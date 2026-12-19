import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../models/models.dart';
import 'risk_engine.dart';

/// Backend URL is set at build time:
///   flutter run --dart-define=GPVC_API=https://your-backend.example.com
const String kApiBase = String.fromEnvironment('GPVC_API', defaultValue: '');

class ApiClient {
  final http.Client _http = http.Client();
  bool get configured => kApiBase.isNotEmpty;

  Future<String?> _token() async {
    try {
      final auth = FirebaseAuth.instance;
      final user = auth.currentUser ?? (await auth.signInAnonymously()).user;
      return await user?.getIdToken();
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, String>?> _headers() async {
    final t = await _token();
    if (t == null) return null;
    return {'Authorization': 'Bearer $t', 'Content-Type': 'application/json'};
  }

  Future<Map<String, dynamic>?> _post(String path, Map<String, dynamic> body) async {
    if (!configured) return null;
    final h = await _headers();
    if (h == null) return null;
    final r = await _http
        .post(Uri.parse('$kApiBase$path'), headers: h, body: jsonEncode(body))
        .timeout(const Duration(seconds: 10));
    if (r.statusCode >= 200 && r.statusCode < 300) {
      return jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    }
    throw http.ClientException('HTTP ${r.statusCode}');
  }

  Future<Map<String, dynamic>?> createAlert({
    required Trigger trigger,
    required Signals signals,
    required List<TrustedContact> contacts,
    LocationFix? location,
    required String language,
    String person = '',
  }) =>
      _post('/v1/alerts', {
        'trigger': trigger.api,
        'signals': signals.toJson(),
        'contacts': contacts.map((c) => c.toJson()).toList(),
        if (location != null) 'location': location.toJson(),
        'country': 'NP',
        'language': language,
        if (person.isNotEmpty) 'person': person,
      });

  Future<void> sendLocation(String alertId, LocationFix fix) async {
    try {
      await _post('/v1/alerts/$alertId/location', fix.toJson());
    } catch (_) {}
  }

  Future<void> setStatus(String alertId, String status, {bool falseAlarm = false}) async {
    try {
      await _post('/v1/alerts/$alertId/status', {'status': status, 'false_alarm': falseAlarm});
    } catch (_) {}
  }

  Future<Map<String, dynamic>?> getAlert(String alertId) async {
    if (!configured) return null;
    final h = await _headers();
    if (h == null) return null;
    try {
      final r = await _http
          .get(Uri.parse('$kApiBase/v1/alerts/$alertId'), headers: h)
          .timeout(const Duration(seconds: 10));
      if (r.statusCode == 200) {
        return jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  Future<dynamic> _get(String path) async {
    if (!configured) return null;
    final h = await _headers();
    if (h == null) return null;
    final r = await _http.get(Uri.parse('$kApiBase$path'), headers: h).timeout(const Duration(seconds: 10));
    if (r.statusCode == 200) return jsonDecode(utf8.decode(r.bodyBytes));
    throw http.ClientException('HTTP ${r.statusCode}');
  }

  // ---------- guardian mode ----------

  /// Returns a 6-character invite code for one of my contacts.
  Future<String?> guardianInvite(TrustedContact c, String myName) async {
    final r = await _post('/v1/guardian/invite',
        {'contact_id': c.id, 'contact_name': c.name, 'owner_name': myName.isEmpty ? 'GPVC' : myName});
    return r?['code'] as String?;
  }

  /// Guardian side: accept a code. Returns the protected person's name.
  Future<String?> guardianAccept(String code, String? fcmToken) async {
    final r = await _post('/v1/guardian/accept', {'code': code.trim().toUpperCase(), 'fcm_token': fcmToken});
    return r?['owner_name'] as String?;
  }

  Future<void> guardianToken(String token) async {
    try {
      await _post('/v1/guardian/token', {'fcm_token': token});
    } catch (_) {}
  }

  Future<int> protectingCount() async {
    try {
      final r = await _get('/v1/guardian/protecting');
      return (r?['count'] as num?)?.toInt() ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<List<Map<String, dynamic>>> guardianAlerts() async {
    try {
      final r = await _get('/v1/guardian/alerts');
      return (r as List? ?? []).cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  Future<bool> guardianAck(String alertId) async {
    try {
      await _post('/v1/guardian/alerts/$alertId/ack', {});
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Set<String>> linkedContactIds() async {
    try {
      final r = await _get('/v1/guardian/links');
      return (r as List? ?? []).map((e) => (e as Map)['contact_id'].toString()).toSet();
    } catch (_) {
      return {};
    }
  }

  Future<void> deleteMyData() async {
    if (!configured) return;
    final h = await _headers();
    if (h == null) return;
    try {
      await _http.delete(Uri.parse('$kApiBase/v1/me'), headers: h);
    } catch (_) {}
  }
}
