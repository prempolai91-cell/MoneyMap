"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import {
  ArrowDown,
  ArrowRight,
  Award,
  Briefcase,
  Coins,
  Home as HomeIcon,
  Lock,
  Play,
  ShieldCheck,
  Smartphone,
  TrendingUp,
  Trophy,
  User as UserIcon,
  UserCircle2,
  Wallet,
} from "lucide-react";

import { BrandLogo } from "@/components/BrandLogo";
import { FinancialServicesSection } from "@/components/FinancialServicesSection";
import { useAuth } from "@/context/AuthContext";

const PERSONAL_WEIGHTS = [
  { label: "Savings Behavior", weight: 25, color: "#10B981" },
  { label: "Expense Management", weight: 20, color: "#8B5CF6" },
  { label: "Debt Management", weight: 20, color: "#8B5CF6" },
  { label: "Financial Consistency", weight: 15, color: "#10B981" },
  { label: "Goal Achievement", weight: 10, color: "#06B6D4" },
  { label: "Asset Growth", weight: 10, color: "#10B981" },
];

const BUSINESS_WEIGHTS = [
  { label: "Profitability", weight: 25, color: "#10B981" },
  { label: "Cash Flow", weight: 20, color: "#06B6D4" },
  { label: "Expense Control", weight: 15, color: "#8B5CF6" },
  { label: "Debt Management", weight: 15, color: "#8B5CF6" },
  { label: "Financial Consistency", weight: 15, color: "#10B981" },
  { label: "Business Goals", weight: 10, color: "#06B6D4" },
];

const WORKSPACE_SECTIONS = [
  {
    name: "Home",
    desc: "Balances, monthly income/expenses, score gauge & goal progress.",
    icon: HomeIcon,
    color: "#8B5CF6",
  },
  {
    name: "Finance",
    desc: "Manual records, assets, liabilities, budgets & transfer rules.",
    icon: Wallet,
    color: "#10B981",
  },
  {
    name: "Growth",
    desc: "0–100 PFS/BFS breakdown, 90-day charts, ranks & PDF/CSV reports.",
    icon: TrendingUp,
    color: "#06B6D4",
  },
  {
    name: "Community",
    desc: "Optional discipline challenges & points leaderboard (privacy default).",
    icon: Trophy,
    color: "#F59E0B",
  },
  {
    name: "Profile",
    desc: "Personal & Business settings, currencies, security & data export.",
    icon: UserCircle2,
    color: "#8B5CF6",
  },
];

const RANKS = [
  { name: "Beginner", range: "0–20" },
  { name: "Learner", range: "21–40" },
  { name: "Builder", range: "41–60" },
  { name: "Achiever", range: "61–80" },
  { name: "Financial Master", range: "81–100" },
];

const CURRENCIES = ["INR ₹", "USD $", "EUR €", "GBP £", "AED د.إ", "JPY ¥"];

