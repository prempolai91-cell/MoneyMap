"""User and settings schemas."""

import uuid
from datetime import datetime

from pydantic import BaseModel, ConfigDict, EmailStr

from app.schemas.profile import FinancialProfileRead


class UserSettingsRead(BaseModel):
    """User preferences and privacy configuration."""

    model_config = ConfigDict(from_attributes=True)

    default_currency: str
    active_profile_type: str
    theme: str
    public_profile_enabled: bool
    email_notifications: bool


class UserRead(BaseModel):
    """Authenticated user account overview."""

    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID
    email: EmailStr
    full_name: str
    is_active: bool
    is_verified: bool
    created_at: datetime
    updated_at: datetime
    profiles: list[FinancialProfileRead] = []
    settings: UserSettingsRead | None = None
