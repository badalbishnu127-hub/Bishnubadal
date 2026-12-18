import 'dart:async';

import 'package:flutter/foundation.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import 'api_client.dart';
import 'location_service.dart';
import 'phrase_matcher.dart';
import 'risk_engine.dart';
import 'shake_detector.dart';
import 'sms_fallback.dart';
import 'storage.dart';
import 'voice_service.dart';

enum Phase { idle, checkIn, countdown, active }

/// Central controller: emergency workflow + app state.
class AppState extends ChangeNotifier {
  final Storage storage;
  final LocationService location;
  final VoiceService voice;
  final ApiClient api;
  final ShakeDetector shake = ShakeDetector();

  AppState({Storage? storage, LocationService? location, VoiceService? voice, ApiClient? api})
      : storage = storage ?? Storage(),
        location = location ?? LocationService(),
        voice = voice ?? VoiceService(),
        api = api ?? ApiClient();

  AppSettings settings = AppSettings();
  List<TrustedContact> contacts = [];
  List<AlertRecord> history = [];
  S get s => S(settings.language);

  Phase phase = Phase.idle;
  int countdownLeft = 0;
  Trigger? pendingTrigger;
  Signals pendingSignals = const Signals();
  RiskAssessment? lastAssessment;
  AlertRecord? active;
  bool voiceListening = false;
  bool voiceAvailable = false;
  LocationState locationState = LocationState.unknown;
  String network = 'unknown';
  String? lastTranscript;

  Timer? _countdownTimer, _checkInTimer, _pollTimer;

  Future<void> init() async {
    await storage.init();
    settings = storage.loadSettings();
    contacts = storage.loadContacts();
    history = storage.loadHistory();
    final open = history.where((h) => h.isOpen).toList();
    if (open.isNotEmpty) {
      active = open.first;
      phase = Phase.active;
      _startActiveLoops();
    }
    voice.onEvent = _onVoice;
    voice.onState = (l) {
      voiceListening = l;
      notifyListeners();
    };
    _applyMatcher();
    if (settings.shakeSos) shake.start(_onShake);
    notifyListeners();
    unawaited(refreshStatus());
    if (settings.voiceProtection) unawaited(setVoiceProtection(true));
  }

  Future<void> refreshStatus() async {
    locationState = await location.ensurePermission();
    network = await LocationService.network();
    notifyListeners();
  }

  // ---------------- settings & contacts ----------------

  Future<void> updateSettings(void Function(AppSettings) edit) async {
    edit(settings);
    await storage.saveSettings(settings);
    _applyMatcher();
    if (settings.shakeSos) {
      shake.start(_onShake);
    } else {
      shake.stop();
    }
    notifyListeners();
  }

  void _applyMatcher() {
    final phrase = settings.customPhrase?.trim();
    voice.matcher = PhraseMatcher(customPhrase: (phrase == null || phrase.isEmpty) ? null : phrase);
  }

  Future<void> saveContact(TrustedContact c) async {
    contacts.removeWhere((e) => e.id == c.id);
    contacts.add(c);
    contacts.sort((a, b) => a.priority.compareTo(b.priority));
    await storage.saveContacts(contacts);
    notifyListeners();
  }

  Future<void> removeContact(String id) async {
    contacts.removeWhere((e) => e.id == id);
    await storage.saveContacts(contacts);
    notifyListeners();
  }

  Future<void> deleteAllData() async {
    await stopEverything();
    await api.deleteMyData();
    await storage.wipe();
    settings = AppSettings();
    contacts = [];
    history = [];
    notifyListeners();
  }

  // ---------------- protection ----------------

  Future<bool> setVoiceProtection(bool on) async {
    if (on) {
      voiceAvailable = voice.available || await voice.init(language: settings.language);
      if (!voiceAvailable) {
        notifyListeners();
        return false;
      }
      await voice.start();
    } else {
      await voice.stop();
    }
    await updateSettings((s) => s.voiceProtection = on);
    return true;
  }

  void _onShake() {
    if (phase == Phase.active || phase == Phase.countdown) return;
    // Discreet: no countdown, no loud screen.
    unawaited(_send(Trigger.discreetSos, const Signals(shakeDetected: true)));
  }

  void _onVoice(VoiceEvent e) {
    lastTranscript = e.transcript;
    if (phase == Phase.active || phase == Phase.countdown) return;
    final signals = Signals(
      phraseMatches: e.match.phraseMatches,
      customPhraseMatch: e.match.customPhrase,
      screamConfidence: settings.aiMonitoring ? e.screamConfidence : 0,
      stressConfidence: settings.aiMonitoring ? e.stressConfidence : 0,
      threatLanguageConfidence: settings.aiMonitoring ? e.match.threatLanguage : 0,
      loudnessDb: e.peakLevel,
    );
    final trigger = e.match.any ? Trigger.voiceCommand : Trigger.aiDetection;
    final a = RiskEngine.assess(trigger, signals);
    lastAssessment = a;
    if (e.match.customPhrase) {
      // Secret phrase: send silently and immediately.
      unawaited(_send(trigger, signals));
    } else if (a.shouldAlert) {
      startCountdown(trigger, signals);
    } else if (a.risk == RiskLevel.medium && phase == Phase.idle) {
      _startCheckIn(trigger, signals);
    }
    notifyListeners();
  }

  // ---------------- emergency workflow ----------------

