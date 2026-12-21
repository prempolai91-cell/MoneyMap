"""Health check endpoint."""

from datetime import datetime, timezone

from fastapi import APIRouter, Depends, Response, status
from sqlalchemy.orm import Session

from app.core.config import get_settings
from app.db.session import check_database_health, get_db
from app.schemas.health import HealthResponse

router = APIRouter(tags=["Health"])


@router.get(
    "/health",
    response_model=HealthResponse,
    summary="Check MoneyMap API and database health",
)
def health_check(response: Response, db: Session = Depends(get_db)) -> HealthResponse:
    """Verify service availability and database connectivity."""
    settings = get_settings()
    db_ok = check_database_health(db)
    if not db_ok:
        response.status_code = status.HTTP_503_SERVICE_UNAVAILABLE

    return HealthResponse(
        status="ok" if db_ok else "degraded",
        service=settings.APP_NAME,
        tagline=settings.APP_TAGLINE,
        version=settings.APP_VERSION,
        environment=settings.APP_ENV,
        database="connected" if db_ok else "disconnected",
        default_currency=settings.DEFAULT_CURRENCY,
        timestamp=datetime.now(timezone.utc),
    )
