"""Cryptographic password hashing (Argon2id) and JWT token helpers."""

import uuid
from datetime import datetime, timedelta, timezone
from typing import Any

import jwt
from argon2 import PasswordHasher, Type
from argon2.exceptions import InvalidHashError, VerificationError, VerifyMismatchError

from app.core.config import get_settings

_password_hasher = PasswordHasher(
    time_cost=3,
    memory_cost=65536,
    parallelism=2,
    hash_len=32,
    salt_len=16,
    type=Type.ID,
)


class TokenError(Exception):
    """Raised when a JWT token is invalid, expired, or has the wrong type."""


def hash_password(password: str) -> str:
    """Hash a plaintext password using Argon2id."""
    return _password_hasher.hash(password)


def verify_password(plain_password: str, password_hash: str) -> tuple[bool, bool]:
    """
    Verify a plaintext password against an Argon2id hash.

    Returns (is_valid, needs_rehash).
    """
    try:
        is_valid = _password_hasher.verify(password_hash, plain_password)
        needs_rehash = _password_hasher.check_needs_rehash(password_hash) if is_valid else False
        return is_valid, needs_rehash
    except (VerifyMismatchError, VerificationError, InvalidHashError):
        return False, False


def _create_token(
    subject: str,
    token_type: str,
    expires_delta: timedelta,
    extra_claims: dict[str, Any] | None = None,
) -> tuple[str, datetime]:
    settings = get_settings()
    now = datetime.now(timezone.utc)
    expires_at = now + expires_delta
    payload: dict[str, Any] = {
        "sub": subject,
        "type": token_type,
        "jti": str(uuid.uuid4()),
        "iss": settings.JWT_ISSUER,
        "iat": int(now.timestamp()),
        "exp": int(expires_at.timestamp()),
    }
    if extra_claims:
        payload.update(extra_claims)

    encoded = jwt.encode(
        payload,
        settings.JWT_SECRET_KEY,
        algorithm=settings.JWT_ALGORITHM,
    )
    return encoded, expires_at


def create_access_token(user_id: uuid.UUID) -> tuple[str, int]:
    """Create a short-lived JWT access token. Returns (token, expires_in_seconds)."""
    settings = get_settings()
    delta = timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    token, _ = _create_token(str(user_id), "access", delta)
    return token, int(delta.total_seconds())


def create_refresh_token(user_id: uuid.UUID) -> tuple[str, int]:
    """Create a JWT refresh token. Returns (token, expires_in_seconds)."""
    settings = get_settings()
    delta = timedelta(days=settings.REFRESH_TOKEN_EXPIRE_DAYS)
    token, _ = _create_token(str(user_id), "refresh", delta)
    return token, int(delta.total_seconds())


def decode_token(token: str, expected_type: str) -> dict[str, Any]:
    """Decode and validate a JWT token including issuer and token type."""
    settings = get_settings()
    try:
        payload = jwt.decode(
            token,
            settings.JWT_SECRET_KEY,
            algorithms=[settings.JWT_ALGORITHM],
            issuer=settings.JWT_ISSUER,
            options={"require": ["sub", "type", "exp", "iat", "iss", "jti"]},
        )
    except jwt.ExpiredSignatureError as exc:
        raise TokenError("Token has expired.") from exc
    except jwt.InvalidTokenError as exc:
        raise TokenError("Invalid authentication token.") from exc

    if payload.get("type") != expected_type:
        raise TokenError(f"Expected {expected_type} token.")

    return payload