  void _startCheckIn(Trigger trigger, Signals signals) {
    phase = Phase.checkIn;
    pendingTrigger = trigger;
    pendingSignals = signals;
    _checkInTimer?.cancel();
    // No answer in 30 s → move to the cancellable countdown.
    _checkInTimer = Timer(const Duration(seconds: 30), () {
      if (phase == Phase.checkIn) startCountdown(trigger, signals);
    });
    notifyListeners();
  }

  void checkInAnswer(bool ok) {
    _checkInTimer?.cancel();
    if (ok) {
      phase = Phase.idle;
      notifyListeners();
    } else {
      unawaited(_send(Trigger.voiceCommand, const Signals(phraseMatches: 1)));
    }
  }

  void startCountdown(Trigger trigger, Signals signals) {
    _checkInTimer?.cancel();
    pendingTrigger = trigger;
    pendingSignals = signals;
    countdownLeft = settings.countdownSeconds.clamp(0, 30).toInt();
    if (countdownLeft == 0) {
      unawaited(_send(trigger, signals));
      return;
    }
    phase = Phase.countdown;
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      countdownLeft--;
      if (countdownLeft <= 0) {
        t.cancel();
        unawaited(_send(trigger, signals));
      }
      notifyListeners();
    });
    notifyListeners();
  }

  void cancelCountdown() {
    _countdownTimer?.cancel();
    phase = Phase.idle;
    history.insert(
        0,
        AlertRecord(
            trigger: pendingTrigger?.api ?? 'unknown',
            risk: lastAssessment?.risk.name ?? 'low',
            status: 'cancelled'));
    unawaited(storage.saveHistory(history));
    notifyListeners();
  }

  /// Manual SOS button (already held for 2 s): send at once.
  Future<void> manualSos() => _send(Trigger.manualSos, const Signals());

  void sendNow() {
    _countdownTimer?.cancel();
    unawaited(_send(pendingTrigger ?? Trigger.manualSos, pendingSignals));
  }

  Future<void> _send(Trigger trigger, Signals signals) async {
    if (phase == Phase.active) return;
    _countdownTimer?.cancel();
    _checkInTimer?.cancel();
    final a = RiskEngine.assess(trigger, signals);
    final rec = AlertRecord(trigger: trigger.api, risk: a.risk.name);
    active = rec;
    phase = Phase.active;
    history.insert(0, rec);
    notifyListeners();

    final fix = await location.current();
    network = await LocationService.network();

    var online = false;
    if (network != 'none' && api.configured) {
      try {
        final res = await api.createAlert(
          trigger: trigger,
          signals: signals,
          contacts: contacts,
          location: fix,
          language: settings.language,
        );
        if (res != null) {
          rec.serverId = res['id'] as String?;
          rec.sentOnline = true;
          online = true;
        }
      } catch (_) {}
    }
    if (!online) {
      rec.smsFallbackUsed = true;
      await SmsFallback.openComposer(contacts, SmsFallback.message(fix, settings.language));
    }
    if (settings.autoCallFirstContact && contacts.isNotEmpty && trigger != Trigger.discreetSos) {
      await SmsFallback.call(contacts.first.phone);
    }
    await storage.saveHistory(history);
    _startActiveLoops();
    notifyListeners();
  }

  void _startActiveLoops() {
    final rec = active;
    if (rec == null) return;
    location.startTracking((fix) {
      final id = rec.serverId;
      if (id != null) unawaited(api.sendLocation(id, fix));
    });
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 10), (_) async {
      final id = rec.serverId;
      if (id == null) return;
      final a = await api.getAlert(id);
      if (a == null) return;
      final acked = (a['acknowledged_by'] as List?)?.map((e) => e.toString()).toList() ?? [];
      if (acked.length != rec.acknowledgedBy.length) {
        rec.acknowledgedBy = acked;
        if (rec.status == 'active' && acked.isNotEmpty) rec.status = 'acknowledged';
        await storage.saveHistory(history);
        notifyListeners();
      }
    });
  }

  Future<void> resendSms() async {
    final fix = location.last ?? await location.current();
    await SmsFallback.openComposer(contacts, SmsFallback.message(fix, settings.language));
  }

  /// Returns 'safe', 'duress' or 'wrong'.
  Future<String> endAlert(String pin, {bool falseAlarm = false}) async {
    final safe = settings.safePin;
    final duress = settings.duressPin;
    final rec = active;
    if (rec == null) return 'wrong';
    if (duress != null && duress.isNotEmpty && pin == duress) {
      // Appear cancelled to anyone watching; the alert keeps running.
      phase = Phase.idle;
      notifyListeners();
      return 'duress';
    }
    if (safe != null && safe.isNotEmpty && pin != safe) return 'wrong';
    rec.status = falseAlarm ? 'cancelled' : 'resolved_safe';
    final id = rec.serverId;
    if (id != null) unawaited(api.setStatus(id, rec.status, falseAlarm: falseAlarm));
    await _closeActive();
    return 'safe';
  }

  Future<void> _closeActive() async {
    location.stopTracking();
    _pollTimer?.cancel();
    active = null;
    phase = Phase.idle;
    await storage.saveHistory(history);
    notifyListeners();
  }

  Future<void> stopEverything() async {
    _countdownTimer?.cancel();
    _checkInTimer?.cancel();
    _pollTimer?.cancel();
    location.stopTracking();
    shake.stop();
    await voice.stop();
  }

  @override
  void dispose() {
    unawaited(stopEverything());
    super.dispose();
  }
}
