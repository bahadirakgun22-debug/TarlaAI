import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

class AppBadge extends StatelessWidget {
  final String text; final Color color;
  const AppBadge(this.text, {this.color = C.accent, super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(18)),
    child: Text(text, style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
  );
}

class StatCard extends StatelessWidget {
  final String label, value; final String? sub; final Color color;
  const StatCard({required this.label, required this.value, this.sub, required this.color, super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
    decoration: BoxDecoration(color: C.card, border: Border.all(color: C.border), borderRadius: BorderRadius.circular(12),
      boxShadow: [BoxShadow(color: C.shadow, blurRadius: 4, offset: const Offset(0, 2))]),
    child: Column(children: [
      Text(label, style: GoogleFonts.dmSans(fontSize: 9, color: C.textMuted, fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Text(value, style: GoogleFonts.ibmPlexMono(fontSize: 15, fontWeight: FontWeight.w700, color: color)),
      if (sub != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text(sub!, style: GoogleFonts.ibmPlexMono(fontSize: 9, color: color.withValues(alpha: 0.7)))),
    ]),
  );
}

class AppInput extends StatelessWidget {
  final String? label, hint; final TextEditingController? controller;
  final TextInputType? keyboardType; final ValueChanged<String>? onChanged; final int maxLines;
  const AppInput({this.label, this.hint, this.controller, this.keyboardType, this.onChanged, this.maxLines = 1, super.key});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    if (label != null) Padding(padding: const EdgeInsets.only(bottom: 5), child: Text(label!, style: GoogleFonts.dmSans(fontSize: 11, color: C.textMuted, fontWeight: FontWeight.w600, letterSpacing: 0.4))),
    TextFormField(controller: controller, keyboardType: keyboardType, onChanged: onChanged, maxLines: maxLines, style: GoogleFonts.dmSans(fontSize: 14, color: C.text), decoration: InputDecoration(hintText: hint)),
  ]);
}

class AppDropdown extends StatelessWidget {
  final String? label; final String value; final List<DropdownMenuItem<String>> items; final ValueChanged<String?> onChanged;
  const AppDropdown({this.label, required this.value, required this.items, required this.onChanged, super.key});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    if (label != null) Padding(padding: const EdgeInsets.only(bottom: 5), child: Text(label!, style: GoogleFonts.dmSans(fontSize: 11, color: C.textMuted, fontWeight: FontWeight.w600, letterSpacing: 0.4))),
    Container(padding: const EdgeInsets.symmetric(horizontal: 12), decoration: BoxDecoration(color: C.bg, border: Border.all(color: C.border), borderRadius: BorderRadius.circular(10)),
      child: DropdownButton<String>(value: value, isExpanded: true, dropdownColor: C.card, underline: const SizedBox(), style: GoogleFonts.dmSans(fontSize: 14, color: C.text), items: items, onChanged: onChanged)),
  ]);
}

// ═══ DATE PICKER INPUT — dd/MM/yyyy ═══
class DatePickerInput extends StatelessWidget {
  final String? label;
  final TextEditingController controller;

  const DatePickerInput({this.label, required this.controller, super.key});

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    if (label != null) Padding(padding: const EdgeInsets.only(bottom: 5), child: Text(label!, style: GoogleFonts.dmSans(fontSize: 11, color: C.textMuted, fontWeight: FontWeight.w600, letterSpacing: 0.4))),
    TextFormField(
      controller: controller,
      readOnly: true,
      style: GoogleFonts.dmSans(fontSize: 14, color: C.text),
      decoration: InputDecoration(
        hintText: 'GG/AA/YYYY',
        suffixIcon: Icon(Icons.calendar_today, size: 18, color: C.textMuted),
      ),
      onTap: () async {
        // Parse existing date
        DateTime initial = DateTime.now();
        if (controller.text.isNotEmpty) {
          try {
            initial = DateFormat('dd/MM/yyyy').parse(controller.text);
          } catch (_) {}
        }
        final picked = await showDatePicker(
          context: context,
          initialDate: initial,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          locale: const Locale('tr', 'TR'),
          builder: (ctx, child) => Theme(
            data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: C.accent, onPrimary: Colors.white, surface: C.card)),
            child: child!,
          ),
        );
        if (picked != null) {
          controller.text = DateFormat('dd/MM/yyyy').format(picked);
        }
      },
    ),
  ]);
}

class AppSpinner extends StatelessWidget {
  final double size; final Color color;
  const AppSpinner({this.size = 32, this.color = C.accent, super.key});
  @override Widget build(BuildContext context) => SizedBox(width: size, height: size, child: CircularProgressIndicator(strokeWidth: 2.5, color: color));
}

