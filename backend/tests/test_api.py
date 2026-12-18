import os
from datetime import datetime, timedelta, timezone

os.environ["GPVC_ALLOW_DEV_TOKENS"] = "true"
os.environ["GPVC_STORE_BACKEND"] = "memory"

import pytest
from fastapi.testclient import TestClient

from app.config import get_settings
from app.emergency import escalate_due
from app.main import create_app
from app.models import RiskLevel, Signals, Trigger
from app.notifier import ConsoleSms, set_sms
from app.risk import assess
from app.store import MemoryStore, set_store

U = {"Authorization": "Bearer dev:user1"}
U2 = {"Authorization": "Bearer dev:user2"}
ADMIN = {"Authorization": "Bearer dev:boss:admin"}
LOC = {"lat": 27.7172, "lng": 85.3240, "accuracy_m": 12, "battery_pct": 54}
CONTACTS = [
    {"id": "c1", "name": "Aama", "phone": "+977 9800000001", "priority": 1},
    {"id": "c2", "name": "Didi", "phone": "9800000002", "priority": 2},
]


@pytest.fixture()
def env():
    get_settings.cache_clear()
    store, sms = MemoryStore(), ConsoleSms()
    set_store(store)
    set_sms(sms)
    return TestClient(create_app()), store, sms


# ---------- risk engine ----------

def test_manual_sos_is_critical():
    r = assess(Trigger.MANUAL_SOS, Signals())
    assert r.risk == RiskLevel.CRITICAL and r.should_alert


def test_scream_alone_never_high():
    r = assess(Trigger.AI_DETECTION, Signals(scream_confidence=1.0, loudness_db=110))
    assert r.risk in (RiskLevel.LOW, RiskLevel.MEDIUM)
    assert not r.should_alert


def test_normal_conversation_low():
    r = assess(Trigger.AI_DETECTION, Signals(stress_confidence=0.2))
    assert r.risk == RiskLevel.LOW and not r.should_alert


def test_multiple_indicators_high():
    r = assess(Trigger.AI_DETECTION, Signals(phrase_matches=1, scream_confidence=0.9,
                                             stress_confidence=0.8))
    assert r.risk in (RiskLevel.HIGH, RiskLevel.CRITICAL) and r.should_alert


def test_strong_evidence_critical():
    r = assess(Trigger.AI_DETECTION, Signals(phrase_matches=2, scream_confidence=0.9,
                                             threat_language_confidence=0.9, shake_detected=True))
    assert r.risk == RiskLevel.CRITICAL


def test_repeated_help_is_high():
    r = assess(Trigger.AI_DETECTION, Signals(phrase_matches=3))
    assert r.risk == RiskLevel.HIGH and r.should_alert


def test_voice_command_single_phrase_alerts():
    r = assess(Trigger.VOICE_COMMAND, Signals(phrase_matches=1))
    assert r.should_alert and r.risk == RiskLevel.HIGH


def test_secret_phrase_critical():
    r = assess(Trigger.VOICE_COMMAND, Signals(custom_phrase_match=True))
    assert r.risk == RiskLevel.CRITICAL


# ---------- auth ----------

def test_requires_auth(env):
    c, _, _ = env
    assert c.post("/v1/alerts", json={"trigger": "manual_sos"}).status_code == 401


def test_dev_tokens_disabled_by_default(env, monkeypatch):
    monkeypatch.setenv("GPVC_ALLOW_DEV_TOKENS", "false")
    get_settings.cache_clear()
    c = TestClient(create_app())
    assert c.get("/v1/alerts", headers=U).status_code == 401
    monkeypatch.setenv("GPVC_ALLOW_DEV_TOKENS", "true")
    get_settings.cache_clear()


def test_non_admin_forbidden(env):
    c, _, _ = env
    assert c.get("/v1/admin/stats", headers=U).status_code == 403


# ---------- emergency flow ----------

def _sos(c, **extra):
    body = {"trigger": "manual_sos", "location": LOC, "contacts": CONTACTS, **extra}
    r = c.post("/v1/alerts", json=body, headers=U)
    assert r.status_code == 201, r.text
    return r.json()


def test_sos_notifies_first_tier_only(env):
    c, _, sms = env
    a = _sos(c)
    assert a["risk"] == "CRITICAL" and a["status"] == "active"
    assert len(sms.sent) == 1 and sms.sent[0][0] == "+9779800000001"
    assert "maps.google.com/?q=27.717200,85.324000" in sms.sent[0][1]
    assert "1145" in sms.sent[0][1]


def test_low_risk_ai_does_not_notify(env):
    c, _, sms = env
    r = c.post("/v1/alerts", headers=U, json={"trigger": "ai_detection",
               "signals": {"scream_confidence": 0.95}, "contacts": CONTACTS})
    assert r.json()["status"] == "cancelled" and sms.sent == []


