"""Financial profile schemas."""

import uuid
from datetime import datetime

from pydantic import BaseModel, ConfigDict


class FinancialProfileRead(BaseModel):
    """Public representation of an authenticated user's financial profile."""

    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID
    user_id: uuid.UUID
    profile_type: str
    name: str
    business_name: str | None
    base_currency: str
    is_default: bool
    is_active: bool
    created_at: datetime
    updated_at: datetime
