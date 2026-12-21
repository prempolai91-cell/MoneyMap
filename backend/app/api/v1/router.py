"""API v1 router registration."""

from fastapi import APIRouter

from app.api.v1 import auth, currencies, health, profiles

api_router = APIRouter()
api_router.include_router(health.router)
api_router.include_router(auth.router)
api_router.include_router(profiles.router)
api_router.include_router(currencies.router)
