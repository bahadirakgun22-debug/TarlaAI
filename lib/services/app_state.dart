import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../services/storage.dart';
import '../services/claude_api.dart' as api;
import '../services/inflation_engine.dart';
import '../constants/products.dart';
import '../constants/app_constants.dart';

final _uuid = Uuid();
String _today() => DateTime.now().toIso8601String().split('T')[0];

class AppState extends ChangeNotifier {
  List<Parcel> parcels = [];
  List<Field> fields = [];
  List<OpTemplate> templates = [];
  InflationData? inflation;
  bool weatherLoading = false, inflationLoading = false, aiLoading = false;
  String? aiResult;
  bool _aiCancelled = false;

  void cancelAI() { _aiCancelled = true; aiLoading = false; aiResult = null; notifyListeners(); }

  Future<void> init() async {
    parcels = await StorageService.loadParcels();
    fields = await StorageService.loadFields();
    templates = await StorageService.loadTemplates();
    inflation = await StorageService.loadInflation();
    if (parcels.isEmpty) _seed();
    if (templates.isEmpty) _seedTemplates();
    notifyListeners();
  }

  void _seed() {
    parcels = [
      Parcel(id: 'p1', name: 'Kuzey Tarla', il: 'Edirne', ilce: 'Merkez', koy: 'Karaağaç', bolge: 'Trakya', area: '120'),
    ];
    fields = [
      Field(id: 'f1', parcelId: 'p1', crop: 'wheat', sowingDate: '2025-10-15', harvestDate: '2026-07-01',
        operations: [
          Operation(id: 'o1', type: 'sowing', date: '2025-10-15', cropType: 'wheat', cropVariety: 'Tosunbey', seedKgDa: '22', notes: 'Tosunbey çeşidi'),
          Operation(id: 'o2', type: 'gubre', date: '2025-10-15', product: 'DAP 18-46', amount: '25 kg/da', notes: 'Taban gübresi', costTotal: 78000),
          Operation(id: 'o3', type: 'gubre', date: '2026-02-20', product: 'Üre %46', amount: '15 kg/da', notes: 'Kardeşlenme', costTotal: 39600),
          Operation(id: 'o4', type: 'ot_ilaci', date: '2026-03-05', product: 'Granstar + Hussar', amount: '20cc+100cc/da', notes: 'Yabancı ot', costTotal: 14400),
        ],
        expenses: [
          Expense(id: 'e1', cat: 'seed', date: '2025-10-10', desc: 'Tosunbey tohum', amount: 42000, unit: 'kg', qty: 2640, unitPrice: 15.9),
          Expense(id: 'e2', cat: 'fuel', date: '2025-10-14', desc: 'Ekim mazotu', amount: 18500, unit: 'lt', qty: 500, unitPrice: 37),
          Expense(id: 'e3', cat: 'rent', date: '2025-09-01', desc: 'Arazi kirası', amount: 96000),
        ],
      ),
    ];
    _save();
  }

  void _seedTemplates() {
    templates = [
      OpTemplate(id: 't1', name: 'DAP 18-46 Taban', category: 'gubre', product: 'DAP 18-46', dose: '25 kg/da'),
      OpTemplate(id: 't2', name: 'Üre %46 Üst Gübre', category: 'gubre', product: 'Üre %46', dose: '15 kg/da'),
      OpTemplate(id: 't3', name: 'CAN %26', category: 'gubre', product: 'CAN %26', dose: '20 kg/da'),
      OpTemplate(id: 't4', name: '20-20-0 Taban', category: 'gubre', product: '20-20-0', dose: '25 kg/da'),
      OpTemplate(id: 't5', name: 'UAN-32 Sıvı Azot', category: 'sulu_gubre', product: 'Sıvı Azot (UAN-32)', dose: '3 lt/da'),
      OpTemplate(id: 't6', name: 'Granstar', category: 'ot_ilaci', product: 'Granstar', dose: '15-20 g/da', notes: 'Geniş yapraklı otlar'),
      OpTemplate(id: 't7', name: 'Hussar', category: 'ot_ilaci', product: 'Hussar', dose: '100 cc/da', notes: 'Dar+geniş yapraklı'),
      OpTemplate(id: 't8', name: 'Axial', category: 'ot_ilaci', product: 'Axial', dose: '45-90 cc/da', notes: 'Yulaf, tilki kuyruğu'),
      OpTemplate(id: 't9', name: 'Kökboğaz İlacı', category: 'kokbogaz', product: 'Carbendazim', dose: '100-150 cc/da'),
      OpTemplate(id: 't10', name: 'Amino Asit Yaprak', category: 'amino_asit', product: 'Amino Asit', dose: '200 cc/da'),
      OpTemplate(id: 't11', name: 'Sürüm (Pulluk)', category: 'surum', notes: 'Derin sürüm'),
      OpTemplate(id: 't12', name: 'Vonvey', category: 'vonvey', notes: 'Toprak hazırlığı'),
      OpTemplate(id: 't13', name: 'Kazık', category: 'kazik', notes: 'Derin kazık'),
    ];
    StorageService.saveTemplates(templates);
  }

