"""Persistence. MemoryStore for dev/tests, FirestoreStore for production."""
from __future__ import annotations

import threading
import uuid
from datetime import datetime, timedelta, timezone
from typing import Protocol

from .models import (Alert, AlertStatus, AuditEntry, GuardianInvite, GuardianLink,
                     SupportOrg)


class Store(Protocol):
    def save_alert(self, alert: Alert) -> None: ...
    def get_alert(self, alert_id: str) -> Alert | None: ...
    def list_alerts(self, uid: str | None = None, limit: int = 100) -> list[Alert]: ...
    def active_alerts(self) -> list[Alert]: ...
    def add_audit(self, entry: AuditEntry) -> None: ...
    def list_audit(self, limit: int = 200) -> list[AuditEntry]: ...
    def save_org(self, org: SupportOrg) -> SupportOrg: ...
    def list_orgs(self, country: str | None = None) -> list[SupportOrg]: ...
    def delete_org(self, org_id: str) -> bool: ...
    def purge_old_locations(self, days: int) -> int: ...
    def delete_user_data(self, uid: str) -> int: ...
    def save_invite(self, inv: GuardianInvite) -> None: ...
    def pop_invite(self, code: str) -> GuardianInvite | None: ...
    def save_link(self, link: GuardianLink) -> None: ...
    def links_for_owner(self, uid: str) -> list[GuardianLink]: ...
    def links_for_guardian(self, guardian_uid: str) -> list[GuardianLink]: ...
    def delete_link(self, owner_uid: str, contact_id: str) -> bool: ...


def new_id() -> str:
    return uuid.uuid4().hex


class MemoryStore:
    def __init__(self) -> None:
        self._lock = threading.Lock()
        self.alerts: dict[str, Alert] = {}
        self.audit: list[AuditEntry] = []
        self.orgs: dict[str, SupportOrg] = {}
        self.invites: dict[str, GuardianInvite] = {}
        self.links: dict[str, GuardianLink] = {}

    def save_alert(self, alert: Alert) -> None:
        with self._lock:
            self.alerts[alert.id] = alert.model_copy(deep=True)

    def get_alert(self, alert_id: str) -> Alert | None:
        a = self.alerts.get(alert_id)
        return a.model_copy(deep=True) if a else None

    def list_alerts(self, uid=None, limit=100):
        items = [a for a in self.alerts.values() if uid is None or a.uid == uid]
        items.sort(key=lambda a: a.created_at, reverse=True)
        return [a.model_copy(deep=True) for a in items[:limit]]

    def active_alerts(self):
        return [a.model_copy(deep=True) for a in self.alerts.values()
                if a.status in (AlertStatus.ACTIVE,)]

    def add_audit(self, entry):
        with self._lock:
            self.audit.append(entry)

    def list_audit(self, limit=200):
        return list(reversed(self.audit))[:limit]

    def save_org(self, org):
        org = org.model_copy()
        org.id = org.id or new_id()
        self.orgs[org.id] = org
        return org

    def list_orgs(self, country=None):
        return [o for o in self.orgs.values() if country is None or o.country == country]

    def delete_org(self, org_id):
        return self.orgs.pop(org_id, None) is not None

    def purge_old_locations(self, days):
        cutoff = datetime.now(timezone.utc) - timedelta(days=days)
        n = 0
        with self._lock:
            for a in self.alerts.values():
                if a.status != AlertStatus.ACTIVE and a.updated_at < cutoff and a.locations:
                    n += len(a.locations)
                    a.locations = []
        return n

    def delete_user_data(self, uid):
        with self._lock:
            ids = [k for k, a in self.alerts.items() if a.uid == uid]
            for k in ids:
                del self.alerts[k]
            for k in [k for k, l in self.links.items()
                      if l.owner_uid == uid or l.guardian_uid == uid]:
                del self.links[k]
        return len(ids)

    def save_invite(self, inv):
        self.invites[inv.code] = inv

    def pop_invite(self, code):
        return self.invites.pop(code, None)

    def save_link(self, link):
        self.links[f"{link.owner_uid}_{link.contact_id}"] = link.model_copy()

    def links_for_owner(self, uid):
        return [l.model_copy() for l in self.links.values() if l.owner_uid == uid]

    def links_for_guardian(self, guardian_uid):
        return [l.model_copy() for l in self.links.values() if l.guardian_uid == guardian_uid]

    def delete_link(self, owner_uid, contact_id):
        return self.links.pop(f"{owner_uid}_{contact_id}", None) is not None


