/// On-device danger risk fusion. Mirrors backend/app/risk.py exactly so the
/// server can verify the phone's decision. Raw audio never leaves the phone:
/// only these numbers are sent.
enum RiskLevel { low, medium, high, critical }

enum Trigger { manualSos, discreetSos, voiceCommand, aiDetection }

extension TriggerApi on Trigger {
  String get api => switch (this) {
        Trigger.manualSos => 'manual_sos',
        Trigger.discreetSos => 'discreet_sos',
        Trigger.voiceCommand => 'voice_command',
        Trigger.aiDetection => 'ai_detection',
      };
}

class Signals {
  final int phraseMatches;
  final bool customPhraseMatch;
  final double screamConfidence;
  final double stressConfidence;
  final double threatLanguageConfidence;
  final bool shakeDetected;
  final double? loudnessDb;

  const Signals({
    this.phraseMatches = 0,
    this.customPhraseMatch = false,
    this.screamConfidence = 0,
    this.stressConfidence = 0,
    this.threatLanguageConfidence = 0,
    this.shakeDetected = false,
    this.loudnessDb,
  });

  Map<String, dynamic> toJson() => {
        'phrase_matches': phraseMatches,
        'custom_phrase_match': customPhraseMatch,
        'scream_confidence': screamConfidence,
        'stress_confidence': stressConfidence,
        'threat_language_confidence': threatLanguageConfidence,
        'shake_detected': shakeDetected,
        if (loudnessDb != null) 'loudness_db': loudnessDb,
      };
}

class RiskAssessment {
  final RiskLevel risk;
  final double confidence;
  final List<String> reasons;
  final bool shouldAlert;
  const RiskAssessment(this.risk, this.confidence, this.reasons, this.shouldAlert);
}

class RiskEngine {
  static const double mediumT = 0.35;
  static const double highT = 0.60;
  static const double criticalT = 0.80;
  static const int minIndicatorsHigh = 2;
  static const int minIndicatorsCritical = 3;

  static RiskAssessment assess(Trigger trigger, Signals s) {
    if (trigger == Trigger.manualSos || trigger == Trigger.discreetSos) {
      return const RiskAssessment(RiskLevel.critical, 1.0, ['user_pressed_sos'], true);
    }
    if (s.customPhraseMatch) {
      return const RiskAssessment(RiskLevel.critical, 0.98, ['custom_secret_phrase'], true);
    }

    final reasons = <String>[];
    var indicators = 0;
    var score = 0.0;

    if (s.phraseMatches >= 1) {
      indicators++;
      reasons.add('emergency_phrase_x${s.phraseMatches}');
      score += s.phraseMatches == 1 ? 0.45 : 0.7;
    }
    if (s.screamConfidence >= 0.6) {
      indicators++;
      reasons.add('scream_detected');
      score += 0.25 * s.screamConfidence;
    }
    if (s.stressConfidence >= 0.6) {
      indicators++;
      reasons.add('voice_stress');
      score += 0.2 * s.stressConfidence;
    }
    if (s.threatLanguageConfidence >= 0.6) {
      indicators++;
      reasons.add('threatening_language');
      score += 0.3 * s.threatLanguageConfidence;
    }
    if (s.shakeDetected) {
      indicators++;
      reasons.add('phone_shaken');
      score += 0.2;
    }
    if (score > 1) score = 1;

    RiskLevel level;
    if (score >= criticalT && indicators >= minIndicatorsCritical) {
      level = RiskLevel.critical;
    } else if (score >= highT && indicators >= minIndicatorsHigh) {
      level = RiskLevel.high;
    } else if (score >= highT && s.phraseMatches >= 2) {
      level = RiskLevel.high;
    } else if (score >= mediumT || indicators >= 1) {
      // One weak sign (e.g. a scream alone) → private check-in, never an alert.
      level = RiskLevel.medium;
    } else {
      level = RiskLevel.low;
    }
    if (reasons.isEmpty) reasons.add('no_indicators');

    final voiceExplicit = trigger == Trigger.voiceCommand && s.phraseMatches >= 1;
    final shouldAlert =
        level == RiskLevel.high || level == RiskLevel.critical || voiceExplicit;
    if (voiceExplicit && (level == RiskLevel.low || level == RiskLevel.medium)) {
      level = RiskLevel.high;
      if (score < highT) score = highT;
    }
    return RiskAssessment(
        level, double.parse(score.toStringAsFixed(3)), reasons, shouldAlert);
  }
}
