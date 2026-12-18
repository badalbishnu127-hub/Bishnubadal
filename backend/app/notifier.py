"""Outbound notifications: push (FCM) and SMS (pluggable provider)."""
import logging

import httpx

from .config import get_settings

log = logging.getLogger("gpvc.notifier")


class SmsProvider:
    def send(self, phone: str, text: str) -> bool:  # pragma: no cover - interface
        raise NotImplementedError


class ConsoleSms(SmsProvider):
    """Development provider: records messages instead of sending."""

    def __init__(self) -> None:
        self.sent: list[tuple[str, str]] = []

    def send(self, phone, text):
        self.sent.append((phone, text))
        log.info("SMS to %s: %s", phone[-4:].rjust(len(phone), "*"), text)
        return True


class SparrowSms(SmsProvider):
    """Sparrow SMS (Nepal). Paid per SMS (check current rates at sparrowsms.com); needs a token."""

    URL = "https://api.sparrowsms.com/v2/sms/"

    def __init__(self, token: str, sender: str) -> None:
        self.token, self.sender = token, sender

    def send(self, phone, text):
        to = phone.removeprefix("+977")
        try:
            r = httpx.post(self.URL, data={"token": self.token, "from": self.sender,
                                           "to": to, "text": text}, timeout=10)
            return r.status_code == 200
        except httpx.HTTPError:
            log.exception("sparrow sms failed")
            return False


_sms: SmsProvider | None = None


def get_sms() -> SmsProvider:
    global _sms
    if _sms is None:
        s = get_settings()
        if s.sms_provider == "sparrow" and s.sparrow_token:
            _sms = SparrowSms(s.sparrow_token, s.sparrow_sender)
        else:
            _sms = ConsoleSms()
    return _sms


def set_sms(provider: SmsProvider) -> None:
    global _sms
    _sms = provider


def send_push(token: str, title: str, body: str, data: dict[str, str]) -> bool:
    try:
        from .firebase import send_push as fcm
        return fcm(token, title, body, data)
    except Exception:
        log.warning("push failed")
        return False
