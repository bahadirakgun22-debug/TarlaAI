// ═══ OPERATION TEMPLATE (Kullanıcı tanımlı işlem) ═══
class OpTemplate {
  String id, name, category, product, dose, notes;
  double defaultCost;

  OpTemplate({
    required this.id, required this.name, required this.category,
    this.product = '', this.dose = '', this.notes = '', this.defaultCost = 0,
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'category': category,
    'product': product, 'dose': dose, 'notes': notes, 'defaultCost': defaultCost,
  };

  factory OpTemplate.fromJson(Map<String, dynamic> j) => OpTemplate(
    id: j['id'], name: j['name'], category: j['category'] ?? '',
    product: j['product'] ?? '', dose: j['dose'] ?? '', notes: j['notes'] ?? '',
    defaultCost: (j['defaultCost'] ?? 0).toDouble(),
  );
}

// ═══ PARCEL ═══
class Parcel {
  String id, name, il, ilce, koy, bolge, area;

  Parcel({required this.id, required this.name, this.il = '', this.ilce = '', this.koy = '', this.bolge = '', this.area = '0'});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'il': il, 'ilce': ilce, 'koy': koy, 'bolge': bolge, 'area': area};

  factory Parcel.fromJson(Map<String, dynamic> j) => Parcel(
    id: j['id'], name: j['name'], il: j['il'] ?? '', ilce: j['ilce'] ?? '',
    koy: j['koy'] ?? '', bolge: j['bolge'] ?? '', area: j['area'] ?? '0');
}

// ═══ OPERATION ═══
class Operation {
  String id, type, date, product, amount, notes;
  String seedVariety, seedKgDa, fuelLt;
  String? prospectusImg;
  String harvestKg, salePrice;
  String cropType, cropVariety;
  // Maliyet bilgisi — otomatik gider kaydı oluşturur
  double costTotal;
  String costDesc;

  Operation({
    required this.id, required this.type, required this.date,
    this.product = '', this.amount = '', this.notes = '',
    this.seedVariety = '', this.seedKgDa = '', this.fuelLt = '',
    this.prospectusImg, this.harvestKg = '', this.salePrice = '',
    this.cropType = '', this.cropVariety = '',
    this.costTotal = 0, this.costDesc = '',
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'type': type, 'date': date, 'product': product,
    'amount': amount, 'notes': notes, 'seedVariety': seedVariety,
    'seedKgDa': seedKgDa, 'fuelLt': fuelLt, 'prospectusImg': prospectusImg,
    'harvestKg': harvestKg, 'salePrice': salePrice,
    'cropType': cropType, 'cropVariety': cropVariety,
    'costTotal': costTotal, 'costDesc': costDesc,
  };

  factory Operation.fromJson(Map<String, dynamic> j) => Operation(
    id: j['id'], type: j['type'], date: j['date'],
    product: j['product'] ?? '', amount: j['amount'] ?? '',
    notes: j['notes'] ?? '', seedVariety: j['seedVariety'] ?? '',
    seedKgDa: j['seedKgDa'] ?? '', fuelLt: j['fuelLt'] ?? '',
    prospectusImg: j['prospectusImg'], harvestKg: j['harvestKg'] ?? '',
    salePrice: j['salePrice'] ?? '', cropType: j['cropType'] ?? '',
    cropVariety: j['cropVariety'] ?? '',
    costTotal: (j['costTotal'] ?? 0).toDouble(), costDesc: j['costDesc'] ?? '');
}

// ═══ PHOTO ═══
class FieldPhoto {
  String id, date, typeLabel, notes, name;
  String? base64;
  FieldPhoto({required this.id, required this.date, this.typeLabel = 'Genel', this.notes = '', this.name = '', this.base64});
  Map<String, dynamic> toJson() => {'id': id, 'date': date, 'typeLabel': typeLabel, 'notes': notes, 'name': name, 'base64': base64};
  factory FieldPhoto.fromJson(Map<String, dynamic> j) => FieldPhoto(id: j['id'], date: j['date'], typeLabel: j['typeLabel'] ?? 'Genel', notes: j['notes'] ?? '', name: j['name'] ?? '', base64: j['base64']);
}

// ═══ EXPENSE ═══
class Expense {
  String id, cat, date, desc, unit;
  double amount, qty, unitPrice;
  Expense({required this.id, required this.cat, required this.date, this.desc = '', this.amount = 0, this.unit = 'lt', this.qty = 0, this.unitPrice = 0});
  Map<String, dynamic> toJson() => {'id': id, 'cat': cat, 'date': date, 'desc': desc, 'amount': amount, 'unit': unit, 'qty': qty, 'unitPrice': unitPrice};
  factory Expense.fromJson(Map<String, dynamic> j) => Expense(id: j['id'], cat: j['cat'], date: j['date'], desc: j['desc'] ?? '', amount: (j['amount'] ?? 0).toDouble(), unit: j['unit'] ?? 'lt', qty: (j['qty'] ?? 0).toDouble(), unitPrice: (j['unitPrice'] ?? 0).toDouble());
}

// ═══ REVENUE ═══
class Revenue {
  String id, date, desc;
  double amount, kg, pricePerKg;
  Revenue({required this.id, required this.date, this.desc = '', this.amount = 0, this.kg = 0, this.pricePerKg = 0});
  Map<String, dynamic> toJson() => {'id': id, 'date': date, 'desc': desc, 'amount': amount, 'kg': kg, 'pricePerKg': pricePerKg};
  factory Revenue.fromJson(Map<String, dynamic> j) => Revenue(id: j['id'], date: j['date'], desc: j['desc'] ?? '', amount: (j['amount'] ?? 0).toDouble(), kg: (j['kg'] ?? 0).toDouble(), pricePerKg: (j['pricePerKg'] ?? 0).toDouble());
}

// ═══ WEATHER ═══
class WeatherDay {
  String date, cond;
  int min, max, humidity;
  double rainMm;
  int? rainProb, wind;
  WeatherDay({required this.date, this.min = 0, this.max = 0, this.rainMm = 0, this.humidity = 0, this.cond = '', this.rainProb, this.wind});
  factory WeatherDay.fromJson(Map<String, dynamic> j) => WeatherDay(date: j['date'] ?? '', min: j['min'] ?? 0, max: j['max'] ?? 0, rainMm: (j['rain_mm'] ?? 0).toDouble(), humidity: j['humidity'] ?? 0, cond: j['cond'] ?? j['condition'] ?? '', rainProb: j['rain_prob'], wind: j['wind'] ?? j['wind_kmh']);
}

class WeatherData {
  List<WeatherDay> forecast;
  WeatherData({this.forecast = const []});
  factory WeatherData.fromJson(Map<String, dynamic> j) => WeatherData(forecast: (j['forecast'] as List? ?? []).map((d) => WeatherDay.fromJson(d)).toList());
}

// ═══ ANALYSIS ═══
class Analysis {
  String id, date, text, mode;
  int photoCount;
  Analysis({required this.id, required this.date, required this.text, this.mode = 'full', this.photoCount = 0});
  Map<String, dynamic> toJson() => {'id': id, 'date': date, 'text': text, 'mode': mode, 'photoCount': photoCount};
  factory Analysis.fromJson(Map<String, dynamic> j) => Analysis(id: j['id'], date: j['date'], text: j['text'], mode: j['mode'] ?? 'full', photoCount: j['photoCount'] ?? 0);
}

// ═══ INFLATION ═══
class InflationData {
  String fetchedDate;
  double annualCPI, depositRate;
  double? fuelTL, dapTL, ureaTL, wheatTL, sunfTL;
  List<double> realMonthlyCPI;
  List<String> monthLabels;
  InflationData({required this.fetchedDate, this.annualCPI = 30, this.depositRate = 45, this.realMonthlyCPI = const [], this.monthLabels = const [], this.fuelTL, this.dapTL, this.ureaTL, this.wheatTL, this.sunfTL});
  factory InflationData.fromJson(Map<String, dynamic> j) => InflationData(fetchedDate: j['fetchedDate'] ?? '', annualCPI: (j['annualCPI'] ?? 30).toDouble(), depositRate: (j['depositRate'] ?? 45).toDouble(), realMonthlyCPI: (j['realMonthlyCPI'] as List? ?? []).map((e) => (e as num).toDouble()).toList(), monthLabels: (j['monthLabels'] as List? ?? []).map((e) => e.toString()).toList(), fuelTL: (j['fuelTL'] as num?)?.toDouble(), dapTL: (j['dapTL'] as num?)?.toDouble(), ureaTL: (j['ureaTL'] as num?)?.toDouble(), wheatTL: (j['wheatTL'] as num?)?.toDouble(), sunfTL: (j['sunfTL'] as num?)?.toDouble());
}

// ═══ FIELD ═══
class Field {
  String id, parcelId, crop, sowingDate, harvestDate;
  List<Operation> operations;
  List<FieldPhoto> photos;
  List<Expense> expenses;
  List<Revenue> revenue;
  List<Analysis> analyses;
  WeatherData? weather;
  String? weatherDate;

