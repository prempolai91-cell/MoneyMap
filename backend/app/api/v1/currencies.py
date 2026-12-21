"""ISO 4217 supported currency endpoints."""

from fastapi import APIRouter, Depends
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.db.session import get_db
from app.models.currency import Currency
from app.schemas.currency import CurrencyRead

router = APIRouter(prefix="/currencies", tags=["Currencies"])


@router.get(
    "",
    response_model=list[CurrencyRead],
    summary="List active ISO 4217 currencies",
)
def list_currencies(db: Session = Depends(get_db)) -> list[CurrencyRead]:
    """Return active currencies ordered with INR first."""
    stmt = select(Currency).where(Currency.is_active.is_(True)).order_by(Currency.code.asc())
    currencies = list(db.scalars(stmt).all())
    currencies.sort(key=lambda item: (0 if item.code == "INR" else 1, item.code))
    return [CurrencyRead.model_validate(item) for item in currencies]
