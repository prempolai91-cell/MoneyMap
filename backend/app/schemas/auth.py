"""Authentication request and response schemas."""

import re

from pydantic import BaseModel, EmailStr, Field, field_validator

from app.schemas.user import UserRead

_UPPER_RE = re.compile(r"[A-Z]")
_LOWER_RE = re.compile(r"[a-z]")
_DIGIT_RE = re.compile(r"\d")


class RegisterRequest(BaseModel):
    """User registration request payload."""

    email: EmailStr
    full_name: str = Field(..., min_length=2, max_length=120)
    password: str = Field(..., min_length=8, max_length=128)
    base_currency: str = Field(default="INR", min_length=3, max_length=3)
    business_name: str | None = Field(default=None, max_length=160)

    @field_validator("email", mode="before")
    @classmethod
    def normalize_email(cls, value: str) -> str:
        return str(value).strip().lower()

    @field_validator("full_name", mode="before")
    @classmethod
    def clean_full_name(cls, value: str) -> str:
        cleaned = str(value).strip()
        if len(cleaned) < 2:
            raise ValueError("Full name must be at least 2 characters.")
        return cleaned

    @field_validator("business_name", mode="before")
    @classmethod
    def clean_business_name(cls, value: str | None) -> str | None:
        if value is None:
            return None
        cleaned = str(value).strip()
        return cleaned or None

    @field_validator("base_currency", mode="before")
    @classmethod
    def normalize_currency(cls, value: str) -> str:
        code = str(value).strip().upper()
        if len(code) != 3 or not code.isalpha():
            raise ValueError("Currency must be a valid 3-letter ISO 4217 code.")
        return code

    @field_validator("password")
    @classmethod
    def validate_password_strength(cls, value: str) -> str:
        if not _UPPER_RE.search(value) or not _LOWER_RE.search(value) or not _DIGIT_RE.search(value):
            raise ValueError(
                "Password must contain at least one uppercase letter, one lowercase letter, and one digit."
            )
        return value


class LoginRequest(BaseModel):
    """User login request payload."""

    email: EmailStr
    password: str = Field(..., min_length=1, max_length=128)

    @field_validator("email", mode="before")
    @classmethod
    def normalize_email(cls, value: str) -> str:
        return str(value).strip().lower()


class RefreshTokenRequest(BaseModel):
    """Refresh token exchange payload."""

    refresh_token: str = Field(..., min_length=10)


class TokenPair(BaseModel):
    """JWT access and refresh token response."""

    access_token: str
    refresh_token: str
    token_type: str = "bearer"
    expires_in: int


class AuthResponse(BaseModel):
    """Authentication response containing tokens and user account with profiles."""

    tokens: TokenPair
    user: UserRead


class MessageResponse(BaseModel):
    """Generic status message response."""

    message: str
