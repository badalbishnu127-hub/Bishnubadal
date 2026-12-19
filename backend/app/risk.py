"""Danger risk fusion.

The same algorithm runs on the phone (app/lib/services/risk_engine.dart) and on
the server, so the server can re-check what the phone reports.

Design rules from the spec:
* A scream or loud sound alone is never proof of danger (capped at MEDIUM).
* Several independent indicators are required for HIGH / CRITICAL.
* An explicit user action (SOS button, emergency phrase) is trusted.
"""
from .models import RiskAssessment, RiskLevel, Signals, Trigger

# Configurable thresholds
MEDIUM_T = 0.35
HIGH_T = 0.60
CRITICAL_T = 0.80
MIN_INDICATORS_HIGH = 2
MIN_INDICATORS_CRITICAL = 3


def assess(trigger: Trigger, s: Signals) -> RiskAssessment:
    reasons: list[str] = []

    if trigger in (Trigger.MANUAL_SOS, Trigger.DISCREET_SOS):
        return RiskAssessment(risk=RiskLevel.CRITICAL, confidence=1.0,
                              reasons=["user_pressed_sos"], should_alert=True)

    if s.custom_phrase_match:
        return RiskAssessment(risk=RiskLevel.CRITICAL, confidence=0.98,
                              reasons=["custom_secret_phrase"], should_alert=True)

    indicators = 0
    score = 0.0

    if s.phrase_matches >= 1:
        indicators += 1
        reasons.append(f"emergency_phrase_x{s.phrase_matches}")
        score += 0.45 if s.phrase_matches == 1 else 0.7
    if s.scream_confidence >= 0.6:
        indicators += 1
        reasons.append("scream_detected")
        score += 0.25 * s.scream_confidence
    if s.stress_confidence >= 0.6:
        indicators += 1
        reasons.append("voice_stress")
        score += 0.2 * s.stress_confidence
    if s.threat_language_confidence >= 0.6:
        indicators += 1
        reasons.append("threatening_language")
        score += 0.3 * s.threat_language_confidence
    if s.shake_detected:
        indicators += 1
        reasons.append("phone_shaken")
        score += 0.2

    score = min(score, 1.0)

    if score >= CRITICAL_T and indicators >= MIN_INDICATORS_CRITICAL:
        level = RiskLevel.CRITICAL
    elif score >= HIGH_T and indicators >= MIN_INDICATORS_HIGH:
        level = RiskLevel.HIGH
    elif score >= HIGH_T and s.phrase_matches >= 2:
        # The user repeated "HELP" — an explicit request, not an inference.
        level = RiskLevel.HIGH
    elif score >= MEDIUM_T or indicators >= 1:
        # One weak sign (e.g. a scream alone) → private check-in, never an alert.
        level = RiskLevel.MEDIUM
    else:
        level = RiskLevel.LOW

    if not reasons:
        reasons.append("no_indicators")

    voice_explicit = trigger == Trigger.VOICE_COMMAND and s.phrase_matches >= 1
    should_alert = level in (RiskLevel.HIGH, RiskLevel.CRITICAL) or voice_explicit
    if voice_explicit and level in (RiskLevel.LOW, RiskLevel.MEDIUM):
        level = RiskLevel.HIGH
        score = max(score, HIGH_T)

    return RiskAssessment(risk=level, confidence=round(score, 3), reasons=reasons,
                          should_alert=should_alert)
