"""Guardian mode.

1. She (owner) creates an invite for one of her trusted contacts → 6-char code.
2. She sends the code to that person (SMS). The person installs GPVC and enters it.
3. The guardian's phone is linked: future alerts reach it by push, and the
   guardian app shows live location and an "I'm responding" button.
Only people she invited can ever see her alerts; she can unlink at any time.
"""
import secrets
from datetime import datetime, timedelta, timezone

from fastapi import APIRouter, Depends, HTTPException

from ..auth import User, current_user
from ..emergency import acknowledge
from ..models import (AcceptRequest, AlertStatus, AuditEntry, GuardianAlert, GuardianInvite,
                      GuardianLink, InviteRequest, TokenUpdate)
from ..store import Store, get_store

router = APIRouter(prefix="/v1/guardian", tags=["guardian"])

ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"  # no 0/O/1/I confusion
INVITE_TTL = timedelta(hours=48)


def _code() -> str:
    return "".join(secrets.choice(ALPHABET) for _ in range(6))


@router.post("/invite")
def invite(req: InviteRequest, user: User = Depends(current_user),
           store: Store = Depends(get_store)):
    inv = GuardianInvite(code=_code(), owner_uid=user.uid, contact_id=req.contact_id,
                         contact_name=req.contact_name, owner_name=req.owner_name,
                         expires_at=datetime.now(timezone.utc) + INVITE_TTL)
    store.save_invite(inv)
    store.add_audit(AuditEntry(actor=user.uid, action="guardian_invite_created",
                               target=req.contact_id))
    return {"code": inv.code, "expires_at": inv.expires_at}


@router.post("/accept")
def accept(req: AcceptRequest, user: User = Depends(current_user),
           store: Store = Depends(get_store)):
    inv = store.pop_invite(req.code.strip().upper())
    if inv is None or inv.expires_at < datetime.now(timezone.utc):
        raise HTTPException(404, "invalid or expired code")
    if inv.owner_uid == user.uid:
        raise HTTPException(400, "you cannot be your own guardian")
    store.save_link(GuardianLink(owner_uid=inv.owner_uid, contact_id=inv.contact_id,
                                 contact_name=inv.contact_name, owner_name=inv.owner_name,
                                 guardian_uid=user.uid,
                                 fcm_token=req.fcm_token))
    store.add_audit(AuditEntry(actor=user.uid, action="guardian_linked", target=inv.owner_uid))
    return {"linked": True, "owner_name": inv.owner_name}


@router.post("/token")
def update_token(req: TokenUpdate, user: User = Depends(current_user),
                 store: Store = Depends(get_store)):
    links = store.links_for_guardian(user.uid)
    for link in links:
        link.fcm_token = req.fcm_token
        store.save_link(link)
    return {"updated": len(links)}


@router.get("/links")
def my_links(user: User = Depends(current_user), store: Store = Depends(get_store)):
    """Owner view: which of my contacts have linked the app."""
    return [{"contact_id": l.contact_id, "contact_name": l.contact_name, "linked_at": l.linked_at}
            for l in store.links_for_owner(user.uid)]


@router.delete("/links/{contact_id}")
def unlink(contact_id: str, user: User = Depends(current_user),
           store: Store = Depends(get_store)):
    if not store.delete_link(user.uid, contact_id):
        raise HTTPException(404, "not linked")
    store.add_audit(AuditEntry(actor=user.uid, action="guardian_unlinked", target=contact_id))
    return {"unlinked": contact_id}


@router.get("/protecting")
def protecting(user: User = Depends(current_user), store: Store = Depends(get_store)):
    """Guardian view: how many people I protect (no personal data)."""
    return {"count": len(store.links_for_guardian(user.uid))}


def _guardian_alerts(store: Store, user: User) -> list[tuple]:
    out = []
    for link in store.links_for_guardian(user.uid):
        for a in store.list_alerts(uid=link.owner_uid, limit=10):
            if a.status not in (AlertStatus.ACTIVE, AlertStatus.ACKNOWLEDGED):
                continue
            d = next((d for d in a.deliveries if d.contact_id == link.contact_id), None)
            if d is None:  # this guardian was not (yet) notified for this alert
                continue
            out.append((a, d, link))
    return out


@router.get("/alerts", response_model=list[GuardianAlert])
def guardian_alerts(user: User = Depends(current_user), store: Store = Depends(get_store)):
    return [GuardianAlert(id=a.id, owner_name=link.owner_name, status=a.status, risk=a.risk,
                          created_at=a.created_at,
                          last_location=a.locations[-1] if a.locations else None,
                          acknowledged_by=a.acknowledged_by, i_acknowledged=d.acknowledged,
                          person=a.person)
            for a, d, link in _guardian_alerts(store, user)]


@router.post("/alerts/{alert_id}/ack")
def guardian_ack(alert_id: str, user: User = Depends(current_user),
                 store: Store = Depends(get_store)):
    for a, d, _ in _guardian_alerts(store, user):
        if a.id == alert_id:
            acknowledge(store, a, d.ack_token)
            return {"acknowledged": True}
    raise HTTPException(404, "alert not found")
