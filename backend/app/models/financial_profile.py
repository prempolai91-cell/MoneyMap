"""FinancialProfile model separating Personal and Business ledgers."""

import uuid
from enum import StrEnum
from typing import TYPE_CHECKING

from sqlalchemy import Boolean, CheckConstraint, ForeignKey, String, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.base import Base, TimestampMixin
from app.db.types import GUID

if TYPE_CHECKING:
    from app.models.user import User


class ProfileType(StrEnum):
    """Allowed financial profile types."""

    PERSONAL = "personal"
    BUSINESS = "business"


class FinancialProfile(TimestampMixin, Base):
    """Isolated financial environment for either Personal or Business finances."""

    __tablename__ = "financial_profiles"
    __table_args__ = (
        UniqueConstraint("user_id", "profile_type", name="uq_financial_profiles_user_type"),
        CheckConstraint("profile_type IN ('personal', 'business')", name="ck_financial_profiles_type"),
    )

    id: Mapped[uuid.UUID] = mapped_column(GUID(), primary_key=True, default=uuid.uuid4)
    user_id: Mapped[uuid.UUID] = mapped_column(
        GUID(),
        ForeignKey("users.id", ondelete="CASCADE"),
        index=True,
        nullable=False,
    )
    profile_type: Mapped[str] = mapped_column(String(20), nullable=False)
    name: Mapped[str] = mapped_column(String(120), nullable=False)
    business_name: Mapped[str | None] = mapped_column(String(160), nullable=True)
    base_currency: Mapped[str] = mapped_column(
        String(3),
        ForeignKey("currencies.code", ondelete="RESTRICT"),
        nullable=False,
        default="INR",
    )
    is_default: Mapped[bool] = mapped_column(Boolean, nullable=False, default=False)
    is_active: Mapped[bool] = mapped_column(Boolean, nullable=False, default=True)

    user: Mapped["User"] = relationship(back_populates="financial_profiles")
