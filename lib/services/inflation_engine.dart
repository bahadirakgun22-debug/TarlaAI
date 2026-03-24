import '../models/models.dart';

const _mm = {'Oca':1,'Şub':2,'Mar':3,'Nis':4,'May':5,'Haz':6,'Tem':7,'Ağu':8,'Eyl':9,'Eki':10,'Kas':11,'Ara':12};

AdjustedExpense adjustExpense(Expense e, String target, InflationData? infl) {
  final nom = e.amount;
  final base = AdjustedExpense(id: e.id, cat: e.cat, date: e.date, desc: e.desc, amount: nom, unit: e.unit, qty: e.qty, unitPrice: e.unitPrice, real: nom, opp: nom);
  if (infl == null || e.date.isEmpty || target.isEmpty) return base;
  final from = DateTime.tryParse(e.date), to = DateTime.tryParse(target);
  if (from == null || to == null || !to.isAfter(from)) return base;
  final rYM = <String, double>{};
  for (var i = 0; i < infl.monthLabels.length && i < infl.realMonthlyCPI.length; i++) {
    final l = infl.monthLabels[i];
    if (l.length >= 4) { final mi = _mm[l.substring(0,3)]; final yr = int.tryParse('20${l.substring(3)}'); if (yr != null && mi != null) rYM['$yr-${mi.toString().padLeft(2,'0')}'] = infl.realMonthlyCPI[i]; }
  }
  final fb = infl.realMonthlyCPI.isNotEmpty ? infl.realMonthlyCPI.reduce((a,b) => a+b) / infl.realMonthlyCPI.length : infl.annualCPI / 12;
  final mD = infl.depositRate / 100 / 12;
  var cur = DateTime(from.year, from.month + 1, 1);
  var rA = nom, oA = nom;
  final rates = <Map<String, dynamic>>[];
  while (!cur.isAfter(to)) { final k = '${cur.year}-${cur.month.toString().padLeft(2,'0')}'; final r = rYM[k] ?? fb; rA *= (1 + r / 100); oA *= (1 + mD); rates.add({'month': k, 'rate': (r * 100).round() / 100}); cur = DateTime(cur.year, cur.month + 1, 1); }
  final mo = from.difference(to).inDays.abs() / 30.44;
  return AdjustedExpense(id: e.id, cat: e.cat, date: e.date, desc: e.desc, amount: nom, unit: e.unit, qty: e.qty, unitPrice: e.unitPrice,
    real: rA.roundToDouble(), opp: oA.roundToDouble(), iDiff: (rA - nom).roundToDouble(), oDiff: (oA - nom).roundToDouble(), mo: (mo * 10).roundToDouble() / 10, appliedRates: rates);
}

class FinanceStats {
  final double totalNom, totalReal, totalOpp, totalRev, area, inflDiff, oppDiff;
  final List<AdjustedExpense> adjExpenses;
  final Map<String, ({double nom, double real})> byCategory;
  FinanceStats({required this.totalNom, required this.totalReal, required this.totalOpp, required this.totalRev, required this.area, required this.inflDiff, required this.oppDiff, required this.adjExpenses, required this.byCategory});
}

FinanceStats calculateStats(Field f, double area, String target, InflationData? infl) {
  final ae = f.expenses.map((e) => adjustExpense(e, target, infl)).toList();
  final tN = ae.fold(0.0, (s, e) => s + e.amount), tR = ae.fold(0.0, (s, e) => s + e.real), tO = ae.fold(0.0, (s, e) => s + e.opp);
  final tRev = f.revenue.fold(0.0, (s, r) => s + r.amount);
  final bc = <String, ({double nom, double real})>{};
  for (final e in ae) { final p = bc[e.cat]; bc[e.cat] = (nom: (p?.nom ?? 0) + e.amount, real: (p?.real ?? 0) + e.real); }
  return FinanceStats(totalNom: tN, totalReal: tR, totalOpp: tO, totalRev: tRev, area: area > 0 ? area : 1, inflDiff: tR - tN, oppDiff: tO - tN, adjExpenses: ae, byCategory: bc);
}
