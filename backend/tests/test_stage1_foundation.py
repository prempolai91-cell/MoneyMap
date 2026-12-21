"""Stage 1 foundation tests: health, currencies, auth, profiles, isolation, and Decimal rules."""

from decimal import Decimal

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.db.types import MoneyDecimal
from app.models.audit_log import AuditLog
from app.models.user import User


def test_health_and_openapi_docs(client: TestClient) -> None:
    health_resp = client.get("/api/v1/health")
    assert health_resp.status_code == 200
    body = health_resp.json()
    assert body["status"] == "ok"
    assert body["service"] == "MoneyMap"
    assert body["database"] == "connected"
    assert body["default_currency"] == "INR"

    openapi_resp = client.get("/api/v1/openapi.json")
    assert openapi_resp.status_code == 200
    assert openapi_resp.json()["info"]["title"] == "MoneyMap"

    docs_resp = client.get("/api/v1/docs")
    assert docs_resp.status_code == 200


def test_currencies_default_inr_first(client: TestClient) -> None:
    resp = client.get("/api/v1/currencies")
    assert resp.status_code == 200
    currencies = resp.json()
    assert len(currencies) >= 6
    assert currencies[0]["code"] == "INR"
    assert currencies[0]["symbol"] == "₹"
    assert currencies[0]["minor_unit"] == 2
    codes = {item["code"] for item in currencies}
    assert {"INR", "USD", "EUR", "GBP", "AED", "JPY"}.issubset(codes)


def test_register_creates_user_and_both_profiles(client: TestClient, db_session: Session) -> None:
    payload = {
        "email": "Aarav.Sharma@Example.com",
        "full_name": "Aarav Sharma",
        "password": "StrongPassword123",
        "base_currency": "INR",
        "business_name": "Sharma Advisory LLP",
    }
    resp = client.post("/api/v1/auth/register", json=payload)
    assert resp.status_code == 201
    data = resp.json()

    assert data["tokens"]["token_type"] == "bearer"
    assert data["tokens"]["access_token"]
    assert data["tokens"]["refresh_token"]

    user = data["user"]
    assert user["email"] == "aarav.sharma@example.com"
    assert user["full_name"] == "Aarav Sharma"
    assert user["settings"]["default_currency"] == "INR"
    assert user["settings"]["public_profile_enabled"] is False
    assert user["settings"]["active_profile_type"] == "personal"

    profiles = user["profiles"]
    assert len(profiles) == 2
    by_type = {p["profile_type"]: p for p in profiles}
    assert "personal" in by_type
    assert "business" in by_type
    assert by_type["personal"]["base_currency"] == "INR"
    assert by_type["business"]["base_currency"] == "INR"
    assert by_type["business"]["business_name"] == "Sharma Advisory LLP"
    assert by_type["personal"]["id"] != by_type["business"]["id"]

    db_user = db_session.scalar(select(User).where(User.email == "aarav.sharma@example.com"))
    assert db_user is not None
    assert db_user.password_hash.startswith("$argon2id$")

    duplicate_resp = client.post("/api/v1/auth/register", json=payload)
    assert duplicate_resp.status_code == 409


def test_login_refresh_me_and_logout(client: TestClient, db_session: Session) -> None:
    register_payload = {
        "email": "meera@example.com",
        "full_name": "Meera Nair",
        "password": "SecurePass2026",
    }
    reg_resp = client.post("/api/v1/auth/register", json=register_payload)
    assert reg_resp.status_code == 201

    bad_login = client.post(
        "/api/v1/auth/login",
        json={"email": "meera@example.com", "password": "WrongPassword1"},
    )
    assert bad_login.status_code == 401

    login_resp = client.post(
        "/api/v1/auth/login",
        json={"email": "meera@example.com", "password": "SecurePass2026"},
    )
    assert login_resp.status_code == 200
    login_data = login_resp.json()
    access_token = login_data["tokens"]["access_token"]
    refresh_token = login_data["tokens"]["refresh_token"]
    assert len(login_data["user"]["profiles"]) == 2

    me_resp = client.get(
        "/api/v1/auth/me",
        headers={"Authorization": f"Bearer {access_token}"},
    )
    assert me_resp.status_code == 200
    assert me_resp.json()["email"] == "meera@example.com"

    # Access token cannot be used as refresh token
    bad_refresh = client.post(
        "/api/v1/auth/refresh",
        json={"refresh_token": access_token},
    )
    assert bad_refresh.status_code == 401

    refresh_resp = client.post(
        "/api/v1/auth/refresh",
        json={"refresh_token": refresh_token},
    )
    assert refresh_resp.status_code == 200
    new_access_token = refresh_resp.json()["access_token"]

    logout_resp = client.post(
        "/api/v1/auth/logout",
        headers={"Authorization": f"Bearer {new_access_token}"},
    )
    assert logout_resp.status_code == 200

    audit_actions = list(db_session.scalars(select(AuditLog.action)).all())
    assert "USER_REGISTERED" in audit_actions
    assert "USER_LOGIN_FAILED" in audit_actions
    assert "USER_LOGIN_SUCCESS" in audit_actions
    assert "TOKEN_REFRESHED" in audit_actions
    assert "USER_LOGOUT" in audit_actions


def test_user_profile_isolation(client: TestClient) -> None:
    user_a = client.post(
        "/api/v1/auth/register",
        json={
            "email": "usera@example.com",
            "full_name": "User Alpha",
            "password": "AlphaPass123",
        },
    ).json()
    user_b = client.post(
        "/api/v1/auth/register",
        json={
            "email": "userb@example.com",
            "full_name": "User Beta",
            "password": "BetaPass123",
        },
    ).json()

    token_a = user_a["tokens"]["access_token"]
    token_b = user_b["tokens"]["access_token"]
    user_a_profile_id = user_a["user"]["profiles"][0]["id"]

    # User A can list and read their own profiles
    list_a = client.get("/api/v1/profiles", headers={"Authorization": f"Bearer {token_a}"})
    assert list_a.status_code == 200
    assert len(list_a.json()) == 2

    own_resp = client.get(
        f"/api/v1/profiles/{user_a_profile_id}",
        headers={"Authorization": f"Bearer {token_a}"},
    )
    assert own_resp.status_code == 200

    # User B cannot access User A's profile
    cross_resp = client.get(
        f"/api/v1/profiles/{user_a_profile_id}",
        headers={"Authorization": f"Bearer {token_b}"},
    )
    assert cross_resp.status_code == 404


def test_money_decimal_rejects_floats() -> None:
    decimal_type = MoneyDecimal()
    assert decimal_type.process_bind_param(Decimal("1250.50"), None) == Decimal("1250.50")
    assert decimal_type.process_bind_param("999.95", None) == Decimal("999.95")
    with pytest.raises(TypeError):
        decimal_type.process_bind_param(1250.50, None)
