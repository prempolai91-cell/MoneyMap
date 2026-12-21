"""Application settings loaded from environment variables and .env files."""

import json
import secrets
from functools import lru_cache
from pathlib import Path
from typing import Annotated, Any

from pydantic import Field, field_validator
from pydantic_settings import BaseSettings, NoDecode, SettingsConfigDict

BASE_DIR = Path(__file__).resolve().parents[2]
ROOT_DIR = BASE_DIR.parent
_EPHEMERAL_DEV_SECRET = secrets.token_urlsafe(64)


class Settings(BaseSettings):
    """Typed application settings."""

    model_config = SettingsConfigDict(
        env_file=(str(ROOT_DIR / ".env"), str(BASE_DIR / ".env")),
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )

    APP_NAME: str = "MoneyMap"
    APP_TAGLINE: str = "Track Money. Measure Growth. Build Wealth."
    APP_ENV: str = "development"
    APP_VERSION: str = "0.1.0"
    API_V1_PREFIX: str = "/api/v1"

    DEFAULT_CURRENCY: str = "INR"

    DATABASE_URL: str = f"sqlite:///{(BASE_DIR / 'moneymap_dev.db').as_posix()}"

    JWT_SECRET_KEY: str = Field(default="")
    JWT_ALGORITHM: str = "HS256"
    JWT_ISSUER: str = "moneymap"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 30
    REFRESH_TOKEN_EXPIRE_DAYS: int = 7

    CORS_ORIGINS: Annotated[list[str], NoDecode] = Field(
        default_factory=lambda: [
            "http://localhost:3000",
            "http://127.0.0.1:3000",
        ]
    )

    RATE_LIMIT_AUTH_REQUESTS: int = 30
    RATE_LIMIT_WINDOW_SECONDS: int = 60

    @field_validator("DATABASE_URL", mode="before")
    @classmethod
    def normalize_database_url(cls, value: Any) -> str:
        url = str(value).strip()
        if url.startswith("postgres://"):
            return "postgresql+psycopg://" + url[len("postgres://"):]
        if url.startswith("postgresql://"):
            return "postgresql+psycopg://" + url[len("postgresql://"):]
        return url

    @field_validator("CORS_ORIGINS", mode="before")
    @classmethod
    def parse_cors_origins(cls, value: Any) -> list[str]:
        if isinstance(value, str):
            trimmed = value.strip()
            if trimmed.startswith("["):
                parsed = json.loads(trimmed)
                return [str(origin).strip() for origin in parsed if str(origin).strip()]
            return [origin.strip() for origin in trimmed.split(",") if origin.strip()]
        if isinstance(value, list):
            return [str(origin).strip() for origin in value if str(origin).strip()]
        return ["http://localhost:3000", "http://127.0.0.1:3000"]

    @field_validator("JWT_SECRET_KEY", mode="after")
    @classmethod
    def validate_jwt_secret(cls, value: str, info: Any) -> str:
        env = str(info.data.get("APP_ENV", "development")).lower()
        cleaned = value.strip()
        if not cleaned:
            if env == "production":
                raise ValueError("JWT_SECRET_KEY must be configured in production.")
            return _EPHEMERAL_DEV_SECRET
        if env == "production" and len(cleaned) < 32:
            raise ValueError("JWT_SECRET_KEY must be at least 32 characters in production.")
        return cleaned


@lru_cache
def get_settings() -> Settings:
    """Return cached settings instance."""
    return Settings()
