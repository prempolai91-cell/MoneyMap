"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import {
  Bell,
  Briefcase,
  Coins,
  Download,
  Lock,
  LogOut,
  Shield,
  Trash2,
  User as UserIcon,
} from "lucide-react";

import { useAuth } from "@/context/AuthContext";
import { apiClient } from "@/lib/api";
import { formatDateShort } from "@/lib/format";
import type { Currency } from "@/types/api";

export default function ProfilePage() {
  const { user, personalProfile, businessProfile, logout } = useAuth();
  const router = useRouter();
  const [currencies, setCurrencies] = useState<Currency[]>([]);

  useEffect(() => {
    apiClient
      .listCurrencies()
      .then(setCurrencies)
      .catch(() => setCurrencies([]));
  }, []);

  if (!user) return null;

  const handleLogout = async () => {
    await logout();
    router.push("/login");
  };

  const initials = user.full_name
    .split(" ")
    .filter(Boolean)
    .slice(0, 2)
    .map((p) => p[0]?.toUpperCase())
    .join("");

  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
      {/* Identity Card */}
      <div
        className="card card-hero-networth"
        style={{
          display: "flex",
          justifyContent: "space-between",
          alignItems: "center",
          flexWrap: "wrap",
          gap: 14,
        }}
      >
        <div style={{ display: "flex", alignItems: "center", gap: 14 }}>
          <div
            style={{
              width: 50,
              height: 50,
              borderRadius: "50%",
              background: "linear-gradient(135deg, #9878FF 0%, #42D69A 100%)",
              color: "#090D19",
              display: "flex",
              alignItems: "center",
              justifyContent: "center",
              fontWeight: 800,
              fontSize: "1.05rem",
              flexShrink: 0,
            }}
          >
            {initials || "MM"}
          </div>
          <div>
            <h1 style={{ margin: 0, fontSize: "1.3rem" }}>{user.full_name}</h1>
            <p style={{ margin: "3px 0 0", color: "#CBD5E1", fontSize: "0.84rem" }}>
              {user.email} · Separate Personal &amp; Business Environments
            </p>
          </div>
        </div>

        <button type="button" onClick={handleLogout} className="btn btn-secondary">
          <LogOut size={16} />
          <span>Logout</span>
        </button>
      </div>

      {/* Personal & Business Profile Settings */}
      <div className="grid-2">
        <div className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 10 }}>
          <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between" }}>
            <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
              <UserIcon size={18} color="#9878FF" />
              <h2 style={{ margin: 0, fontSize: "1.02rem" }}>Personal Finance Profile</h2>
            </div>
            <span className="badge badge-purple">Active</span>
          </div>
          {personalProfile ? (
            <div className="card-elevated" style={{ display: "flex", flexDirection: "column", gap: 6, fontSize: "0.86rem" }}>
              <div>Name: <strong>{personalProfile.name}</strong></div>
              <div>Base Currency: <strong>{personalProfile.base_currency}</strong></div>
              <div style={{ wordBreak: "break-all" }}>Profile ID: <code>{personalProfile.id}</code></div>
              <div>Created: {formatDateShort(personalProfile.created_at)}</div>
            </div>
          ) : (
            <div className="alert-error">Personal profile missing.</div>
          )}
        </div>

        <div className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 10 }}>
          <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between" }}>
            <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
              <Briefcase size={18} color="#42D69A" />
              <h2 style={{ margin: 0, fontSize: "1.02rem" }}>Business Finance Profile</h2>
            </div>
            <span className="badge badge-emerald">Active</span>
          </div>
          {businessProfile ? (
            <div className="card-elevated" style={{ display: "flex", flexDirection: "column", gap: 6, fontSize: "0.86rem" }}>
              <div>Name: <strong>{businessProfile.name}</strong></div>
              <div>Business Name: <strong>{businessProfile.business_name ?? "Not set"}</strong></div>
              <div>Base Currency: <strong>{businessProfile.base_currency}</strong></div>
              <div style={{ wordBreak: "break-all" }}>Profile ID: <code>{businessProfile.id}</code></div>
            </div>
          ) : (
            <div className="alert-error">Business profile missing.</div>
          )}
        </div>
      </div>

      {/* Multi-Currency System (ISO 4217) */}
      <div className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 12 }}>
        <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", flexWrap: "wrap", gap: 8 }}>
          <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
            <Coins size={18} color="#42D69A" />
            <h2 style={{ margin: 0, fontSize: "1.02rem" }}>Multi-Currency &amp; Decimal Precision</h2>
          </div>
          <span className="badge badge-emerald">Default: {user.settings?.default_currency ?? "INR"}</span>
        </div>

        <div className="grid-3">
          {currencies.map((c) => (
            <div
              key={c.code}
              className="card-elevated"
              style={{
                padding: 12,
                display: "flex",
                alignItems: "center",
                justifyContent: "space-between",
                gap: 8,
              }}
            >
              <div>
                <div style={{ fontWeight: 700, fontSize: "0.9rem" }}>
                  {c.code} ({c.symbol})
                </div>
                <div style={{ fontSize: "0.74rem", color: "var(--text-secondary)" }}>{c.name}</div>
              </div>
              <span className="badge">{c.minor_unit} dp</span>
            </div>
          ))}
        </div>

        <div style={{ fontSize: "0.78rem", color: "var(--text-secondary)" }}>
          All monetary values use exact Decimal arithmetic (`NUMERIC(18, 4)`). Historical records
          retain their original currency and are never silently re-converted.
        </div>
      </div>

      {/* Security, Notifications, Privacy & Data Management */}
      <div className="grid-2">
        <div className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 10 }}>
          <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
            <Lock size={17} color="#9878FF" />
            <h2 style={{ margin: 0, fontSize: "1.02rem" }}>Security &amp; Notifications</h2>
          </div>
          <div className="card-elevated" style={{ display: "flex", flexDirection: "column", gap: 8, fontSize: "0.86rem" }}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
              <span style={{ color: "var(--text-secondary)" }}>Password Hashing</span>
              <span className="badge badge-emerald">Argon2id</span>
            </div>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
              <span style={{ color: "var(--text-secondary)" }}>Session Auth</span>
              <span className="badge badge-purple">JWT Access + Refresh</span>
            </div>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
              <span style={{ color: "var(--text-secondary)", display: "inline-flex", alignItems: "center", gap: 5 }}>
                <Bell size={13} /> Email Notifications
              </span>
              <span className="badge">
                {user.settings?.email_notifications ? "Enabled" : "Disabled"}
              </span>
            </div>
          </div>
        </div>

        <div className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 10 }}>
          <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
            <Shield size={17} color="#42D69A" />
            <h2 style={{ margin: 0, fontSize: "1.02rem" }}>Privacy, Data Export &amp; Account</h2>
          </div>
          <div className="card-elevated" style={{ display: "flex", flexDirection: "column", gap: 8, fontSize: "0.86rem" }}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
              <span style={{ color: "var(--text-secondary)" }}>Public Community Profile</span>
              <span className="badge badge-emerald">
                {user.settings?.public_profile_enabled ? "Enabled" : "Private (Default)"}
              </span>
            </div>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
              <span style={{ color: "var(--text-secondary)", display: "inline-flex", alignItems: "center", gap: 5 }}>
                <Download size={13} /> Data Export (CSV / PDF)
              </span>
              <span className="badge">Stage 7</span>
            </div>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
              <span style={{ color: "var(--text-secondary)", display: "inline-flex", alignItems: "center", gap: 5 }}>
                <Trash2 size={13} /> Account Deletion
              </span>
              <span className="badge">Stage 9</span>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