def test_ack_via_link(env):
    c, store, _ = env
    a = _sos(c)
    token = store.get_alert(a["id"]).deliveries[0].ack_token
    page = c.get(f"/r/{a['id']}/{token}")
    assert page.status_code == 200 and "maps.google.com" in page.text
    assert c.post(f"/r/{a['id']}/{token}/ack").status_code == 200
    got = c.get(f"/v1/alerts/{a['id']}", headers=U).json()
    assert got["status"] == "acknowledged" and got["acknowledged_by"] == ["Aama"]


def test_bad_ack_token_404(env):
    c, _, _ = env
    a = _sos(c)
    assert c.get(f"/r/{a['id']}/wrongtoken").status_code == 404


def test_escalates_when_no_ack(env):
    c, store, sms = env
    a = _sos(c)
    later = datetime.now(timezone.utc) + timedelta(seconds=get_settings().ack_timeout_seconds + 1)
    assert escalate_due(store, now=later) == [a["id"]]
    assert [p for p, _ in sms.sent] == ["+9779800000001", "9800000002"]
    assert store.get_alert(a["id"]).escalation_level == 2


def test_acknowledged_alert_not_escalated(env):
    c, store, _ = env
    a = _sos(c)
    token = store.get_alert(a["id"]).deliveries[0].ack_token
    c.post(f"/r/{a['id']}/{token}/ack")
    later = datetime.now(timezone.utc) + timedelta(hours=1)
    assert escalate_due(store, now=later) == []


def test_location_updates_and_ownership(env):
    c, _, _ = env
    a = _sos(c)
    r = c.post(f"/v1/alerts/{a['id']}/location", headers=U, json={"lat": 27.7, "lng": 85.3})
    assert len(r.json()["locations"]) == 2
    assert c.post(f"/v1/alerts/{a['id']}/location", headers=U2,
                  json={"lat": 1, "lng": 1}).status_code == 404


def test_gps_failure_still_alerts(env):
    c, _, sms = env
    r = c.post("/v1/alerts", headers=U, json={"trigger": "manual_sos", "contacts": CONTACTS})
    assert r.status_code == 201 and "location unavailable" in sms.sent[0][1]


def test_user_resolves_safe_and_marks_false_alarm(env):
    c, _, _ = env
    a = _sos(c)
    r = c.post(f"/v1/alerts/{a['id']}/status", headers=U,
               json={"status": "resolved_safe", "false_alarm": True})
    assert r.json()["status"] == "resolved_safe" and "false_alarm" in r.json()["reasons"]
    assert c.post(f"/v1/alerts/{a['id']}/location", headers=U,
                  json={"lat": 1, "lng": 1}).status_code == 409


def test_invalid_coordinates_rejected(env):
    c, _, _ = env
    r = c.post("/v1/alerts", headers=U, json={"trigger": "manual_sos",
               "location": {"lat": 200, "lng": 0}})
    assert r.status_code == 422


# ---------- admin privacy ----------

def test_admin_sees_no_location_or_phones(env):
    c, _, _ = env
    _sos(c)
    rows = c.get("/v1/admin/alerts", headers=ADMIN).json()
    assert len(rows) == 1
    blob = str(rows)
    assert "locations" not in rows[0] and "9800000001" not in blob and "27.71" not in blob


def test_admin_stats_and_audit(env):
    c, _, _ = env
    a = _sos(c)
    c.post(f"/v1/alerts/{a['id']}/status", headers=U, json={"status": "cancelled", "false_alarm": True})
    s = c.get("/v1/admin/stats", headers=ADMIN).json()
    assert s["total"] == 1 and s["false_alarms"] == 1
    actions = [e["action"] for e in c.get("/v1/admin/audit", headers=ADMIN).json()]
    assert "alert_created" in actions and "status_cancelled" in actions


def test_org_verification_requires_source(env):
    c, _, _ = env
    bad = {"name": "X Org", "category": "legal", "verified": True}
    assert c.post("/v1/admin/orgs", headers=ADMIN, json=bad).status_code == 400
    ok = {**bad, "source_url": "https://nwc.gov.np/en"}
    assert c.post("/v1/admin/orgs", headers=ADMIN, json=ok).status_code == 201
    assert len(c.get("/v1/orgs").json()) == 1


def test_delete_my_data(env):
    c, store, _ = env
    _sos(c)
    assert c.delete("/v1/me", headers=U).json() == {"deleted_alerts": 1}
    assert store.list_alerts(uid="user1") == []


def test_policy_never_auto_contacts_authorities():
    from app.policies import POLICIES
    assert all(not p.auto_contact_authorities for p in POLICIES.values())


def test_admin_dashboard_served(env):
    c, _, _ = env
    r = c.get("/admin/")
    assert r.status_code == 200 and "GPVC Admin" in r.text


def test_healthz(env):
    c, _, _ = env
    assert c.get("/healthz").json() == {"ok": True}
