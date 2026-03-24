class Product {
  final String type;
  final String? npk, active, target, desc, timing, dose, soil, rain, waiting, form;
  final int n, p, k;
  const Product({required this.type, this.npk, this.n = 0, this.p = 0, this.k = 0, this.active, this.target, this.desc, this.timing, this.dose, this.soil, this.rain, this.waiting, this.form});
}
const Map<String, Product> products = {
  'DAP 18-46': Product(type: 'fertilizer', npk: '18-46-0', n: 18, p: 46, k: 0, desc: 'Diamonyum fosfat. Taban gübresi.', timing: 'Ekim ile birlikte', soil: 'Fosfor + başlangıç azotu'),
  'Üre %46': Product(type: 'fertilizer', npk: '46-0-0', n: 46, p: 0, k: 0, desc: 'Yüksek azot gübresi.', timing: 'Kardeşlenme (Şub-Mar)', soil: 'Saf azot — kardeşlenme'),
  'Amonyum Sülfat %21': Product(type: 'fertilizer', npk: '21-0-0+24S', n: 21, p: 0, k: 0, desc: 'Azot + kükürt.', timing: 'Erken ilkbahar'),
  '20-20-0': Product(type: 'fertilizer', npk: '20-20-0', n: 20, p: 20, k: 0, desc: 'Kompoze gübre.', timing: 'Ekim ile taban'),
  'CAN %26': Product(type: 'fertilizer', npk: '26-0-0', n: 26, p: 0, k: 0, desc: 'Kalsiyum amonyum nitrat.', timing: 'Üst gübre'),
  'Granstar': Product(type: 'herbicide', active: 'Tribenuron-metil %75', target: 'Geniş yapraklı otlar', dose: '15-20 g/da', timing: 'Kardeşlenme', rain: '4 saat yağışsız'),
  'Hussar': Product(type: 'herbicide', active: 'Iodosülfüron-metil-sodyum', target: 'Dar+geniş yapraklı', dose: '100 cc/da', timing: 'Kardeşlenme — sapa kalkma', rain: '4-6 saat yağışsız'),
  'Axial': Product(type: 'herbicide', active: 'Pinoxaden %45', target: 'Yulaf, tilki kuyruğu', dose: '45-90 cc/da', timing: 'Kardeşlenme'),
  'Tilt': Product(type: 'fungicide', active: 'Propiconazol %250', target: 'Pas, külleme, septoria', dose: '50 cc/da', timing: 'Bayrak yaprağı — başaklanma'),
  'Prosaro': Product(type: 'fungicide', active: 'Protiokonazol + Tebukonazol', target: 'Başak yanıklığı, pas', dose: '75-100 cc/da', timing: 'Başaklanma — çiçeklenme'),
  'Süne ilacı': Product(type: 'insecticide', active: 'Alpha-sipermethrin', target: 'Süne', dose: '20-25 cc/da', timing: 'Süne çıkışı'),
  'Karate Zeon': Product(type: 'insecticide', active: 'Lambda-sihalotrin %50', target: 'Süne, yaprak biti', dose: '33 cc/da', timing: 'Zararlı eşik değerinde'),
};
MapEntry<String, Product>? findProduct(String? name) {
  if (name == null || name.isEmpty) return null;
  final n = name.toLowerCase();
  for (final e in products.entries) { if (n.contains(e.key.toLowerCase()) || e.key.toLowerCase().contains(n.split(RegExp(r'[+,/]'))[0].trim())) return e; }
  return null;
}
class NPKResult { final double n, p, k; const NPKResult(this.n, this.p, this.k); }
NPKResult computeNPK(List ops, double area) {
  double tN = 0, tP = 0, tK = 0;
  for (final op in ops) { final p = op.product ?? ''; final a = op.amount ?? ''; if (p.isEmpty || a.isEmpty) continue;
    final m = RegExp(r'([\d.]+)\s*kg', caseSensitive: false).firstMatch(a); final kgDa = m != null ? double.tryParse(m.group(1)!) ?? 0 : 0;
    for (final part in p.split(RegExp(r'[+,/]'))) { final pr = findProduct(part.trim()); if (pr != null && kgDa > 0) { tN += kgDa * pr.value.n / 100; tP += kgDa * pr.value.p / 100; tK += kgDa * pr.value.k / 100; } } }
  return NPKResult((tN * 10).roundToDouble() / 10, (tP * 10).roundToDouble() / 10, (tK * 10).roundToDouble() / 10);
}
String buildProductSpecs(List ops) {
  final s = <String>{}; for (final op in ops) { if ((op.product ?? '').isEmpty) continue;
    for (final part in (op.product as String).split(RegExp(r'[+,/]'))) { final pr = findProduct(part.trim()); if (pr != null) { final p = pr.value; s.add('${pr.key}: ${p.npk ?? p.active ?? ""} ${p.target ?? ""} ${p.dose ?? ""} ${p.timing ?? ""}'); } } }
  return s.join('\n');
}
