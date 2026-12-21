"""Financial profile lookup and isolation service."""

import uuid

from fastapi import HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models.financial_profile import FinancialProfile, ProfileType


def list_user_profiles(db: Session, user_id: uuid.UUID) -> list[FinancialProfile]:
    """Return all financial profiles owned by the authenticated user."""
    stmt = (
        select(FinancialProfile)
        .where(FinancialProfile.user_id == user_id)
        .order_by(FinancialProfile.profile_type.asc())
    )
    return list(db.scalars(stmt).all())


def get_user_profile_by_id(
    db: Session,
    *,
    user_id: uuid.UUID,
    profile_id: uuid.UUID,
) -> FinancialProfile:
    """
    Fetch a single financial profile strictly verifying ownership.

    Returns 404 even if the profile exists for another user to prevent ID enumeration.
    """
    stmt = select(FinancialProfile).where(
        FinancialProfile.id == profile_id,
        FinancialProfile.user_id == user_id,
    )
    profile = db.scalar(stmt)
    if profile is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Financial profile not found.",
        )
    return profile


def create_default_profiles_for_user(
    db: Session,
    *,
    user_id: uuid.UUID,
    base_currency: str,
    business_name: str | None = None,
) -> tuple[FinancialProfile, FinancialProfile]:
    """Create separate Personal and Business financial profiles for a newly registered user."""
    personal_profile = FinancialProfile(
        user_id=user_id,
        profile_type=ProfileType.PERSONAL.value,
        name="Personal Finance",
        business_name=None,
        base_currency=base_currency,
        is_default=True,
        is_active=True,
    )
    business_profile = FinancialProfile(
        user_id=user_id,
        profile_type=ProfileType.BUSINESS.value,
        name="Business Finance",
        business_name=business_name,
        base_currency=base_currency,
        is_default=False,
        is_active=True,
    )
    db.add(personal_profile)
    db.add(business_profile)
    db.flush()
    return personal_profile, business_profile
