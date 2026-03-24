import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_constants.dart';
import '../services/app_state.dart';
import '../widgets/common.dart';
import 'parcels_screen.dart';
import 'field_detail_screen.dart';
import 'add_field_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppState state;
  const HomeScreen({required this.state, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: Column(children: [
        // App Bar
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              RichText(text: TextSpan(children: [
                TextSpan(text: 'Tarla', style: GoogleFonts.playfairDisplay(fontSize: 26, fontWeight: FontWeight.w700, color: C.text)),
                TextSpan(text: 'AI', style: GoogleFonts.playfairDisplay(fontSize: 26, fontWeight: FontWeight.w700, color: C.accent)),
              ])),
              Text('Prospektüs destekli akıllı tarla takip', style: GoogleFonts.dmSans(fontSize: 11, color: C.textMuted)),
            ])),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ParcelsScreen(state: state))),
              icon: const Icon(Icons.landscape_outlined, size: 14, color: C.bg),
              label: Text('Tarlalar', style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w700, color: C.bg)),
              style: ElevatedButton.styleFrom(backgroundColor: C.accent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8)),
            ),
          ]),
        ),
        Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 60), children: [
          if (state.inflation != null) _inflBanner(),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: OutlinedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ParcelsScreen(state: state))),
              icon: const Icon(Icons.landscape, size: 14),
              label: Text('Tarla Tanımları (${state.parcels.length})', style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600)),
              style: OutlinedButton.styleFrom(foregroundColor: C.accent, side: const BorderSide(color: C.accent, width: 1.5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)), padding: const EdgeInsets.symmetric(vertical: 10)),
            )),
            const SizedBox(width: 8),
            Expanded(child: ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddFieldScreen(state: state))),
              icon: const Icon(Icons.add, size: 14, color: C.bg),
              label: Text('Yeni Ekim', style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w700, color: C.bg)),
              style: ElevatedButton.styleFrom(backgroundColor: C.accent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)), padding: const EdgeInsets.symmetric(vertical: 10)),
            )),
          ]),
          const SizedBox(height: 12),
          ...state.fields.map((f) => _fieldCard(context, f)),
        ])),
      ])),
    );
  }

  Widget _inflBanner() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(color: C.warn.withValues(alpha: 0.05), border: Border.all(color: C.warn.withValues(alpha: 0.1)), borderRadius: BorderRadius.circular(10)),
    child: Row(children: [
      const Icon(Icons.trending_up, size: 16, color: C.warn),
      const SizedBox(width: 8),
      Text('TÜFE %${state.inflation!.annualCPI}', style: GoogleFonts.dmSans(fontSize: 11, color: C.warn, fontWeight: FontWeight.w600)),
      const SizedBox(width: 10),
      Text('Mevduat %${state.inflation!.depositRate}', style: GoogleFonts.dmSans(fontSize: 11, color: C.textMuted)),
      if (state.inflation!.fuelTL != null) ...[const SizedBox(width: 10), Text('Mazot ${state.inflation!.fuelTL}₺', style: GoogleFonts.dmSans(fontSize: 11, color: C.textMuted))],
    ]),
  );

  Widget _fieldCard(BuildContext context, field) {
    final pcl = state.getParcel(field.parcelId);
    final cr = crops.firstWhere((c) => c.value == field.crop, orElse: () => crops.first);
    final stats = state.getStats(field);
    final npk = state.getNPK(field);

    return Padding(padding: const EdgeInsets.only(bottom: 10), child: GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FieldDetailScreen(state: state, fieldId: field.id))),
      child: Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: C.card, border: Border.all(color: C.border), borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(pcl?.name ?? '?', style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w600, color: C.text)),
                const SizedBox(width: 6),
                AppBadge(cr.label, color: cr.color),
              ]),
              const SizedBox(height: 3),
              Text('${pcl?.il ?? ""}/${pcl?.ilce ?? ""} · ${pcl?.area ?? "0"} da', style: GoogleFonts.dmSans(fontSize: 10, color: C.textMuted)),
              if (field.sowingDate.isNotEmpty) Text('Ekim: ${fmtDate(field.sowingDate)}', style: GoogleFonts.dmSans(fontSize: 10, color: C.textDim)),
            ])),
            Text(cr.emoji, style: const TextStyle(fontSize: 24)),
          ]),
          if (npk.n > 0 || npk.p > 0) ...[
            const SizedBox(height: 8),
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(8)),
              child: Row(children: [
                _npk('N', npk.n, C.accent), const SizedBox(width: 12),
                _npk('P', npk.p, C.warn), const SizedBox(width: 12),
                _npk('K', npk.k, C.violet),
              ])),
          ],
          if (stats.totalNom > 0) ...[
            const SizedBox(height: 8),
            Container(padding: const EdgeInsets.only(top: 8), decoration: const BoxDecoration(border: Border(top: BorderSide(color: C.border))),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Nominal', style: GoogleFonts.dmSans(fontSize: 9, color: C.textMuted)),
                  Text(fmtMoney(stats.totalNom), style: GoogleFonts.ibmPlexMono(fontSize: 13, fontWeight: FontWeight.w600, color: C.rose)),
                ]),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('Reel (TÜFE)', style: GoogleFonts.dmSans(fontSize: 9, color: C.textMuted)),
                  Text(fmtMoney(stats.totalReal), style: GoogleFonts.ibmPlexMono(fontSize: 13, fontWeight: FontWeight.w600, color: C.danger)),
                  Text('+${fmtMoney(stats.inflDiff)}', style: GoogleFonts.ibmPlexMono(fontSize: 9, color: C.warn)),
                ]),
              ])),
          ],
        ])),
    ));
  }

  Widget _npk(String l, double v, Color c) => Row(children: [
    Text(l, style: GoogleFonts.dmSans(fontSize: 9, fontWeight: FontWeight.w700, color: c)),
    const SizedBox(width: 3),
    Text(v.toString(), style: GoogleFonts.ibmPlexMono(fontSize: 11, color: C.textDim)),
    Text(' kg/da', style: GoogleFonts.dmSans(fontSize: 8, color: C.textMuted)),
  ]);
}
