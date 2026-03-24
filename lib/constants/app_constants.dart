import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class C {
  static const bg = Color(0xFFF8FAF8);
  static const card = Colors.white;
  static const cardAlt = Color(0xFFF0F5F1);
  static const accent = Color(0xFF16A34A);
  static const accentLight = Color(0xFFDCFCE7);
  static const accentDim = Color(0xFF059669);
  static const gold = Color(0xFFD97706);
  static const goldLight = Color(0xFFFEF3C7);
  static const warn = Color(0xFFEA580C);
  static const danger = Color(0xFFDC2626);
  static const sky = Color(0xFF0284C7);
  static const skyLight = Color(0xFFE0F2FE);
  static const violet = Color(0xFF7C3AED);
  static const rose = Color(0xFFE11D48);
  static const teal = Color(0xFF0D9488);
  static const text = Color(0xFF1A2E1D);
  static const textDim = Color(0xFF4B6B50);
  static const textMuted = Color(0xFF8BA38E);
  static const border = Color(0xFFE2EBE4);
  static const borderLight = Color(0xFFD1DDD3);
  static const wheat = Color(0xFFB8860B);
  static const sunflower = Color(0xFFD97706);
  static const profit = Color(0xFF16A34A);
  static const loss = Color(0xFFDC2626);
  static const shadow = Color(0x0A000000);
}

ThemeData appTheme() {
  return ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: C.bg,
    primaryColor: C.accent,
    colorScheme: const ColorScheme.light(primary: C.accent, secondary: C.gold, surface: C.card, error: C.danger),
    textTheme: GoogleFonts.dmSansTextTheme(ThemeData.light().textTheme).apply(bodyColor: C.text, displayColor: C.text),
    appBarTheme: AppBarTheme(
      backgroundColor: C.bg, elevation: 0, scrolledUnderElevation: 1,
      surfaceTintColor: Colors.transparent,
      iconTheme: const IconThemeData(color: C.text),
      titleTextStyle: GoogleFonts.dmSans(fontSize: 18, fontWeight: FontWeight.w600, color: C.text),
    ),
    cardTheme: CardThemeData(color: C.card, elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: C.border))),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: C.bg,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: C.border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: C.border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: C.accent, width: 1.5)),
      labelStyle: GoogleFonts.dmSans(fontSize: 11, color: C.textMuted, fontWeight: FontWeight.w600),
      hintStyle: GoogleFonts.dmSans(fontSize: 13, color: C.textMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    ),
  );
}

// ═══ CROPS — Expanded list ═══
class CropType {
  final String value, label, emoji;
  final Color color;
  const CropType(this.value, this.label, this.emoji, this.color);
}

const crops = [
  CropType('wheat', 'Buğday', '🌾', C.wheat),
  CropType('sunflower', 'Ayçiçeği', '🌻', C.sunflower),
  CropType('canola', 'Kanola', '🌼', Color(0xFFCA8A04)),
  CropType('corn', 'Mısır', '🌽', Color(0xFFEAB308)),
  CropType('rice', 'Çeltik', '🍚', Color(0xFF65A30D)),
  CropType('barley', 'Arpa', '🌿', Color(0xFF84CC16)),
  CropType('oat', 'Yulaf', '🥣', Color(0xFFA3E635)),
  CropType('chickpea', 'Nohut', '🫘', Color(0xFFD4A843)),
  CropType('lentil', 'Mercimek', '🟤', Color(0xFFB45309)),
  CropType('sugar_beet', 'Şeker Pancarı', '🥬', Color(0xFF15803D)),
  CropType('cotton', 'Pamuk', '☁️', Color(0xFF6B7280)),
  CropType('other', 'Diğer', '🌱', C.textMuted),
];

CropType findCrop(String v) => crops.firstWhere((c) => c.value == v, orElse: () => crops.last);

// ═══ OPERATION TYPES ═══
class OpType {
  final String value, label, icon;
  final Color color;
  const OpType(this.value, this.label, this.icon, this.color);
}

// Base operation categories (sabit)
const opCategories = [
  OpType('sowing', 'Ekim', 'leaf', C.accent),
  OpType('surum', 'Sürüm', 'plow', C.textDim),
  OpType('vonvey', 'Vonvey', 'plow', C.textDim),
  OpType('aysan', 'Aysan', 'plow', C.textDim),
  OpType('kazik', 'Kazık', 'plow', C.textDim),
  OpType('salyangoz', 'Salyangoz', 'plow', C.textDim),
  OpType('gubre', 'Gübre', 'flask', C.gold),
  OpType('sulu_gubre', 'Sulu Gübre', 'flask', C.gold),
  OpType('ot_ilaci', 'Ot İlacı', 'bug', C.warn),
  OpType('kokbogaz', 'Kökboğaz', 'bug', C.violet),
  OpType('amino_asit', 'Amino Asit', 'flask', C.teal),
  OpType('bicim', 'Biçim', 'leaf', C.wheat),
  OpType('harvest', 'Hasat', 'leaf', C.wheat),
  OpType('other', 'Diğer', 'chart', C.textDim),
];

// For backwards compat
const opTypes = opCategories;

OpType findOpType(String v) => opCategories.firstWhere((o) => o.value == v, orElse: () => opCategories.last);

// Category → expense category mapping
String opCatToExpCat(String opCat) {
  if (opCat == 'sowing') return 'seed';
  if (['gubre', 'sulu_gubre', 'amino_asit'].contains(opCat)) return 'fertilizer';
  if (['ot_ilaci', 'kokbogaz'].contains(opCat)) return 'pesticide';
  if (['surum', 'vonvey', 'aysan', 'kazik', 'salyangoz'].contains(opCat)) return 'labor';
  if (opCat == 'bicim') return 'labor';
  return 'other';
}

// ═══ EXPENSE CATEGORIES ═══
class ExpCat {
  final String value, label, icon;
  final Color color;
  const ExpCat(this.value, this.label, this.icon, this.color);
}

const expCats = [
  ExpCat('seed', 'Tohum', 'leaf', C.accent),
  ExpCat('fertilizer', 'Gübre', 'flask', C.gold),
  ExpCat('pesticide', 'İlaç', 'bug', C.warn),
  ExpCat('fuel', 'Yakıt', 'fuel', C.rose),
  ExpCat('labor', 'İşçilik', 'truck', C.violet),
  ExpCat('rent', 'Kira', 'tag', C.sky),
  ExpCat('machinery', 'Makine', 'truck', C.textDim),
  ExpCat('transport', 'Nakliye', 'truck', C.warn),
  ExpCat('insurance', 'Sigorta', 'tag', C.accentDim),
  ExpCat('other', 'Diğer', 'wallet', C.textMuted),
];

ExpCat findExpCat(String v) => expCats.firstWhere((c) => c.value == v, orElse: () => expCats.last);
const unitOptions = ['lt', 'kg', 'gr', 'adt'];