  Future<void> _save() async {
    await StorageService.saveParcels(parcels);
    await StorageService.saveFields(fields);
    await StorageService.saveTemplates(templates);
    if (inflation != null) await StorageService.saveInflation(inflation!);
  }

  Parcel? getParcel(String? id) => parcels.where((p) => p.id == id).firstOrNull;
  String fieldName(Field f) => getParcel(f.parcelId)?.name ?? 'Tarla';
  double fieldArea(Field f) => double.tryParse(getParcel(f.parcelId)?.area ?? '0') ?? 0;
  FinanceStats getStats(Field f) { final t = f.harvestDate.isNotEmpty ? f.harvestDate : _today(); return calculateStats(f, fieldArea(f), t, inflation); }
  NPKResult getNPK(Field f) => computeNPK(f.operations, fieldArea(f));
  bool parcelHasActiveCrop(String pid) => fields.any((f) => f.parcelId == pid && !f.hasHarvest);

  // ═══ TEMPLATE CRUD ═══
  void addTemplate(OpTemplate t) { templates.add(t); _save(); notifyListeners(); }
  void editTemplate(OpTemplate t) { final i = templates.indexWhere((x) => x.id == t.id); if (i >= 0) { templates[i] = t; _save(); notifyListeners(); } }
  void removeTemplate(String id) { templates.removeWhere((t) => t.id == id); _save(); notifyListeners(); }

  // ═══ PARCEL CRUD + EDIT ═══
  void addParcel(Parcel p) { parcels.add(p); _save(); notifyListeners(); }
  void editParcel(Parcel p) { final i = parcels.indexWhere((x) => x.id == p.id); if (i >= 0) { parcels[i] = p; _save(); notifyListeners(); } }
  void removeParcel(String id) { parcels.removeWhere((p) => p.id == id); fields.removeWhere((f) => f.parcelId == id); _save(); notifyListeners(); }

  // ═══ FIELD ═══
  void addField(Field f) { fields.add(f); _save(); notifyListeners(); }
  void removeField(String id) { fields.removeWhere((f) => f.id == id); _save(); notifyListeners(); }
  void updateField(String id, void Function(Field) fn) { final f = fields.firstWhere((f) => f.id == id); fn(f); _save(); notifyListeners(); }

  // ═══ Op type → expense category ═══
  String _opToCat(String type) => opCatToExpCat(type);

  // ═══ OPERATIONS — add, edit, delete ═══
  void addOperation(String fId, Operation op) {
    updateField(fId, (f) {
      f.operations.add(op);
      // Auto-create expense if cost entered
      if (op.costTotal > 0) {
        final desc = op.costDesc.isNotEmpty ? op.costDesc : '${findOpType(op.type).label}${op.product.isNotEmpty ? " — ${op.product}" : ""}';
        f.expenses.add(Expense(id: _uuid.v4(), cat: _opToCat(op.type), date: op.date, desc: desc, amount: op.costTotal));
      }
      // Auto-create revenue for harvest
      if (op.type == 'harvest' && op.harvestKg.isNotEmpty && op.salePrice.isNotEmpty) {
        final kg = double.tryParse(op.harvestKg) ?? 0, pr = double.tryParse(op.salePrice) ?? 0;
        if (kg > 0 && pr > 0) f.revenue.add(Revenue(id: _uuid.v4(), date: op.date, desc: 'Hasat satışı', amount: kg * pr, kg: kg, pricePerKg: pr));
      }
    });
  }
  void editOperation(String fId, Operation op) {
    updateField(fId, (f) { final i = f.operations.indexWhere((o) => o.id == op.id); if (i >= 0) f.operations[i] = op; });
  }
  void deleteOp(String fId, String oId) => updateField(fId, (f) => f.operations.removeWhere((o) => o.id == oId));

  void addExpense(String fId, Expense e) => updateField(fId, (f) => f.expenses.add(e));
  void addRevenue(String fId, Revenue r) => updateField(fId, (f) => f.revenue.add(r));
  void addPhoto(String fId, FieldPhoto p) => updateField(fId, (f) => f.photos.add(p));
  void deleteExpense(String fId, String eId) => updateField(fId, (f) => f.expenses.removeWhere((e) => e.id == eId));
  void deleteRevenue(String fId, String rId) => updateField(fId, (f) => f.revenue.removeWhere((r) => r.id == rId));
  void deletePhoto(String fId, String pId) => updateField(fId, (f) => f.photos.removeWhere((p) => p.id == pId));
  void setAiResult(String t) { aiResult = t; notifyListeners(); }

