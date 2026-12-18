import 'dart:async';

import 'package:flutter/foundation.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import 'api_client.dart';
import 'audio_ai_service.dart';
import 'background_service.dart';
import 'location_service.dart';
import 'phrase_matcher.dart';
import 'push_service.dart';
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
  final AudioAiService audioAi = AudioAiService();
  final PushService push = PushService();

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
  bool aiReady = false;
  String? lastAudioLabel;

  // Guardian mode
  int protectingCount = 0;
  List<Map<String, dynamic>> guardianAlerts = [];
  Set<String> linkedContactIds = {};
  Timer? _guardianTimer;

  Timer? _countdownTimer, _checkInTimer, _pollTimer;
  bool _aiBursting = false;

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
    audioAi.onScores = _onAudioScores;
    voice.onBurstEnd = _onBurstEnd;
    notifyListeners();
    unawaited(refreshStatus());
    unawaited(_initGuardian());
    if (settings.voiceProtection || settings.aiMonitoring) unawaited(_applyListening());
  }

  // ---------------- listening coordination ----------------
  //
  // Only one component may use the microphone at a time.
  //  * AI monitoring ON  → YAMNet listens continuously; when it hears distress
  //    (or speech, if voice protection is ON) it hands the mic to the speech
  //    recogniser for a short burst, then takes it back.
  //  * Only voice protection ON → speech recogniser listens continuously.

  Future<void> _applyListening() async {
    final wantAi = settings.aiMonitoring;
    final wantVoice = settings.voiceProtection;
    if (wantVoice || wantAi) {
      voiceAvailable = voice.available || await voice.init(language: settings.language);
    }
    if (wantAi) {
      aiReady = await audioAi.load();
    }
    if (wantAi && aiReady) {
      await voice.stop();
      if (!_aiBursting) await audioAi.start();
    } else if (wantVoice && voiceAvailable) {
      await audioAi.stop();
      await voice.start();
    } else {
      await audioAi.stop();
      await voice.stop();
    }
    if (wantVoice || wantAi) {
      await BackgroundService.start(
        title: 'GPVC',
        text: s.ne ? 'सुरक्षा खुला छ — आपतकालीन शब्द सुन्दै' : 'Protection is on — listening for emergency words',
      );
    } else {
      await BackgroundService.stop();
    }
    notifyListeners();
  }

  void _onAudioScores(AudioScores a) {
    lastAudioLabel = a.top;
    if (phase == Phase.active || phase == Phase.countdown || _aiBursting) return;
    final distress = a.distress >= 0.6;
    final speech = settings.voiceProtection && a.speech >= 0.5;
    if (!distress && !speech) return;
    _aiBursting = true;
    voice.aiDistress = distress ? a.distress : 0;
    if (distress) {
      final r = RiskEngine.assess(Trigger.aiDetection, Signals(screamConfidence: a.distress));
      lastAssessment = r;
      if (r.risk == RiskLevel.medium && phase == Phase.idle) {
        _startCheckIn(Trigger.aiDetection, Signals(screamConfidence: a.distress));
      }
    }
    unawaited(() async {
      await audioAi.stop();
      await voice.burst(Duration(seconds: distress ? 12 : 8));
    }());
    notifyListeners();
  }

  void _onBurstEnd() {
    _aiBursting = false;
    if (settings.aiMonitoring && aiReady && phase != Phase.active) {
      unawaited(audioAi.start());
    }
  }

  Future<bool> setAiMonitoring(bool on) async {
    await updateSettings((x) => x.aiMonitoring = on);
    await _applyListening();
    return !on || aiReady || voiceAvailable;
  }

  // ---------------- guardian mode ----------------

  Future<void> _initGuardian() async {
    push.onAlertPush = () => unawaited(refreshGuardian());
    final token = await push.init();
    push.tokenRefresh.listen((t) => unawaited(api.guardianToken(t)));
    await refreshGuardian();
    if (token != null && protectingCount > 0) await api.guardianToken(token);
    linkedContactIds = await api.linkedContactIds();
    notifyListeners();
  }

  Future<void> refreshGuardian() async {
    protectingCount = await api.protectingCount();
    guardianAlerts = protectingCount > 0 ? await api.guardianAlerts() : [];
    _guardianTimer?.cancel();
    if (protectingCount > 0) {
      _guardianTimer = Timer.periodic(
          Duration(seconds: guardianAlerts.isEmpty ? 60 : 10), (_) => unawaited(_pollGuardian()));
    }
    notifyListeners();
  }

  Future<void> _pollGuardian() async {
    final before = guardianAlerts.length;
    guardianAlerts = await api.guardianAlerts();
    if (guardianAlerts.length != before) {
      unawaited(refreshGuardian());
    } else {
      notifyListeners();
    }
  }

  /// Returns the invite code, or null if the server is unreachable.
  Future<String?> inviteGuardian(TrustedContact c) async {
    try {
      final code = await api.guardianInvite(c, settings.myName);
      if (code == null) return null;
      final who = settings.myName.isEmpty ? '' : ' (${settings.myName})';
      final text = settings.language == 'ne'
          ? 'नमस्ते! म$who GPVC सुरक्षा एप चलाउँछु। मलाई खतरा पर्दा तपाईंलाई तुरुन्त खबर आओस् भनेर GPVC एप इन्स्टल गरी "Guardian" मा यो कोड हाल्नुहोस्: $code (४८ घण्टाभित्र)'
          : 'Hi! I use the GPVC safety app$who. Install GPVC, open "Guardian" and enter this code so you get my emergency alerts: $code (valid 48 h)';
      await SmsFallback.openComposer([c], text);
      return code;
    } catch (_) {
      return null;
    }
  }

  /// Guardian side. Returns the protected person's name, or null on failure.
  Future<String?> acceptGuardianCode(String code) async {
    try {
      final name = await api.guardianAccept(code, push.token);
      await refreshGuardian();
      return name;
    } catch (_) {
      return null;
    }
  }

  Future<void> ackGuardianAlert(String id) async {
    await api.guardianAck(id);
    await refreshGuardian();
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
    }
    await updateSettings((s) => s.voiceProtection = on);
    await _applyListening();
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
    _guardianTimer?.cancel();
    shake.stop();
    await audioAi.stop();
    await voice.stop();
    await BackgroundService.stop();
  }

  @override
  void dispose() {
    unawaited(stopEverything());
    super.dispose();
  }
}
