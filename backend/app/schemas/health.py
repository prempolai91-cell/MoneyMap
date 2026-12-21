"""Health check response schema."""

from datetime import datetime

from pydantic import BaseModel


class HealthResponse(BaseModel):
    """Service and database health status."""

    status: str
    service: str
    tagline: str
    version: str
    environment: str
    database: str
    default_currency: str
    timestamp: datetime
