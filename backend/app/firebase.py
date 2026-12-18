"""Firebase Admin SDK initialisation (lazy, credentials from env)."""
import firebase_admin
from firebase_admin import credentials, firestore

from .config import get_settings


def _app():
    if not firebase_admin._apps:
        path = get_settings().firebase_credentials
        cred = credentials.Certificate(path) if path else credentials.ApplicationDefault()
        firebase_admin.initialize_app(cred)
    return firebase_admin.get_app()


def firestore_client():
    _app()
    return firestore.client()


def verify_id_token(token: str) -> dict:
    from firebase_admin import auth
    _app()
    return auth.verify_id_token(token, check_revoked=True)


def send_push(token: str, title: str, body: str, data: dict[str, str]) -> bool:
    from firebase_admin import messaging
    _app()
    msg = messaging.Message(
        token=token,
        notification=messaging.Notification(title=title, body=body),
        data=data,
        android=messaging.AndroidConfig(priority="high"),
        apns=messaging.APNSConfig(headers={"apns-priority": "10"}),
    )
    messaging.send(msg)
    return True
