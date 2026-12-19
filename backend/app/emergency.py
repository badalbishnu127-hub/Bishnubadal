"""Emergency response engine: create → notify tier 1 → wait for ack → escalate."""
import secrets
from datetime import datetime, timedelta, timezone

from .config import get_settings
from .models import (Alert, AlertCreate, AlertStatus, AuditEntry, ContactDelivery,
                     GeoPoint, RiskLevel)
from .notifier import get_sms, send_push
from .policies import policy_for
from .risk import assess
from .store import Store, new_id

MESSAGES = {
    "ne": ("GPVC आपतकालीन सूचना: तपाईंको विश्वासिलो व्यक्तिलाई सहयोग चाहिएको हुन सक्छ। "
           "स्थान: {map} | जवाफ दिन: {ack} | आवश्यक भए प्रहरी {police} वा महिला हेल्पलाइन {women} मा फोन गर्नुहोस्।"),
    "en": ("GPVC EMERGENCY: someone who trusts you may need help. Location: {map} | "
           "Respond: {ack} | If needed call Police {police} or Women Helpline {women}."),
}


def map_link(p: GeoPoint | None) -> str:
    if p is None:
        return "(location unavailable)"
    return f"https://maps.google.com/?q={p.lat:.6f},{p.lng:.6f}"


def _now() -> datetime:
    return datetime.now(timezone.utc)


def _message(alert: Alert, ack_url: str) -> str:
    pol = policy_for(alert.country)
    tpl = MESSAGES.get(alert.language, MESSAGES["en"])
    last = alert.locations[-1] if alert.locations else None
    text = tpl.format(map=map_link(last), ack=ack_url, police=pol.police,
                      women=pol.women_helpline or pol.police)
    if alert.person:
        text = f"{alert.person.strip()} — {text}"
    return text


def _notify_tier(store: Store, alert: Alert, level: int) -> int:
    base = get_settings().public_base_url.rstrip("/")
    sent = 0
    already = {d.contact_id for d in alert.deliveries}
    for c in alert.contacts:
        if c.priority != level or c.id in already:
            continue
        token = secrets.token_urlsafe(16)
        ack_url = f"{base}/r/{alert.id}/{token}"
        text = _message(alert, ack_url)
        # SMS always (works without internet on the receiving phone); push in
        # addition for guardians who linked the GPVC app.
        pushed = False
        if c.fcm_token:
            pushed = send_push(c.fcm_token, "GPVC Emergency", text,
                               {"alert_id": alert.id, "ack": ack_url, "type": "alert"})
        delivered = get_sms().send(c.phone, text) or pushed
        channel = "push+sms" if pushed else "sms"
        alert.deliveries.append(ContactDelivery(
            contact_id=c.id, name=c.name, channel=channel, escalation_level=level,
            delivered=delivered, ack_token=token))
        sent += 1
    store.add_audit(AuditEntry(actor="system", action=f"notify_tier_{level}",
                               target=alert.id))
    return sent


def create_alert(store: Store, uid: str, req: AlertCreate) -> Alert:
    a = assess(req.trigger, req.signals)
    alert = Alert(
        id=new_id(), uid=uid, trigger=req.trigger, risk=a.risk, confidence=a.confidence,
        reasons=a.reasons, country=req.country.upper(), language=req.language,
        contacts=req.contacts, locations=[req.location] if req.location else [],
        person=(req.person or None),
    )
    if not a.should_alert:
        # Logged for false-positive monitoring, nobody is contacted.
        alert.status = AlertStatus.CANCELLED
        alert.reasons.append("below_threshold")
        store.save_alert(alert)
        store.add_audit(AuditEntry(actor=uid, action="alert_below_threshold", target=alert.id))
        return alert

    # Guardians who linked with an invite code get a push instead of/as well as SMS.
    links = {l.contact_id: l for l in store.links_for_owner(uid)}
    for c in alert.contacts:
        link = links.get(c.id)
        if link and link.fcm_token:
            c.fcm_token = link.fcm_token

    first = min((c.priority for c in alert.contacts), default=1)
    alert.escalation_level = first
    _notify_tier(store, alert, first)
    alert.last_escalated_at = _now()
    store.save_alert(alert)
    store.add_audit(AuditEntry(actor=uid, action="alert_created", target=alert.id))
    return alert


def add_location(store: Store, alert: Alert, p: GeoPoint) -> Alert:
    alert.locations.append(p)
    alert.locations = alert.locations[-500:]
    alert.updated_at = _now()
    store.save_alert(alert)
    return alert


def acknowledge(store: Store, alert: Alert, token: str) -> str | None:
    for d in alert.deliveries:
        if secrets.compare_digest(d.ack_token, token):
            d.acknowledged = True
            if d.name not in alert.acknowledged_by:
                alert.acknowledged_by.append(d.name)
            if alert.status == AlertStatus.ACTIVE:
                alert.status = AlertStatus.ACKNOWLEDGED
            alert.updated_at = _now()
            store.save_alert(alert)
            store.add_audit(AuditEntry(actor=f"contact:{d.contact_id}",
                                       action="alert_acknowledged", target=alert.id))
            return d.name
    return None


def set_status(store: Store, alert: Alert, status: AlertStatus, actor: str,
               false_alarm: bool = False) -> Alert:
    alert.status = status
    alert.updated_at = _now()
    if false_alarm and "false_alarm" not in alert.reasons:
        alert.reasons.append("false_alarm")
    store.save_alert(alert)
    store.add_audit(AuditEntry(actor=actor, action=f"status_{status.value}", target=alert.id))
    return alert


def escalate_due(store: Store, now: datetime | None = None) -> list[str]:
    """Escalate active, unacknowledged alerts whose ack window expired."""
    s = get_settings()
    now = now or _now()
    escalated = []
    for alert in store.active_alerts():
        pol = policy_for(alert.country)
        timeout = timedelta(seconds=min(s.ack_timeout_seconds, pol.ack_timeout_seconds))
        if now - alert.last_escalated_at < timeout:
            continue
        max_level = min(s.max_escalation_level, pol.max_escalation_level)
        if alert.escalation_level >= max_level:
            # Final stage: re-notify everyone once more; still never auto-call police.
            if "final_reminder_sent" not in alert.reasons:
                base = get_settings().public_base_url.rstrip("/")
                for d in alert.deliveries:
                    c = next((c for c in alert.contacts if c.id == d.contact_id), None)
                    if c:
                        get_sms().send(c.phone, _message(alert, f"{base}/r/{alert.id}/{d.ack_token}"))
                alert.reasons.append("final_reminder_sent")
                alert.last_escalated_at = now
                store.save_alert(alert)
                escalated.append(alert.id)
            continue
        alert.escalation_level += 1
        _notify_tier(store, alert, alert.escalation_level)
        alert.last_escalated_at = now
        alert.updated_at = now
        store.save_alert(alert)
        escalated.append(alert.id)
    return escalated


def is_high(alert: Alert) -> bool:
    return alert.risk in (RiskLevel.HIGH, RiskLevel.CRITICAL)
