"""Currency schema."""

from pydantic import BaseModel, ConfigDict


class CurrencyRead(BaseModel):
    """ISO 4217 currency representation."""

    model_config = ConfigDict(from_attributes=True)

    code: str
    name: str
    symbol: str
    minor_unit: int
    is_active: bool
