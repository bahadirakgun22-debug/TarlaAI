import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_constants.dart';
import '../services/app_state.dart';
import '../widgets/common.dart';
import 'add_field_screen.dart';
import 'field_detail_screen.dart';

class ProductionHome extends StatelessWidget {
  final AppState state;
  const ProductionHome({required this.state, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Üretim Takibi')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddFieldScreen(state: state))),
        backgroundColor: C.accent, foregroundColor: Colors.white, icon: const Icon(Icons.add), label: const Text('Yeni Ekim')),
      body: state.fields.isEmpty
        ? const Center(child: EmptyState('Henüz ekim kaydı yok', icon: Icons.eco_outlined))
        : ListView(padding: const EdgeInsets.all(16), children: state.fields.map((f) => _card(context, f)).toList()),
    );
  }

  Widget _card(BuildContext context, field) {
    final pcl = state.getParcel(field.parcelId);
    final cr = findCrop(field.crop);
    final npk = state.getNPK(field);
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FieldDetailScreen(state: state, fieldId: field.id))),
      child: Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: C.border),
          boxShadow: [BoxShadow(color: C.shadow, blurRadius: 4, offset: const Offset(0, 2))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(cr.emoji, style: const TextStyle(fontSize: 28)), const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(pcl?.name ?? '?', style: GoogleFonts.dmSans(fontSize: 17, fontWeight: FontWeight.w600, color: C.text)),
                const SizedBox(width: 8), AppBadge(cr.label, color: cr.color),
                if (field.hasHarvest) ...[const SizedBox(width: 6), const AppBadge('HASAT ✓', color: C.accent)],
              ]),
              Text('${pcl?.il ?? ""}/${pcl?.ilce ?? ""} · ${pcl?.area ?? "0"} da', style: GoogleFonts.dmSans(fontSize: 11, color: C.textMuted)),
            ])),
          ]),
          if (field.sowingDate.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6),
            child: Text('Ekim: ${isoToDisplay(field.sowingDate)} · ${daysBetween(field.sowingDate, state.today())} gün', style: GoogleFonts.dmSans(fontSize: 12, color: C.textDim))),
          if (npk.n > 0 || npk.p > 0) Padding(padding: const EdgeInsets.only(top: 6),
            child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: C.accentLight, borderRadius: BorderRadius.circular(8)),
              child: Text('N: ${npk.n}  P: ${npk.p}  K: ${npk.k} kg/da', style: GoogleFonts.ibmPlexMono(fontSize: 12, fontWeight: FontWeight.w600, color: C.accent)))),
          Padding(padding: const EdgeInsets.only(top: 8), child: Row(children: [
            _stat('İşlem', field.operations.length, C.accent),
            _stat('Foto', field.photos.length, C.gold),
            _stat('AI', field.analyses.length, C.sky),
          ])),
        ])),
    );
  }

  Widget _stat(String l, int n, Color c) => Expanded(child: Row(children: [
    Text('$n', style: GoogleFonts.ibmPlexMono(fontSize: 16, fontWeight: FontWeight.w700, color: c)),
    const SizedBox(width: 4), Text(l, style: GoogleFonts.dmSans(fontSize: 10, color: C.textMuted)),
  ]));
}
