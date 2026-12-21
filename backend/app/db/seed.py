"""Idempotent reference data seeding for MoneyMap."""

from sqlalchemy.orm import Session

from app.models.currency import Currency

DEFAULT_CURRENCIES: tuple[dict[str, object], ...] = (
    {"code": "INR", "name": "Indian Rupee", "symbol": "₹", "minor_unit": 2},
    {"code": "USD", "name": "US Dollar", "symbol": "$", "minor_unit": 2},
    {"code": "EUR", "name": "Euro", "symbol": "€", "minor_unit": 2},
    {"code": "GBP", "name": "British Pound", "symbol": "£", "minor_unit": 2},
    {"code": "AED", "name": "UAE Dirham", "symbol": "د.إ", "minor_unit": 2},
    {"code": "JPY", "name": "Japanese Yen", "symbol": "¥", "minor_unit": 0},
)


def seed_currencies(db: Session) -> None:
    """Ensure baseline ISO 4217 currencies exist."""
    existing_codes = {code for (code,) in db.query(Currency.code).all()}
    added = False
    for item in DEFAULT_CURRENCIES:
        if item["code"] not in existing_codes:
            db.add(
                Currency(
                    code=str(item["code"]),
                    name=str(item["name"]),
                    symbol=str(item["symbol"]),
                    minor_unit=int(item["minor_unit"]),
                    is_active=True,
                )
            )
            added = True
    if added:
        db.commit()
