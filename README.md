# MoneyMap

**Tagline:** Track Money. Measure Growth. Build Wealth.

MoneyMap is a cross-platform Personal and Business Financial Management Platform (Android, iOS, Web) built with **strictly deterministic financial logic and zero AI functionality**.

## Stage 1 Foundation Status

- **Backend:** Python + FastAPI (`/api/v1`), Pydantic v2, SQLAlchemy 2.0, Alembic migrations, Argon2id password hashing, JWT authentication, sliding-window rate limiting, audit logging, and OpenAPI docs (`/api/v1/docs`).
- **Database:** PostgreSQL-first schema with UUID primary keys, `NUMERIC(18, 4)` (`Decimal`) monetary types, ISO 4217 currency seeding (`INR` default), isolated `personal` and `business` `financial_profiles`, `user_settings` (privacy by default), and `audit_logs`. Supports local SQLite fallback when PostgreSQL is not running locally.
- **Web App:** Next.js + React + TypeScript + Recharts + responsive dark-navy/purple/emerald UI (`#090D19`, `#9878FF`, `#42D69A`) with 5 navigation sections (`Home`, `Finance`, `Growth`, `Community`, `Profile`) and Personal/Business profile switcher.
- **Mobile App:** Flutter + Dart + Material 3 foundation with secure token storage (`flutter_secure_storage`), REST API client, dark-navy theme, login/register screens, and 5-tab navigation shell.

## Quick Start (Windows PowerShell)

### 1. Backend

```powershell
cd d:\MoneyMap\backend
.\.venv\Scripts\python.exe -m alembic upgrade head
.\.venv\Scripts\python.exe -m pytest
.\.venv\Scripts\python.exe -m uvicorn app.main:app --host 127.0.0.1 --port 8000
```

OpenAPI docs: `http://127.0.0.1:8000/api/v1/docs`  
Health endpoint: `http://127.0.0.1:8000/api/v1/health`

### 2. Web Frontend

```powershell
cd d:\MoneyMap\web
npm run dev
```

Web app URL: `http://localhost:3000`

### 3. Docker Compose (PostgreSQL + Backend + Web)

```powershell
cd d:\MoneyMap
Copy-Item .env.example .env
# Edit .env and set a strong JWT_SECRET_KEY
docker compose up --build
```
