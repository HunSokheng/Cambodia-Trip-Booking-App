from datetime import datetime, timedelta, timezone
import jwt
from pwdlib import PasswordHash
from .config import get_settings

_password_hash = PasswordHash.recommended()


def hash_password(password: str) -> str:
    return _password_hash.hash(password)


def verify_password(password: str, password_hash: str) -> bool:
    try:
        return _password_hash.verify(password, password_hash)
    except Exception:
        return False


def create_access_token(subject: str) -> tuple[str, int]:
    settings = get_settings()
    expires = settings.access_token_minutes * 60
    now = datetime.now(timezone.utc)
    token = jwt.encode(
        {"sub": subject, "iat": now, "exp": now + timedelta(seconds=expires)},
        settings.jwt_secret,
        algorithm=settings.jwt_algorithm,
    )
    return token, expires


def decode_access_token(token: str) -> str | None:
    settings = get_settings()
    try:
        payload = jwt.decode(token, settings.jwt_secret, algorithms=[settings.jwt_algorithm])
        subject = payload.get("sub")
        return subject if isinstance(subject, str) else None
    except jwt.PyJWTError:
        return None
