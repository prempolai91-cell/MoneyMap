"""Authentication endpoints for registration, login, refresh, logout, and current user."""

from fastapi import APIRouter, Depends, Request, status
from sqlalchemy.orm import Session

from app.api.deps import get_client_ip, get_current_user
from app.core.rate_limit import enforce_auth_rate_limit
from app.db.session import get_db
from app.models.user import User
from app.schemas.auth import (
    AuthResponse,
    LoginRequest,
    MessageResponse,
    RefreshTokenRequest,
    RegisterRequest,
    TokenPair,
)
from app.schemas.user import UserRead
from app.services.audit_service import record_audit_event
from app.services.auth_service import (
    authenticate_user,
    build_user_read,
    refresh_user_tokens,
    register_user,
)

router = APIRouter(prefix="/auth", tags=["Authentication"])


@router.post(
    "/register",
    response_model=AuthResponse,
    status_code=status.HTTP_201_CREATED,
    dependencies=[Depends(enforce_auth_rate_limit)],
    summary="Register a new MoneyMap user and initialize Personal & Business profiles",
)
def register(
    payload: RegisterRequest,
    request: Request,
    db: Session = Depends(get_db),
) -> AuthResponse:
    """Create a user account with isolated Personal and Business profiles."""
    return register_user(db, payload, ip_address=get_client_ip(request))


@router.post(
    "/login",
    response_model=AuthResponse,
    dependencies=[Depends(enforce_auth_rate_limit)],
    summary="Authenticate with email and password",
)
def login(
    payload: LoginRequest,
    request: Request,
    db: Session = Depends(get_db),
) -> AuthResponse:
    """Verify credentials using Argon2id and return JWT access/refresh tokens."""
    return authenticate_user(db, payload, ip_address=get_client_ip(request))


@router.post(
    "/refresh",
    response_model=TokenPair,
    dependencies=[Depends(enforce_auth_rate_limit)],
    summary="Exchange a valid refresh token for a new token pair",
)
def refresh_tokens(
    payload: RefreshTokenRequest,
    request: Request,
    db: Session = Depends(get_db),
) -> TokenPair:
    """Issue new access and refresh tokens from a valid refresh JWT."""
    return refresh_user_tokens(db, payload.refresh_token, ip_address=get_client_ip(request))


@router.post(
    "/logout",
    response_model=MessageResponse,
    summary="Record user logout event",
)
def logout(
    request: Request,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> MessageResponse:
    """Audit logout for the authenticated user."""
    record_audit_event(
        db,
        action="USER_LOGOUT",
        entity_type="user",
        entity_id=str(current_user.id),
        user_id=current_user.id,
        ip_address=get_client_ip(request),
    )
    db.commit()
    return MessageResponse(message="Logged out successfully.")


@router.get(
    "/me",
    response_model=UserRead,
    summary="Get authenticated user, profiles, and settings",
)
def get_me(current_user: User = Depends(get_current_user)) -> UserRead:
    """Return the authenticated user's profile and isolated Personal & Business environments."""
    return build_user_read(current_user)
