import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class StorageService {
  static const _pK = 'parcels', _fK = 'fields', _iK = 'inflation', _tK = 'templates';

  static Future<List<Parcel>> loadParcels() async {
    final p = await SharedPreferences.getInstance();
    final d = p.getString(_pK);
    return d == null ? [] : (jsonDecode(d) as List).map((j) => Parcel.fromJson(j)).toList();
  }

  static Future<void> saveParcels(List<Parcel> l) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_pK, jsonEncode(l.map((x) => x.toJson()).toList()));
  }

  static Future<List<Field>> loadFields() async {
    final p = await SharedPreferences.getInstance();
    final d = p.getString(_fK);
    return d == null ? [] : (jsonDecode(d) as List).map((j) => Field.fromJson(j)).toList();
  }

  static Future<void> saveFields(List<Field> l) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_fK, jsonEncode(l.map((x) => x.toJson()).toList()));
  }

  static Future<InflationData?> loadInflation() async {
    final p = await SharedPreferences.getInstance();
    final d = p.getString(_iK);
    return d == null ? null : InflationData.fromJson(jsonDecode(d));
  }

  static Future<void> saveInflation(InflationData i) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_iK, jsonEncode({
      'fetchedDate': i.fetchedDate, 'annualCPI': i.annualCPI, 'depositRate': i.depositRate,
      'realMonthlyCPI': i.realMonthlyCPI, 'monthLabels': i.monthLabels,
      'fuelTL': i.fuelTL, 'dapTL': i.dapTL, 'ureaTL': i.ureaTL, 'wheatTL': i.wheatTL, 'sunfTL': i.sunfTL,
    }));
  }

  static Future<List<OpTemplate>> loadTemplates() async {
    final p = await SharedPreferences.getInstance();
    final d = p.getString(_tK);
    return d == null ? [] : (jsonDecode(d) as List).map((j) => OpTemplate.fromJson(j)).toList();
  }

  static Future<void> saveTemplates(List<OpTemplate> l) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_tK, jsonEncode(l.map((x) => x.toJson()).toList()));
  }
}
