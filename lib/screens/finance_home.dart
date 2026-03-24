import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_constants.dart';
import '../services/app_state.dart';
import '../widgets/common.dart';
import 'field_finance_screen.dart';

class FinanceHome extends StatelessWidget {
  final AppState state;
  const FinanceHome({required this.state, super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => state.fetchInflation());
    return Scaffold(
      appBar: AppBar(title: const Text('Finansal Takip')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (state.inflation != null) Container(
          padding: const EdgeInsets.all(14), margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(color: C.goldLight, borderRadius: BorderRadius.circular(12), border: Border.all(color: C.gold.withValues(alpha: 0.2))),
          child: Row(children: [
            const Icon(Icons.trending_up, size: 20, color: C.gold), const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Güncel Veriler', style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w700, color: C.gold)),
              const SizedBox(height: 4),
              Text('TÜFE: %${state.inflation!.annualCPI}  ·  Mevduat: %${state.inflation!.depositRate}  ·  Mazot: ${state.inflation!.fuelTL ?? "?"}₺', style: GoogleFonts.ibmPlexMono(fontSize: 11, color: C.text)),
            ])),
          ])),
        if (state.fields.isEmpty)
          const EmptyState('Finansal takip için önce ekim kaydı oluşturun', icon: Icons.account_balance_wallet_outlined)
        else
          ...state.fields.map((f) {
            final pcl = state.getParcel(f.parcelId);
            final cr = findCrop(f.crop);
            final stats = state.getStats(f);
            return GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FieldFinanceScreen(state: state, fieldId: f.id))),
              child: Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: C.border), boxShadow: [BoxShadow(color: C.shadow, blurRadius: 4, offset: const Offset(0, 2))]),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text(cr.emoji, style: const TextStyle(fontSize: 24)), const SizedBox(width: 10),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [Text(pcl?.name ?? '?', style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w600, color: C.text)), const SizedBox(width: 8), AppBadge(cr.label, color: cr.color)]),
                      Text('${pcl?.area ?? "0"} da · ${f.expenses.length} gider · ${f.revenue.length} gelir', style: GoogleFonts.dmSans(fontSize: 11, color: C.textMuted)),
                    ])),
                  ]),
                  if (stats.totalNom > 0) ...[
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(child: _box('Nominal', fmtMoney(stats.totalNom), C.rose)),
                      const SizedBox(width: 8),
                      Expanded(child: _box('Reel', fmtMoney(stats.totalReal), C.danger)),
                      const SizedBox(width: 8),
                      Expanded(child: _box('+Enflasyon', fmtMoney(stats.inflDiff), C.warn)),
                    ]),
                  ],
                ])),
            );
          }),
      ]),
    );
  }

  Widget _box(String l, String v, Color c) => Container(
    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
    decoration: BoxDecoration(color: c.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(8)),
    child: Column(children: [
      Text(l, style: GoogleFonts.dmSans(fontSize: 9, color: C.textMuted, fontWeight: FontWeight.w600)),
      const SizedBox(height: 2),
      Text(v, style: GoogleFonts.ibmPlexMono(fontSize: 12, fontWeight: FontWeight.w700, color: c)),
    ]),
  );
}
