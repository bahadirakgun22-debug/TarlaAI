import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';

const _model = 'claude-sonnet-4-20250514';
const apiKey = 'YOUR_ANTHROPIC_API_KEY';
const _url = 'https://api.anthropic.com/v1/messages';

Future<String> callClaude({required List<Map<String, dynamic>> messages, String? system, bool webSearch = false, int maxTokens = 800, int retries = 2}) async {
  for (var i = 0; i <= retries; i++) {
    try {
      final body = <String, dynamic>{'model': _model, 'max_tokens': maxTokens, 'messages': messages};
      if (system != null) body['system'] = system;
      if (webSearch) body['tools'] = [{'type': 'web_search_20250305', 'name': 'web_search'}];
      final r = await http.post(Uri.parse(_url), headers: {'Content-Type': 'application/json', 'x-api-key': apiKey, 'anthropic-version': '2023-06-01'}, body: jsonEncode(body));
      if (r.statusCode == 429) { await Future.delayed(Duration(seconds: (i + 1) * 15)); continue; }
      if (r.statusCode != 200) throw Exception('API ${r.statusCode}');
      final data = jsonDecode(r.body);
      return (data['content'] as List? ?? []).where((c) => c['type'] == 'text').map((c) => c['text'] as String).join('\n');
    } catch (e) { if (i == retries) rethrow; await Future.delayed(Duration(seconds: (i + 1) * 10)); }
  }
  throw Exception('API başarısız');
}

Map<String, dynamic>? extractJson(String t) {
  final c = t.replaceAll(RegExp(r'```json|```'), '').trim();
  final m = RegExp(r'\{[\s\S]*\}').firstMatch(c);
  if (m != null) { try { return jsonDecode(m.group(0)!); } catch (_) {} }
  return null;
}

Future<WeatherData?> fetchWeather(String il) async {
  try {
    final today = DateTime.now().toIso8601String().split('T')[0];
    final t = await callClaude(webSearch: true, maxTokens: 500, messages: [{'role': 'user', 'content': 'Bugün $today. $il 7 günlük hava tahmini. JSON: {"forecast":[{"date":"YYYY-MM-DD","min":3,"max":15,"rain_mm":0,"rain_prob":10,"humidity":55,"cond":"Güneşli","wind":15}]}'}]);
    final j = extractJson(t);
    return j != null ? WeatherData.fromJson(j) : null;
  } catch (e) { print('Weather: $e'); return null; }
}

Future<InflationData?> fetchInflation() async {
  try {
    final today = DateTime.now().toIso8601String().split('T')[0];
    final t = await callClaude(webSearch: true, maxTokens: 500, messages: [{'role': 'user', 'content': 'Bugün $today. TÜFE yıllık%, 12 ay aylık%, mevduat%, mazot/DAP/Üre/buğday/ayçiçeği fiyat. JSON: {"fetchedDate":"$today","annualCPI":35,"realMonthlyCPI":[2.9,3.2,2.1,1.8,3.5,2.4,3.1,2.7,1.9,2.3,2.0,1.5],"monthLabels":["Nis25","May25","Haz25","Tem25","Ağu25","Eyl25","Eki25","Kas25","Ara25","Oca26","Şub26","Mar26"],"depositRate":42,"fuelTL":38.5,"dapTL":28,"ureaTL":24,"wheatTL":10.5,"sunfTL":18}'}]);
    final j = extractJson(t);
    return j != null ? InflationData.fromJson(j) : null;
  } catch (e) { print('Inflation: $e'); return null; }
}

const productionPrompt = 'Sen Trakya/Edirne uzman tarım danışmanısın. Zadoks, NPK, hastalık/zararlı. Fotoğrafları kronolojik karşılaştır. Somut öneri: ürün+dozaj+tarih. Türkçe.';
const financePrompt = 'Sen Trakya tarım ekonomisti. Ay-ay TÜFE maliyet, fırsat maliyeti, 3 senaryo kârlılık. Kalem bazlı. Türkçe.';

Future<String> runProductionAI({required String context, List<Map<String, dynamic>>? images}) async {
  final content = <Map<String, dynamic>>[];
  if (images != null) for (final img in images.take(4)) {
    content.add({'type': 'image', 'source': {'type': 'base64', 'media_type': 'image/jpeg', 'data': img['base64']}});
    if (img['label'] != null) content.add({'type': 'text', 'text': img['label']});
  }
  content.add({'type': 'text', 'text': context});
  return callClaude(system: productionPrompt, maxTokens: 800, messages: [{'role': 'user', 'content': content}]);
}

Future<String> runFinanceAI({required String context}) async {
  return callClaude(system: financePrompt, maxTokens: 800, messages: [{'role': 'user', 'content': context}]);
}
