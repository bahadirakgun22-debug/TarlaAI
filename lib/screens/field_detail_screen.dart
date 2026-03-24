import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../constants/app_constants.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../widgets/common.dart';

final _uuid = Uuid();

class FieldDetailScreen extends StatefulWidget {
  final AppState state; final String fieldId;
  const FieldDetailScreen({required this.state, required this.fieldId, super.key});
  @override State<FieldDetailScreen> createState() => _S();
}

class _S extends State<FieldDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tc;
  Field get f => widget.state.fields.firstWhere((f) => f.id == widget.fieldId);

  @override void initState() { super.initState(); _tc = TabController(length: 4, vsync: this); widget.state.addListener(_r);
    WidgetsBinding.instance.addPostFrameCallback((_) { if (f.weather == null || f.weatherDate != widget.state.today()) widget.state.fetchWeather(f); }); }
  void _r() { if (mounted) setState(() {}); }
  @override void dispose() { _tc.dispose(); widget.state.removeListener(_r); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final pcl = widget.state.getParcel(f.parcelId);
    final cr = findCrop(f.crop);
    final npk = widget.state.getNPK(f);

    return Scaffold(
      appBar: AppBar(title: Text(pcl?.name ?? 'Tarla')),
      body: ListView(padding: const EdgeInsets.fromLTRB(14, 0, 14, 50), children: [
        // Header
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: C.border), boxShadow: [BoxShadow(color: C.shadow, blurRadius: 4, offset: const Offset(0, 2))]),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Text(cr.emoji, style: const TextStyle(fontSize: 26)), const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [AppBadge(cr.label, color: cr.color), const SizedBox(width: 8), Text('${pcl?.area ?? "0"} da', style: GoogleFonts.ibmPlexMono(fontSize: 12, color: C.textMuted))]),
                if (pcl != null) Padding(padding: const EdgeInsets.only(top: 3), child: Text('${pcl.il}/${pcl.ilce} · ${pcl.koy}', style: GoogleFonts.dmSans(fontSize: 11, color: C.textMuted))),
              ]))]),
            if (f.sowingDate.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text('Ekim: ${isoToDisplay(f.sowingDate)} · ${daysBetween(f.sowingDate, widget.state.today())} gün', style: GoogleFonts.dmSans(fontSize: 13, color: C.textDim))),
            if (npk.n > 0 || npk.p > 0) Padding(padding: const EdgeInsets.only(top: 8), child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: C.accentLight, borderRadius: BorderRadius.circular(10)),
              child: Text('N: ${npk.n}  ·  P: ${npk.p}  ·  K: ${npk.k}  kg/da', style: GoogleFonts.ibmPlexMono(fontSize: 13, fontWeight: FontWeight.w600, color: C.accent)))),
          ])),

        const SizedBox(height: 12),
        // Weather
        if (f.weather != null && f.weather!.forecast.isNotEmpty) ...[
          Text('Hava Tahmini — 7 Gün', style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w700, color: C.text)),
          const SizedBox(height: 8),
          SizedBox(height: 120, child: ListView(scrollDirection: Axis.horizontal, children: f.weather!.forecast.map((d) => Padding(padding: const EdgeInsets.only(right: 8),
            child: WeatherChip(date: d.date, min: d.min, max: d.max, rain: d.rainMm, rainProb: d.rainProb, wind: d.wind, cond: d.cond))).toList())),
          const SizedBox(height: 12),
        ],

        // Actions — photo now has camera+gallery
        Row(children: [
          _act('İşlem', Icons.add_circle_outline, C.accent, () => _showOpForm(context, null)),
          const SizedBox(width: 8),
          _act('Fotoğraf', Icons.photo_camera_outlined, C.gold, () => _showPhotoOptions(context)),
        ]),
        const SizedBox(height: 12),

        // AI — with cancel button
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: C.accentLight, borderRadius: BorderRadius.circular(14), border: Border.all(color: C.accent.withValues(alpha: 0.2))),
          child: Column(children: [
            Row(children: [const Icon(Icons.auto_awesome, size: 16, color: C.accent), const SizedBox(width: 8), Text('Üretim AI', style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w700, color: C.accent))]),
            const SizedBox(height: 10),
            if (widget.state.aiLoading)
              Row(children: [
                Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(color: C.accent, borderRadius: BorderRadius.circular(10)),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                    const SizedBox(width: 10),
                    Text('Analiz yapılıyor...', style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                  ]))),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: () { widget.state.cancelAI(); },
                  style: ElevatedButton.styleFrom(backgroundColor: C.danger, minimumSize: const Size(60, 44), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  child: Text('İptal', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, color: Colors.white))),
              ])
            else
              SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => _runAI('full'),
                style: ElevatedButton.styleFrom(backgroundColor: C.accent, minimumSize: const Size.fromHeight(44)),
                child: Text('Tam Analiz', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, color: Colors.white)))),
            if (!widget.state.aiLoading) ...[
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: OutlinedButton(onPressed: f.photos.isEmpty ? null : () => _runAI('photo'), style: OutlinedButton.styleFrom(foregroundColor: C.accent, side: const BorderSide(color: C.accent)), child: const Text('Fotoğraf'))),
                const SizedBox(width: 8),
                Expanded(child: OutlinedButton(onPressed: () => _runAI('weather'), style: OutlinedButton.styleFrom(foregroundColor: C.accent, side: const BorderSide(color: C.accent)), child: const Text('Hava'))),
              ]),
            ],
          ])),
        const SizedBox(height: 12),

        // Tabs
        Container(decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(10)),
          child: TabBar(controller: _tc, indicatorSize: TabBarIndicatorSize.tab,
            indicator: BoxDecoration(color: C.accent, borderRadius: BorderRadius.circular(8)),
            labelColor: Colors.white, unselectedLabelColor: C.textDim,
            labelStyle: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w700),
            tabs: [Tab(text: 'İşlem (${f.operations.length})'), Tab(text: 'Foto (${f.photos.length})'), const Tab(text: 'Hava'), Tab(text: 'AI (${f.analyses.where((a) => a.mode != "finance").length})')],
          )),
        const SizedBox(height: 12),

        ListenableBuilder(listenable: _tc, builder: (_, __) {
          switch (_tc.index) { case 0: return _opsTab(); case 1: return _photosTab(); case 2: return _weatherTab(); case 3: return _aiTab(); default: return const SizedBox(); }
        }),
      ]),
    );
  }

  // ═══ OPS TAB ═══
  Widget _opsTab() {
    final ops = [...f.operations]..sort((a, b) => b.date.compareTo(a.date));
    if (ops.isEmpty) return const EmptyState('İşlem yok', icon: Icons.assignment_outlined);
    return Column(children: ops.map((op) {
      final t = findOpType(op.type);
      final cr = op.cropType.isNotEmpty ? findCrop(op.cropType) : null;
      return Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: C.card, border: Border.all(color: C.border), borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: C.shadow, blurRadius: 2, offset: const Offset(0, 1))]),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 36, height: 36, decoration: BoxDecoration(color: t.color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: Icon(opIcon(t.icon), size: 18, color: t.color)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.label, style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: C.text)),
            Text(isoToDisplay(op.date), style: GoogleFonts.dmSans(fontSize: 11, color: C.textMuted)),
            if (op.type == 'sowing' && cr != null) Text('${cr.emoji} ${cr.label} — ${op.cropVariety} · ${op.seedKgDa} kg/da', style: GoogleFonts.ibmPlexMono(fontSize: 11, color: C.accent)),
            if (op.product.isNotEmpty) Text('${op.product}${op.amount.isNotEmpty ? " · ${op.amount}" : ""}', style: GoogleFonts.ibmPlexMono(fontSize: 11, color: C.accentDim)),
            if (op.fuelLt.isNotEmpty) Text('⛽ ${op.fuelLt} lt mazot', style: GoogleFonts.ibmPlexMono(fontSize: 11, color: C.rose)),
            if (op.harvestKg.isNotEmpty) Text('🌾 ${op.harvestKg} kg${op.salePrice.isNotEmpty ? " · ${op.salePrice} ₺/kg" : ""}', style: GoogleFonts.ibmPlexMono(fontSize: 11, color: C.wheat)),
            if (op.costTotal > 0) Text('💰 ${fmtMoney(op.costTotal)}', style: GoogleFonts.ibmPlexMono(fontSize: 11, fontWeight: FontWeight.w600, color: C.rose)),
            if (op.notes.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 3), child: Text(op.notes, style: GoogleFonts.dmSans(fontSize: 12, color: C.textDim))),
          ])),
          Column(children: [
            IconButton(icon: const Icon(Icons.edit_outlined, size: 16, color: C.accentDim), onPressed: () => _showOpForm(context, op), padding: EdgeInsets.zero, constraints: const BoxConstraints()),
            IconButton(icon: Icon(Icons.delete_outline, size: 16, color: C.danger.withValues(alpha: 0.5)), onPressed: () => widget.state.deleteOp(f.id, op.id), padding: EdgeInsets.zero, constraints: const BoxConstraints()),
          ]),
        ]));
    }).toList());
  }

  Widget _photosTab() {
    final photos = [...f.photos]..sort((a, b) => b.date.compareTo(a.date));
    if (photos.isEmpty) return const EmptyState('Fotoğraf yok', icon: Icons.photo_library_outlined);
    return GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 0.85),
      itemCount: photos.length, itemBuilder: (_, i) {
        final p = photos[i];
        return Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: C.border)), clipBehavior: Clip.hardEdge,
          child: Column(children: [
            Expanded(child: p.base64 != null ? Image.memory(base64Decode(p.base64!), fit: BoxFit.cover, width: double.infinity) : Container(color: C.bg)),
            Container(padding: const EdgeInsets.all(8), color: C.card, child: Row(children: [
              Expanded(child: Text('${isoToDisplay(p.date)} · ${p.typeLabel}', style: GoogleFonts.dmSans(fontSize: 10, color: C.textDim))),
              GestureDetector(onTap: () => widget.state.deletePhoto(f.id, p.id), child: Icon(Icons.delete_outline, size: 14, color: C.danger.withValues(alpha: 0.5))),
            ])),
          ]));
      });
  }

  Widget _weatherTab() {
    if (f.weather == null || f.weather!.forecast.isEmpty) return const EmptyState('Hava verisi yüklenmemiş', icon: Icons.cloud_outlined);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('7 Gün Tahmini', style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w700, color: C.text)),
        widget.state.weatherLoading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: C.sky))
          : IconButton(icon: const Icon(Icons.refresh, size: 18, color: C.textMuted), onPressed: () => widget.state.fetchWeather(f)),
      ]),
      const SizedBox(height: 8),
      ...f.weather!.forecast.map((d) => Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: C.card, border: Border.all(color: d.min <= 0 ? C.danger.withValues(alpha: 0.3) : C.border), borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          SizedBox(width: 75, child: Text(isoToDisplay(d.date), style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600, color: C.textDim))),
          Expanded(child: Text(d.cond, style: GoogleFonts.dmSans(fontSize: 13, color: C.text))),
          Text('${d.min}°/${d.max}°', style: GoogleFonts.ibmPlexMono(fontSize: 16, fontWeight: FontWeight.w700, color: d.min <= 0 ? C.danger : C.text)),
          if (d.rainMm > 0 || (d.rainProb ?? 0) > 20) Padding(padding: const EdgeInsets.only(left: 8), child: Row(children: [const Icon(Icons.water_drop, size: 14, color: C.sky), Text(d.rainMm > 0 ? ' ${d.rainMm}mm' : ' %${d.rainProb}', style: GoogleFonts.ibmPlexMono(fontSize: 12, color: C.sky))])),
        ]))),
    ]);
  }

  Widget _aiTab() {
    if (widget.state.aiLoading) return Container(padding: const EdgeInsets.all(28), decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(14)),
      child: Column(children: [
        const AppSpinner(), const SizedBox(height: 14),
        Text('AI Analiz Yapılıyor...', style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600, color: C.accent)),
        const SizedBox(height: 10),
        OutlinedButton(onPressed: () => widget.state.cancelAI(), style: OutlinedButton.styleFrom(foregroundColor: C.danger, side: const BorderSide(color: C.danger)),
          child: Text('İptal Et', style: GoogleFonts.dmSans(fontWeight: FontWeight.w600))),
      ]));
    if (widget.state.aiResult != null) return Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: C.card, border: Border.all(color: C.accent.withValues(alpha: 0.15)), borderRadius: BorderRadius.circular(14)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [const Icon(Icons.auto_awesome, size: 16, color: C.accent), const SizedBox(width: 8), Text('AI Rapor', style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w700, color: C.accent))]),
        const Divider(height: 20),
        SelectableText(widget.state.aiResult!, style: GoogleFonts.dmSans(fontSize: 13.5, color: C.text, height: 1.8)),
      ]));
    final list = f.analyses.where((a) => a.mode != 'finance').toList()..sort((a, b) => b.date.compareTo(a.date));
    if (list.isEmpty) return const EmptyState('AI analizi başlatın', icon: Icons.auto_awesome);
    return Column(children: list.map((a) => Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: C.card, border: Border.all(color: C.border), borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          AppBadge({'full':'Tam','photo':'Foto','weather':'Hava'}[a.mode] ?? a.mode, color: C.accent),
          Text(isoToDisplay(a.date), style: GoogleFonts.dmSans(fontSize: 10, color: C.textMuted)),
        ]),
        const SizedBox(height: 8),
        Text(a.text, maxLines: 5, overflow: TextOverflow.ellipsis, style: GoogleFonts.dmSans(fontSize: 12, color: C.textDim, height: 1.6)),
        TextButton(onPressed: () { widget.state.setAiResult(a.text); _tc.animateTo(3); }, child: Text('Tamamını Oku →', style: GoogleFonts.dmSans(fontSize: 11, color: C.accent))),
      ]))).toList());
  }

  // ═══ HELPERS ═══
  Widget _act(String t, IconData ic, Color c, VoidCallback fn) => Expanded(child: ElevatedButton.icon(
    onPressed: fn, icon: Icon(ic, size: 16, color: Colors.white), label: Text(t, style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
    style: ElevatedButton.styleFrom(backgroundColor: c, minimumSize: const Size.fromHeight(44), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))));

  void _runAI(String mode) async { await widget.state.runProductionAI(f, mode); if (mounted) _tc.animateTo(3); }

  // ═══ PHOTO — Camera + Gallery ═══
  void _showPhotoOptions(BuildContext context) {
    showModalBottomSheet(context: context, backgroundColor: C.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Fotoğraf Ekle', style: GoogleFonts.dmSans(fontSize: 18, fontWeight: FontWeight.w700, color: C.text)),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _photoBtn('Kamera', Icons.camera_alt, C.accent, () { Navigator.pop(context); _pickPhoto(ImageSource.camera); })),
            const SizedBox(width: 12),
            Expanded(child: _photoBtn('Galeri', Icons.photo_library, C.gold, () { Navigator.pop(context); _pickPhoto(ImageSource.gallery); })),
          ]),
          const SizedBox(height: 8),
        ])),
    );
  }

  Widget _photoBtn(String t, IconData ic, Color c, VoidCallback fn) => GestureDetector(onTap: fn,
    child: Container(padding: const EdgeInsets.symmetric(vertical: 24), decoration: BoxDecoration(color: c.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(14), border: Border.all(color: c.withValues(alpha: 0.2))),
      child: Column(children: [Icon(ic, size: 36, color: c), const SizedBox(height: 8), Text(t, style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: c))])));

  Future<void> _pickPhoto(ImageSource source) async {
    final img = await ImagePicker().pickImage(source: source, maxWidth: 1024, imageQuality: 75);
    if (img == null) return;
    widget.state.addPhoto(f.id, FieldPhoto(id: _uuid.v4(), date: widget.state.today(), base64: base64Encode(await img.readAsBytes()), name: img.name));
  }

  // ═══ OPERATION FORM — uses templates ═══
  void _showOpForm(BuildContext context, Operation? existing) {
    final isEdit = existing != null;
    String opType = existing?.type ?? 'sowing';
    String sowCrop = existing?.cropType ?? f.crop;
    String? selectedTemplateId;
    final c = <String, TextEditingController>{
      'date': TextEditingController(text: isEdit ? isoToDisplay(existing.date) : todayDisplay()),
      'product': TextEditingController(text: existing?.product ?? ''),
      'amount': TextEditingController(text: existing?.amount ?? ''),
      'notes': TextEditingController(text: existing?.notes ?? ''),
      'variety': TextEditingController(text: existing?.cropVariety ?? ''),
      'seedKg': TextEditingController(text: existing?.seedKgDa ?? ''),
      'fuelLt': TextEditingController(text: existing?.fuelLt ?? ''),
      'harvKg': TextEditingController(text: existing?.harvestKg ?? ''),
      'salePr': TextEditingController(text: existing?.salePrice ?? ''),
      'cost': TextEditingController(text: existing != null && existing.costTotal > 0 ? existing.costTotal.round().toString() : ''),
      'costDesc': TextEditingController(text: existing?.costDesc ?? ''),
    };

    void applyTemplate(OpTemplate t, void Function(void Function()) setSt) {
      setSt(() {
        opType = t.category;
        selectedTemplateId = t.id;
        c['product']!.text = t.product;
        c['amount']!.text = t.dose;
        c['notes']!.text = t.notes;
        if (t.defaultCost > 0) c['cost']!.text = t.defaultCost.round().toString();
        c['costDesc']!.text = t.name;
      });
    }

    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: C.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(builder: (ctx, setSt) {
        // Templates filtered by current opType
        final matchingTemplates = widget.state.templates.where((t) => t.category == opType).toList();

        return Padding(
        padding: EdgeInsets.fromLTRB(16, 20, 16, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(isEdit ? 'İşlem Düzenle' : 'İşlem Ekle', style: GoogleFonts.dmSans(fontSize: 20, fontWeight: FontWeight.w700, color: C.text)),
          const SizedBox(height: 14),

          // İşlem tipi seçici
          Text('İŞLEM TİPİ', style: GoogleFonts.dmSans(fontSize: 11, color: C.textMuted, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Wrap(spacing: 6, runSpacing: 6, children: opCategories.map((cat) => GestureDetector(
            onTap: () => setSt(() { opType = cat.value; selectedTemplateId = null; }),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: opType == cat.value ? cat.color.withValues(alpha: 0.15) : C.bg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: opType == cat.value ? cat.color : C.border, width: opType == cat.value ? 2 : 1)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(opIcon(cat.icon), size: 14, color: opType == cat.value ? cat.color : C.textMuted),
                const SizedBox(width: 4),
                Text(cat.label, style: GoogleFonts.dmSans(fontSize: 11, fontWeight: opType == cat.value ? FontWeight.w700 : FontWeight.w500, color: opType == cat.value ? cat.color : C.text)),
              ])),
          )).toList()),
          const SizedBox(height: 12),

          // Tanımlı işlemlerden seç (template picker)
          if (opType != 'sowing' && opType != 'harvest' && matchingTemplates.isNotEmpty) ...[
            Text('TANIMLI İŞLEMLERDEN SEÇ', style: GoogleFonts.dmSans(fontSize: 11, color: C.textMuted, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Wrap(spacing: 6, runSpacing: 6, children: matchingTemplates.map((t) => GestureDetector(
              onTap: () => applyTemplate(t, setSt),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: selectedTemplateId == t.id ? C.accent.withValues(alpha: 0.12) : C.bg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: selectedTemplateId == t.id ? C.accent : C.border, width: selectedTemplateId == t.id ? 2 : 1)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.name, style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600, color: selectedTemplateId == t.id ? C.accent : C.text)),
                  if (t.dose.isNotEmpty) Text(t.dose, style: GoogleFonts.ibmPlexMono(fontSize: 10, color: C.textMuted)),
                ])),
            )).toList()),
            const SizedBox(height: 12),
          ],

          DatePickerInput(label: 'TARİH', controller: c['date']!),
          const SizedBox(height: 10),

          // ─── EKİM ───
          if (opType == 'sowing') ...[
            Text('EKİLECEK ÜRÜN', style: GoogleFonts.dmSans(fontSize: 11, color: C.textMuted, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Wrap(spacing: 6, runSpacing: 6, children: crops.map((cr) => GestureDetector(
              onTap: () => setSt(() => sowCrop = cr.value),
              child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(color: sowCrop == cr.value ? cr.color.withValues(alpha: 0.15) : C.bg, borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: sowCrop == cr.value ? cr.color : C.border, width: sowCrop == cr.value ? 2 : 1)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [Text(cr.emoji, style: const TextStyle(fontSize: 16)), const SizedBox(width: 4),
                  Text(cr.label, style: GoogleFonts.dmSans(fontSize: 12, fontWeight: sowCrop == cr.value ? FontWeight.w700 : FontWeight.w500, color: sowCrop == cr.value ? cr.color : C.text))])),
            )).toList()),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(flex: 2, child: AppInput(label: 'ÇEŞİT', hint: 'Tosunbey', controller: c['variety']!)),
              const SizedBox(width: 8),
              Expanded(child: AppInput(label: 'KG/DA', hint: '22', controller: c['seedKg']!, keyboardType: TextInputType.number)),
            ]),
          ],

          // ─── GÜBRE, OT İLACI, KÖKBOĞAZ, AMİNO ASİT, SULU GÜBRE ───
          if (['gubre', 'sulu_gubre', 'ot_ilaci', 'kokbogaz', 'amino_asit'].contains(opType)) ...[
            AppInput(label: 'ÜRÜN ADI', hint: 'DAP 18-46, Granstar...', controller: c['product']!),
            const SizedBox(height: 8),
            AppInput(label: 'DOZAJ', hint: '25 kg/da, 100 cc/da...', controller: c['amount']!),
          ],

          // ─── HASAT ───
          if (opType == 'harvest') ...[
            Row(children: [
              Expanded(child: AppInput(label: 'TOPLAM KG', hint: '48000', controller: c['harvKg']!, keyboardType: TextInputType.number)),
              const SizedBox(width: 8),
              Expanded(child: AppInput(label: '₺/KG', hint: '9.50', controller: c['salePr']!, keyboardType: TextInputType.number)),
            ]),
          ],

          // ─── TOPRAK İŞLEME (sürüm, vonvey, aysan, kazık, salyangoz, biçim) ───
          if (['surum', 'vonvey', 'aysan', 'kazik', 'salyangoz', 'bicim', 'other'].contains(opType)) ...[
            AppInput(label: 'AÇIKLAMA', hint: 'Detaylar...', controller: c['product']!),
          ],

          // ─── MALİYET (hasat hariç tümü) ───
          if (opType != 'harvest') ...[
            const SizedBox(height: 14),
            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: C.goldLight, borderRadius: BorderRadius.circular(10)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('💰 MALİYET (Opsiyonel)', style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w700, color: C.gold)),
                Text('Girilirse otomatik gider kaydı oluşturulur', style: GoogleFonts.dmSans(fontSize: 10, color: C.textMuted)),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(flex: 2, child: AppInput(label: 'TUTAR (₺)', hint: '5000', controller: c['cost']!, keyboardType: TextInputType.number)),
                  const SizedBox(width: 8),
                  Expanded(flex: 3, child: AppInput(label: 'AÇIKLAMA', hint: 'DAP gübresi 3 ton', controller: c['costDesc']!)),
                ]),
              ])),
          ],

          const SizedBox(height: 10),
          AppInput(label: 'NOT', hint: 'Gözlemler...', controller: c['notes']!, maxLines: 2),
          const SizedBox(height: 16),

          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () {
              if (c['date']!.text.isEmpty) {
                ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('Tarih seçmeden kaydedemezsiniz!'), backgroundColor: C.danger));
                return;
              }
              final op = Operation(
                id: existing?.id ?? _uuid.v4(), type: opType,
                date: dateToIso(c['date']!.text),
                product: c['product']!.text, amount: c['amount']!.text, notes: c['notes']!.text,
                cropType: sowCrop, cropVariety: c['variety']!.text, seedKgDa: c['seedKg']!.text,
                fuelLt: c['fuelLt']!.text, harvestKg: c['harvKg']!.text, salePrice: c['salePr']!.text,
                costTotal: double.tryParse(c['cost']!.text) ?? 0, costDesc: c['costDesc']!.text,
              );
              if (isEdit) { widget.state.editOperation(f.id, op); }
              else { widget.state.addOperation(f.id, op); }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: C.accent, minimumSize: const Size.fromHeight(48)),
            child: Text(isEdit ? 'Güncelle' : (opType == 'harvest' ? 'Hasat Kaydet + Gelir' : 'Kaydet'), style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, color: Colors.white)),
          )),
        ])));
      }),
    );
  }
}
