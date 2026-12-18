import 'package:flutter_test/flutter_test.dart';
import 'package:gpvc/models/models.dart';
import 'package:gpvc/services/phrase_matcher.dart';
import 'package:gpvc/services/risk_engine.dart';
import 'package:gpvc/services/shake_detector.dart';
import 'package:gpvc/services/sms_fallback.dart';

void main() {
  group('RiskEngine', () {
    test('manual SOS is critical', () {
      final r = RiskEngine.assess(Trigger.manualSos, const Signals());
      expect(r.risk, RiskLevel.critical);
      expect(r.shouldAlert, isTrue);
    });

    test('scream alone never alerts (false-positive guard)', () {
      final r = RiskEngine.assess(Trigger.aiDetection,
          const Signals(screamConfidence: 1, loudnessDb: 110));
      expect(r.shouldAlert, isFalse);
      expect(r.risk, anyOf(RiskLevel.low, RiskLevel.medium));
    });

    test('normal conversation is low', () {
      final r = RiskEngine.assess(Trigger.aiDetection, const Signals(stressConfidence: 0.2));
      expect(r.risk, RiskLevel.low);
    });

    test('multiple indicators are high', () {
      final r = RiskEngine.assess(Trigger.aiDetection,
          const Signals(phraseMatches: 1, screamConfidence: 0.9, stressConfidence: 0.8));
      expect(r.shouldAlert, isTrue);
    });

    test('strong evidence is critical', () {
      final r = RiskEngine.assess(
          Trigger.aiDetection,
          const Signals(
              phraseMatches: 2,
              screamConfidence: 0.9,
              threatLanguageConfidence: 0.9,
              shakeDetected: true));
      expect(r.risk, RiskLevel.critical);
    });

    test('repeated HELP is high (false-negative guard)', () {
      final r = RiskEngine.assess(Trigger.aiDetection, const Signals(phraseMatches: 3));
      expect(r.risk, RiskLevel.high);
    });

    test('secret phrase is critical', () {
      final r = RiskEngine.assess(Trigger.voiceCommand, const Signals(customPhraseMatch: true));
      expect(r.risk, RiskLevel.critical);
    });
  });

  group('PhraseMatcher', () {
    final m = PhraseMatcher(customPhrase: 'mero chhata kaha cha');

    test('detects default commands', () {
      expect(m.match('GPVC HELP!').phraseMatches, 1);
      expect(m.match('please, I need help').phraseMatches, 1);
      expect(m.match('बचाउ बचाउ').phraseMatches, 2);
      expect(m.match('guhar').any, isTrue);
    });

    test('single casual "help" is ignored', () {
      expect(m.match('can you help me with homework').any, isFalse);
    });

    test('repeated help counts', () {
      expect(m.match('help help help').phraseMatches, 3);
    });

    test('custom secret phrase', () {
      final r = m.match('Hey, mero chhata kaha cha?');
      expect(r.customPhrase, isTrue);
    });

    test('threat language is a weak signal', () {
      final r = m.match("don't scream, get in the car");
      expect(r.threatLanguage, greaterThan(0.6));
      expect(r.any, isFalse);
    });
  });

  group('ShakeCounter', () {
    test('3 strong shakes in 2 s trigger', () {
      final c = ShakeCounter();
      final t0 = DateTime(2026);
      expect(c.add(20, 0, 0, t0), isFalse);
      expect(c.add(0, 20, 0, t0.add(const Duration(milliseconds: 400))), isFalse);
      expect(c.add(0, 0, 25, t0.add(const Duration(milliseconds: 800))), isTrue);
    });

    test('walking does not trigger', () {
      final c = ShakeCounter();
      final t0 = DateTime(2026);
      for (var i = 0; i < 50; i++) {
        expect(c.add(3, 4, 2, t0.add(Duration(milliseconds: i * 100))), isFalse);
      }
    });

    test('slow shakes outside window do not trigger', () {
      final c = ShakeCounter();
      final t0 = DateTime(2026);
      expect(c.add(20, 0, 0, t0), isFalse);
      expect(c.add(20, 0, 0, t0.add(const Duration(seconds: 3))), isFalse);
      expect(c.add(20, 0, 0, t0.add(const Duration(seconds: 6))), isFalse);
    });
  });

  group('SMS fallback', () {
    test('message contains map link and helplines', () {
      final msg = SmsFallback.message(LocationFix(27.7172, 85.324, batteryPct: 40), 'en');
      expect(msg, contains('maps.google.com/?q=27.717200,85.324000'));
      expect(msg, contains('1145'));
      expect(msg, contains('40%'));
    });

    test('GPS failure still produces a message', () {
      expect(SmsFallback.message(null, 'ne'), contains('स्थान उपलब्ध छैन'));
    });

    test('platform SMS URIs', () {
      expect(SmsFallback.smsUri(['1', '2'], 'hi', ios: false).toString(), 'sms:1,2?body=hi');
      expect(SmsFallback.smsUri(['1'], 'hi', ios: true).toString(),
          'sms:/open?addresses=1&body=hi');
    });
  });

  group('Models', () {
    test('settings round-trip', () {
      final s = AppSettings(language: 'en', safePin: '1234', countdownSeconds: 7);
      final back = AppSettings.fromJson(s.toJson());
      expect(back.language, 'en');
      expect(back.safePin, '1234');
      expect(back.countdownSeconds, 7);
    });
  });
}
