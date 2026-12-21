"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import {
  ArrowDownRight,
  ArrowUpRight,
  BarChart3,
  PiggyBank,
  Plus,
  ReceiptText,
  ShieldCheck,
  Target,
  Wallet,
} from "lucide-react";

import { AdvancedCalculatorSuite } from "@/components/AdvancedCalculatorSuite";
import { ScoreRing } from "@/components/ScoreRing";
import { useAuth } from "@/context/AuthContext";
import { apiClient } from "@/lib/api";
import { formatZeroMoney } from "@/lib/format";
import type { HealthStatus } from "@/types/api";

export default function HomePage() {
  const { user, activeProfile } = useAuth();
  const [health, setHealth] = useState<HealthStatus | null>(null);

  useEffect(() => {
    apiClient
      .getHealth()
      .then(setHealth)
      .catch(() => setHealth(null));
  }, []);

  if (!user) return null;

  const isBusiness = activeProfile?.profile_type === "business";
  const activeCurrency = activeProfile?.base_currency ?? "INR";

  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 26, paddingTop: 6 }}>
      {/* Row 1: Spacious Hero Net Worth + Score Gauge */}
      <section className="grid-bento-main" style={{ gap: 22 }}>
        <div
          className="card card-hero-networth"
          style={{
            padding: 26,
            display: "flex",
            flexDirection: "column",
            justifyContent: "space-between",
            gap: 20,
          }}
        >
          <div
            style={{
              display: "flex",
              alignItems: "center",
              justifyContent: "space-between",
              flexWrap: "wrap",
              gap: 10,
            }}
          >
            <div>
              <span style={{ fontSize: "0.75rem", color: "#94A3B8", fontWeight: 600 }}>
                {isBusiness ? "BUSINESS PROFILE" : "PERSONAL PROFILE"} · {activeCurrency}
              </span>
              <h1 style={{ margin: "4px 0 0", fontSize: "1.15rem", color: "#FFFFFF", fontWeight: 700 }}>
                {isBusiness ? "Business Net Worth" : "Personal Net Worth"}
              </h1>
            </div>

            <span className="badge badge-emerald">
              <ShieldCheck size={13} />
              {health ? `API ${health.status.toUpperCase()}` : "Checking API"}
            </span>
          </div>

          <div>
            <div
              className="tabular-nums"
              style={{
                fontSize: "clamp(2.1rem, 4.8vw, 2.95rem)",
                fontWeight: 800,
                letterSpacing: "-0.03em",
                lineHeight: 1.08,
              }}
            >
              {formatZeroMoney(activeCurrency)}
            </div>
            <div style={{ fontSize: "0.85rem", color: "#CBD5E1", marginTop: 8 }}>
              Welcome back, <strong style={{ color: "#FFFFFF" }}>{user.full_name}</strong>
            </div>
          </div>

          <div style={{ display: "flex", flexDirection: "column", gap: 8 }}>
            <div style={{ display: "flex", justifyContent: "space-between", fontSize: "0.8rem" }}>
              <span style={{ color: "#CBD5E1" }}>Monthly Progress</span>
              <span className="tabular-nums" style={{ color: "#6EE7B7", fontWeight: 600 }}>
                0.0% · Provisional
              </span>
            </div>
            <div className="progress-track">
              <div className="progress-fill-emerald" style={{ width: "0%" }} />
            </div>
          </div>

          {/* Clean Inline Quick Actions */}
          <div style={{ display: "flex", flexWrap: "wrap", gap: 10, paddingTop: 4 }}>
            <Link
              href="/finance?action=add"
              className="btn iridescent-pill"
              style={{ padding: "10px 18px", borderRadius: 999, fontSize: "0.85rem" }}
            >
              <Plus size={16} />
              <span>Add Record</span>
            </Link>
            <Link
              href="/growth?tab=analytics"
              className="btn"
              style={{
                padding: "10px 16px",
                borderRadius: 999,
                fontSize: "0.84rem",
                background: "rgba(255,255,255,0.1)",
                color: "#F8FAFC",
                border: "1px solid rgba(255,255,255,0.16)",
              }}
            >
              <BarChart3 size={15} />
              <span>Analytics</span>
            </Link>
            <Link
              href="/growth?tab=goals"
              className="btn"
              style={{
                padding: "10px 16px",
                borderRadius: 999,
                fontSize: "0.84rem",
                background: "rgba(255,255,255,0.1)",
                color: "#F8FAFC",
                border: "1px solid rgba(255,255,255,0.16)",
              }}
            >
              <Target size={15} />
              <span>Goals</span>
            </Link>
            <Link
              href="/finance"
              className="btn"
              style={{
                padding: "10px 16px",
                borderRadius: 999,
                fontSize: "0.84rem",
                background: "rgba(255,255,255,0.1)",
                color: "#F8FAFC",
                border: "1px solid rgba(255,255,255,0.16)",
              }}
            >
              <Wallet size={15} />
              <span>Balances</span>
            </Link>
          </div>
        </div>

        <ScoreRing
          title={isBusiness ? "Business Financial Score" : "Personal Financial Score"}
          score={null}
          rankLabel="Provisional"
          confidenceLabel="Low (0 records)"
          accent={isBusiness ? "emerald" : "purple"}
        />
      </section>

      {/* Row 2: 3 Clean Summary Cards with Breathing Space */}
      <section className="grid-3" style={{ gap: 20 }}>
        <div className="card card-income" style={{ padding: 22, display: "flex", flexDirection: "column", gap: 10 }}>
          <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between" }}>
            <span style={{ fontSize: "0.85rem", color: "#047857", fontWeight: 600 }}>
              {isBusiness ? "Monthly Revenue" : "Monthly Income"}
            </span>
            <span
              style={{
                width: 32,
                height: 32,
                borderRadius: 10,
                background: "rgba(16, 185, 129, 0.16)",
                color: "#059669",
                display: "inline-flex",
                alignItems: "center",
                justifyContent: "center",
              }}
            >
              <ArrowUpRight size={17} />
            </span>
          </div>
          <div className="tabular-nums" style={{ fontSize: "1.65rem", fontWeight: 800 }}>
            {formatZeroMoney(activeCurrency)}
          </div>
          <span style={{ fontSize: "0.78rem", color: "var(--text-secondary)" }}>
            0 entries this month
          </span>
        </div>

        <div className="card card-expense" style={{ padding: 22, display: "flex", flexDirection: "column", gap: 10 }}>
          <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between" }}>
            <span style={{ fontSize: "0.85rem", color: "#B91C1C", fontWeight: 600 }}>
              {isBusiness ? "Operating Costs" : "Monthly Expenses"}
            </span>
            <span
              style={{
                width: 32,
                height: 32,
                borderRadius: 10,
                background: "rgba(239, 68, 68, 0.16)",
                color: "#DC2626",
                display: "inline-flex",
                alignItems: "center",
                justifyContent: "center",
              }}
            >
              <ArrowDownRight size={17} />
            </span>
          </div>
          <div className="tabular-nums" style={{ fontSize: "1.65rem", fontWeight: 800 }}>
            {formatZeroMoney(activeCurrency)}
          </div>
          <span style={{ fontSize: "0.78rem", color: "var(--text-secondary)" }}>
            0 entries this month
          </span>
        </div>

        <div className="card card-aurora-cyan" style={{ padding: 22, display: "flex", flexDirection: "column", gap: 10 }}>
          <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between" }}>
            <span style={{ fontSize: "0.85rem", color: "#0E7490", fontWeight: 600 }}>
              Savings &amp; Goals
            </span>
            <span
              style={{
                width: 32,
                height: 32,
                borderRadius: 10,
                background: "var(--accent-cyan-soft)",
                color: "#0891B2",
                display: "inline-flex",
                alignItems: "center",
                justifyContent: "center",
              }}
            >
              <PiggyBank size={17} />
            </span>
          </div>
          <div className="tabular-nums" style={{ fontSize: "1.65rem", fontWeight: 800 }}>
            {formatZeroMoney(activeCurrency)}
          </div>
          <span style={{ fontSize: "0.78rem", color: "var(--text-secondary)" }}>
            0 active goals · Stage 6
          </span>
        </div>
      </section>

      {/* Row 3: Professional Advanced Financial Calculator Suite */}
      <AdvancedCalculatorSuite currencyCode={activeCurrency} />

      {/* Row 4: Recent Transactions */}
      <section className="card card-glass" style={{ padding: 24, display: "flex", flexDirection: "column", gap: 16 }}>
        <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", flexWrap: "wrap", gap: 10 }}>
          <div>
            <h2 style={{ margin: 0, fontSize: "1.08rem", fontWeight: 700 }}>Recent Transactions</h2>
            <div style={{ fontSize: "0.8rem", color: "var(--text-secondary)", marginTop: 3 }}>
              {activeProfile?.name ?? "Personal Finance"} ({activeCurrency})
            </div>
          </div>
          <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
            <span className="badge">0 Entries</span>
            <Link
              href="/finance"
              className="btn btn-secondary"
              style={{ borderRadius: 999, padding: "8px 16px", fontSize: "0.82rem" }}
            >
              Open Finance →
            </Link>
          </div>
        </div>

        <div
          className="card-elevated"
          style={{
            display: "flex",
            flexDirection: "column",
            alignItems: "center",
            justifyContent: "center",
            textAlign: "center",
            gap: 8,
            padding: "26px 18px",
            borderStyle: "dashed",
          }}
        >
          <ReceiptText size={22} color="#7C3AED" />
          <div style={{ fontWeight: 600, fontSize: "0.94rem" }}>No transactions yet</div>
          <div style={{ fontSize: "0.82rem", color: "var(--text-secondary)", maxWidth: 360 }}>
            Manual income, expense, and transfer records unlock in Stage 3.
          </div>
        </div>
      </section>
    </div>
  );
}