  Field({required this.id, required this.parcelId, this.crop = 'wheat', this.sowingDate = '', this.harvestDate = '',
    List<Operation>? operations, List<FieldPhoto>? photos, List<Expense>? expenses, List<Revenue>? revenue, List<Analysis>? analyses, this.weather, this.weatherDate})
    : operations = operations ?? [], photos = photos ?? [], expenses = expenses ?? [], revenue = revenue ?? [], analyses = analyses ?? [];

  bool get hasHarvest => operations.any((o) => o.type == 'harvest');

  Map<String, dynamic> toJson() => {'id': id, 'parcelId': parcelId, 'crop': crop, 'sowingDate': sowingDate, 'harvestDate': harvestDate,
    'operations': operations.map((o) => o.toJson()).toList(), 'photos': photos.map((p) => p.toJson()).toList(),
    'expenses': expenses.map((e) => e.toJson()).toList(), 'revenue': revenue.map((r) => r.toJson()).toList(), 'analyses': analyses.map((a) => a.toJson()).toList()};

  factory Field.fromJson(Map<String, dynamic> j) => Field(id: j['id'], parcelId: j['parcelId'], crop: j['crop'] ?? 'wheat', sowingDate: j['sowingDate'] ?? '', harvestDate: j['harvestDate'] ?? '',
    operations: (j['operations'] as List? ?? []).map((o) => Operation.fromJson(o)).toList(),
    photos: (j['photos'] as List? ?? []).map((p) => FieldPhoto.fromJson(p)).toList(),
    expenses: (j['expenses'] as List? ?? []).map((e) => Expense.fromJson(e)).toList(),
    revenue: (j['revenue'] as List? ?? []).map((r) => Revenue.fromJson(r)).toList(),
    analyses: (j['analyses'] as List? ?? []).map((a) => Analysis.fromJson(a)).toList());
}

// ═══ ADJUSTED EXPENSE ═══
class AdjustedExpense extends Expense {
  double real, opp, iDiff, oDiff, mo;
  List<Map<String, dynamic>> appliedRates;
  AdjustedExpense({required super.id, required super.cat, required super.date, super.desc, super.amount, super.unit, super.qty, super.unitPrice,
    this.real = 0, this.opp = 0, this.iDiff = 0, this.oDiff = 0, this.mo = 0, this.appliedRates = const []});
}
