"""Stage 1 foundation schema: currencies, users, financial_profiles, user_settings, audit_logs.

Revision ID: 20261202_0001
Revises:
Create Date: 2026-12-02 23:16:00
"""

from datetime import datetime, timezone
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

from app.db.types import GUID

revision: str = "20261202_0001"
down_revision: Union[str, Sequence[str], None] = None
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.create_table(
        "currencies",
        sa.Column("code", sa.String(length=3), primary_key=True, nullable=False),
        sa.Column("name", sa.String(length=80), nullable=False),
        sa.Column("symbol", sa.String(length=10), nullable=False),
        sa.Column("minor_unit", sa.Integer(), nullable=False, server_default="2"),
        sa.Column("is_active", sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
    )

    op.create_table(
        "users",
        sa.Column("id", GUID(), primary_key=True, nullable=False),
        sa.Column("email", sa.String(length=255), nullable=False),
        sa.Column("full_name", sa.String(length=120), nullable=False),
        sa.Column("password_hash", sa.String(length=255), nullable=False),
        sa.Column("is_active", sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.Column("is_verified", sa.Boolean(), nullable=False, server_default=sa.false()),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index("ix_users_email", "users", ["email"], unique=True)

    op.create_table(
        "financial_profiles",
        sa.Column("id", GUID(), primary_key=True, nullable=False),
        sa.Column(
            "user_id",
            GUID(),
            sa.ForeignKey("users.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column("profile_type", sa.String(length=20), nullable=False),
        sa.Column("name", sa.String(length=120), nullable=False),
        sa.Column("business_name", sa.String(length=160), nullable=True),
        sa.Column(
            "base_currency",
            sa.String(length=3),
            sa.ForeignKey("currencies.code", ondelete="RESTRICT"),
            nullable=False,
            server_default="INR",
        ),
        sa.Column("is_default", sa.Boolean(), nullable=False, server_default=sa.false()),
        sa.Column("is_active", sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
        sa.UniqueConstraint("user_id", "profile_type", name="uq_financial_profiles_user_type"),
        sa.CheckConstraint(
            "profile_type IN ('personal', 'business')",
            name="ck_financial_profiles_type",
        ),
    )
    op.create_index("ix_financial_profiles_user_id", "financial_profiles", ["user_id"], unique=False)

    op.create_table(
        "user_settings",
        sa.Column("id", GUID(), primary_key=True, nullable=False),
        sa.Column(
            "user_id",
            GUID(),
            sa.ForeignKey("users.id", ondelete="CASCADE"),
            nullable=False,
            unique=True,
        ),
        sa.Column(
            "default_currency",
            sa.String(length=3),
            sa.ForeignKey("currencies.code", ondelete="RESTRICT"),
            nullable=False,
            server_default="INR",
        ),
        sa.Column("active_profile_type", sa.String(length=20), nullable=False, server_default="personal"),
        sa.Column("theme", sa.String(length=32), nullable=False, server_default="dark_navy"),
        sa.Column("public_profile_enabled", sa.Boolean(), nullable=False, server_default=sa.false()),
        sa.Column("email_notifications", sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
        sa.CheckConstraint(
            "active_profile_type IN ('personal', 'business')",
            name="ck_user_settings_active_profile_type",
        ),
    )

    op.create_table(
        "audit_logs",
        sa.Column("id", GUID(), primary_key=True, nullable=False),
        sa.Column(
            "user_id",
            GUID(),
            sa.ForeignKey("users.id", ondelete="SET NULL"),
            nullable=True,
        ),
        sa.Column(
            "financial_profile_id",
            GUID(),
            sa.ForeignKey("financial_profiles.id", ondelete="SET NULL"),
            nullable=True,
        ),
        sa.Column("action", sa.String(length=80), nullable=False),
        sa.Column("entity_type", sa.String(length=60), nullable=False),
        sa.Column("entity_id", sa.String(length=64), nullable=True),
        sa.Column("details", sa.JSON(), nullable=True),
        sa.Column("ip_address", sa.String(length=64), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index("ix_audit_logs_user_id", "audit_logs", ["user_id"], unique=False)
    op.create_index("ix_audit_logs_financial_profile_id", "audit_logs", ["financial_profile_id"], unique=False)
    op.create_index("ix_audit_logs_action", "audit_logs", ["action"], unique=False)
    op.create_index("ix_audit_logs_created_at", "audit_logs", ["created_at"], unique=False)

    now = datetime.now(timezone.utc)
    currencies_table = sa.table(
        "currencies",
        sa.column("code", sa.String),
        sa.column("name", sa.String),
        sa.column("symbol", sa.String),
        sa.column("minor_unit", sa.Integer),
        sa.column("is_active", sa.Boolean),
        sa.column("created_at", sa.DateTime(timezone=True)),
    )
    op.bulk_insert(
        currencies_table,
        [
            {"code": "INR", "name": "Indian Rupee", "symbol": "₹", "minor_unit": 2, "is_active": True, "created_at": now},
            {"code": "USD", "name": "US Dollar", "symbol": "$", "minor_unit": 2, "is_active": True, "created_at": now},
            {"code": "EUR", "name": "Euro", "symbol": "€", "minor_unit": 2, "is_active": True, "created_at": now},
            {"code": "GBP", "name": "British Pound", "symbol": "£", "minor_unit": 2, "is_active": True, "created_at": now},
            {"code": "AED", "name": "UAE Dirham", "symbol": "د.إ", "minor_unit": 2, "is_active": True, "created_at": now},
            {"code": "JPY", "name": "Japanese Yen", "symbol": "¥", "minor_unit": 0, "is_active": True, "created_at": now},
        ],
    )


def downgrade() -> None:
    op.drop_index("ix_audit_logs_created_at", table_name="audit_logs")
    op.drop_index("ix_audit_logs_action", table_name="audit_logs")
    op.drop_index("ix_audit_logs_financial_profile_id", table_name="audit_logs")
    op.drop_index("ix_audit_logs_user_id", table_name="audit_logs")
    op.drop_table("audit_logs")
    op.drop_table("user_settings")
    op.drop_index("ix_financial_profiles_user_id", table_name="financial_profiles")
    op.drop_table("financial_profiles")
    op.drop_index("ix_users_email", table_name="users")
    op.drop_table("users")
    op.drop_table("currencies")
