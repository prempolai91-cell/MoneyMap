"use client";

import React, { useMemo, useState } from "react";
import {
  Briefcase,
  Calculator,
  Coins,
  CreditCard,
  FileSpreadsheet,
  Landmark,
  Layers,
  Lock,
  PiggyBank,
  ShieldCheck,
  TrendingUp,
  Trophy,
} from "lucide-react";

type CalcTab = "savings" | "emi" | "emergency" | "margin";

interface ServiceItem {
  id: string;
  title: string;
  desc: string;
  tag: string;
  auroraClass: string;
  badgeClass: string;
  iconColor: string;
  icon: typeof Landmark;
  renderVisual: () => React.ReactNode;
}

const SERVICES: ServiceItem[] = [
  {
    id: "dual-ledger",
    title: "Dual-Ledger Accounting",
    desc: "Strictly separated Personal and Business environments with double-entry readiness.",
    tag: "Core Ledger",
    auroraClass: "card-aurora-violet",
    badgeClass: "badge-purple",
    iconColor: "#7C3AED",
    icon: Layers,
    renderVisual: () => (
      <div className="service-float-stage">
        <div
          className="float-slow"
          style={{
            padding: "6px 10px",
            borderRadius: 10,
            background: "rgba(139, 92, 246, 0.14)",
            border: "1px solid rgba(139, 92, 246, 0.3)",
            fontSize: "0.72rem",
            fontWeight: 700,
            color: "#6D28D9",
          }}
        >
          Personal
        </div>
        <span style={{ fontSize: "0.72rem", color: "#94A3B8", fontWeight: 700 }}>≠</span>
        <div
          className="float-reverse"
          style={{
            padding: "6px 10px",
            borderRadius: 10,
            background: "rgba(16, 185, 129, 0.14)",
            border: "1px solid rgba(16, 185, 129, 0.3)",
            fontSize: "0.72rem",
            fontWeight: 700,
            color: "#047857",
          }}
        >
          Business
        </div>
      </div>
    ),
  },
  {
    id: "multi-currency",
    title: "Multi-Currency Engine",
    desc: "INR ₹ default with USD, EUR, GBP, AED, JPY and auditable exchange-rate history.",
    tag: "ISO 4217",
    auroraClass: "card-aurora-cyan",
    badgeClass: "badge-cyan",
    iconColor: "#0891B2",
    icon: Coins,
    renderVisual: () => (
      <div className="service-float-stage" style={{ justifyContent: "space-around" }}>
        {[
          { sym: "₹", bg: "#ECFDF5", color: "#059669", cls: "float-slow" },
          { sym: "$", bg: "#ECFEFF", color: "#0891B2", cls: "float-reverse" },
          { sym: "€", bg: "#F5F3FF", color: "#7C3AED", cls: "float-medium" },
          { sym: "£", bg: "#FFFBEB", color: "#D97706", cls: "float-slow" },
        ].map((c) => (
          <span
            key={c.sym}
            className={c.cls}
            style={{
              width: 34,
              height: 34,
              borderRadius: "50%",
              background: c.bg,
              color: c.color,
              border: "1px solid rgba(15, 23, 42, 0.08)",
              boxShadow: "0 6px 14px rgba(15, 23, 42, 0.08)",
              display: "inline-flex",
              alignItems: "center",
              justifyContent: "center",
              fontWeight: 800,
              fontSize: "0.9rem",
            }}
          >
            {c.sym}
          </span>
        ))}
      </div>
    ),
  },
  {
    id: "net-worth",
    title: "Net Worth & Assets",
    desc: "Track cash, banks, fixed deposits, stocks, mutual funds, gold, and property.",
    tag: "Wealth",
    auroraClass: "card-aurora-amber",
    badgeClass: "badge-amber",
    iconColor: "#D97706",
    icon: Landmark,
    renderVisual: () => (
      <div className="service-float-stage">
        <div style={{ display: "flex", alignItems: "flex-end", gap: 6, height: 42 }}>
          {[18, 28, 24, 38].map((h, i) => (
            <span
              key={i}
              className={i % 2 === 0 ? "float-slow" : "float-reverse"}
              style={{
                width: 11,
                height: h,
                borderRadius: 4,
                background: i === 3 ? "linear-gradient(180deg, #F59E0B, #10B981)" : "#FDE68A",
              }}
            />
          ))}
        </div>
        <span
          className="float-medium"
          style={{
            padding: "5px 10px",
            borderRadius: 999,
            background: "#FFFBEB",
            border: "1px solid rgba(245, 158, 11, 0.35)",
            fontSize: "0.7rem",
            fontWeight: 700,
            color: "#B45309",
          }}
        >
          Assets − Debt
        </span>
      </div>
    ),
  },
  {
    id: "debt-emi",
    title: "Debt & EMI Management",
    desc: "Monitor personal, home, vehicle, education, and business loans with interest rates.",
    tag: "Liabilities",
    auroraClass: "card-aurora-emerald",
    badgeClass: "badge-emerald",
    iconColor: "#059669",
    icon: CreditCard,
    renderVisual: () => (
      <div className="service-float-stage">
        <div style={{ display: "flex", flexDirection: "column", gap: 4, flex: 1, marginRight: 10 }}>
          <span style={{ fontSize: "0.68rem", fontWeight: 700, color: "#047857" }}>
            EMI Paydown Tracker
          </span>
          <div className="progress-track" style={{ height: 7 }}>
            <div className="progress-fill-emerald" style={{ width: "68%" }} />
          </div>
        </div>
        <span
          className="float-slow"
          style={{
            padding: "5px 9px",
            borderRadius: 8,
            background: "#ECFDF5",
            border: "1px solid rgba(16, 185, 129, 0.3)",
            fontSize: "0.7rem",
            fontWeight: 700,
            color: "#059669",
          }}
        >
          EMI Plan
        </span>
      </div>
    ),
  },
  {
    id: "scoring",
    title: "0–100 Scoring Engine",
    desc: "Transparent PFS & BFS scores evaluated across a rolling 90-day window.",
    tag: "Zero AI",
    auroraClass: "card-aurora-emerald",
    badgeClass: "badge-emerald",
    iconColor: "#059669",
    icon: TrendingUp,
    renderVisual: () => (
      <div className="service-float-stage">
        <div
          className="float-slow"
          style={{
            width: 46,
            height: 46,
            borderRadius: "50%",
            border: "4px solid #10B981",
            background: "#FFFFFF",
            display: "flex",
            alignItems: "center",
            justifyContent: "center",
            fontSize: "0.68rem",
            fontWeight: 800,
            color: "#0F172A",
          }}
        >
          0–100
        </div>
        <span
          className="float-reverse"
          style={{
            padding: "5px 10px",
            borderRadius: 999,
            background: "#ECFDF5",
            border: "1px solid rgba(16, 185, 129, 0.3)",
            fontSize: "0.7rem",
            fontWeight: 700,
            color: "#047857",
          }}
        >
          90-Day Rules
        </span>
      </div>
    ),
  },
  {
    id: "budgets",
    title: "Budgets & Transfer Rules",
    desc: "Category caps and internal transfers excluded from income/expense totals.",
    tag: "Discipline",
    auroraClass: "card-aurora-cyan",
    badgeClass: "badge-cyan",
    iconColor: "#0891B2",
    icon: PiggyBank,
    renderVisual: () => (
      <div className="service-float-stage">
        <span
          className="float-medium"
          style={{
            padding: "5px 9px",
            borderRadius: 8,
            background: "#ECFEFF",
            border: "1px solid rgba(6, 182, 212, 0.3)",
            fontSize: "0.69rem",
            fontWeight: 700,
            color: "#0E7490",
          }}
        >
          Transfer ≠ Income
        </span>
        <span
          className="float-slow"
          style={{
            width: 30,
            height: 30,
            borderRadius: 9,
            background: "#FFFFFF",
            border: "1px solid #E2E8F0",
            display: "inline-flex",
            alignItems: "center",
            justifyContent: "center",
            color: "#0891B2",
          }}
        >
          <PiggyBank size={16} />
        </span>
      </div>
    ),
  },
  {
    id: "reports",
    title: "Reports & PDF/CSV Export",
    desc: "Daily, weekly, monthly, yearly, and custom-range exports from real records.",
    tag: "Analytics",
    auroraClass: "card-aurora-violet",
    badgeClass: "badge-purple",
    iconColor: "#7C3AED",
    icon: FileSpreadsheet,
    renderVisual: () => (
      <div className="service-float-stage">
        <div style={{ display: "flex", gap: 8 }}>
          <span
            className="float-slow"
            style={{
              padding: "6px 10px",
              borderRadius: 8,
              background: "#F5F3FF",
              border: "1px solid rgba(139, 92, 246, 0.3)",
              fontSize: "0.7rem",
              fontWeight: 800,
              color: "#6D28D9",
            }}
          >
            PDF
          </span>
          <span
            className="float-reverse"
            style={{
              padding: "6px 10px",
              borderRadius: 8,
              background: "#ECFDF5",
              border: "1px solid rgba(16, 185, 129, 0.3)",
              fontSize: "0.7rem",
              fontWeight: 800,
              color: "#047857",
            }}
          >
            CSV
          </span>
        </div>
        <span style={{ fontSize: "0.7rem", color: "#64748B", fontWeight: 600 }}>Real Ledger</span>
      </div>
    ),
  },
  {
    id: "challenges",
    title: "Privacy-First Challenges",
    desc: "Opt-in discipline challenges and achievement badges without exposing balances.",
    tag: "Community",
    auroraClass: "card-aurora-amber",
    badgeClass: "badge-amber",
    iconColor: "#D97706",
    icon: Trophy,
    renderVisual: () => (
      <div className="service-float-stage">
        <span
          className="float-slow"
          style={{
            padding: "5px 10px",
            borderRadius: 999,
            background: "#FFFBEB",
            border: "1px solid rgba(245, 158, 11, 0.32)",
            fontSize: "0.7rem",
            fontWeight: 700,
            color: "#B45309",
            display: "inline-flex",
            alignItems: "center",
            gap: 5,
          }}
        >
          <Trophy size={12} /> Habit Badges
        </span>
        <span
          className="float-reverse"
          style={{
            width: 30,
            height: 30,
            borderRadius: "50%",
            background: "#ECFDF5",
            border: "1px solid rgba(16, 185, 129, 0.3)",
            color: "#059669",
            display: "inline-flex",
            alignItems: "center",
            justifyContent: "center",
          }}
        >
          <Lock size={14} />
        </span>
      </div>
    ),
  },
];

