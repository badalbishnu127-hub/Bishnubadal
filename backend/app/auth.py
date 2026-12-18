"""Firebase ID-token auth. Role comes from the custom claim `role` ("admin")."""
from dataclasses import dataclass

from fastapi import Depends, Header, HTTPException, status

from .config import get_settings


@dataclass
class User:
    uid: str
    is_admin: bool = False


def current_user(authorization: str | None = Header(default=None)) -> User:
    if not authorization or not authorization.lower().startswith("bearer "):
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "missing bearer token")
    token = authorization.split(" ", 1)[1].strip()
    settings = get_settings()

    if token.startswith("dev:"):
        if not settings.allow_dev_tokens:
            raise HTTPException(status.HTTP_401_UNAUTHORIZED, "dev tokens disabled")
        parts = token.split(":")
        if len(parts) < 2 or not parts[1]:
            raise HTTPException(status.HTTP_401_UNAUTHORIZED, "bad dev token")
        return User(uid=parts[1], is_admin=len(parts) > 2 and parts[2] == "admin")

    try:
        from .firebase import verify_id_token
        claims = verify_id_token(token)
    except Exception:
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "invalid token")
    return User(uid=claims["uid"], is_admin=claims.get("role") == "admin")


def admin_user(user: User = Depends(current_user)) -> User:
    if not user.is_admin:
        raise HTTPException(status.HTTP_403_FORBIDDEN, "admin only")
    return user
