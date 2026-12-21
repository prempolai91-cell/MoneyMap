"use client";

import { Suspense, useEffect, useState } from "react";
import { useSearchParams } from "next/navigation";
import {
  Award,
  Briefcase,
  CalendarRange,
  CheckCircle2,
  Download,
  Flame,
  Info,
  PiggyBank,
  ShieldCheck,
  Sparkles,
  Target,
  TrendingDown,
  TrendingUp,
  Trophy,
} from "lucide-react";
import {
  Area,
  AreaChart,
  Bar,
  BarChart,
  CartesianGrid,
  Cell,
  Pie,
  PieChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts";

import { useAuth } from "@/context/AuthContext";
import { formatZeroMoney } from "@/lib/format";
import type { ProfileType } from "@/types/api";

type GrowthView = "goals" | "analytics";
type TimeRange = "Daily" | "Weekly" | "Monthly" | "Yearly" | "Custom";

const EMPTY_SERIES: Array<{ period: string; value: number }> = [];
const EMPTY_DONUT = [{ name: "No Data", value: 1 }];

const PERSONAL_COMPONENTS = [
  { name: "Savings Behavior", weight: "25%", tone: "emerald" as const },
  { name: "Expense Management", weight: "20%", tone: "purple" as const },
  { name: "Debt Management", weight: "20%", tone: "purple" as const },
  { name: "Financial Consistency", weight: "15%", tone: "emerald" as const },
  { name: "Goal Achievement", weight: "10%", tone: "purple" as const },
  { name: "Asset Growth", weight: "10%", tone: "emerald" as const },
];

const BUSINESS_COMPONENTS = [
  { name: "Profitability", weight: "25%", tone: "emerald" as const },
  { name: "Cash Flow", weight: "20%", tone: "emerald" as const },
  { name: "Expense Control", weight: "15%", tone: "purple" as const },
  { name: "Debt Management", weight: "15%", tone: "purple" as const },
  { name: "Financial Consistency", weight: "15%", tone: "emerald" as const },
  { name: "Business Goals", weight: "10%", tone: "purple" as const },
];

const RANKS = [
  { name: "Beginner", range: "0–20" },
  { name: "Learner", range: "21–40" },
  { name: "Builder", range: "41–60" },
  { name: "Achiever", range: "61–80" },
  { name: "Master", range: "81–100" },
];

const ACHIEVEMENTS = [
  { title: "First Savings", icon: PiggyBank, color: "#42D69A" },
  { title: "First Financial Record", icon: CheckCircle2, color: "#9878FF" },
  { title: "7-Day Discipline", icon: ShieldCheck, color: "#9878FF" },
  { title: "30-Day Discipline", icon: Flame, color: "#42D69A" },
  { title: "Goal Achiever", icon: Target, color: "#42D69A" },
  { title: "Savings Streak", icon: Sparkles, color: "#9878FF" },
  { title: "Financial Growth", icon: Trophy, color: "#42D69A" },
  { title: "Debt Reduction", icon: TrendingDown, color: "#9878FF" },
  { title: "Business Growth", icon: Briefcase, color: "#42D69A" },
];

function GrowthContent() {
  const { activeProfile, activeProfileType, setActiveProfileType } = useAuth();
  const searchParams = useSearchParams();

  const [view, setView] = useState<GrowthView>("goals");
  const [timeRange, setTimeRange] = useState<TimeRange>("Monthly");
  const [selectedScoreTab, setSelectedScoreTab] = useState<ProfileType>(activeProfileType);

  useEffect(() => {
    const tabParam = searchParams.get("tab");
    if (tabParam === "analytics") setView("analytics");
    if (tabParam === "goals") setView("goals");
  }, [searchParams]);

  const handleSelectScore = (type: ProfileType) => {
    setSelectedScoreTab(type);
    setActiveProfileType(type);
  };

  const currency = activeProfile?.base_currency ?? "INR";
  const components =
    selectedScoreTab === "business" ? BUSINESS_COMPONENTS : PERSONAL_COMPONENTS;

  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
      {/* Top Sub-Navigation */}
      <div className="segmented-tabs" role="tablist" aria-label="Growth views">
        <button
          type="button"
          role="tab"
          aria-selected={view === "goals"}
          onClick={() => setView("goals")}
          className={`segmented-tab ${view === "goals" ? "segmented-tab-active" : ""}`}
        >
          Goals &amp; Growth
        </button>
        <button
          type="button"
          role="tab"
          aria-selected={view === "analytics"}
          onClick={() => setView("analytics")}
          className={`segmented-tab ${view === "analytics" ? "segmented-tab-active" : ""}`}
        >
          Financial Analytics
        </button>
      </div>

      {view === "analytics" ? (
        <>
          <section className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 14 }}>
            <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", flexWrap: "wrap", gap: 10 }}>
              <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
                <CalendarRange size={18} color="#9878FF" />
                <h1 style={{ margin: 0, fontSize: "1.12rem", fontWeight: 700 }}>
                  Financial Analytics &amp; Reports
                </h1>
              </div>
              <div style={{ display: "flex", gap: 8 }}>
                <span className="badge">
                  <Download size={12} /> PDF (Stage 7)
                </span>
                <span className="badge">
                  <Download size={12} /> CSV (Stage 7)
                </span>
              </div>
            </div>

            <div className="pill-scroll">
              {(["Daily", "Weekly", "Monthly", "Yearly", "Custom"] as const).map((r) => (
                <button
                  key={r}
                  type="button"
                  onClick={() => setTimeRange(r)}
                  className={`badge ${timeRange === r ? "badge-purple" : ""}`}
                  style={{ cursor: "pointer", padding: "7px 12px", flexShrink: 0 }}
                >
                  {r}
                </button>
              ))}
            </div>

            <div className="grid-4-compact">
              <div className="card-elevated" style={{ padding: 14 }}>
                <div style={{ fontSize: "0.74rem", color: "var(--text-secondary)" }}>Savings Rate ({timeRange})</div>
                <div className="tabular-nums" style={{ fontSize: "1.3rem", fontWeight: 800, marginTop: 6, color: "#059669" }}>
                  0.0%
                </div>
                <div style={{ fontSize: "0.7rem", color: "var(--text-secondary)", marginTop: 4 }}>0 records</div>
              </div>

              <div className="card-elevated" style={{ padding: 14 }}>
                <div style={{ fontSize: "0.74rem", color: "var(--text-secondary)" }}>Net Cash Flow</div>
                <div className="tabular-nums" style={{ fontSize: "1.3rem", fontWeight: 800, marginTop: 6 }}>
                  {formatZeroMoney(currency)}
                </div>
                <div style={{ fontSize: "0.7rem", color: "var(--text-secondary)", marginTop: 4 }}>Transfers excluded</div>
              </div>

              <div className="card-elevated" style={{ padding: 14 }}>
                <div style={{ fontSize: "0.74rem", color: "var(--text-secondary)" }}>Net Profit / Surplus</div>
                <div className="tabular-nums" style={{ fontSize: "1.3rem", fontWeight: 800, marginTop: 6, color: "#6D28D9" }}>
                  {formatZeroMoney(currency)}
                </div>
                <div style={{ fontSize: "0.7rem", color: "var(--text-secondary)", marginTop: 4 }}>Stage 4 calculation</div>
              </div>

              <div className="card-elevated" style={{ padding: 14 }}>
                <div style={{ fontSize: "0.74rem", color: "var(--text-secondary)" }}>Debt-to-Asset Ratio</div>
                <div className="tabular-nums" style={{ fontSize: "1.3rem", fontWeight: 800, marginTop: 6 }}>
                  0.0%
                </div>
                <div style={{ fontSize: "0.7rem", color: "var(--text-secondary)", marginTop: 4 }}>No liabilities</div>
              </div>
            </div>
          </section>

          <section className="grid-2">
            <div className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 12 }}>
              <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between" }}>
                <h2 style={{ margin: 0, fontSize: "1.02rem" }}>Expense Distribution</h2>
                <span className="badge badge-purple">{timeRange}</span>
              </div>
              <div style={{ position: "relative", width: "100%", height: 205 }}>
                <ResponsiveContainer width="100%" height="100%">
                  <PieChart>
                    <Pie data={EMPTY_DONUT} dataKey="value" innerRadius={56} outerRadius={80} stroke="none">
                      <Cell fill="rgba(152, 120, 255, 0.18)" />
                    </Pie>
                  </PieChart>
                </ResponsiveContainer>
                <div
                  style={{
                    position: "absolute",
                    inset: 0,
                    display: "flex",
                    flexDirection: "column",
                    alignItems: "center",
                    justifyContent: "center",
                    pointerEvents: "none",
                    textAlign: "center",
                    padding: 16,
                  }}
                >
                  <strong className="tabular-nums" style={{ fontSize: "1.05rem" }}>
                    {formatZeroMoney(currency)}
                  </strong>
                  <span style={{ fontSize: "0.74rem", color: "var(--text-secondary)", marginTop: 4 }}>
                    No expense categories yet
                  </span>
                </div>
              </div>
            </div>

            <div className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 12 }}>
              <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between" }}>
                <h2 style={{ margin: 0, fontSize: "1.02rem" }}>Monthly Income vs Expense</h2>
                <span className="badge badge-emerald">{timeRange}</span>
              </div>
              <div style={{ position: "relative", width: "100%", height: 205 }}>
                <ResponsiveContainer width="100%" height="100%">
                  <BarChart data={EMPTY_SERIES}>
                    <CartesianGrid stroke="#E2E8F0" strokeDasharray="3 3" />
                    <XAxis dataKey="period" stroke="#64748B" />
                    <YAxis stroke="#64748B" />
                    <Tooltip />
                    <Bar dataKey="value" fill="#42D69A" radius={[6, 6, 0, 0]} />
                  </BarChart>
                </ResponsiveContainer>
                <div
                  style={{
                    position: "absolute",
                    inset: 0,
                    display: "flex",
                    alignItems: "center",
                    justifyContent: "center",
                    textAlign: "center",
                    padding: 16,
                    color: "var(--text-secondary)",
                    fontSize: "0.84rem",
                    pointerEvents: "none",
                  }}
                >
                  Monthly comparison bars render from real stored transactions in Stage 7.
                </div>
              </div>
            </div>
          </section>

          <section className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 12 }}>
            <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between" }}>
              <h2 style={{ margin: 0, fontSize: "1.02rem" }}>Net Worth History (90-Day)</h2>
              <span className="badge badge-emerald">0 Snapshots</span>
            </div>
            <div style={{ position: "relative", width: "100%", height: 195 }}>
              <ResponsiveContainer width="100%" height="100%">
                <AreaChart data={EMPTY_SERIES}>
                  <defs>
                    <linearGradient id="nwGradient" x1="0" y1="0" x2="0" y2="1">
                      <stop offset="5%" stopColor="#42D69A" stopOpacity={0.45} />
                      <stop offset="95%" stopColor="#42D69A" stopOpacity={0} />
                    </linearGradient>
                  </defs>
                  <CartesianGrid stroke="#222D45" strokeDasharray="3 3" />
                  <XAxis dataKey="period" stroke="#929DB2" />
                  <YAxis stroke="#929DB2" />
                  <Tooltip />
                  <Area type="monotone" dataKey="value" stroke="#42D69A" fill="url(#nwGradient)" />
                </AreaChart>
              </ResponsiveContainer>
              <div
                style={{
                  position: "absolute",
                  inset: 0,
                  display: "flex",
                  alignItems: "center",
                  justifyContent: "center",
                  textAlign: "center",
                  padding: 16,
                  color: "var(--text-secondary)",
                  fontSize: "0.84rem",
                  pointerEvents: "none",
                }}
              >
                Real net worth trajectory renders here once Stage 3–4 records are stored.
              </div>
            </div>
          </section>
        </>
      ) : (
        <>
          {/* Dual Score Selector Cards */}
          <section className="grid-2-compact">
            <button
              type="button"
              onClick={() => handleSelectScore("personal")}
              className="card card-glass"
              style={{
                display: "flex",
                flexDirection: "column",
                justifyContent: "space-between",
                gap: 8,
                padding: "14px 16px",
                cursor: "pointer",
                textAlign: "left",
                borderColor:
                  selectedScoreTab === "personal"
                    ? "rgba(152, 120, 255, 0.75)"
                    : "var(--border-color)",
                boxShadow:
                  selectedScoreTab === "personal"
                    ? "0 0 22px rgba(152, 120, 255, 0.22)"
                    : "var(--shadow-card)",
              }}
            >
              <div style={{ fontSize: "0.84rem", fontWeight: 700, color: "var(--text-primary)" }}>
                Personal Score (PFS)
              </div>
              <div className="tabular-nums" style={{ fontSize: "1.45rem", fontWeight: 800, color: "#6D28D9" }}>
                — <span style={{ fontSize: "0.82rem", fontWeight: 500, color: "var(--text-secondary)" }}>/100</span>
              </div>
              <span className="badge badge-purple" style={{ alignSelf: "flex-start" }}>Provisional</span>
            </button>

            <button
              type="button"
              onClick={() => handleSelectScore("business")}
              className="card card-glass"
              style={{
                display: "flex",
                flexDirection: "column",
                justifyContent: "space-between",
                gap: 8,
                padding: "14px 16px",
                cursor: "pointer",
                textAlign: "left",
                borderColor:
                  selectedScoreTab === "business"
                    ? "rgba(16, 185, 129, 0.75)"
                    : "var(--border-color)",
                boxShadow:
                  selectedScoreTab === "business"
                    ? "0 0 22px rgba(16, 185, 129, 0.16)"
                    : "var(--shadow-card)",
              }}
            >
              <div style={{ fontSize: "0.84rem", fontWeight: 700, color: "var(--text-primary)" }}>
                Business Score (BFS)
              </div>
              <div className="tabular-nums" style={{ fontSize: "1.45rem", fontWeight: 800, color: "#059669" }}>
                — <span style={{ fontSize: "0.82rem", fontWeight: 500, color: "var(--text-secondary)" }}>/100</span>
              </div>
              <span className="badge badge-emerald" style={{ alignSelf: "flex-start" }}>Provisional</span>
            </button>
          </section>

          {/* Financial Discipline Stats + Score Explanation */}
          <section className="grid-4-compact">
            <div className="card card-glass" style={{ padding: 14 }}>
              <div style={{ fontSize: "0.74rem", color: "var(--text-secondary)" }}>Current Streak</div>
              <div className="tabular-nums" style={{ fontSize: "1.25rem", fontWeight: 800, marginTop: 4, color: "#059669" }}>
                0 Days
              </div>
            </div>
            <div className="card card-glass" style={{ padding: 14 }}>
              <div style={{ fontSize: "0.74rem", color: "var(--text-secondary)" }}>Longest Streak</div>
              <div className="tabular-nums" style={{ fontSize: "1.25rem", fontWeight: 800, marginTop: 4 }}>
                0 Days
              </div>
            </div>
            <div className="card card-glass" style={{ padding: 14 }}>
              <div style={{ fontSize: "0.74rem", color: "var(--text-secondary)" }}>90-Day Active Days</div>
              <div className="tabular-nums" style={{ fontSize: "1.25rem", fontWeight: 800, marginTop: 4, color: "#6D28D9" }}>
                0 / 90
              </div>
            </div>
            <div className="card card-glass" style={{ padding: 14 }}>
              <div style={{ fontSize: "0.74rem", color: "var(--text-secondary)" }}>Data Confidence</div>
              <div style={{ fontSize: "1.05rem", fontWeight: 800, marginTop: 6, color: "#475569" }}>
                Low (Provisional)
              </div>
            </div>
          </section>

          {/* Financial Levels Ladder */}
          <section className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 12 }}>
            <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", flexWrap: "wrap", gap: 8 }}>
              <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
                <TrendingUp size={17} color="#42D69A" />
                <h2 style={{ margin: 0, fontSize: "1rem" }}>Financial Levels</h2>
              </div>
              <span className="badge badge-purple">Independent Personal &amp; Business Ranks</span>
            </div>
            <div
              style={{
                display: "grid",
                gridTemplateColumns: "repeat(auto-fit, minmax(92px, 1fr))",
                gap: 8,
              }}
            >
              {RANKS.map((rank) => (
                <div
                  key={rank.name}
                  className="card-elevated"
                  style={{ padding: "10px 6px", textAlign: "center" }}
                >
                  <div style={{ fontSize: "0.76rem", fontWeight: 700 }}>{rank.name}</div>
                  <div className="tabular-nums" style={{ fontSize: "0.7rem", color: "var(--text-secondary)", marginTop: 3 }}>
                    {rank.range}
                  </div>
                </div>
              ))}
            </div>
          </section>

          {/* Score Breakdown + Deterministic Explanation */}
          <section className="grid-2">
            <div className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 12 }}>
              <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", flexWrap: "wrap", gap: 8 }}>
                <h2 style={{ margin: 0, fontSize: "1.02rem", fontWeight: 700 }}>
                  Score Breakdown ({selectedScoreTab === "business" ? "Business" : "Personal"})
                </h2>
                <span className="badge badge-purple">Stage 5 Engine</span>
              </div>

              <div style={{ display: "flex", flexDirection: "column", gap: 11 }}>
                {components.map((comp) => (
                  <div key={comp.name} style={{ display: "flex", flexDirection: "column", gap: 5 }}>
                    <div style={{ display: "flex", justifyContent: "space-between", fontSize: "0.83rem" }}>
                      <span style={{ fontWeight: 600 }}>
                        {comp.name}{" "}
                        <span style={{ color: "var(--text-secondary)", fontWeight: 400 }}>
                          ({comp.weight})
                        </span>
                      </span>
                      <span className="tabular-nums" style={{ color: "var(--text-secondary)", fontWeight: 600 }}>
                        0/100
                      </span>
                    </div>
                    <div className="progress-track">
                      <div
                        className={
                          comp.tone === "emerald" ? "progress-fill-emerald" : "progress-fill-purple"
                        }
                        style={{ width: "0%" }}
                      />
                    </div>
                  </div>
                ))}
              </div>
            </div>

            <div className="card card-glass" style={{ display: "flex", flexDirection: "column", justifyContent: "space-between", gap: 12 }}>
              <div>
                <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
                  <Info size={17} color="#9878FF" />
                  <h2 style={{ margin: 0, fontSize: "1.02rem" }}>Transparent Formula &amp; Reasons</h2>
                </div>
                <p style={{ margin: "10px 0 0", fontSize: "0.84rem", color: "var(--text-secondary)", lineHeight: 1.55 }}>
                  {selectedScoreTab === "business"
                    ? "BFS = (Profitability × 0.25) + (Cash Flow × 0.20) + (Expense Control × 0.15) + (Debt Management × 0.15) + (Consistency × 0.15) + (Business Goals × 0.10)"
                    : "PFS = (Savings × 0.25) + (Expense Management × 0.20) + (Debt Management × 0.20) + (Consistency × 0.15) + (Goals × 0.10) + (Asset Growth × 0.10)"}
                </p>
              </div>

              <div className="card-elevated" style={{ padding: 14, fontSize: "0.82rem", color: "var(--text-secondary)", lineHeight: 1.5 }}>
                <strong style={{ color: "var(--text-primary)" }}>Why score is Provisional:</strong> No
                financial records exist yet in the rolling 90-day window. Zero-income, zero-debt,
                and incomplete records are handled fairly without penalty.
              </div>
            </div>
          </section>

          {/* 0-100 Score Historical Trend */}
          <section className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 12 }}>
            <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between" }}>
              <h2 style={{ margin: 0, fontSize: "1.02rem" }}>0–100 Score Historical Trend</h2>
              <span className="badge badge-purple">Provisional</span>
            </div>
            <div style={{ position: "relative", width: "100%", height: 185 }}>
              <ResponsiveContainer width="100%" height="100%">
                <AreaChart data={EMPTY_SERIES}>
                  <defs>
                    <linearGradient id="scoreTrendGrad" x1="0" y1="0" x2="0" y2="1">
                      <stop offset="5%" stopColor="#9878FF" stopOpacity={0.45} />
                      <stop offset="95%" stopColor="#9878FF" stopOpacity={0} />
                    </linearGradient>
                  </defs>
                  <CartesianGrid stroke="#222D45" strokeDasharray="3 3" />
                  <XAxis dataKey="period" stroke="#929DB2" />
                  <YAxis domain={[0, 100]} stroke="#929DB2" />
                  <Tooltip />
                  <Area type="monotone" dataKey="value" stroke="#9878FF" fill="url(#scoreTrendGrad)" />
                </AreaChart>
              </ResponsiveContainer>
              <div
                style={{
                  position: "absolute",
                  inset: 0,
                  display: "flex",
                  alignItems: "center",
                  justifyContent: "center",
                  textAlign: "center",
                  padding: 16,
                  color: "var(--text-secondary)",
                  fontSize: "0.84rem",
                  pointerEvents: "none",
                }}
              >
                Monthly score snapshots begin once Stage 5 records exist.
              </div>
            </div>
          </section>

          {/* Financial Goals & Full 9-Achievement Grid */}
          <section className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 12 }}>
            <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between" }}>
              <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
                <Target size={18} color="#42D69A" />
                <h2 style={{ margin: 0, fontSize: "1.02rem" }}>Financial Goals</h2>
              </div>
              <span className="badge">Stage 6</span>
            </div>
            <div className="grid-3">
              {["Emergency Fund", "Debt Reduction", "Wealth / Capital Target"].map((goal) => (
                <div key={goal} className="card-elevated" style={{ padding: 14, display: "flex", flexDirection: "column", gap: 8 }}>
                  <div style={{ display: "flex", justifyContent: "space-between", fontSize: "0.84rem" }}>
                    <span style={{ fontWeight: 600 }}>{goal}</span>
                    <span className="tabular-nums" style={{ color: "var(--text-secondary)" }}>0%</span>
                  </div>
                  <div className="progress-track">
                    <div className="progress-fill-emerald" style={{ width: "0%" }} />
                  </div>
                  <div style={{ fontSize: "0.72rem", color: "var(--text-secondary)" }}>
                    Template ready in Stage 6
                  </div>
                </div>
              ))}
            </div>
          </section>

          <section className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 12 }}>
            <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between" }}>
              <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
                <Award size={18} color="#9878FF" />
                <h2 style={{ margin: 0, fontSize: "1.02rem" }}>Financial Discipline Achievements (0 / 9)</h2>
              </div>
              <span className="badge badge-purple">Stage 6</span>
            </div>

            <div className="grid-3">
              {ACHIEVEMENTS.map((ach) => {
                const Icon = ach.icon;
                return (
                  <div
                    key={ach.title}
                    className="card-elevated"
                    style={{
                      padding: 14,
                      display: "flex",
                      alignItems: "center",
                      gap: 12,
                    }}
                  >
                    <div
                      style={{
                        width: 38,
                        height: 38,
                        borderRadius: 11,
                        background: "rgba(152, 120, 255, 0.14)",
                        color: ach.color,
                        display: "flex",
                        alignItems: "center",
                        justifyContent: "center",
                        flexShrink: 0,
                      }}
                    >
                      <Icon size={18} />
                    </div>
                    <div>
                      <div style={{ fontWeight: 700, fontSize: "0.85rem" }}>{ach.title}</div>
                      <div style={{ fontSize: "0.72rem", color: "var(--text-secondary)", marginTop: 2 }}>
                        Locked · Healthy behavior reward
                      </div>
                    </div>
                  </div>
                );
              })}
            </div>
          </section>
        </>
      )}
    </div>
  );
}

export default function GrowthPage() {
  return (
    <Suspense fallback={<div className="skeleton" style={{ height: 280 }} />}>
      <GrowthContent />
    </Suspense>
  );
}