function formatMoney(amount: number, currencyCode: string): string {
  const safe = Number.isFinite(amount) ? amount : 0;
  const code = currencyCode.toUpperCase();
  const locale = code === "INR" ? "en-IN" : "en-US";
  const digits = code === "JPY" ? 0 : 2;
  return new Intl.NumberFormat(locale, {
    style: "currency",
    currency: code,
    minimumFractionDigits: digits,
    maximumFractionDigits: digits,
  }).format(safe);
}

export function FinancialServicesSection({
  currencyCode = "INR",
  showCatalog = true,
  showCalculators = true,
}: {
  currencyCode?: string;
  showCatalog?: boolean;
  showCalculators?: boolean;
}) {
  const [calcTab, setCalcTab] = useState<CalcTab>("savings");

  const [goalTarget, setGoalTarget] = useState("100000");
  const [goalCurrent, setGoalCurrent] = useState("15000");
  const [goalMonths, setGoalMonths] = useState("12");

  const [loanPrincipal, setLoanPrincipal] = useState("500000");
  const [annualRate, setAnnualRate] = useState("9.5");
  const [tenureMonths, setTenureMonths] = useState("36");

  const [monthlyEssentials, setMonthlyEssentials] = useState("35000");
  const [coverMonths, setCoverMonths] = useState("6");

  const [bizRevenue, setBizRevenue] = useState("250000");
  const [bizCosts, setBizCosts] = useState("165000");

  const savingsResult = useMemo(() => {
    const target = Math.max(0, Number.parseFloat(goalTarget) || 0);
    const current = Math.max(0, Number.parseFloat(goalCurrent) || 0);
    const months = Math.max(1, Math.round(Number.parseFloat(goalMonths) || 1));
    const remaining = Math.max(0, target - current);
    const monthlyRequired = remaining / months;
    const progressPct = target > 0 ? Math.min(100, (current / target) * 100) : 0;
    return { remaining, monthlyRequired, progressPct, months };
  }, [goalTarget, goalCurrent, goalMonths]);

  const emiResult = useMemo(() => {
    const p = Math.max(0, Number.parseFloat(loanPrincipal) || 0);
    const annual = Math.max(0, Number.parseFloat(annualRate) || 0);
    const n = Math.max(1, Math.round(Number.parseFloat(tenureMonths) || 1));
    const r = annual / 12 / 100;
    let emi = 0;
    if (r === 0) {
      emi = p / n;
    } else {
      const factor = Math.pow(1 + r, n);
      emi = (p * r * factor) / (factor - 1);
    }
    const totalPayable = emi * n;
    const totalInterest = Math.max(0, totalPayable - p);
    return { emi, totalPayable, totalInterest };
  }, [loanPrincipal, annualRate, tenureMonths]);

  const emergencyResult = useMemo(() => {
    const monthly = Math.max(0, Number.parseFloat(monthlyEssentials) || 0);
    const months = Math.max(1, Math.round(Number.parseFloat(coverMonths) || 1));
    return { targetFund: monthly * months, months };
  }, [monthlyEssentials, coverMonths]);

  const marginResult = useMemo(() => {
    const rev = Math.max(0, Number.parseFloat(bizRevenue) || 0);
    const cost = Math.max(0, Number.parseFloat(bizCosts) || 0);
    const netProfit = rev - cost;
    const marginPct = rev > 0 ? (netProfit / rev) * 100 : 0;
    return { netProfit, marginPct };
  }, [bizRevenue, bizCosts]);

  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 22 }}>
      {showCatalog && (
        <section style={{ display: "flex", flexDirection: "column", gap: 14 }}>
          <div
            style={{
              display: "flex",
              alignItems: "center",
              justifyContent: "space-between",
              flexWrap: "wrap",
              gap: 8,
            }}
          >
            <div>
              <h2 style={{ margin: 0, fontSize: "1.22rem", fontWeight: 700 }}>
                MoneyMap Financial Services
              </h2>
              <div style={{ fontSize: "0.82rem", color: "var(--text-secondary)", marginTop: 2 }}>
                Complete personal &amp; business toolkit powered by transparent rules
              </div>
            </div>
            <span className="badge badge-cyan">
              <ShieldCheck size={13} /> 8 Integrated Services
            </span>
          </div>

          <div className="grid-4-compact">
            {SERVICES.map((svc) => {
              const Icon = svc.icon;
              return (
                <div
                  key={svc.id}
                  className={`card ${svc.auroraClass}`}
                  style={{ padding: 16, display: "flex", flexDirection: "column", justifyContent: "space-between", gap: 12 }}
                >
                  <div style={{ display: "flex", flexDirection: "column", gap: 10 }}>
                    <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", gap: 8 }}>
                      <div
                        style={{
                          width: 36,
                          height: 36,
                          borderRadius: 10,
                          background: "#FFFFFF",
                          border: "1px solid var(--border-color)",
                          color: svc.iconColor,
                          display: "flex",
                          alignItems: "center",
                          justifyContent: "center",
                        }}
                      >
                        <Icon size={18} />
                      </div>
                      <span className={`badge ${svc.badgeClass}`} style={{ fontSize: "0.68rem" }}>
                        {svc.tag}
                      </span>
                    </div>

                    {svc.renderVisual()}

                    <div style={{ fontWeight: 700, fontSize: "0.95rem" }}>{svc.title}</div>
                    <p style={{ margin: 0, fontSize: "0.79rem", color: "var(--text-secondary)", lineHeight: 1.5 }}>
                      {svc.desc}
                    </p>
                  </div>
                </div>
              );
            })}
          </div>
        </section>
      )}

      {showCalculators && (
        <section
          className="card card-aurora-cyan"
          style={{
            padding: 24,
            display: "flex",
            flexDirection: "column",
            justifyContent: "space-between",
            gap: 18,
            height: "100%",
          }}
        >
          <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", flexWrap: "wrap", gap: 10 }}>
            <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
              <div
                style={{
                  width: 38,
                  height: 38,
                  borderRadius: 11,
                  background: "var(--accent-cyan-soft)",
                  color: "#0891B2",
                  display: "flex",
                  alignItems: "center",
                  justifyContent: "center",
                }}
              >
                <Calculator size={19} />
              </div>
              <div>
                <h2 style={{ margin: 0, fontSize: "1.08rem", fontWeight: 700 }}>
                  Financial Planning Calculators
                </h2>
                <div style={{ fontSize: "0.78rem", color: "var(--text-secondary)", marginTop: 2 }}>
                  Transparent formula tools ({currencyCode})
                </div>
              </div>
            </div>
            <span className="badge badge-emerald">Formula-Based</span>
          </div>

          <div
            className="pill-scroll"
            style={{
              padding: 4,
              borderRadius: 12,
              background: "var(--bg-elevated)",
              border: "1px solid var(--border-color)",
            }}
          >
            {(
              [
                { id: "savings", label: "Savings Goal" },
                { id: "emi", label: "EMI Planner" },
                { id: "emergency", label: "Emergency Fund" },
                { id: "margin", label: "Business Margin" },
              ] as const
            ).map((item) => (
              <button
                key={item.id}
                type="button"
                onClick={() => setCalcTab(item.id)}
                className={`segmented-tab ${calcTab === item.id ? "segmented-tab-active" : ""}`}
                style={{ padding: "8px 14px", fontSize: "0.82rem", flexShrink: 0 }}
              >
                {item.label}
              </button>
            ))}
          </div>

          {calcTab === "savings" && (
            <div style={{ display: "flex", flexDirection: "column", gap: 14 }}>
              <div className="grid-3" style={{ gap: 10 }}>
                <div className="field">
                  <label className="field-label" htmlFor="calc-goal-target">Target ({currencyCode})</label>
                  <input id="calc-goal-target" type="number" min="0" className="input" value={goalTarget} onChange={(e) => setGoalTarget(e.target.value)} />
                </div>
                <div className="field">
                  <label className="field-label" htmlFor="calc-goal-current">Saved ({currencyCode})</label>
                  <input id="calc-goal-current" type="number" min="0" className="input" value={goalCurrent} onChange={(e) => setGoalCurrent(e.target.value)} />
                </div>
                <div className="field">
                  <label className="field-label" htmlFor="calc-goal-months">Months</label>
                  <input id="calc-goal-months" type="number" min="1" className="input" value={goalMonths} onChange={(e) => setGoalMonths(e.target.value)} />
                </div>
              </div>

              <div className="card-elevated" style={{ padding: 14, display: "flex", flexDirection: "column", justifyContent: "space-between", gap: 8 }}>
                <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", gap: 8 }}>
                  <span style={{ fontSize: "0.82rem", color: "var(--text-secondary)" }}>Required Monthly Savings</span>
                  <strong className="tabular-nums" style={{ fontSize: "1.25rem", color: "#059669" }}>
                    {formatMoney(savingsResult.monthlyRequired, currencyCode)} / mo
                  </strong>
                </div>
                <div className="progress-track">
                  <div className="progress-fill-emerald" style={{ width: `${savingsResult.progressPct}%` }} />
                </div>
                <div style={{ fontSize: "0.75rem", color: "var(--text-secondary)" }}>
                  Formula: (Target − Saved) ÷ Months · Progress: {savingsResult.progressPct.toFixed(1)}% · Remaining:{" "}
                  {formatMoney(savingsResult.remaining, currencyCode)}
                </div>
              </div>
            </div>
          )}

          {calcTab === "emi" && (
            <div style={{ display: "flex", flexDirection: "column", gap: 14 }}>
              <div className="grid-3" style={{ gap: 10 }}>
                <div className="field">
                  <label className="field-label" htmlFor="calc-emi-principal">Loan Amount ({currencyCode})</label>
                  <input id="calc-emi-principal" type="number" min="0" className="input" value={loanPrincipal} onChange={(e) => setLoanPrincipal(e.target.value)} />
                </div>
                <div className="field">
                  <label className="field-label" htmlFor="calc-emi-rate">Rate (% p.a.)</label>
                  <input id="calc-emi-rate" type="number" step="0.1" min="0" className="input" value={annualRate} onChange={(e) => setAnnualRate(e.target.value)} />
                </div>
                <div className="field">
                  <label className="field-label" htmlFor="calc-emi-months">Tenure (Months)</label>
                  <input id="calc-emi-months" type="number" min="1" className="input" value={tenureMonths} onChange={(e) => setTenureMonths(e.target.value)} />
                </div>
              </div>

              <div className="card-elevated" style={{ padding: 14, display: "flex", flexDirection: "column", justifyContent: "space-between", gap: 8 }}>
                <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", gap: 8 }}>
                  <span style={{ fontSize: "0.82rem", color: "var(--text-secondary)" }}>Estimated Monthly EMI</span>
                  <strong className="tabular-nums" style={{ fontSize: "1.25rem", color: "#0891B2" }}>
                    {formatMoney(emiResult.emi, currencyCode)} / mo
                  </strong>
                </div>
                <div style={{ fontSize: "0.8rem", color: "var(--text-secondary)" }}>
                  Total Interest: <strong style={{ color: "#B45309" }}>{formatMoney(emiResult.totalInterest, currencyCode)}</strong> · Total
                  Repayment: <strong>{formatMoney(emiResult.totalPayable, currencyCode)}</strong>
                </div>
                <div style={{ fontSize: "0.73rem", color: "var(--text-secondary)" }}>
                  Formula: P × r × (1 + r)^n ÷ ((1 + r)^n − 1)
                </div>
              </div>
            </div>
          )}

          {calcTab === "emergency" && (
            <div style={{ display: "flex", flexDirection: "column", gap: 14 }}>
              <div className="grid-2-compact" style={{ gap: 10 }}>
                <div className="field">
                  <label className="field-label" htmlFor="calc-em-monthly">Monthly Essentials ({currencyCode})</label>
                  <input id="calc-em-monthly" type="number" min="0" className="input" value={monthlyEssentials} onChange={(e) => setMonthlyEssentials(e.target.value)} />
                </div>
                <div className="field">
                  <label className="field-label" htmlFor="calc-em-months">Coverage (Months)</label>
                  <input id="calc-em-months" type="number" min="1" className="input" value={coverMonths} onChange={(e) => setCoverMonths(e.target.value)} />
                </div>
              </div>

              <div className="card-elevated" style={{ padding: 14, display: "flex", flexDirection: "column", justifyContent: "space-between", gap: 8 }}>
                <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", gap: 8 }}>
                  <span style={{ fontSize: "0.82rem", color: "var(--text-secondary)" }}>Recommended Reserve</span>
                  <strong className="tabular-nums" style={{ fontSize: "1.25rem", color: "#B45309" }}>
                    {formatMoney(emergencyResult.targetFund, currencyCode)}
                  </strong>
                </div>
                <div style={{ fontSize: "0.76rem", color: "var(--text-secondary)" }}>
                  Formula: Monthly Essentials × {emergencyResult.months} Months
                </div>
              </div>
            </div>
          )}

          {calcTab === "margin" && (
            <div style={{ display: "flex", flexDirection: "column", gap: 14 }}>
              <div className="grid-2-compact" style={{ gap: 10 }}>
                <div className="field">
                  <label className="field-label" htmlFor="calc-biz-rev">Revenue ({currencyCode})</label>
                  <input id="calc-biz-rev" type="number" min="0" className="input" value={bizRevenue} onChange={(e) => setBizRevenue(e.target.value)} />
                </div>
                <div className="field">
                  <label className="field-label" htmlFor="calc-biz-cost">Operating Costs ({currencyCode})</label>
                  <input id="calc-biz-cost" type="number" min="0" className="input" value={bizCosts} onChange={(e) => setBizCosts(e.target.value)} />
                </div>
              </div>

              <div className="card-elevated" style={{ padding: 14, display: "flex", flexDirection: "column", justifyContent: "space-between", gap: 8 }}>
                <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", gap: 8 }}>
                  <span style={{ fontSize: "0.82rem", color: "var(--text-secondary)", display: "inline-flex", alignItems: "center", gap: 6 }}>
                    <Briefcase size={14} color="#059669" /> Net Profit &amp; Margin
                  </span>
                  <strong
                    className="tabular-nums"
                    style={{
                      fontSize: "1.2rem",
                      color: marginResult.netProfit >= 0 ? "#059669" : "#DC2626",
                    }}
                  >
                    {formatMoney(marginResult.netProfit, currencyCode)} ({marginResult.marginPct.toFixed(1)}%)
                  </strong>
                </div>
                <div style={{ fontSize: "0.76rem", color: "var(--text-secondary)" }}>
                  Formula: (Revenue − Operating Costs) ÷ Revenue × 100
                </div>
              </div>
            </div>
          )}
        </section>
      )}
    </div>
  );
}
