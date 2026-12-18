
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'phrase_matcher.dart';

/// Everything is recognised on the phone by the OS speech engine; GPVC keeps
/// no recordings and uploads no audio. Only matched-phrase counts and a
/// loudness estimate feed the risk engine.
class VoiceEvent {
  final PhraseMatch match;
  final double screamConfidence;
  final double stressConfidence;
  final double peakLevel;
  final String transcript;
  const VoiceEvent(this.match, this.screamConfidence, this.stressConfidence,
      this.peakLevel, this.transcript);
}

class VoiceService {
  final SpeechToText _stt = SpeechToText();
  bool available = false;
  bool _wanted = false;
  bool get listening => _stt.isListening;

  PhraseMatcher matcher = PhraseMatcher();
  void Function(VoiceEvent)? onEvent;
  void Function(bool listening)? onState;

  /// Called when a short listening burst (see [burst]) has finished.
  void Function()? onBurstEnd;

  /// Distress score from the on-device audio AI, merged into voice events.
  double aiDistress = 0;

  DateTime? _burstUntil;
  bool get _keepGoing =>
      _wanted || (_burstUntil != null && DateTime.now().isBefore(_burstUntil!));

  final List<double> _levels = [];
  String _localeId = 'en_US';

  Future<bool> init({String language = 'ne'}) async {
    available = await _stt.initialize(
      onStatus: (s) {
        onState?.call(_stt.isListening);
        // OS engines stop after a pause: restart while protection is on.
        if (s == 'done' || s == 'notListening') {
          if (_keepGoing) {
            Future.delayed(const Duration(milliseconds: 400), _listen);
          } else {
            _endBurst();
          }
        }
      },
      onError: (_) {
        if (_keepGoing) {
          Future.delayed(const Duration(seconds: 1), _listen);
        } else {
          _endBurst();
        }
      },
    );
    if (available) {
      final locales = await _stt.locales();
      final ne = locales.where((l) => l.localeId.toLowerCase().startsWith('ne'));
      _localeId = (language == 'ne' && ne.isNotEmpty)
          ? ne.first.localeId
          : (locales.any((l) => l.localeId == 'en_IN') ? 'en_IN' : 'en_US');
    }
    return available;
  }

  Future<void> start() async {
    _wanted = true;
    await _listen();
  }

  /// Listen for [d] only (used when the audio AI hears speech or distress).
  Future<void> burst(Duration d) async {
    if (!available) {
      onBurstEnd?.call();
      return;
    }
    _burstUntil = DateTime.now().add(d);
    Future.delayed(d + const Duration(milliseconds: 300), () async {
      if (_burstUntil != null && !_wanted) {
        await _stt.stop();
        _endBurst();
      }
    });
    await _listen();
  }

  void _endBurst() {
    if (_burstUntil == null) return;
    _burstUntil = null;
    aiDistress = 0;
    onBurstEnd?.call();
  }

  Future<void> stop() async {
    _wanted = false;
    _burstUntil = null;
    await _stt.stop();
    onState?.call(false);
  }

  Future<void> _listen() async {
    if (!available || !_keepGoing || _stt.isListening) return;
    _levels.clear();
    await _stt.listen(
      onResult: _onResult,
      localeId: _localeId,
      listenFor: Duration(seconds: _wanted ? 30 : 12),
      pauseFor: const Duration(seconds: 5),
      onSoundLevelChange: (level) {
        _levels.add(level);
        if (_levels.length > 200) _levels.removeAt(0);
      },
      listenOptions: SpeechListenOptions(
        partialResults: true,
        cancelOnError: false,
        listenMode: ListenMode.dictation,
      ),
    );
    onState?.call(true);
  }

  void _onResult(SpeechRecognitionResult r) {
    final m = matcher.match(r.recognizedWords);
    final peak = _levels.isEmpty ? 0.0 : _levels.reduce((a, b) => a > b ? a : b);
    final avg = _levels.isEmpty ? 0.0 : _levels.reduce((a, b) => a + b) / _levels.length;
    // Heuristic only (platform levels differ). Phase 2 replaces this with an
    // on-device YAMNet audio classifier. The risk engine never alerts on it alone.
    final heuristic = ((peak - 8) / 4).clamp(0.0, 1.0).toDouble();
    final scream = aiDistress > heuristic ? aiDistress : heuristic;
    final stress = ((avg - 5) / 5).clamp(0.0, 1.0).toDouble();
    if (m.any || m.threatLanguage > 0 || scream >= 0.6) {
      onEvent?.call(VoiceEvent(m, scream, stress, peak, r.recognizedWords));
    }
  }
}