class FirestoreStore:
    """Firestore layout:
    alerts/{alertId}            -> alert document (owner uid inside)
    audit/{autoId}              -> audit entries
    support_orgs/{orgId}        -> welfare organisations
    """

    def __init__(self, client) -> None:
        self.db = client

    def save_alert(self, alert):
        self.db.collection("alerts").document(alert.id).set(alert.model_dump(mode="json"))

    def get_alert(self, alert_id):
        snap = self.db.collection("alerts").document(alert_id).get()
        return Alert.model_validate(snap.to_dict()) if snap.exists else None

    def list_alerts(self, uid=None, limit=100):
        from google.cloud.firestore_v1 import Query
        q = self.db.collection("alerts")
        if uid:
            q = q.where("uid", "==", uid)
        q = q.order_by("created_at", direction=Query.DESCENDING).limit(limit)
        return [Alert.model_validate(d.to_dict()) for d in q.stream()]

    def active_alerts(self):
        q = self.db.collection("alerts").where("status", "==", AlertStatus.ACTIVE.value)
        return [Alert.model_validate(d.to_dict()) for d in q.stream()]

    def add_audit(self, entry):
        self.db.collection("audit").add(entry.model_dump(mode="json"))

    def list_audit(self, limit=200):
        from google.cloud.firestore_v1 import Query
        q = self.db.collection("audit").order_by("at", direction=Query.DESCENDING).limit(limit)
        return [AuditEntry.model_validate(d.to_dict()) for d in q.stream()]

    def save_org(self, org):
        org = org.model_copy()
        org.id = org.id or new_id()
        self.db.collection("support_orgs").document(org.id).set(org.model_dump(mode="json"))
        return org

    def list_orgs(self, country=None):
        q = self.db.collection("support_orgs")
        if country:
            q = q.where("country", "==", country)
        return [SupportOrg.model_validate(d.to_dict()) for d in q.stream()]

    def delete_org(self, org_id):
        ref = self.db.collection("support_orgs").document(org_id)
        if not ref.get().exists:
            return False
        ref.delete()
        return True

    def purge_old_locations(self, days):
        cutoff = datetime.now(timezone.utc) - timedelta(days=days)
        n = 0
        for d in self.db.collection("alerts").where("status", "!=", AlertStatus.ACTIVE.value).stream():
            a = Alert.model_validate(d.to_dict())
            if a.updated_at < cutoff and a.locations:
                n += len(a.locations)
                d.reference.update({"locations": []})
        return n

    def delete_user_data(self, uid):
        n = 0
        for d in self.db.collection("alerts").where("uid", "==", uid).stream():
            d.reference.delete()
            n += 1
        for field in ("owner_uid", "guardian_uid"):
            for d in self.db.collection("guardian_links").where(field, "==", uid).stream():
                d.reference.delete()
        return n

    def save_invite(self, inv):
        self.db.collection("guardian_invites").document(inv.code).set(inv.model_dump(mode="json"))

    def pop_invite(self, code):
        ref = self.db.collection("guardian_invites").document(code)
        snap = ref.get()
        if not snap.exists:
            return None
        ref.delete()
        return GuardianInvite.model_validate(snap.to_dict())

    def save_link(self, link):
        self.db.collection("guardian_links").document(f"{link.owner_uid}_{link.contact_id}") \
            .set(link.model_dump(mode="json"))

    def links_for_owner(self, uid):
        q = self.db.collection("guardian_links").where("owner_uid", "==", uid)
        return [GuardianLink.model_validate(d.to_dict()) for d in q.stream()]

    def links_for_guardian(self, guardian_uid):
        q = self.db.collection("guardian_links").where("guardian_uid", "==", guardian_uid)
        return [GuardianLink.model_validate(d.to_dict()) for d in q.stream()]

    def delete_link(self, owner_uid, contact_id):
        ref = self.db.collection("guardian_links").document(f"{owner_uid}_{contact_id}")
        if not ref.get().exists:
            return False
        ref.delete()
        return True


_store: Store | None = None


def get_store() -> Store:
    global _store
    if _store is None:
        from .config import get_settings
        s = get_settings()
        if s.store_backend == "firestore":
            from .firebase import firestore_client
            _store = FirestoreStore(firestore_client())
        else:
            _store = MemoryStore()
    return _store


def set_store(store: Store) -> None:
    global _store
    _store = store
