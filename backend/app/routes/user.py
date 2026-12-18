from fastapi import APIRouter, Depends, HTTPException

from ..auth import User, current_user
from ..emergency import add_location, create_alert, set_status
from ..models import (Alert, AlertCreate, AlertStatus, GeoPoint, RiskAssessment,
                      Signals, StatusUpdate, Trigger)
from ..policies import policy_for
from ..risk import assess
from ..store import Store, get_store

router = APIRouter(prefix="/v1", tags=["user"])


def _own(store: Store, alert_id: str, user: User) -> Alert:
    alert = store.get_alert(alert_id)
    if alert is None or alert.uid != user.uid:
        raise HTTPException(404, "alert not found")
    return alert


@router.post("/risk/assess", response_model=RiskAssessment)
def risk_assess(signals: Signals, trigger: Trigger = Trigger.AI_DETECTION,
                user: User = Depends(current_user)):
    return assess(trigger, signals)


@router.post("/alerts", response_model=Alert, status_code=201)
def post_alert(req: AlertCreate, user: User = Depends(current_user),
               store: Store = Depends(get_store)):
    return create_alert(store, user.uid, req)


@router.get("/alerts", response_model=list[Alert])
def my_alerts(user: User = Depends(current_user), store: Store = Depends(get_store)):
    return store.list_alerts(uid=user.uid, limit=50)


@router.get("/alerts/{alert_id}", response_model=Alert)
def get_alert(alert_id: str, user: User = Depends(current_user),
              store: Store = Depends(get_store)):
    return _own(store, alert_id, user)


@router.post("/alerts/{alert_id}/location", response_model=Alert)
def post_location(alert_id: str, p: GeoPoint, user: User = Depends(current_user),
                  store: Store = Depends(get_store)):
    alert = _own(store, alert_id, user)
    if alert.status not in (AlertStatus.ACTIVE, AlertStatus.ACKNOWLEDGED):
        raise HTTPException(409, "alert is closed")
    return add_location(store, alert, p)


@router.post("/alerts/{alert_id}/status", response_model=Alert)
def post_status(alert_id: str, body: StatusUpdate, user: User = Depends(current_user),
                store: Store = Depends(get_store)):
    if body.status not in (AlertStatus.RESOLVED_SAFE, AlertStatus.CANCELLED):
        raise HTTPException(400, "users may only resolve or cancel")
    alert = _own(store, alert_id, user)
    return set_status(store, alert, body.status, user.uid, body.false_alarm)


@router.get("/policy/{country}")
def get_policy(country: str):
    p = policy_for(country)
    return {"country": p.country, "police": p.police, "women_helpline": p.women_helpline,
            "ambulance": p.ambulance, "child_helpline": p.child_helpline,
            "auto_contact_authorities": p.auto_contact_authorities, "sources": p.sources}


@router.get("/orgs")
def orgs(country: str = "NP", store: Store = Depends(get_store)):
    return [o for o in store.list_orgs(country) if o.verified]


@router.delete("/me", status_code=200)
def delete_me(user: User = Depends(current_user), store: Store = Depends(get_store)):
    n = store.delete_user_data(user.uid)
    return {"deleted_alerts": n}