  Future<void> fetchWeather(Field f) async {
    final p = getParcel(f.parcelId); if (p == null) return;
    weatherLoading = true; notifyListeners();
    final d = await api.fetchWeather(p.il.isNotEmpty ? p.il : 'Edirne');
    if (d != null) updateField(f.id, (fld) { fld.weather = d; fld.weatherDate = _today(); });
    weatherLoading = false; notifyListeners();
  }

  Future<void> fetchInflation() async {
    if (inflation != null && inflation!.fetchedDate == _today()) return;
    inflationLoading = true; notifyListeners();
    final d = await api.fetchInflation();
    if (d != null) { inflation = d; await StorageService.saveInflation(d); }
    inflationLoading = false; notifyListeners();
  }

  Future<void> runProductionAI(Field f, String mode) async {
    aiLoading = true; aiResult = null; _aiCancelled = false; notifyListeners();
    final area = fieldArea(f); final pcl = getParcel(f.parcelId);
    final cr = findCrop(f.crop); final npk = getNPK(f);
    final ops = [...f.operations]..sort((a, b) => a.date.compareTo(b.date));
    final opsText = ops.map((o) {
      final t = findOpType(o.type);
      String extra = '';
      if (o.type == 'sowing') extra = ' [${o.cropType.isNotEmpty ? findCrop(o.cropType).label : ""} ${o.cropVariety} ${o.seedKgDa}kg/da]';
      if (o.type == 'harvest' && o.harvestKg.isNotEmpty) extra = ' [${o.harvestKg}kg ${o.salePrice}₺/kg]';
      return '${o.date}: ${t.label} ${o.product} ${o.amount}$extra${o.notes.isNotEmpty ? " — ${o.notes}" : ""}';
    }).join('\n');
    String wT = f.weather?.forecast.map((w) => '${w.date}: ${w.min}°/${w.max}°C ${w.rainMm}mm ${w.cond}').join('\n') ?? '';
    final images = <Map<String, dynamic>>[];
    final photos = [...f.photos]..sort((a, b) => a.date.compareTo(b.date));
    final recent = photos.length > 4 ? photos.sublist(photos.length - 4) : photos;
    for (var i = 0; i < recent.length; i++) {
      if (recent[i].base64 != null) images.add({'base64': recent[i].base64, 'label': '[FOTO ${i + 1} — ${recent[i].date} — ${recent[i].typeLabel}]'});
    }
    final ctx = '${cr.label} ${cr.emoji} | ${pcl?.name} | $area da | ${pcl?.il}/${pcl?.ilce} ${pcl?.koy} ${pcl?.bolge}\nEkim: ${f.sowingDate} | Bugün: ${_today()}\nNPK: N:${npk.n} P:${npk.p} K:${npk.k} kg/da\nİŞLEMLER:\n$opsText\nHAVA:\n$wT\nPROSPEKTÜS:\n${buildProductSpecs(f.operations)}\n\nAnaliz modu: $mode';
    try {
      final r = await api.runProductionAI(context: ctx, images: images);
      if (_aiCancelled) return;
      aiResult = r;
      updateField(f.id, (fld) => fld.analyses.add(Analysis(id: _uuid.v4(), date: _today(), text: r, mode: mode, photoCount: images.length)));
    } catch (e) { if (!_aiCancelled) aiResult = '⚠️ Hata: $e'; }
    aiLoading = false; notifyListeners();
  }

  Future<void> runFinanceAI(Field f) async {
    aiLoading = true; aiResult = null; _aiCancelled = false; notifyListeners();
    final stats = getStats(f); final cr = findCrop(f.crop);
    final items = stats.adjExpenses.map((e) => '${e.date} ${e.cat} ${e.desc}: ₺${e.amount.round()} → ₺${e.real.round()} (+₺${e.iDiff.round()}, ${e.mo}ay)').join('\n');
    final ctx = '${cr.label} | ${fieldArea(f)} da\nNom: ₺${stats.totalNom.round()} | Reel: ₺${stats.totalReal.round()} (+₺${stats.inflDiff.round()}) | Gelir: ₺${stats.totalRev.round()}\nKALEM:\n$items\nTÜFE: %${inflation?.annualCPI ?? "?"} | Mevduat: %${inflation?.depositRate ?? "?"}\n3 SENARYO KÂRLILIK analiz et.';
    try {
      final r = await api.runFinanceAI(context: ctx);
      if (_aiCancelled) return;
      aiResult = r;
      updateField(f.id, (fld) => fld.analyses.add(Analysis(id: _uuid.v4(), date: _today(), text: r, mode: 'finance')));
    } catch (e) { if (!_aiCancelled) aiResult = '⚠️ Hata: $e'; }
    aiLoading = false; notifyListeners();
  }

  String uid() => _uuid.v4();
  String today() => _today();
}
