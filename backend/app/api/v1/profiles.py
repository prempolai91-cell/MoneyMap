"""Financial profile endpoints with strict user ownership isolation."""

import uuid

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.api.deps import get_current_user
from app.db.session import get_db
from app.models.user import User
from app.schemas.profile import FinancialProfileRead
from app.services.profile_service import get_user_profile_by_id, list_user_profiles

router = APIRouter(prefix="/profiles", tags=["Financial Profiles"])


@router.get(
    "",
    response_model=list[FinancialProfileRead],
    summary="List financial profiles belonging to the authenticated user",
)
def get_profiles(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> list[FinancialProfileRead]:
    """Return Personal and Business financial profiles owned by current_user."""
    profiles = list_user_profiles(db, current_user.id)
    return [FinancialProfileRead.model_validate(item) for item in profiles]


@router.get(
    "/{profile_id}",
    response_model=FinancialProfileRead,
    summary="Get a single financial profile owned by the authenticated user",
)
def get_profile(
    profile_id: uuid.UUID,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> FinancialProfileRead:
    """Return a specific financial profile after verifying ownership."""
    profile = get_user_profile_by_id(
        db,
        user_id=current_user.id,
        profile_id=profile_id,
    )
    return FinancialProfileRead.model_validate(profile)
