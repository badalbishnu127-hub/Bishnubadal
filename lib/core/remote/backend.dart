import 'dart:convert';

import 'package:http/http.dart' as http;

import '../dataset.dart';

/// Bhavishya ko lagi: phone ma nachalne thulo model (Random Forest, XGBoost,
/// Deep Learning, LLM/AI) server ma train garne.
/// Server code: `backend/main.py` (FastAPI). Deploy garepachhi URL yaha rakha
/// wa app ko Settings ma halnus.
class RemoteBackend {
  RemoteBackend(this.baseUrl);
  final String baseUrl;

  Future<Map<String, dynamic>> train(Dataset d, int target, double testPct) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/train'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'columns': d.columns,
            'rows': d.rows,
            'target': d.columns[target],
            'test_size': testPct / 100,
          }),
        )
        .timeout(const Duration(seconds: 60));
    if (res.statusCode != 200) {
      throw Exception('Server error ${res.statusCode}: ${res.body}');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  /// AI le data bare sajilo bhasa ma bujhauna (LLM) — backend ma /explain.
  Future<String> explain(String question, Map<String, dynamic> summary) async {
    final res = await http.post(
      Uri.parse('$baseUrl/explain'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'question': question, 'summary': summary}),
    );
    return (jsonDecode(res.body) as Map<String, dynamic>)['answer'] as String? ?? '';
  }

  static Future<Dataset> loadCsvFromUrl(String url) async {
    final res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 30));
    if (res.statusCode != 200) throw Exception('Download fail: ${res.statusCode}');
    final name = Uri.parse(url).pathSegments.isEmpty ? 'data' : Uri.parse(url).pathSegments.last;
    return Dataset.fromCsv(name, utf8.decode(res.bodyBytes));
  }
}
