"""Admin API. Admins see alert metadata only — never locations, contact phone
numbers, or audio (audio never leaves the phone)."""
from collections import Counter

from fastapi import APIRouter, Depends, HTTPException

from ..auth import User, admin_user
from ..models import AlertPublic, AlertStatus, AuditEntry, SupportOrg
from ..store import Store, get_store

router = APIRouter(prefix="/v1/admin", tags=["admin"])


def _public(a) -> AlertPublic:
    return AlertPublic(id=a.id, trigger=a.trigger, risk=a.risk, confidence=a.confidence,
                       status=a.status, country=a.country, created_at=a.created_at,
                       escalation_level=a.escalation_level,
                       contacts_notified=len(a.deliveries),
                       acknowledged=bool(a.acknowledged_by))


@router.get("/alerts", response_model=list[AlertPublic])
def alerts(admin: User = Depends(admin_user), store: Store = Depends(get_store)):
    store.add_audit(AuditEntry(actor=admin.uid, action="admin_list_alerts"))
    return [_public(a) for a in store.list_alerts(limit=200)]


@router.get("/stats")
def stats(admin: User = Depends(admin_user), store: Store = Depends(get_store)):
    items = store.list_alerts(limit=1000)
    by_status = Counter(a.status.value for a in items)
    by_trigger = Counter(a.trigger.value for a in items)
    by_risk = Counter(a.risk.value for a in items)
    ai = [a for a in items if a.trigger.value == "ai_detection"]
    false_alarms = sum(1 for a in items if "false_alarm" in a.reasons)
    ai_false = sum(1 for a in ai if "false_alarm" in a.reasons)
    acked = [a for a in items if a.acknowledged_by]
    return {
        "total": len(items),
        "by_status": by_status, "by_trigger": by_trigger, "by_risk": by_risk,
        "active": by_status.get(AlertStatus.ACTIVE.value, 0),
        "false_alarms": false_alarms,
        "ai_detections": len(ai),
        "ai_false_positive_rate": round(ai_false / len(ai), 3) if ai else None,
        "acknowledged_rate": round(len(acked) / len(items), 3) if items else None,
    }


@router.get("/health")
def health(admin: User = Depends(admin_user), store: Store = Depends(get_store)):
    return {"store": type(store).__name__, "active_alerts": len(store.active_alerts())}


@router.get("/audit", response_model=list[AuditEntry])
def audit(admin: User = Depends(admin_user), store: Store = Depends(get_store)):
    return store.list_audit()


@router.get("/orgs", response_model=list[SupportOrg])
def list_orgs(admin: User = Depends(admin_user), store: Store = Depends(get_store)):
    return store.list_orgs()


@router.post("/orgs", response_model=SupportOrg, status_code=201)
def add_org(org: SupportOrg, admin: User = Depends(admin_user),
            store: Store = Depends(get_store)):
    if org.verified and not org.source_url:
        raise HTTPException(400, "verified organisations need a source_url")
    saved = store.save_org(org)
    store.add_audit(AuditEntry(actor=admin.uid, action="org_saved", target=saved.id))
    return saved


@router.delete("/orgs/{org_id}")
def del_org(org_id: str, admin: User = Depends(admin_user),
            store: Store = Depends(get_store)):
    if not store.delete_org(org_id):
        raise HTTPException(404, "not found")
    store.add_audit(AuditEntry(actor=admin.uid, action="org_deleted", target=org_id))
    return {"deleted": org_id}
