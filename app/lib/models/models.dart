import 'dart:convert';
import 'dart:math';

String newId() {
  final r = Random.secure();
  return List.generate(16, (_) => r.nextInt(16).toRadixString(16)).join();
}

class TrustedContact {
  final String id;
  final String name;
  final String phone;
  final String relation; // family | friend | trusted | organisation
  final int priority; // 1 = notified first, 2/3 = escalation tiers

  TrustedContact({
    String? id,
    required this.name,
    required this.phone,
    this.relation = 'family',
    this.priority = 1,
  }) : id = id ?? newId();

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'phone': phone, 'relation': relation, 'priority': priority};

  factory TrustedContact.fromJson(Map<String, dynamic> j) => TrustedContact(
        id: j['id'] as String,
        name: j['name'] as String,
        phone: j['phone'] as String,
        relation: (j['relation'] as String?) ?? 'family',
        priority: (j['priority'] as num?)?.toInt() ?? 1,
      );
}

class LocationFix {
  final double lat;
  final double lng;
  final double? accuracyM;
  final int? batteryPct;
  final String? network;
  final DateTime at;

  LocationFix(this.lat, this.lng,
      {this.accuracyM, this.batteryPct, this.network, DateTime? at})
      : at = at ?? DateTime.now().toUtc();

  String get mapLink =>
      'https://maps.google.com/?q=${lat.toStringAsFixed(6)},${lng.toStringAsFixed(6)}';

  Map<String, dynamic> toJson() => {
        'lat': lat,
        'lng': lng,
        if (accuracyM != null) 'accuracy_m': accuracyM,
        if (batteryPct != null) 'battery_pct': batteryPct,
        if (network != null) 'network': network,
        'at': at.toIso8601String(),
      };
}

/// Local record of an alert (emergency history kept on the phone).
class AlertRecord {
  final String localId;
  String? serverId;
  final String trigger;
  final String risk;
  final DateTime createdAt;
  String status; // active | acknowledged | resolved_safe | cancelled
  bool sentOnline;
  bool smsFallbackUsed;
  List<String> acknowledgedBy;

  AlertRecord({
    String? localId,
    this.serverId,
    required this.trigger,
    required this.risk,
    DateTime? createdAt,
    this.status = 'active',
    this.sentOnline = false,
    this.smsFallbackUsed = false,
    List<String>? acknowledgedBy,
  })  : localId = localId ?? newId(),
        createdAt = createdAt ?? DateTime.now(),
        acknowledgedBy = acknowledgedBy ?? [];

  bool get isOpen => status == 'active' || status == 'acknowledged';

  Map<String, dynamic> toJson() => {
        'localId': localId,
        'serverId': serverId,
        'trigger': trigger,
        'risk': risk,
        'createdAt': createdAt.toIso8601String(),
        'status': status,
        'sentOnline': sentOnline,
        'smsFallbackUsed': smsFallbackUsed,
        'acknowledgedBy': acknowledgedBy,
      };

  factory AlertRecord.fromJson(Map<String, dynamic> j) => AlertRecord(
        localId: j['localId'] as String,
        serverId: j['serverId'] as String?,
        trigger: j['trigger'] as String,
        risk: j['risk'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        status: j['status'] as String,
        sentOnline: j['sentOnline'] as bool? ?? false,
        smsFallbackUsed: j['smsFallbackUsed'] as bool? ?? false,
        acknowledgedBy:
            (j['acknowledgedBy'] as List?)?.map((e) => e.toString()).toList() ?? [],
      );
}

class AppSettings {
  String language; // 'ne' | 'en'
  String myName; // shown to guardians
  String? customPhrase;
  String? safePin; // cancels / resolves an alert
  String? duressPin; // looks like a cancel, but keeps the alert running
  bool voiceProtection;
  bool shakeSos;
  bool aiMonitoring;
  int countdownSeconds;
  bool autoCallFirstContact;
  bool onboarded;

  AppSettings({
    this.language = 'ne',
    this.myName = '',
    this.customPhrase,
    this.safePin,
    this.duressPin,
    this.voiceProtection = false,
    this.shakeSos = true,
    this.aiMonitoring = false,
    this.countdownSeconds = 5,
    this.autoCallFirstContact = false,
    this.onboarded = false,
  });

  Map<String, dynamic> toJson() => {
        'language': language,
        'myName': myName,
        'customPhrase': customPhrase,
        'safePin': safePin,
        'duressPin': duressPin,
        'voiceProtection': voiceProtection,
        'shakeSos': shakeSos,
        'aiMonitoring': aiMonitoring,
        'countdownSeconds': countdownSeconds,
        'autoCallFirstContact': autoCallFirstContact,
        'onboarded': onboarded,
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
        language: j['language'] as String? ?? 'ne',
        myName: j['myName'] as String? ?? '',
        customPhrase: j['customPhrase'] as String?,
        safePin: j['safePin'] as String?,
        duressPin: j['duressPin'] as String?,
        voiceProtection: j['voiceProtection'] as bool? ?? false,
        shakeSos: j['shakeSos'] as bool? ?? true,
        aiMonitoring: j['aiMonitoring'] as bool? ?? false,
        countdownSeconds: (j['countdownSeconds'] as num?)?.toInt() ?? 5,
        autoCallFirstContact: j['autoCallFirstContact'] as bool? ?? false,
        onboarded: j['onboarded'] as bool? ?? false,
      );

  String encode() => jsonEncode(toJson());
}