export default function LandingPage() {
  const { user, loading } = useAuth();
  const router = useRouter();
  const [previewMode, setPreviewMode] = useState<"personal" | "business">("personal");

  useEffect(() => {
    if (!loading && user) {
      router.replace("/home");
    }
  }, [loading, user, router]);

  const activeWeights = previewMode === "business" ? BUSINESS_WEIGHTS : PERSONAL_WEIGHTS;

  return (
    <div className="landing-page">
      <div className="landing-inner">
        {/* Clean Minimal Editorial Navbar */}
        <header
          style={{
            display: "flex",
            alignItems: "center",
            justifyContent: "space-between",
            flexWrap: "wrap",
            gap: 14,
            paddingBottom: 6,
          }}
        >
          <BrandLogo />

          <nav
            style={{
              display: "flex",
              alignItems: "center",
              gap: 22,
              flexWrap: "wrap",
              fontSize: "0.88rem",
              fontWeight: 600,
              color: "#334155",
            }}
          >
            <a href="#features">Features</a>
            <a href="#services">Services</a>
            <a href="#formulas">Scoring</a>
            <Link href="/login" style={{ letterSpacing: "0.04em", fontWeight: 700 }}>
              LOGIN IN
            </Link>
            <Link
              href="/register"
              className="iridescent-text"
              style={{ letterSpacing: "0.04em", fontWeight: 800 }}
            >
              SIGNUP NOW
            </Link>
          </nav>
        </header>

        {/* 3-Column Editorial Hero inspired by uploaded style */}
        <section className="landing-editorial-hero">
          {/* Left Hero Copy & Iridescent CTA */}
          <div style={{ display: "flex", flexDirection: "column", gap: 18 }}>
            <h1
              style={{
                margin: 0,
                fontSize: "clamp(2.25rem, 4.1vw, 3.35rem)",
                lineHeight: 1.09,
                letterSpacing: "-0.03em",
                fontWeight: 800,
                color: "#0F172A",
              }}
            >
              Easiest way to{" "}
              <span style={{ position: "relative", display: "inline-block" }}>
                track money
                <svg
                  viewBox="0 0 210 16"
                  fill="none"
                  style={{
                    position: "absolute",
                    left: 0,
                    bottom: -6,
                    width: "100%",
                    height: 12,
                  }}
                >
                  <path
                    d="M3 6C55 2 140 2 206 5"
                    stroke="#0F172A"
                    strokeWidth="2.8"
                    strokeLinecap="round"
                  />
                  <path
                    d="M14 13C72 9 148 9 194 11"
                    stroke="#8B5CF6"
                    strokeWidth="2.4"
                    strokeLinecap="round"
                  />
                </svg>
              </span>
              <br />
              &amp; build wealth.
            </h1>

            <p
              style={{
                margin: "6px 0 0",
                fontSize: "0.98rem",
                color: "var(--text-secondary)",
                lineHeight: 1.62,
                maxWidth: 440,
              }}
            >
              Manage separated Personal and Business financial ledgers with INR ₹ default,
              multi-currency Decimal precision, and transparent 0–100 scoring — zero AI guesswork.
            </p>

            <div style={{ display: "flex", flexWrap: "wrap", gap: 12, alignItems: "center" }}>
              <Link
                href="/register"
                className="btn iridescent-pill"
                style={{ padding: "12px 24px", borderRadius: 12, letterSpacing: "0.03em" }}
              >
                SIGNUP NOW
              </Link>
              <Link
                href="/login"
                className="btn btn-secondary"
                style={{
                  padding: "11px 18px",
                  borderRadius: 12,
                  borderColor: "#0F172A",
                  color: "#0F172A",
                }}
              >
                <Smartphone size={16} />
                <span>Sign In · Web &amp; Mobile</span>
              </Link>
            </div>

            {/* Editorial Circular Stamp Badge + Hand-drawn arrow accent */}
            <div style={{ display: "flex", alignItems: "center", gap: 18, marginTop: 8 }}>
              <div
                style={{
                  width: 96,
                  height: 96,
                  borderRadius: "50%",
                  background: "linear-gradient(135deg, #F5D0FE 0%, #DDD6FE 50%, #A5F3FC 100%)",
                  display: "flex",
                  flexDirection: "column",
                  alignItems: "center",
                  justifyContent: "center",
                  position: "relative",
                  boxShadow: "0 12px 28px rgba(139, 92, 246, 0.22)",
                  flexShrink: 0,
                }}
              >
                <Link
                  href="/register"
                  aria-label="Get started with MoneyMap"
                  style={{
                    width: 42,
                    height: 42,
                    borderRadius: "50%",
                    background: "#0F172A",
                    color: "#FFFFFF",
                    display: "flex",
                    alignItems: "center",
                    justifyContent: "center",
                  }}
                >
                  <Play size={16} fill="#FFFFFF" />
                </Link>
                <span
                  style={{
                    fontSize: "0.55rem",
                    fontWeight: 800,
                    letterSpacing: "0.08em",
                    color: "#0F172A",
                    marginTop: 5,
                  }}
                >
                  SIGNUP TODAY
                </span>
              </div>

              <div style={{ fontSize: "0.82rem", color: "var(--text-secondary)", lineHeight: 1.5 }}>
                <strong style={{ color: "#0F172A" }}>Personal + Business</strong>
                <div>Both profiles created automatically in INR ₹</div>
              </div>
            </div>
          </div>

          {/* Center Tilted Phone Frame Showcase */}
          <div style={{ padding: "8px 0" }}>
            <div className="phone-showcase-frame">
              <div className="phone-showcase-screen">
                <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between" }}>
                  <div>
                    <div style={{ fontSize: "0.66rem", color: "#94A3B8" }}>MoneyMap App</div>
                    <div style={{ fontSize: "0.85rem", fontWeight: 700 }}>Welcome Back</div>
                  </div>
                  <span
                    style={{
                      fontSize: "0.66rem",
                      padding: "3px 8px",
                      borderRadius: 999,
                      background: "rgba(16, 185, 129, 0.2)",
                      color: "#6EE7B7",
                      fontWeight: 600,
                    }}
                  >
                    INR ₹
                  </span>
                </div>

                {/* Iridescent Wallet Card inside phone */}
                <div className="phone-iridescent-wallet">
                  <div style={{ fontSize: "0.68rem", opacity: 0.9 }}>Net Worth Overview</div>
                  <div
                    className="tabular-nums"
                    style={{ fontSize: "1.6rem", fontWeight: 800, margin: "4px 0 10px" }}
                  >
                    ₹0.00
                  </div>
                  <div style={{ display: "grid", gridTemplateColumns: "repeat(3, 1fr)", gap: 6 }}>
                    {["Personal", "Business", "Score"].map((pill) => (
                      <div
                        key={pill}
                        style={{
                          textAlign: "center",
                          padding: "5px 4px",
                          borderRadius: 8,
                          background: "rgba(255, 255, 255, 0.2)",
                          fontSize: "0.66rem",
                          fontWeight: 600,
                        }}
                      >
                        {pill}
                      </div>
                    ))}
                  </div>
                </div>

                <div
                  style={{
                    display: "flex",
                    justifyContent: "space-between",
                    fontSize: "0.7rem",
                    color: "#94A3B8",
                    padding: "2px 4px",
                  }}
                >
                  <span>Isolated Ledgers</span>
                  <span>0–100 Rules</span>
                </div>

                {/* Crisp White Mini Bento Cards inside Dark Phone */}
                <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 8 }}>
                  <div
                    style={{
                      background: "#FFFFFF",
                      color: "#0F172A",
                      borderRadius: 14,
                      padding: 10,
                    }}
                  >
                    <div style={{ fontSize: "0.7rem", fontWeight: 700 }}>Personal</div>
                    <div style={{ fontSize: "0.62rem", color: "#64748B", marginBottom: 8 }}>
                      Wealth Ledger
                    </div>
                    <div className="tabular-nums" style={{ fontSize: "0.85rem", fontWeight: 800 }}>
                      ₹0.00
                    </div>
                  </div>

                  <div
                    style={{
                      background: "#FFFFFF",
                      color: "#0F172A",
                      borderRadius: 14,
                      padding: 10,
                    }}
                  >
                    <div style={{ fontSize: "0.7rem", fontWeight: 700 }}>Business</div>
                    <div style={{ fontSize: "0.62rem", color: "#64748B", marginBottom: 8 }}>
                      Cash Flow
                    </div>
                    <div className="tabular-nums" style={{ fontSize: "0.85rem", fontWeight: 800 }}>
                      ₹0.00
                    </div>
                  </div>

                  <div
                    style={{
                      background: "#FFFFFF",
                      color: "#0F172A",
                      borderRadius: 14,
                      padding: 10,
                    }}
                  >
                    <div style={{ fontSize: "0.7rem", fontWeight: 700 }}>PFS / BFS</div>
                    <div style={{ fontSize: "0.62rem", color: "#64748B", marginBottom: 8 }}>
                      90-Day Rules
                    </div>
                    <div style={{ fontSize: "0.82rem", fontWeight: 800, color: "#059669" }}>
                      Provisional
                    </div>
                  </div>

                  <div
                    style={{
                      background: "#FFFFFF",
                      color: "#0F172A",
                      borderRadius: 14,
                      padding: 10,
                    }}
                  >
                    <div style={{ fontSize: "0.7rem", fontWeight: 700 }}>Security</div>
                    <div style={{ fontSize: "0.62rem", color: "#64748B", marginBottom: 8 }}>
                      Privacy Default
                    </div>
                    <div style={{ fontSize: "0.82rem", fontWeight: 800, color: "#7C3AED" }}>
                      Argon2id
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </div>

          {/* Right Editorial Metric + Curved Arrow + Scroll Down Circle */}
          <div
            style={{
              display: "flex",
              flexDirection: "column",
              alignItems: "flex-start",
              gap: 14,
            }}
          >
            <div>
              <div
                style={{
                  fontSize: "clamp(2.2rem, 3.8vw, 3.2rem)",
                  fontWeight: 400,
                  letterSpacing: "-0.03em",
                  color: "#0F172A",
                  lineHeight: 1.05,
                }}
              >
                100%
              </div>
              <div style={{ fontSize: "1.25rem", color: "#334155", lineHeight: 1.35, marginTop: 4 }}>
                Deterministic
                <br />
                Zero AI Rules
              </div>
            </div>

            {/* Hand-drawn curved arrow SVG */}
            <svg viewBox="0 0 120 70" fill="none" style={{ width: 110, height: 64 }}>
              <path
                d="M110 10C95 36 52 38 14 48"
                stroke="#0F172A"
                strokeWidth="2.8"
                strokeLinecap="round"
              />
              <path
                d="M25 36L11 49L29 56"
                stroke="#0F172A"
                strokeWidth="2.8"
                strokeLinecap="round"
                strokeLinejoin="round"
              />
            </svg>

            <a
              href="#services"
              aria-label="Scroll to MoneyMap services"
              style={{
                width: 44,
                height: 44,
                borderRadius: "50%",
                border: "1.5px solid #0F172A",
                display: "inline-flex",
                alignItems: "center",
                justifyContent: "center",
                color: "#0F172A",
                marginTop: 8,
              }}
            >
              <ArrowDown size={18} />
            </a>
          </div>
        </section>

        {/* Section 2: 4 Core Platform Pillars */}
        <section id="features" style={{ display: "flex", flexDirection: "column", gap: 14 }}>
          <div style={{ display: "flex", alignItems: "baseline", justifyContent: "space-between", flexWrap: "wrap", gap: 8 }}>
            <h2 style={{ margin: 0, fontSize: "1.35rem" }}>Built for Financial Clarity &amp; Isolation</h2>
            <span style={{ fontSize: "0.85rem", color: "var(--text-secondary)" }}>
              Personal and business records are never mixed
            </span>
          </div>

          <div className="grid-4-compact">
            <div className="card card-aurora-violet" style={{ display: "flex", flexDirection: "column", gap: 12 }}>
              <div className="pillar-visual-stage">
                <img
                  src="/illustrations/personal-finance.jpg"
                  alt="Personal Finance 3D illustration"
                  className="float-slow"
                  style={{ height: 108, width: "auto", objectFit: "contain" }}
                />
                <span
                  className="badge badge-purple float-reverse"
                  style={{ position: "absolute", top: 8, right: 8, fontSize: "0.66rem" }}
                >
                  PFS 0–100
                </span>
              </div>
              <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
                <UserIcon size={18} color="#7C3AED" />
                <h3 style={{ margin: 0, fontSize: "1rem" }}>Personal Finance Profile</h3>
              </div>
              <p style={{ margin: 0, fontSize: "0.84rem", color: "var(--text-secondary)", lineHeight: 1.55 }}>
                Income, expenses, savings, investments, assets, liabilities, budgets, goals, and
                Personal Financial Score (PFS).
              </p>
            </div>

            <div className="card card-aurora-emerald" style={{ display: "flex", flexDirection: "column", gap: 12 }}>
              <div className="pillar-visual-stage">
                <img
                  src="/illustrations/business-finance.jpg"
                  alt="Business Finance 3D illustration"
                  className="float-medium"
                  style={{ height: 108, width: "auto", objectFit: "contain" }}
                />
                <span
                  className="badge badge-emerald float-slow"
                  style={{ position: "absolute", top: 8, right: 8, fontSize: "0.66rem" }}
                >
                  BFS Ledger
                </span>
              </div>
              <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
                <Briefcase size={18} color="#059669" />
                <h3 style={{ margin: 0, fontSize: "1rem" }}>Business Finance Profile</h3>
              </div>
              <p style={{ margin: 0, fontSize: "0.84rem", color: "var(--text-secondary)", lineHeight: 1.55 }}>
                Revenue, operating costs, owner capital flows, cash flow, profit &amp; loss, and
                Business Financial Score (BFS).
              </p>
            </div>

            <div className="card card-aurora-cyan" style={{ display: "flex", flexDirection: "column", gap: 12 }}>
              <div className="pillar-visual-stage">
                <img
                  src="/illustrations/multi-currency.jpg"
                  alt="Multi-Currency 3D illustration"
                  className="float-reverse"
                  style={{ height: 108, width: "auto", objectFit: "contain" }}
                />
                <span
                  className="badge badge-cyan float-medium"
                  style={{ position: "absolute", top: 8, right: 8, fontSize: "0.66rem" }}
                >
                  INR ₹ Default
                </span>
              </div>
              <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
                <Coins size={18} color="#0891B2" />
                <h3 style={{ margin: 0, fontSize: "1rem" }}>Multi-Currency Precision</h3>
              </div>
              <p style={{ margin: 0, fontSize: "0.84rem", color: "var(--text-secondary)", lineHeight: 1.55 }}>
                INR default with ISO 4217 codes and exact Decimal arithmetic — never binary
                floating-point approximations.
              </p>
            </div>

            <div className="card card-aurora-amber" style={{ display: "flex", flexDirection: "column", gap: 12 }}>
              <div className="pillar-visual-stage">
                <img
                  src="/illustrations/privacy-audit.jpg"
                  alt="Privacy and Audit 3D illustration"
                  className="float-slow"
                  style={{ height: 108, width: "auto", objectFit: "contain" }}
                />
                <span
                  className="badge badge-amber float-reverse"
                  style={{ position: "absolute", top: 8, right: 8, fontSize: "0.66rem" }}
                >
                  Argon2id
                </span>
              </div>
              <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
                <ShieldCheck size={18} color="#D97706" />
                <h3 style={{ margin: 0, fontSize: "1rem" }}>Privacy &amp; Audit Integrity</h3>
              </div>
              <p style={{ margin: 0, fontSize: "0.84rem", color: "var(--text-secondary)", lineHeight: 1.55 }}>
                Argon2id hashing, user-level data isolation, private-by-default community settings,
                and immutable audit logs.
              </p>
            </div>
          </div>
        </section>

        {/* Section 3: 8 Services + Deterministic Calculators */}
        <div id="services">
          <FinancialServicesSection currencyCode="INR" showCatalog showCalculators />
        </div>

        {/* Section 4: 5 Primary Navigation Modules */}
        <section style={{ display: "flex", flexDirection: "column", gap: 14 }}>
          <div style={{ display: "flex", alignItems: "baseline", justifyContent: "space-between", flexWrap: "wrap", gap: 8 }}>
            <h2 style={{ margin: 0, fontSize: "1.35rem" }}>Five Focused Workspaces</h2>
            <span className="badge badge-purple">Desktop + Mobile PWA + Flutter</span>
          </div>

          <div className="grid-5">
            {WORKSPACE_SECTIONS.map((sec) => {
              const Icon = sec.icon;
              return (
                <div
                  key={sec.name}
                  className="card card-glass"
                  style={{ padding: 16, display: "flex", flexDirection: "column", gap: 10 }}
                >
                  <div
                    style={{
                      width: 38,
                      height: 38,
                      borderRadius: 11,
                      background: "var(--bg-elevated)",
                      border: "1px solid var(--border-color)",
                      color: sec.color,
                      display: "flex",
                      alignItems: "center",
                      justifyContent: "center",
                    }}
                  >
                    <Icon size={18} />
                  </div>
                  <div style={{ fontWeight: 700, fontSize: "0.96rem" }}>{sec.name}</div>
                  <p style={{ margin: 0, fontSize: "0.8rem", color: "var(--text-secondary)", lineHeight: 1.5 }}>
                    {sec.desc}
                  </p>
                </div>
              );
            })}
          </div>
        </section>

        {/* Section 5: Scoring Formula Explorer + Ranks & Cross-Platform CTA */}
        <section id="formulas" className="grid-2">
          <div className="card card-hero-networth" style={{ display: "flex", flexDirection: "column", gap: 16 }}>
            <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", flexWrap: "wrap", gap: 10 }}>
              <div>
                <div style={{ fontSize: "0.74rem", color: "#94A3B8", fontWeight: 600 }}>
                  90-DAY DETERMINISTIC SCORING
                </div>
                <h2 style={{ margin: "2px 0 0", fontSize: "1.1rem" }}>
                  {previewMode === "business"
                    ? "Business Financial Score (BFS)"
                    : "Personal Financial Score (PFS)"}
                </h2>
              </div>

              <div className="segmented-tabs" style={{ minWidth: 196, background: "rgba(255,255,255,0.1)", borderColor: "rgba(255,255,255,0.2)" }}>
                <button
                  type="button"
                  onClick={() => setPreviewMode("personal")}
                  className={`segmented-tab ${previewMode === "personal" ? "segmented-tab-active" : ""}`}
                  style={{
                    padding: "6px 12px",
                    fontSize: "0.8rem",
                    color: previewMode === "personal" ? "#0F172A" : "#E2E8F0",
                  }}
                >
                  Personal
                </button>
                <button
                  type="button"
                  onClick={() => setPreviewMode("business")}
                  className={`segmented-tab ${previewMode === "business" ? "segmented-tab-active" : ""}`}
                  style={{
                    padding: "6px 12px",
                    fontSize: "0.8rem",
                    color: previewMode === "business" ? "#0F172A" : "#E2E8F0",
                  }}
                >
                  Business
                </button>
              </div>
            </div>

            <div className="card-elevated" style={{ padding: 14, display: "flex", flexDirection: "column", gap: 10 }}>
              {activeWeights.map((item) => (
                <div key={item.label} style={{ display: "flex", flexDirection: "column", gap: 4 }}>
                  <div style={{ display: "flex", justifyContent: "space-between", fontSize: "0.8rem" }}>
                    <span>{item.label}</span>
                    <strong className="tabular-nums" style={{ color: "#6EE7B7" }}>
                      {item.weight}%
                    </strong>
                  </div>
                  <div className="progress-track" style={{ height: 6 }}>
                    <div
                      style={{
                        width: `${item.weight * 3}%`,
                        maxWidth: "100%",
                        height: "100%",
                        borderRadius: 999,
                        background: item.color,
                      }}
                    />
                  </div>
                </div>
              ))}
            </div>
          </div>

          <div className="card card-glass" style={{ display: "flex", flexDirection: "column", justifyContent: "space-between", gap: 14 }}>
            <div style={{ display: "flex", flexDirection: "column", gap: 12 }}>
              <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between" }}>
                <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
                  <Award size={18} color="#8B5CF6" />
                  <h2 style={{ margin: 0, fontSize: "1.08rem" }}>Transparent Rank Progression</h2>
                </div>
                <span className="badge">0–100 Scale</span>
              </div>

              <div
                style={{
                  display: "grid",
                  gridTemplateColumns: "repeat(auto-fit, minmax(92px, 1fr))",
                  gap: 8,
                }}
              >
                {RANKS.map((r) => (
                  <div key={r.name} className="card-elevated" style={{ padding: "10px 8px", textAlign: "center" }}>
                    <div style={{ fontSize: "0.78rem", fontWeight: 700 }}>{r.name}</div>
                    <div className="tabular-nums" style={{ fontSize: "0.72rem", color: "#059669", marginTop: 3 }}>
                      {r.range}
                    </div>
                  </div>
                ))}
              </div>

              <div style={{ display: "flex", flexWrap: "wrap", gap: 8 }}>
                {CURRENCIES.map((code) => (
                  <span key={code} className="badge" style={{ padding: "6px 11px" }}>
                    {code}
                  </span>
                ))}
              </div>
            </div>

            <div
              className="card-elevated"
              style={{
                padding: 14,
                display: "flex",
                alignItems: "center",
                justifyContent: "space-between",
                flexWrap: "wrap",
                gap: 12,
              }}
            >
              <div style={{ fontSize: "0.86rem" }}>
                <strong>Ready to organize your finances?</strong>
                <div style={{ fontSize: "0.76rem", color: "var(--text-secondary)", marginTop: 2 }}>
                  Register once to initialize both Personal &amp; Business profiles.
                </div>
              </div>
              <Link href="/register" className="btn iridescent-pill" style={{ padding: "10px 18px" }}>
                <span>SIGNUP NOW</span>
                <ArrowRight size={15} />
              </Link>
            </div>
          </div>
        </section>

        {/* Footer */}
        <footer
          style={{
            paddingTop: 18,
            borderTop: "1px solid var(--border-color)",
            display: "flex",
            justifyContent: "space-between",
            flexWrap: "wrap",
            gap: 12,
            color: "var(--text-secondary)",
            fontSize: "0.82rem",
          }}
        >
          <span>MoneyMap · Track Money. Measure Growth. Build Wealth.</span>
          <span style={{ display: "inline-flex", alignItems: "center", gap: 6 }}>
            <Lock size={14} /> Privacy-first architecture · Deterministic formulas · No AI functionality
          </span>
        </footer>
      </div>
    </div>
  );
}
