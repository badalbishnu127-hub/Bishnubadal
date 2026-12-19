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
def env(monkeypatch):
    monkeypatch.setattr("app.emergency.send_push", lambda *a, **k: False)  # no network in tests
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
    assert r.risk == RiskLevel.MEDIUM  # → "Are you OK?" check-in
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


# ---------- guardian mode ----------

G = {"Authorization": "Bearer dev:guardian1"}


def _link(c):
    code = c.post("/v1/guardian/invite", headers=U, json={
        "contact_id": "c1", "contact_name": "Aama", "owner_name": "Sita"}).json()["code"]
    r = c.post("/v1/guardian/accept", headers=G, json={"code": code.lower(), "fcm_token": "tok-abcdefghij"})
    assert r.status_code == 200 and r.json()["owner_name"] == "Sita"
    return code


def test_guardian_link_push_and_ack(env, monkeypatch):
    c, store, sms = env
    pushes = []
    monkeypatch.setattr("app.emergency.send_push",
                        lambda tok, t, b, d: pushes.append((tok, d["alert_id"])) or True)
    code = _link(c)
    assert c.post("/v1/guardian/accept", headers=G, json={"code": code}).status_code == 404  # single use
    a = _sos(c)
    assert pushes == [("tok-abcdefghij", a["id"])] and len(sms.sent) == 1  # push AND sms
    rows = c.get("/v1/guardian/alerts", headers=G).json()
    assert len(rows) == 1 and rows[0]["owner_name"] == "Sita"
    assert rows[0]["last_location"]["lat"] == 27.7172
    assert c.post(f"/v1/guardian/alerts/{a['id']}/ack", headers=G).json() == {"acknowledged": True}
    assert c.get(f"/v1/alerts/{a['id']}", headers=U).json()["acknowledged_by"] == ["Aama"]


def test_stranger_sees_nothing(env):
    c, _, _ = env
    _link(c)
    a = _sos(c)
    stranger = {"Authorization": "Bearer dev:stranger"}
    assert c.get("/v1/guardian/alerts", headers=stranger).json() == []
    assert c.post(f"/v1/guardian/alerts/{a['id']}/ack", headers=stranger).status_code == 404


def test_bad_code_and_self_link(env):
    c, _, _ = env
    assert c.post("/v1/guardian/accept", headers=G, json={"code": "ZZZZZZ"}).status_code == 404
    code = c.post("/v1/guardian/invite", headers=U, json={
        "contact_id": "c1", "contact_name": "Aama"}).json()["code"]
    assert c.post("/v1/guardian/accept", headers=U, json={"code": code}).status_code == 400


def test_owner_unlinks(env):
    c, _, _ = env
    _link(c)
    assert len(c.get("/v1/guardian/links", headers=U).json()) == 1
    c.delete("/v1/guardian/links/c1", headers=U)
    _sos(c)
    assert c.get("/v1/guardian/alerts", headers=G).json() == []


def test_guardian_only_sees_alerts_after_notified(env):
    c, store, _ = env
    # Guardian is contact c2 (tier 2): not visible until escalation reaches tier 2.
    code = c.post("/v1/guardian/invite", headers=U, json={
        "contact_id": "c2", "contact_name": "Didi"}).json()["code"]
    c.post("/v1/guardian/accept", headers=G, json={"code": code})
    a = _sos(c)
    assert c.get("/v1/guardian/alerts", headers=G).json() == []
    later = datetime.now(timezone.utc) + timedelta(seconds=get_settings().ack_timeout_seconds + 1)
    escalate_due(store, now=later)
    assert [r["id"] for r in c.get("/v1/guardian/alerts", headers=G).json()] == [a["id"]]


def test_person_details_go_to_contacts_not_admin(env):
    c, _, sms = env
    body = {"trigger": "manual_sos", "location": LOC, "contacts": CONTACTS,
            "person": "Sita | Age 16 | Lives at: Baneshwor, Kathmandu-10"}
    a = c.post("/v1/alerts", json=body, headers=U).json()
    assert "Sita | Age 16" in sms.sent[0][1]
    assert "Sita" not in str(c.get("/v1/admin/alerts", headers=ADMIN).json())
    assert c.get(f"/v1/alerts/{a['id']}", headers=U).json()["person"].startswith("Sita")