class EmptyState extends StatelessWidget {
  final String text; final IconData? icon;
  const EmptyState(this.text, {this.icon, super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(28), decoration: BoxDecoration(color: C.card, border: Border.all(color: C.border), borderRadius: BorderRadius.circular(14)),
    child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      if (icon != null) Icon(icon, size: 32, color: C.textMuted),
      if (icon != null) const SizedBox(height: 10),
      Text(text, style: GoogleFonts.dmSans(fontSize: 13, color: C.textMuted), textAlign: TextAlign.center),
    ])),
  );
}

class WeatherChip extends StatelessWidget {
  final String date; final int min, max; final double rain; final int? rainProb, wind; final String cond;
  const WeatherChip({required this.date, required this.min, required this.max, this.rain = 0, this.rainProb, this.wind, this.cond = '', super.key});
  @override
  Widget build(BuildContext context) {
    final isDanger = min <= 0;
    final hasRain = rain > 0 || (rainProb != null && rainProb! > 20);
    return Container(width: 90, padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: isDanger ? C.danger.withValues(alpha: 0.05) : hasRain ? C.sky.withValues(alpha: 0.05) : C.card,
        borderRadius: BorderRadius.circular(12), border: Border.all(color: isDanger ? C.danger.withValues(alpha: 0.3) : C.border),
        boxShadow: [BoxShadow(color: C.shadow, blurRadius: 3, offset: const Offset(0, 1))]),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(date.length >= 5 ? date.substring(5) : date, style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600, color: C.textDim)),
        const SizedBox(height: 4),
        Text(cond.length > 8 ? cond.substring(0, 8) : cond, style: GoogleFonts.dmSans(fontSize: 10, color: C.textMuted)),
        const SizedBox(height: 6),
        Text('$min° / $max°', style: GoogleFonts.ibmPlexMono(fontSize: 15, fontWeight: FontWeight.w700, color: isDanger ? C.danger : C.text)),
        if (hasRain) Padding(padding: const EdgeInsets.only(top: 4), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.water_drop, size: 12, color: C.sky), const SizedBox(width: 2),
          Text(rain > 0 ? '${rain}mm' : '%$rainProb', style: GoogleFonts.ibmPlexMono(fontSize: 11, fontWeight: FontWeight.w600, color: C.sky))])),
        if (wind != null && wind! > 0) Padding(padding: const EdgeInsets.only(top: 2), child: Text('${wind}km/h', style: GoogleFonts.dmSans(fontSize: 9, color: C.textMuted))),
        if (isDanger) Padding(padding: const EdgeInsets.only(top: 4), child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: C.danger.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
          child: Text('DON!', style: GoogleFonts.dmSans(fontSize: 9, fontWeight: FontWeight.w800, color: C.danger)))),
      ]),
    );
  }
}

// ═══ HELPERS ═══
String fmtMoney(double n) => '₺${n.round().toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';

String fmtDate(String d) {
  if (d.isEmpty) return '';
  // Try dd/MM/yyyy first
  try { return d; } catch (_) {}
  // Try ISO
  try { final dt = DateTime.parse(d); return DateFormat('dd/MM/yyyy').format(dt); } catch (_) { return d; }
}

String dateToIso(String ddmmyyyy) {
  if (ddmmyyyy.isEmpty) return '';
  try { final dt = DateFormat('dd/MM/yyyy').parse(ddmmyyyy); return DateFormat('yyyy-MM-dd').format(dt); } catch (_) { return ddmmyyyy; }
}

String isoToDisplay(String iso) {
  if (iso.isEmpty) return '';
  try { final dt = DateTime.parse(iso); return DateFormat('dd/MM/yyyy').format(dt); } catch (_) { return iso; }
}

int daysBetween(String a, String b) {
  try {
    DateTime da, db;
    try { da = DateFormat('dd/MM/yyyy').parse(a); } catch (_) { da = DateTime.parse(a); }
    try { db = DateFormat('dd/MM/yyyy').parse(b); } catch (_) { db = DateTime.parse(b); }
    return db.difference(da).inDays;
  } catch (_) { return 0; }
}

String todayDisplay() => DateFormat('dd/MM/yyyy').format(DateTime.now());
String todayIso() => DateFormat('yyyy-MM-dd').format(DateTime.now());

IconData opIcon(String name) {
  switch (name) { case 'leaf': return Icons.eco_outlined; case 'flask': return Icons.science_outlined; case 'bug': return Icons.bug_report_outlined; case 'drop': return Icons.water_drop_outlined; case 'plow': return Icons.agriculture_outlined; default: return Icons.circle_outlined; }
}
