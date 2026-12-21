"""User registration, authentication, and token lifecycle services."""

import uuid

from fastapi import HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session, selectinload

from app.core.security import (
    TokenError,
    create_access_token,
    create_refresh_token,
    decode_token,
    hash_password,
    verify_password,
)
from app.models.currency import Currency
from app.models.user import User
from app.models.user_settings import UserSettings
from app.schemas.auth import AuthResponse, LoginRequest, RegisterRequest, TokenPair
from app.schemas.profile import FinancialProfileRead
from app.schemas.user import UserRead, UserSettingsRead
from app.services.audit_service import record_audit_event
from app.services.profile_service import create_default_profiles_for_user


def build_user_read(user: User) -> UserRead:
    """Serialize a User ORM instance with its isolated profiles and settings."""
    return UserRead(
        id=user.id,
        email=user.email,
        full_name=user.full_name,
        is_active=user.is_active,
        is_verified=user.is_verified,
        created_at=user.created_at,
        updated_at=user.updated_at,
        profiles=[FinancialProfileRead.model_validate(p) for p in user.financial_profiles],
        settings=UserSettingsRead.model_validate(user.settings) if user.settings else None,
    )


def _issue_token_pair(user_id: uuid.UUID) -> TokenPair:
    access_token, expires_in = create_access_token(user_id)
    refresh_token, _ = create_refresh_token(user_id)
    return TokenPair(
        access_token=access_token,
        refresh_token=refresh_token,
        token_type="bearer",
        expires_in=expires_in,
    )


def _load_user_with_relations(db: Session, user_id: uuid.UUID) -> User | None:
    stmt = (
        select(User)
        .options(
            selectinload(User.financial_profiles),
            selectinload(User.settings),
        )
        .where(User.id == user_id)
    )
    return db.scalar(stmt)


def register_user(
    db: Session,
    payload: RegisterRequest,
    *,
    ip_address: str | None = None,
) -> AuthResponse:
    """Register a new user and create separate Personal and Business profiles atomically."""
    existing = db.scalar(select(User).where(User.email == payload.email))
    if existing is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="An account with this email already exists.",
        )

    currency = db.scalar(
        select(Currency).where(
            Currency.code == payload.base_currency,
            Currency.is_active.is_(True),
        )
    )
    if currency is None:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Unsupported or inactive currency code: {payload.base_currency}.",
        )

    user = User(
        email=payload.email,
        full_name=payload.full_name,
        password_hash=hash_password(payload.password),
        is_active=True,
        is_verified=False,
    )
    db.add(user)
    db.flush()

    personal_profile, business_profile = create_default_profiles_for_user(
        db,
        user_id=user.id,
        base_currency=currency.code,
        business_name=payload.business_name,
    )

    settings_row = UserSettings(
        user_id=user.id,
        default_currency=currency.code,
        active_profile_type="personal",
        theme="dark_navy",
        public_profile_enabled=False,
        email_notifications=True,
    )
    db.add(settings_row)

    record_audit_event(
        db,
        action="USER_REGISTERED",
        entity_type="user",
        entity_id=str(user.id),
        user_id=user.id,
        details={"default_currency": currency.code},
        ip_address=ip_address,
    )
    record_audit_event(
        db,
        action="PROFILE_CREATED",
        entity_type="financial_profile",
        entity_id=str(personal_profile.id),
        user_id=user.id,
        financial_profile_id=personal_profile.id,
        details={"profile_type": personal_profile.profile_type, "base_currency": currency.code},
        ip_address=ip_address,
    )
    record_audit_event(
        db,
        action="PROFILE_CREATED",
        entity_type="financial_profile",
        entity_id=str(business_profile.id),
        user_id=user.id,
        financial_profile_id=business_profile.id,
        details={"profile_type": business_profile.profile_type, "base_currency": currency.code},
        ip_address=ip_address,
    )

    db.commit()

    hydrated_user = _load_user_with_relations(db, user.id)
    assert hydrated_user is not None

    return AuthResponse(
        tokens=_issue_token_pair(hydrated_user.id),
        user=build_user_read(hydrated_user),
    )


def authenticate_user(
    db: Session,
    payload: LoginRequest,
    *,
    ip_address: str | None = None,
) -> AuthResponse:
    """Authenticate an existing user with Argon2id password verification."""
    stmt = (
        select(User)
        .options(
            selectinload(User.financial_profiles),
            selectinload(User.settings),
        )
        .where(User.email == payload.email)
    )
    user = db.scalar(stmt)

    if user is None:
        record_audit_event(
            db,
            action="USER_LOGIN_FAILED",
            entity_type="user",
            details={"reason": "unknown_email", "email": payload.email},
            ip_address=ip_address,
        )
        db.commit()
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password.",
        )

    is_valid, needs_rehash = verify_password(payload.password, user.password_hash)
    if not is_valid:
        record_audit_event(
            db,
            action="USER_LOGIN_FAILED",
            entity_type="user",
            entity_id=str(user.id),
            user_id=user.id,
            details={"reason": "invalid_password"},
            ip_address=ip_address,
        )
        db.commit()
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password.",
        )

    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="This user account is deactivated.",
        )

    if needs_rehash:
        user.password_hash = hash_password(payload.password)

    record_audit_event(
        db,
        action="USER_LOGIN_SUCCESS",
        entity_type="user",
        entity_id=str(user.id),
        user_id=user.id,
        ip_address=ip_address,
    )
    db.commit()
    db.refresh(user)

    hydrated_user = _load_user_with_relations(db, user.id)
    assert hydrated_user is not None

    return AuthResponse(
        tokens=_issue_token_pair(hydrated_user.id),
        user=build_user_read(hydrated_user),
    )


def refresh_user_tokens(
    db: Session,
    refresh_token: str,
    *,
    ip_address: str | None = None,
) -> TokenPair:
    """Validate a refresh token and issue a fresh JWT token pair."""
    try:
        payload = decode_token(refresh_token, expected_type="refresh")
        user_id = uuid.UUID(str(payload["sub"]))
    except (TokenError, ValueError) as exc:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=str(exc) if isinstance(exc, TokenError) else "Invalid refresh token.",
        ) from exc

    user = db.scalar(select(User).where(User.id == user_id))
    if user is None or not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="User account is unavailable.",
        )

    record_audit_event(
        db,
        action="TOKEN_REFRESHED",
        entity_type="user",
        entity_id=str(user.id),
        user_id=user.id,
        ip_address=ip_address,
    )
    db.commit()

    return _issue_token_pair(user.id)
