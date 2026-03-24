import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../constants/app_constants.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../widgets/common.dart';

final _uuid = Uuid();

class FieldFinanceScreen extends StatefulWidget {
  final AppState state; final String fieldId;
  const FieldFinanceScreen({required this.state, required this.fieldId, super.key});
  @override State<FieldFinanceScreen> createState() => _S();
}

class _S extends State<FieldFinanceScreen> {
  int _tab = 0;
  Field get f => widget.state.fields.firstWhere((f) => f.id == widget.fieldId);
  @override void initState() { super.initState(); widget.state.addListener(_r); widget.state.fetchInflation(); }
  void _r() { if (mounted) setState(() {}); }
  @override void dispose() { widget.state.removeListener(_r); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final pcl = widget.state.getParcel(f.parcelId);
    final cr = findCrop(f.crop);
    final stats = widget.state.getStats(f);

    return Scaffold(
      appBar: AppBar(title: Text('${pcl?.name ?? "Tarla"} — Finans')),
      body: ListView(padding: const EdgeInsets.fromLTRB(14, 8, 14, 50), children: [
        // Header
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: C.goldLight, borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            Text(cr.emoji, style: const TextStyle(fontSize: 24)), const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Text(pcl?.name ?? '?', style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w600, color: C.text)), const SizedBox(width: 8), AppBadge(cr.label, color: cr.color)]),
              Text('${pcl?.area ?? "0"} da · ${f.expenses.length} gider · ${f.revenue.length} gelir', style: GoogleFonts.dmSans(fontSize: 11, color: C.textDim)),
            ])),
          ])),
        const SizedBox(height: 12),

        // AI button with cancel
        if (widget.state.aiLoading)
          Row(children: [
            Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: C.gold, borderRadius: BorderRadius.circular(12)),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                const SizedBox(width: 10),
                Text('Analiz yapılıyor...', style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
              ]))),
            const SizedBox(width: 8),
            ElevatedButton(onPressed: () => widget.state.cancelAI(),
              style: ElevatedButton.styleFrom(backgroundColor: C.danger, minimumSize: const Size(60, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: Text('İptal', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, color: Colors.white))),
          ])
        else
        SizedBox(width: double.infinity, child: ElevatedButton.icon(
          onPressed: () { widget.state.runFinanceAI(f); setState(() => _tab = 3); },
          icon: const Icon(Icons.auto_awesome, size: 16, color: Colors.white),
          label: Text('AI Kârlılık Analizi (3 Senaryo)', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, color: Colors.white)),
          style: ElevatedButton.styleFrom(backgroundColor: C.gold, minimumSize: const Size.fromHeight(48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        )),
        const SizedBox(height: 14),

        // Tabs
        Container(decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(10)),
          child: Row(children: [0, 1, 2, 3].map((i) => Expanded(child: GestureDetector(onTap: () => setState(() => _tab = i),
            child: Container(padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(color: _tab == i ? C.gold : Colors.transparent, borderRadius: BorderRadius.circular(8)),
              child: Text(['Özet', 'Giderler', 'Gelirler', 'AI'][i], textAlign: TextAlign.center, style: GoogleFonts.dmSans(fontSize: 12, fontWeight: _tab == i ? FontWeight.w700 : FontWeight.w400, color: _tab == i ? Colors.white : C.textDim)))))).toList())),
        const SizedBox(height: 14),

        if (_tab == 0) _summary(stats),
        if (_tab == 1) _expenses(stats),
        if (_tab == 2) _revenues(),
        if (_tab == 3) _ai(),
      ]),
    );
  }

  Widget _summary(stats) => Column(children: [
    Row(children: [
      Expanded(child: StatCard(label: 'NOMİNAL', value: fmtMoney(stats.totalNom), sub: '${fmtMoney(stats.totalNom / stats.area)}/da', color: C.rose)),
      const SizedBox(width: 6),
      Expanded(child: StatCard(label: 'REEL (TÜFE)', value: fmtMoney(stats.totalReal), sub: '+${fmtMoney(stats.inflDiff)}', color: C.danger)),
      const SizedBox(width: 6),
      Expanded(child: StatCard(label: 'FIRSAT', value: fmtMoney(stats.totalOpp), sub: '+${fmtMoney(stats.oppDiff)}', color: C.warn)),
    ]),
    if (stats.totalRev > 0) ...[
      const SizedBox(height: 12),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: (stats.totalRev - stats.totalReal >= 0 ? C.profit : C.loss).withValues(alpha: 0.06), borderRadius: BorderRadius.circular(14)),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _pCol('Nom.Kâr', stats.totalRev - stats.totalNom),
          _pCol('Reel Kâr', stats.totalRev - stats.totalReal),
          _pCol('Fırsat Dahil', stats.totalRev - stats.totalOpp),
        ])),
    ],
    if (stats.byCategory.isNotEmpty) ...[
      const SizedBox(height: 14),
      Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: C.card, border: Border.all(color: C.border), borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('GİDER DAĞILIMI', style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w700, color: C.textMuted)),
          const SizedBox(height: 10),
          ...stats.byCategory.entries.toList().map((e) {
            final ci = findExpCat(e.key);
            final pct = stats.totalReal > 0 ? e.value.real / stats.totalReal * 100 : 0;
            return Padding(padding: const EdgeInsets.only(bottom: 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(ci.label, style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600, color: C.text)),
                Text(fmtMoney(e.value.real), style: GoogleFonts.ibmPlexMono(fontSize: 12, fontWeight: FontWeight.w600, color: ci.color)),
              ]),
              const SizedBox(height: 4),
              ClipRRect(borderRadius: BorderRadius.circular(3), child: LinearProgressIndicator(value: pct / 100, minHeight: 5, backgroundColor: C.border, color: ci.color)),
            ]));
          }),
        ])),
    ],
  ]);

  Widget _pCol(String l, double v) => Column(children: [
    Text(l, style: GoogleFonts.dmSans(fontSize: 10, color: C.textMuted)),
    Text(fmtMoney(v), style: GoogleFonts.ibmPlexMono(fontSize: 16, fontWeight: FontWeight.w700, color: v >= 0 ? C.profit : C.loss)),
  ]);

  Widget _expenses(stats) => Column(children: [
    SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: () => _addExp(context), icon: const Icon(Icons.add, size: 16), label: const Text('Gider Ekle'),
      style: OutlinedButton.styleFrom(foregroundColor: C.accent, side: const BorderSide(color: C.accent), minimumSize: const Size.fromHeight(42)))),
    const SizedBox(height: 10),
    if (f.expenses.isEmpty) const EmptyState('Gider kaydı yok')
    else ...stats.adjExpenses.reversed.map((e) { final ci = findExpCat(e.cat);
      return Container(margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: C.card, border: Border.all(color: C.border), borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.desc.isNotEmpty ? e.desc : ci.label, style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600, color: C.text)),
            Text('${isoToDisplay(e.date)} · ${ci.label} · ${e.mo} ay', style: GoogleFonts.dmSans(fontSize: 10, color: C.textMuted)),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(fmtMoney(e.amount), style: GoogleFonts.ibmPlexMono(fontSize: 13, fontWeight: FontWeight.w600, color: C.rose)),
            if (e.iDiff > 50) Text('→ ${fmtMoney(e.real)} (+${fmtMoney(e.iDiff)})', style: GoogleFonts.ibmPlexMono(fontSize: 9, color: C.warn)),
          ]),
        ]));
    }),
  ]);

  Widget _revenues() => Column(children: [
    SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: () => _addRev(context), icon: const Icon(Icons.add, size: 16), label: const Text('Gelir Ekle'),
      style: OutlinedButton.styleFrom(foregroundColor: C.accent, side: const BorderSide(color: C.accent), minimumSize: const Size.fromHeight(42)))),
    const SizedBox(height: 10),
    if (f.revenue.isEmpty) const EmptyState('Satış kaydı yok')
    else ...f.revenue.reversed.map((r) => Container(margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: C.card, border: Border.all(color: C.accent.withValues(alpha: 0.1)), borderRadius: BorderRadius.circular(12)),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(r.desc.isNotEmpty ? r.desc : 'Satış', style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600, color: C.text)),
          Text(isoToDisplay(r.date), style: GoogleFonts.dmSans(fontSize: 10, color: C.textMuted)),
          if (r.kg > 0) Text('${r.kg} kg × ${fmtMoney(r.pricePerKg)}/kg', style: GoogleFonts.ibmPlexMono(fontSize: 10, color: C.textDim)),
        ]),
        Text(fmtMoney(r.amount), style: GoogleFonts.ibmPlexMono(fontSize: 15, fontWeight: FontWeight.w700, color: C.accent)),
      ]))),
  ]);

  Widget _ai() {
    if (widget.state.aiLoading) return Container(padding: const EdgeInsets.all(28), decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(14)),
      child: Column(children: [const AppSpinner(color: C.gold), const SizedBox(height: 14), Text('Finansal AI...', style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600, color: C.gold)),
        const SizedBox(height: 10),
        OutlinedButton(onPressed: () => widget.state.cancelAI(), style: OutlinedButton.styleFrom(foregroundColor: C.danger, side: const BorderSide(color: C.danger)),
          child: Text('İptal Et', style: GoogleFonts.dmSans(fontWeight: FontWeight.w600)))]));
    if (widget.state.aiResult != null) return Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: C.card, border: Border.all(color: C.gold.withValues(alpha: 0.15)), borderRadius: BorderRadius.circular(14)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [const Icon(Icons.auto_awesome, size: 16, color: C.gold), const SizedBox(width: 8), Text('Finansal Rapor', style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w700, color: C.gold))]),
        const Divider(height: 20),
        SelectableText(widget.state.aiResult!, style: GoogleFonts.dmSans(fontSize: 13.5, color: C.text, height: 1.8)),
      ]));
    final list = f.analyses.where((a) => a.mode == 'finance').toList()..sort((a, b) => b.date.compareTo(a.date));
    if (list.isEmpty) return const EmptyState('Finansal AI analizi başlatın', icon: Icons.auto_awesome);
    return Column(children: list.map((a) => Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: C.card, border: Border.all(color: C.border), borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const AppBadge('Maliyet Analizi', color: C.gold),
          Text(isoToDisplay(a.date), style: GoogleFonts.dmSans(fontSize: 10, color: C.textMuted)),
        ]),
        const SizedBox(height: 8),
        Text(a.text, maxLines: 5, overflow: TextOverflow.ellipsis, style: GoogleFonts.dmSans(fontSize: 12, color: C.textDim, height: 1.6)),
        TextButton(onPressed: () { widget.state.setAiResult(a.text); setState(() => _tab = 3); }, child: Text('Tamamını Oku →', style: GoogleFonts.dmSans(fontSize: 11, color: C.gold))),
      ]))).toList());
  }

  // ═══ FORMS ═══
  void _addExp(BuildContext context) {
    String cat = 'fuel', unit = 'lt';
    final c = {for (final k in ['date','desc','qty','up','total']) k: TextEditingController()};
    c['date']!.text = todayDisplay();
    void calc() { final q = double.tryParse(c['qty']!.text) ?? 0, u = double.tryParse(c['up']!.text) ?? 0; if (q > 0 && u > 0) c['total']!.text = (q * u).round().toString(); }

    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: C.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(builder: (ctx, setSt) => Padding(
        padding: EdgeInsets.fromLTRB(16, 20, 16, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Gider Ekle', style: GoogleFonts.dmSans(fontSize: 20, fontWeight: FontWeight.w700, color: C.text)),
          const SizedBox(height: 14),
          AppDropdown(label: 'KATEGORİ', value: cat, items: expCats.map((c) => DropdownMenuItem(value: c.value, child: Text(c.label))).toList(), onChanged: (v) => setSt(() => cat = v ?? 'fuel')),
          const SizedBox(height: 10),
          DatePickerInput(label: 'TARİH', controller: c['date']!),
          const SizedBox(height: 10),
          AppInput(label: 'AÇIKLAMA', hint: 'Ekim mazotu', controller: c['desc']!),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(flex: 2, child: AppInput(label: 'MİKTAR', hint: '100', controller: c['qty']!, keyboardType: TextInputType.number, onChanged: (_) => calc())),
            const SizedBox(width: 6),
            Expanded(child: AppDropdown(label: 'BİRİM', value: unit, items: unitOptions.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(), onChanged: (v) => setSt(() => unit = v ?? 'lt'))),
            const SizedBox(width: 6),
            Expanded(flex: 2, child: AppInput(label: 'BR.FİYAT ₺', hint: '37', controller: c['up']!, keyboardType: TextInputType.number, onChanged: (_) => calc())),
          ]),
          const SizedBox(height: 10),
          AppInput(label: 'TOPLAM ₺', controller: c['total']!, keyboardType: TextInputType.number),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () {
            if (c['date']!.text.isEmpty) { ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('Tarih seçmeden kaydedemezsiniz!'), backgroundColor: C.danger)); return; }
            widget.state.addExpense(f.id, Expense(id: _uuid.v4(), cat: cat, date: dateToIso(c['date']!.text), desc: c['desc']!.text, amount: double.tryParse(c['total']!.text) ?? 0, unit: unit, qty: double.tryParse(c['qty']!.text) ?? 0, unitPrice: double.tryParse(c['up']!.text) ?? 0));
            Navigator.pop(ctx);
          }, style: ElevatedButton.styleFrom(backgroundColor: C.accent, minimumSize: const Size.fromHeight(48)), child: Text('Kaydet', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, color: Colors.white)))),
        ])))));
  }

  void _addRev(BuildContext context) {
    final c = {for (final k in ['date','desc','kg','pr','total']) k: TextEditingController()};
    c['date']!.text = todayDisplay();
    void calc() { final k = double.tryParse(c['kg']!.text) ?? 0, p = double.tryParse(c['pr']!.text) ?? 0; if (k > 0 && p > 0) c['total']!.text = (k * p).round().toString(); }

    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: C.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(padding: EdgeInsets.fromLTRB(16, 20, 16, MediaQuery.of(context).viewInsets.bottom + 20),
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Gelir Ekle', style: GoogleFonts.dmSans(fontSize: 20, fontWeight: FontWeight.w700, color: C.text)),
          const SizedBox(height: 14),
          DatePickerInput(label: 'TARİH', controller: c['date']!),
          const SizedBox(height: 10),
          AppInput(label: 'AÇIKLAMA', hint: 'TMO buğday satışı', controller: c['desc']!),
          const SizedBox(height: 10),
          Row(children: [Expanded(child: AppInput(label: 'KG', hint: '48000', controller: c['kg']!, keyboardType: TextInputType.number, onChanged: (_) => calc())), const SizedBox(width: 8), Expanded(child: AppInput(label: '₺/KG', hint: '9.50', controller: c['pr']!, keyboardType: TextInputType.number, onChanged: (_) => calc()))]),
          const SizedBox(height: 10),
          AppInput(label: 'TOPLAM ₺', controller: c['total']!, keyboardType: TextInputType.number),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () {
            if (c['date']!.text.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Tarih seçmeden kaydedemezsiniz!'), backgroundColor: C.danger)); return; }
            widget.state.addRevenue(f.id, Revenue(id: _uuid.v4(), date: dateToIso(c['date']!.text), desc: c['desc']!.text, amount: double.tryParse(c['total']!.text) ?? 0, kg: double.tryParse(c['kg']!.text) ?? 0, pricePerKg: double.tryParse(c['pr']!.text) ?? 0));
            Navigator.pop(context);
          }, style: ElevatedButton.styleFrom(backgroundColor: C.accent, minimumSize: const Size.fromHeight(48)), child: Text('Kaydet', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, color: Colors.white)))),
        ]))));
  }
}
