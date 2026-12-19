from datetime import datetime, timezone
from enum import Enum

from pydantic import BaseModel, Field, field_validator


def utcnow() -> datetime:
    return datetime.now(timezone.utc)


class RiskLevel(str, Enum):
    LOW = "LOW"
    MEDIUM = "MEDIUM"
    HIGH = "HIGH"
    CRITICAL = "CRITICAL"


class Trigger(str, Enum):
    MANUAL_SOS = "manual_sos"
    DISCREET_SOS = "discreet_sos"
    VOICE_COMMAND = "voice_command"
    AI_DETECTION = "ai_detection"


class AlertStatus(str, Enum):
    ACTIVE = "active"
    ACKNOWLEDGED = "acknowledged"
    RESOLVED_SAFE = "resolved_safe"
    CANCELLED = "cancelled"


class Signals(BaseModel):
    """On-device signal summary. Raw audio is never sent."""
    phrase_matches: int = Field(0, ge=0, le=50)
    custom_phrase_match: bool = False
    scream_confidence: float = Field(0.0, ge=0, le=1)
    stress_confidence: float = Field(0.0, ge=0, le=1)
    threat_language_confidence: float = Field(0.0, ge=0, le=1)
    shake_detected: bool = False
    loudness_db: float | None = None


class GeoPoint(BaseModel):
    lat: float = Field(..., ge=-90, le=90)
    lng: float = Field(..., ge=-180, le=180)
    accuracy_m: float | None = Field(None, ge=0)
    battery_pct: int | None = Field(None, ge=0, le=100)
    network: str | None = None
    at: datetime = Field(default_factory=utcnow)


class TrustedContact(BaseModel):
    id: str
    name: str = Field(..., min_length=1, max_length=80)
    phone: str = Field(..., min_length=3, max_length=20)
    relation: str = "trusted"
    priority: int = Field(1, ge=1, le=3)  # escalation tier
    fcm_token: str | None = None

    @field_validator("phone")
    @classmethod
    def clean_phone(cls, v: str) -> str:
        cleaned = "".join(c for c in v if c.isdigit() or c == "+")
        if len(cleaned) < 3:
            raise ValueError("invalid phone number")
        return cleaned


class AlertCreate(BaseModel):
    trigger: Trigger
    signals: Signals = Signals()
    location: GeoPoint | None = None
    contacts: list[TrustedContact] = Field(default_factory=list, max_length=20)
    country: str = "NP"
    language: str = "ne"
    # Only the details she chose to share (name, age, address…), built on her phone.
    person: str | None = Field(None, max_length=400)


class ContactDelivery(BaseModel):
    contact_id: str
    name: str
    channel: str  # sms | push
    escalation_level: int
    delivered: bool
    acknowledged: bool = False
    ack_token: str


class Alert(BaseModel):
    id: str
    uid: str
    trigger: Trigger
    risk: RiskLevel
    confidence: float
    reasons: list[str]
    status: AlertStatus = AlertStatus.ACTIVE
    country: str = "NP"
    language: str = "ne"
    created_at: datetime = Field(default_factory=utcnow)
    updated_at: datetime = Field(default_factory=utcnow)
    escalation_level: int = 1
    last_escalated_at: datetime = Field(default_factory=utcnow)
    contacts: list[TrustedContact] = Field(default_factory=list)
    deliveries: list[ContactDelivery] = Field(default_factory=list)
    locations: list[GeoPoint] = Field(default_factory=list)
    acknowledged_by: list[str] = Field(default_factory=list)
    person: str | None = None


class AlertPublic(BaseModel):
    """What an administrator may see: no locations, no contact phone numbers."""
    id: str
    trigger: Trigger
    risk: RiskLevel
    confidence: float
    status: AlertStatus
    country: str
    created_at: datetime
    escalation_level: int
    contacts_notified: int
    acknowledged: bool


class RiskAssessment(BaseModel):
    risk: RiskLevel
    confidence: float
    reasons: list[str]
    should_alert: bool


class StatusUpdate(BaseModel):
    status: AlertStatus
    false_alarm: bool = False


class SupportOrg(BaseModel):
    id: str | None = None
    name: str = Field(..., min_length=2, max_length=120)
    country: str = "NP"
    category: str  # legal | counseling | health | shelter | helpline
    phone: str | None = None
    website: str | None = None
    verified: bool = False
    source_url: str | None = None


class AuditEntry(BaseModel):
    at: datetime = Field(default_factory=utcnow)
    actor: str
    action: str
    target: str | None = None


class GuardianInvite(BaseModel):
    code: str
    owner_uid: str
    contact_id: str
    contact_name: str
    owner_name: str = "GPVC"
    expires_at: datetime


class GuardianLink(BaseModel):
    owner_uid: str
    contact_id: str
    contact_name: str
    owner_name: str = "GPVC"
    guardian_uid: str
    fcm_token: str | None = None
    linked_at: datetime = Field(default_factory=utcnow)


class InviteRequest(BaseModel):
    contact_id: str = Field(..., min_length=1, max_length=64)
    contact_name: str = Field(..., min_length=1, max_length=80)
    owner_name: str = Field("GPVC", min_length=1, max_length=80)


class AcceptRequest(BaseModel):
    code: str = Field(..., min_length=6, max_length=12)
    fcm_token: str | None = Field(None, max_length=4096)


class TokenUpdate(BaseModel):
    fcm_token: str = Field(..., min_length=10, max_length=4096)


class GuardianAlert(BaseModel):
    """What a linked guardian sees: the alert of the person who invited her/him."""
    id: str
    owner_name: str
    status: AlertStatus
    risk: RiskLevel
    created_at: datetime
    last_location: GeoPoint | None
    acknowledged_by: list[str]
    i_acknowledged: bool
    person: str | None = None
