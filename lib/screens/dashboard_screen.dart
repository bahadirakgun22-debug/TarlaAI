import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_constants.dart';
import '../services/app_state.dart';
import 'parcels_screen.dart';
import 'production_home.dart';
import 'finance_home.dart';
import 'op_templates_screen.dart';

class DashboardScreen extends StatelessWidget {
  final AppState state;
  const DashboardScreen({required this.state, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
        Row(children: [
          Text('🌾', style: TextStyle(fontSize: 32)),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            RichText(text: TextSpan(children: [
              TextSpan(text: 'Tarla', style: GoogleFonts.playfairDisplay(fontSize: 30, fontWeight: FontWeight.w700, color: C.text)),
              TextSpan(text: 'AI', style: GoogleFonts.playfairDisplay(fontSize: 30, fontWeight: FontWeight.w700, color: C.accent)),
            ])),
            Text('Akıllı tarla takip & danışmanlık', style: GoogleFonts.dmSans(fontSize: 12, color: C.textMuted)),
          ]),
        ]),
        const SizedBox(height: 28),
        _card(context, Icons.landscape_outlined, C.teal, 'Tarla Tanımları', '${state.parcels.length} tarla kayıtlı', () => Navigator.push(context, MaterialPageRoute(builder: (_) => ParcelsScreen(state: state)))),
        const SizedBox(height: 12),
        _card(context, Icons.eco_outlined, C.accent, 'Üretim Takibi', '${state.fields.length} ekim · İşlem, fotoğraf, AI', () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductionHome(state: state)))),
        const SizedBox(height: 12),
        _card(context, Icons.account_balance_wallet_outlined, C.gold, 'Finansal Takip', state.inflation != null ? 'TÜFE %${state.inflation!.annualCPI} · Gider, gelir' : 'Gider, gelir, kârlılık', () => Navigator.push(context, MaterialPageRoute(builder: (_) => FinanceHome(state: state)))),
        const SizedBox(height: 12),
        _card(context, Icons.playlist_add_outlined, C.violet, 'İşlem Tanımları', '${state.templates.length} tanımlı işlem · Ekle, düzenle', () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) => OpTemplatesScreen(state: state)))),
        const SizedBox(height: 28),
        if (state.fields.isNotEmpty) Container(
          padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: C.border)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Özet', style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w700, color: C.text)),
            const SizedBox(height: 10),
            _row('Toplam tarla', '${state.parcels.length}'),
            _row('Aktif ekim', '${state.fields.where((f) => !f.hasHarvest).length}'),
            _row('Toplam işlem', '${state.fields.fold(0, (s, f) => s + f.operations.length)}'),
            _row('Toplam fotoğraf', '${state.fields.fold(0, (s, f) => s + f.photos.length)}'),
          ])),
      ])),
    );
  }

  Widget _card(BuildContext c, IconData ic, Color cl, String t, String s, VoidCallback fn) => GestureDetector(onTap: fn,
    child: Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: C.border), boxShadow: [BoxShadow(color: C.shadow, blurRadius: 6, offset: const Offset(0, 2))]),
      child: Row(children: [
        Container(width: 50, height: 50, decoration: BoxDecoration(color: cl.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)), child: Icon(ic, size: 24, color: cl)),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t, style: GoogleFonts.dmSans(fontSize: 17, fontWeight: FontWeight.w700, color: C.text)),
          const SizedBox(height: 2),
          Text(s, style: GoogleFonts.dmSans(fontSize: 12, color: C.textDim)),
        ])),
        Icon(Icons.chevron_right, color: C.textMuted, size: 22),
      ])));

  Widget _row(String l, String v) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
    Text(l, style: GoogleFonts.dmSans(fontSize: 13, color: C.textDim)),
    Text(v, style: GoogleFonts.ibmPlexMono(fontSize: 14, fontWeight: FontWeight.w700, color: C.accent)),
  ]));

}
