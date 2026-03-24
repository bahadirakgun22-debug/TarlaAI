import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_constants.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../widgets/common.dart';

class OpTemplatesScreen extends StatelessWidget {
  final AppState state;
  const OpTemplatesScreen({required this.state, super.key});

  @override
  Widget build(BuildContext context) {
    // Group templates by category
    final grouped = <String, List<OpTemplate>>{};
    for (final t in state.templates) {
      grouped.putIfAbsent(t.category, () => []).add(t);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('İşlem Tanımları')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context, null),
        backgroundColor: C.accent, foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: state.templates.isEmpty
        ? const Center(child: EmptyState('Henüz işlem tanımı yok.\n+ butonu ile ekleyin.', icon: Icons.playlist_add))
        : ListView(padding: const EdgeInsets.all(16), children: [
            // Category summary
            Wrap(spacing: 6, runSpacing: 6, children: opCategories.where((c) => c.value != 'sowing' && c.value != 'harvest').map((cat) {
              final count = grouped[cat.value]?.length ?? 0;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: cat.color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
                child: Text('${cat.label} ($count)', style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600, color: cat.color)),
              );
            }).toList()),
            const SizedBox(height: 16),

            // Template cards
            ...state.templates.map((t) {
              final cat = findOpType(t.category);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: C.card, border: Border.all(color: C.border), borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: C.shadow, blurRadius: 2, offset: const Offset(0, 1))]),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(width: 40, height: 40, decoration: BoxDecoration(color: cat.color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                    child: Icon(opIcon(cat.icon), size: 20, color: cat.color)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(t.name, style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600, color: C.text))),
                      AppBadge(cat.label, color: cat.color),
                    ]),
                    if (t.product.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4),
                      child: Text('Ürün: ${t.product}', style: GoogleFonts.ibmPlexMono(fontSize: 11, color: C.accentDim))),
                    if (t.dose.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2),
                      child: Text('Dozaj: ${t.dose}', style: GoogleFonts.ibmPlexMono(fontSize: 11, color: C.gold))),
                    if (t.defaultCost > 0) Padding(padding: const EdgeInsets.only(top: 2),
                      child: Text('Varsayılan maliyet: ${fmtMoney(t.defaultCost)}', style: GoogleFonts.ibmPlexMono(fontSize: 11, color: C.rose))),
                    if (t.notes.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2),
                      child: Text(t.notes, style: GoogleFonts.dmSans(fontSize: 11, color: C.textDim))),
                  ])),
                  Column(children: [
                    IconButton(icon: const Icon(Icons.edit_outlined, size: 18, color: C.accentDim),
                      onPressed: () => _showForm(context, t), padding: EdgeInsets.zero, constraints: const BoxConstraints()),
                    IconButton(icon: Icon(Icons.delete_outline, size: 18, color: C.danger.withValues(alpha: 0.5)),
                      onPressed: () => _confirmDelete(context, t), padding: EdgeInsets.zero, constraints: const BoxConstraints()),
                  ]),
                ]),
              );
            }),
          ]),
    );
  }

  void _confirmDelete(BuildContext context, OpTemplate t) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text('"${t.name}" Sil?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
        TextButton(onPressed: () { state.removeTemplate(t.id); Navigator.pop(context); },
          child: const Text('Sil', style: TextStyle(color: C.danger))),
      ],
    ));
  }

  void _showForm(BuildContext context, OpTemplate? existing) {
    final isEdit = existing != null;
    String cat = existing?.category ?? 'gubre';
    final name = TextEditingController(text: existing?.name ?? '');
    final product = TextEditingController(text: existing?.product ?? '');
    final dose = TextEditingController(text: existing?.dose ?? '');
    final notes = TextEditingController(text: existing?.notes ?? '');
    final cost = TextEditingController(text: existing != null && existing.defaultCost > 0 ? existing.defaultCost.round().toString() : '');

    // Only non-sowing, non-harvest categories for templates
    final templateCats = opCategories.where((c) => c.value != 'sowing' && c.value != 'harvest').toList();

    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: C.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(builder: (ctx, setSt) => Padding(
        padding: EdgeInsets.fromLTRB(16, 20, 16, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(isEdit ? 'İşlem Düzenle' : 'Yeni İşlem Tanımla', style: GoogleFonts.dmSans(fontSize: 20, fontWeight: FontWeight.w700, color: C.text)),
          const SizedBox(height: 16),

          // Category selector
          Text('KATEGORİ', style: GoogleFonts.dmSans(fontSize: 11, color: C.textMuted, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: templateCats.map((c) => GestureDetector(
            onTap: () => setSt(() => cat = c.value),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: cat == c.value ? c.color.withValues(alpha: 0.15) : C.bg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: cat == c.value ? c.color : C.border, width: cat == c.value ? 2 : 1),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(opIcon(c.icon), size: 14, color: cat == c.value ? c.color : C.textMuted),
                const SizedBox(width: 4),
                Text(c.label, style: GoogleFonts.dmSans(fontSize: 12, fontWeight: cat == c.value ? FontWeight.w700 : FontWeight.w500, color: cat == c.value ? c.color : C.text)),
              ]),
            ),
          )).toList()),

          const SizedBox(height: 14),
          AppInput(label: 'İŞLEM ADI', hint: 'DAP 18-46 Taban Gübresi', controller: name),
          const SizedBox(height: 10),

          // Product/dose only for relevant categories
          if (['gubre', 'sulu_gubre', 'ot_ilaci', 'kokbogaz', 'amino_asit'].contains(cat)) ...[
            AppInput(label: 'ÜRÜN ADI', hint: 'DAP 18-46, Granstar, Amino Asit...', controller: product),
            const SizedBox(height: 10),
            AppInput(label: 'DOZAJ', hint: '25 kg/da, 100 cc/da...', controller: dose),
            const SizedBox(height: 10),
          ],

          AppInput(label: 'VARSAYILAN MALİYET (₺)', hint: '5000', controller: cost, keyboardType: TextInputType.number),
          const SizedBox(height: 10),
          AppInput(label: 'NOT', hint: 'Ek bilgiler...', controller: notes, maxLines: 2),
          const SizedBox(height: 18),

          SizedBox(width: double.infinity, child: ElevatedButton.icon(
            onPressed: () {
              if (name.text.isEmpty) {
                ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('İşlem adı giriniz!'), backgroundColor: C.danger));
                return;
              }
              final tmpl = OpTemplate(
                id: existing?.id ?? state.uid(),
                name: name.text, category: cat, product: product.text,
                dose: dose.text, notes: notes.text,
                defaultCost: double.tryParse(cost.text) ?? 0,
              );
              if (isEdit) { state.editTemplate(tmpl); } else { state.addTemplate(tmpl); }
              Navigator.pop(ctx);
            },
            icon: Icon(isEdit ? Icons.save : Icons.check, size: 16, color: Colors.white),
            label: Text(isEdit ? 'Güncelle' : 'Kaydet', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, color: Colors.white)),
            style: ElevatedButton.styleFrom(backgroundColor: C.accent, minimumSize: const Size.fromHeight(48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          )),
        ])),
      )),
    );
  }
}
