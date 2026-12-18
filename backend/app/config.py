"""Runtime configuration. Every secret comes from environment variables."""
from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_prefix="GPVC_", env_file=".env", extra="ignore")

    # "firestore" in production, "memory" for local development and tests.
    store_backend: str = "memory"
    # Path to a Firebase service-account JSON file (never commit it).
    firebase_credentials: str | None = None
    # Dev-only auth bypass: tokens of the form "dev:<uid>" or "dev:<uid>:admin".
    # Must be False in production.
    allow_dev_tokens: bool = False

    public_base_url: str = "http://localhost:8000"

    # Escalation policy
    ack_timeout_seconds: int = 120
    max_escalation_level: int = 3
    escalation_check_interval_seconds: int = 30

    # SMS provider: "console" (logs only) or "sparrow" (Sparrow SMS, Nepal; paid).
    sms_provider: str = "console"
    sparrow_token: str | None = None
    sparrow_sender: str = "InfoSMS"

    # Retention: location points of a resolved alert are deleted after N days.
    location_retention_days: int = 7

    cors_origins: str = "*"


@lru_cache
def get_settings() -> Settings:
    return Settings()
