# MoneyMap Architecture & Stage 1 Specification

## Core Design Principles

1. **No AI / No LLM / No ML:** Every calculation, financial score, rank, goal progress metric, and report is driven exclusively by deterministic mathematical formulas and explicit business rules.
2. **Dual-Profile Isolation:** One user account owns two completely separated financial environments (`personal` and `business`), enforced at both the database (`financial_profiles` with `(user_id, profile_type)` unique constraint) and service layers (`user_id` ownership checks).
3. **Exact Monetary Arithmetic:** All monetary columns use `MoneyDecimal` (`NUMERIC(18, 4)` -> Python `Decimal`). Binary floating-point values are rejected.
4. **Default Currency & ISO 4217:** `INR` (₹) is the default currency across profiles and user settings, with explicit support for `USD`, `EUR`, `GBP`, `AED`, `JPY`.

## Stage 1 API Endpoints (`/api/v1`)

| Method | Path | Auth | Purpose |
|---|---|---|---|
| `GET` | `/api/v1/health` | Public | API and database health check |
| `GET` | `/api/v1/currencies` | Public | List active ISO 4217 currencies (INR first) |
| `POST` | `/api/v1/auth/register` | Public (Rate-limited) | Register user, hash password (Argon2id), create Personal & Business profiles + settings atomically |
| `POST` | `/api/v1/auth/login` | Public (Rate-limited) | Authenticate user and return access & refresh JWT tokens |
| `POST` | `/api/v1/auth/refresh` | Public (Rate-limited) | Exchange refresh JWT for a fresh token pair |
| `POST` | `/api/v1/auth/logout` | Bearer JWT | Record logout audit event |
| `GET` | `/api/v1/auth/me` | Bearer JWT | Fetch authenticated user, both profiles, and settings |
| `GET` | `/api/v1/profiles` | Bearer JWT | List profiles owned by authenticated user |
| `GET` | `/api/v1/profiles/{profile_id}` | Bearer JWT | Fetch a single profile with strict ownership validation |

## Security Controls in Stage 1

- **Argon2id** (`argon2-cffi`, `Type.ID`, `memory_cost=65536`, `time_cost=3`, `parallelism=2`)
- **JWT** (`PyJWT` HS256 with `sub`, `type`, `jti`, `iss`, `iat`, `exp`)
- **Sliding-Window Rate Limiting** on `/auth/register`, `/auth/login`, and `/auth/refresh`
- **Privacy by Default**: `user_settings.public_profile_enabled = False`
- **Audit Logging**: Registration, profile creation, login success/failure, token refresh, and logout recorded in `audit_logs`
