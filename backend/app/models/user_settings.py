"""User settings model with privacy-first defaults."""

import uuid
from typing import TYPE_CHECKING

from sqlalchemy import Boolean, CheckConstraint, ForeignKey, String
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.base import Base, TimestampMixin
from app.db.types import GUID

if TYPE_CHECKING:
    from app.models.user import User


class UserSettings(TimestampMixin, Base):
    """Per-user preferences and privacy controls."""

    __tablename__ = "user_settings"
    __table_args__ = (
        CheckConstraint(
            "active_profile_type IN ('personal', 'business')",
            name="ck_user_settings_active_profile_type",
        ),
    )

    id: Mapped[uuid.UUID] = mapped_column(GUID(), primary_key=True, default=uuid.uuid4)
    user_id: Mapped[uuid.UUID] = mapped_column(
        GUID(),
        ForeignKey("users.id", ondelete="CASCADE"),
        unique=True,
        nullable=False,
    )
    default_currency: Mapped[str] = mapped_column(
        String(3),
        ForeignKey("currencies.code", ondelete="RESTRICT"),
        nullable=False,
        default="INR",
    )
    active_profile_type: Mapped[str] = mapped_column(String(20), nullable=False, default="personal")
    theme: Mapped[str] = mapped_column(String(32), nullable=False, default="dark_navy")
    public_profile_enabled: Mapped[bool] = mapped_column(Boolean, nullable=False, default=False)
    email_notifications: Mapped[bool] = mapped_column(Boolean, nullable=False, default=True)

    user: Mapped["User"] = relationship(back_populates="settings")
