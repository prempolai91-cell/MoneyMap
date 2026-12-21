"use client";

import React, { Suspense, useEffect, useState } from "react";
import { useSearchParams } from "next/navigation";
import {
  Briefcase,
  Building2,
  Calendar,
  Car,
  CreditCard,
  Download,
  FileUp,
  Filter,
  GraduationCap,
  HeartPulse,
  Home as HomeIcon,
  Landmark,
  Layers,
  PiggyBank,
  Plus,
  Search,
  ShoppingBag,
  TrendingUp,
  Utensils,
  Wallet,
  X,
} from "lucide-react";

import { useAuth } from "@/context/AuthContext";
import { formatZeroMoney, getCurrencySymbol } from "@/lib/format";

type FinanceTab = "overview" | "assets" | "liabilities" | "budgets" | "add";
type RecordType = "income" | "expense" | "savings" | "transfer" | "asset" | "debt";

const ASSET_SLOTS = [
  { label: "Cash & Bank Balances", category: "Liquid · Stage 2–3", icon: Landmark, color: "#42D69A" },
  { label: "Fixed Deposits", category: "Savings · Stage 3", icon: PiggyBank, color: "#60A5FA" },
  { label: "Stocks & Mutual Funds", category: "Investments · Stage 3", icon: TrendingUp, color: "#9878FF" },
  { label: "Gold & Precious Metals", category: "Commodity · Stage 3", icon: Layers, color: "#F59E0B" },
  { label: "Real Estate & Vehicles", category: "Property · Stage 3", icon: Car, color: "#42D69A" },
  { label: "Business Equipment", category: "Fixed Asset · Stage 3", icon: Building2, color: "#9878FF" },
];

const LIABILITY_SLOTS = [
  { label: "Home & Vehicle Loans", category: "Secured · Stage 3", icon: HomeIcon, color: "#F87171" },
  { label: "Personal & Education Loans", category: "Installment · Stage 3", icon: Wallet, color: "#F59E0B" },
  { label: "Credit Card Debt", category: "Revolving · Stage 3", icon: CreditCard, color: "#9878FF" },
  { label: "Business Loans", category: "Commercial · Stage 3", icon: Briefcase, color: "#F87171" },
];

const PERSONAL_CATEGORIES = [
  { id: "salary", label: "Salary", icon: Wallet, color: "#42D69A" },
  { id: "food", label: "Food", icon: Utensils, color: "#F59E0B" },
  { id: "household", label: "Household", icon: HomeIcon, color: "#9878FF" },
  { id: "education", label: "Education", icon: GraduationCap, color: "#60A5FA" },
  { id: "healthcare", label: "Healthcare", icon: HeartPulse, color: "#F87171" },
  { id: "savings", label: "Savings", icon: PiggyBank, color: "#42D69A" },
];

const BUSINESS_CATEGORIES = [
  { id: "sales", label: "Sales Revenue", icon: TrendingUp, color: "#42D69A" },
  { id: "operating", label: "Operating", icon: Briefcase, color: "#9878FF" },
  { id: "salaries", label: "Salaries", icon: Wallet, color: "#60A5FA" },
  { id: "rent", label: "Rent", icon: Building2, color: "#F59E0B" },
  { id: "equipment", label: "Equipment", icon: ShoppingBag, color: "#9878FF" },
  { id: "tax", label: "Tax Payment", icon: Landmark, color: "#F87171" },
];

const PERSONAL_BUDGETS = ["Household", "Food", "Transportation", "Healthcare", "Education"];
const BUSINESS_BUDGETS = ["Operating Expenses", "Employee Salaries", "Marketing", "Rent", "Tax Reserve"];

function FinanceContent() {
  const { activeProfile } = useAuth();
  const searchParams = useSearchParams();
  const [tab, setTab] = useState<FinanceTab>("overview");
  const [recordType, setRecordType] = useState<RecordType>("expense");
  const [amount, setAmount] = useState("");
  const [selectedCategory, setSelectedCategory] = useState("food");
  const [paymentMethod, setPaymentMethod] = useState("upi");
  const [recordDate, setRecordDate] = useState("2026-12-12");
  const [notes, setNotes] = useState("");
  const [searchQuery, setSearchQuery] = useState("");
  const [stageNotice, setStageNotice] = useState(false);

  const isBusiness = activeProfile?.profile_type === "business";
  const currency = activeProfile?.base_currency ?? "INR";
  const symbol = getCurrencySymbol(currency);
  const profileLabel = activeProfile?.name ?? "Personal Finance";
  const categories = isBusiness ? BUSINESS_CATEGORIES : PERSONAL_CATEGORIES;
  const budgetList = isBusiness ? BUSINESS_BUDGETS : PERSONAL_BUDGETS;

  useEffect(() => {
    const action = searchParams.get("action");
    const tabParam = searchParams.get("tab");
    if (action === "add") {
      setTab("add");
    } else if (action === "transfer") {
      setRecordType("transfer");
      setTab("add");
    } else if (tabParam === "accounts") {
      setTab("budgets");
    }
  }, [searchParams]);

  useEffect(() => {
    setSelectedCategory(isBusiness ? "sales" : "salary");
  }, [isBusiness]);

  const handleQuickAddAmount = (delta: number) => {
    const current = Number.parseFloat(amount || "0");
    const safeCurrent = Number.isNaN(current) ? 0 : current;
    setAmount(String(safeCurrent + delta));
  };

  const handlePreviewSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setStageNotice(true);
  };

  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 16, paddingBottom: 74 }}>
      {/* Scrollable Segmented Tabs that fit cleanly on any screen width */}
      <div
        className="card-glass"
        style={{
          padding: 5,
          borderRadius: 14,
          border: "1px solid var(--border-color)",
        }}
      >
        <div className="pill-scroll" role="tablist" aria-label="Finance sections">
          {(
            [
              { id: "overview", label: "Overview" },
              { id: "assets", label: "Assets" },
              { id: "liabilities", label: "Liabilities" },
              { id: "budgets", label: "Budgets & Accounts" },
              { id: "add", label: "+ Add Record" },
            ] as const
          ).map((item) => (
            <button
              key={item.id}
              type="button"
              role="tab"
              aria-selected={tab === item.id}
              onClick={() => setTab(item.id)}
              className={`segmented-tab ${tab === item.id ? "segmented-tab-active" : ""}`}
              style={{ flexShrink: 0, whiteSpace: "nowrap", padding: "9px 14px", fontSize: "0.84rem" }}
            >
              {item.label}
            </button>
          ))}
        </div>
      </div>

      {/* OVERVIEW TAB */}
      {tab === "overview" && (
        <>
          <section className="grid-3">
            <div className="card card-hero-networth" style={{ padding: 16 }}>
              <div style={{ fontSize: "0.78rem", color: "var(--text-secondary)" }}>
                {profileLabel} · Net Worth
              </div>
              <div className="tabular-nums" style={{ fontSize: "1.6rem", fontWeight: 800, marginTop: 6 }}>
                {formatZeroMoney(currency)}
              </div>
              <div style={{ fontSize: "0.74rem", color: "#42D69A", marginTop: 4 }}>
                Assets − Liabilities
              </div>
            </div>

            <div className="card card-aurora-emerald" style={{ padding: 16 }}>
              <div style={{ fontSize: "0.78rem", color: "var(--text-secondary)" }}>
                Total Assets
              </div>
              <div className="tabular-nums" style={{ fontSize: "1.6rem", fontWeight: 800, marginTop: 6, color: "#42D69A" }}>
                {formatZeroMoney(currency)}
              </div>
              <div style={{ fontSize: "0.74rem", color: "var(--text-secondary)", marginTop: 4 }}>
                0 recorded assets
              </div>
            </div>

            <div className="card card-expense" style={{ padding: 16 }}>
              <div style={{ fontSize: "0.78rem", color: "var(--text-secondary)" }}>
                Total Liabilities
              </div>
              <div className="tabular-nums" style={{ fontSize: "1.6rem", fontWeight: 800, marginTop: 6, color: "#F87171" }}>
                {formatZeroMoney(currency)}
              </div>
              <div style={{ fontSize: "0.74rem", color: "var(--text-secondary)", marginTop: 4 }}>
                0 recorded liabilities
              </div>
            </div>
          </section>

          {/* Accounts & Wallets Strip */}
          <section className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 12 }}>
            <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", flexWrap: "wrap", gap: 8 }}>
              <h2 style={{ margin: 0, fontSize: "1.02rem" }}>Accounts &amp; Wallets</h2>
              <span className="badge badge-purple">Stage 2 Setup</span>
            </div>
            <div className="grid-3">
              {[
                { name: "Cash Wallet", type: "Cash" },
                { name: isBusiness ? "Business Bank" : "Primary Savings Bank", type: "Bank" },
                { name: isBusiness ? "Reserve Capital" : "Emergency Reserve", type: "Reserve" },
              ].map((acct) => (
                <div key={acct.name} className="card-elevated" style={{ padding: 14, display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                  <div>
                    <div style={{ fontWeight: 600, fontSize: "0.9rem" }}>{acct.name}</div>
                    <div style={{ fontSize: "0.74rem", color: "var(--text-secondary)" }}>{acct.type} · {currency}</div>
                  </div>
                  <div className="tabular-nums" style={{ fontWeight: 700, color: "var(--text-secondary)" }}>
                    {formatZeroMoney(currency)}
                  </div>
                </div>
              ))}
            </div>
          </section>

          {/* Transaction History & Filters */}
          <section className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 14 }}>
            <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", flexWrap: "wrap", gap: 8 }}>
              <h2 style={{ margin: 0, fontSize: "1.02rem" }}>Transaction History &amp; Filters</h2>
              <span className="badge">
                <Download size={12} /> Export (Stage 7)
              </span>
            </div>

            <div style={{ display: "flex", gap: 8, flexWrap: "wrap", alignItems: "center" }}>
              <div style={{ position: "relative", flex: "1 1 220px", minWidth: 0 }}>
                <Search
                  size={15}
                  color="#929DB2"
                  style={{ position: "absolute", left: 12, top: "50%", transform: "translateY(-50%)" }}
                />
                <input
                  type="search"
                  className="input"
                  placeholder="Search description, category, or notes..."
                  value={searchQuery}
                  onChange={(e) => setSearchQuery(e.target.value)}
                  style={{ paddingLeft: 36 }}
                />
              </div>
              <div className="pill-scroll">
                <span className="badge"><Filter size={12} /> Date</span>
                <span className="badge">Category</span>
                <span className="badge">Type</span>
                <span className="badge">Amount</span>
              </div>
            </div>

            <div
              className="card-elevated"
              style={{
                padding: "24px 14px",
                textAlign: "center",
                borderStyle: "dashed",
                color: "var(--text-secondary)",
                fontSize: "0.84rem",
              }}
            >
              {searchQuery
                ? `No matching transactions for "${searchQuery}" — transaction recording unlocks in Stage 3.`
                : `No transactions recorded for ${profileLabel}. Double-entry & manual ledger controls unlock in Stage 3.`}
            </div>
          </section>
        </>
      )}

      {/* ADD RECORD COMPOSER TAB */}
      {tab === "add" && (
        <form
          onSubmit={handlePreviewSubmit}
          className="card card-glass"
          style={{ display: "flex", flexDirection: "column", gap: 16 }}
        >
          <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", flexWrap: "wrap", gap: 8 }}>
            <div>
              <h1 style={{ margin: 0, fontSize: "1.15rem", fontWeight: 700 }}>Add Financial Record</h1>
              <div style={{ fontSize: "0.78rem", color: "var(--text-secondary)", marginTop: 2 }}>
                Target Ledger: <strong style={{ color: "var(--text-primary)" }}>{profileLabel}</strong> ({currency})
              </div>
            </div>
            <span className="badge badge-purple">Stage 3 UI Preview</span>
          </div>

          {/* Scrollable Transaction Type Pills */}
          <div className="pill-scroll" style={{ padding: 4, borderRadius: 12, background: "var(--bg-secondary)", border: "1px solid var(--border-color)" }}>
            {(["income", "expense", "savings", "transfer", "asset", "debt"] as const).map((type) => (
              <button
                key={type}
                type="button"
                onClick={() => setRecordType(type)}
                className={`segmented-tab ${recordType === type ? "segmented-tab-active" : ""}`}
                style={{ padding: "8px 12px", fontSize: "0.8rem", textTransform: "capitalize", flexShrink: 0 }}
              >
                {type}
              </button>
            ))}
          </div>

          <div
            className="card-elevated"
            style={{
              display: "flex",
              flexDirection: "column",
              alignItems: "center",
              gap: 10,
              padding: "18px 14px",
              borderColor: "rgba(152, 120, 255, 0.35)",
            }}
          >
            <span style={{ fontSize: "0.74rem", color: "var(--text-secondary)", fontWeight: 600 }}>
              ENTER AMOUNT ({currency})
            </span>
            <div style={{ display: "flex", alignItems: "center", justifyContent: "center", gap: 6, width: "100%" }}>
              <span style={{ fontSize: "1.75rem", fontWeight: 700, color: "#42D69A" }}>{symbol}</span>
              <input
                type="number"
                step="0.01"
                min="0"
                inputMode="decimal"
                placeholder="0.00"
                value={amount}
                onChange={(e) => setAmount(e.target.value)}
                className="tabular-nums"
                style={{
                  background: "transparent",
                  border: "none",
                  outline: "none",
                  color: "var(--text-primary)",
                  fontSize: "2.1rem",
                  fontWeight: 800,
                  width: 185,
                  textAlign: "center",
                }}
              />
            </div>

            <div style={{ display: "flex", gap: 8, flexWrap: "wrap", justifyContent: "center" }}>
              {[500, 1000, 5000].map((chip) => (
                <button
                  key={chip}
                  type="button"
                  onClick={() => handleQuickAddAmount(chip)}
                  className="badge"
                  style={{ cursor: "pointer", padding: "6px 12px", fontSize: "0.78rem" }}
                >
                  +{symbol}
                  {chip.toLocaleString("en-IN")}
                </button>
              ))}
              {amount && (
                <button
                  type="button"
                  onClick={() => setAmount("")}
                  className="badge"
                  style={{ cursor: "pointer", padding: "6px 10px" }}
                >
                  <X size={12} /> Clear
                </button>
              )}
            </div>
          </div>

          <div style={{ display: "flex", flexDirection: "column", gap: 8 }}>
            <span className="field-label">Category ({isBusiness ? "Business" : "Personal"})</span>
            <div style={{ display: "grid", gridTemplateColumns: "repeat(3, minmax(0, 1fr))", gap: 8 }}>
              {categories.map((cat) => {
                const Icon = cat.icon;
                const active = selectedCategory === cat.id;
                return (
                  <button
                    key={cat.id}
                    type="button"
                    onClick={() => setSelectedCategory(cat.id)}
                    className="card-elevated"
                    style={{
                      padding: "11px 6px",
                      display: "flex",
                      flexDirection: "column",
                      alignItems: "center",
                      gap: 6,
                      cursor: "pointer",
                      borderColor: active ? "rgba(152, 120, 255, 0.7)" : "var(--border-color)",
                      background: active ? "rgba(152, 120, 255, 0.14)" : "var(--bg-elevated)",
                    }}
                  >
                    <Icon size={18} color={cat.color} />
                    <span style={{ fontSize: "0.76rem", fontWeight: 600, color: "var(--text-primary)" }}>
                      {cat.label}
                    </span>
                  </button>
                );
              })}
            </div>
          </div>

          <div className="grid-3">
            <div className="field">
              <label className="field-label" htmlFor="rec-date">
                <Calendar size={13} style={{ verticalAlign: "middle", marginRight: 5 }} />
                Date
              </label>
              <input
                id="rec-date"
                type="date"
                className="input"
                value={recordDate}
                onChange={(e) => setRecordDate(e.target.value)}
              />
            </div>

            <div className="field">
              <label className="field-label" htmlFor="rec-payment">
                Payment Method
              </label>
              <select
                id="rec-payment"
                className="input"
                value={paymentMethod}
                onChange={(e) => setPaymentMethod(e.target.value)}
              >
                <option value="upi">UPI</option>
                <option value="bank">Bank Transfer</option>
                <option value="card">Debit / Credit Card</option>
                <option value="cash">Cash</option>
              </select>
            </div>

            <div className="field">
              <label className="field-label" htmlFor="rec-account">
                Account / Wallet
              </label>
              <select id="rec-account" className="input" defaultValue="stage2">
                <option value="stage2">Accounts unlock in Stage 2</option>
              </select>
            </div>
          </div>

          <div className="field">
            <label className="field-label" htmlFor="rec-notes">
              Notes
            </label>
            <input
              id="rec-notes"
              type="text"
              className="input"
              placeholder="Optional description or payment reference"
              value={notes}
              onChange={(e) => setNotes(e.target.value)}
            />
          </div>

          <div
            className="card-elevated"
            style={{
              padding: "13px 14px",
              borderStyle: "dashed",
              display: "flex",
              alignItems: "center",
              justifyContent: "space-between",
              gap: 10,
              color: "var(--text-secondary)",
              fontSize: "0.84rem",
            }}
          >
            <span style={{ display: "inline-flex", alignItems: "center", gap: 8 }}>
              <FileUp size={17} color="#9878FF" />
              <span>Optional receipt attachment (Stage 3)</span>
            </span>
            <span className="badge">PDF / Image</span>
          </div>

          {stageNotice && (
            <div className="alert-success" role="status" style={{ display: "flex", alignItems: "center", gap: 10 }}>
              <Layers size={18} />
              <span>
                Add Record UI is ready. Persisting transactions and account balances unlocks after
                Stages 2 &amp; 3 are approved.
              </span>
            </div>
          )}

          <button type="submit" className="btn btn-emerald" style={{ width: "100%" }}>
            <Plus size={17} />
            <span>Save Record (Stage 3)</span>
          </button>
        </form>
      )}

      {/* ASSETS TAB */}
      {tab === "assets" && (
        <section className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 14 }}>
          <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", flexWrap: "wrap", gap: 8 }}>
            <div>
              <div style={{ fontSize: "0.82rem", color: "var(--text-secondary)" }}>
                {profileLabel} · Total Assets
              </div>
              <div className="tabular-nums" style={{ fontSize: "1.7rem", fontWeight: 800, marginTop: 4 }}>
                {formatZeroMoney(currency)}
              </div>
            </div>
            <span className="badge badge-emerald">0 Recorded</span>
          </div>

          <div className="grid-2">
            {ASSET_SLOTS.map((slot) => {
              const Icon = slot.icon;
              return (
                <div
                  key={slot.label}
                  className="card-elevated"
                  style={{
                    padding: "12px 14px",
                    display: "flex",
                    alignItems: "center",
                    justifyContent: "space-between",
                    gap: 12,
                  }}
                >
                  <div style={{ display: "flex", alignItems: "center", gap: 12 }}>
                    <div
                      style={{
                        width: 38,
                        height: 38,
                        borderRadius: 11,
                        background: "rgba(152, 120, 255, 0.12)",
                        display: "flex",
                        alignItems: "center",
                        justifyContent: "center",
                        color: slot.color,
                        flexShrink: 0,
                      }}
                    >
                      <Icon size={18} />
                    </div>
                    <div>
                      <div style={{ fontWeight: 600, fontSize: "0.9rem" }}>{slot.label}</div>
                      <div style={{ fontSize: "0.74rem", color: "var(--text-secondary)" }}>
                        {slot.category}
                      </div>
                    </div>
                  </div>
                  <div className="tabular-nums" style={{ fontWeight: 700, color: "var(--text-secondary)" }}>
                    {formatZeroMoney(currency)}
                  </div>
                </div>
              );
            })}
          </div>
        </section>
      )}

      {/* LIABILITIES TAB */}
      {tab === "liabilities" && (
        <section className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 14 }}>
          <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", flexWrap: "wrap", gap: 8 }}>
            <div>
              <div style={{ fontSize: "0.82rem", color: "var(--text-secondary)" }}>
                {profileLabel} · Total Liabilities
              </div>
              <div className="tabular-nums" style={{ fontSize: "1.7rem", fontWeight: 800, marginTop: 4 }}>
                {formatZeroMoney(currency)}
              </div>
            </div>
            <span className="badge badge-purple">0 Recorded</span>
          </div>

          <div className="grid-2">
            {LIABILITY_SLOTS.map((slot) => {
              const Icon = slot.icon;
              return (
                <div
                  key={slot.label}
                  className="card-elevated"
                  style={{
                    padding: "12px 14px",
                    display: "flex",
                    alignItems: "center",
                    justifyContent: "space-between",
                    gap: 12,
                  }}
                >
                  <div style={{ display: "flex", alignItems: "center", gap: 12 }}>
                    <div
                      style={{
                        width: 38,
                        height: 38,
                        borderRadius: 11,
                        background: "rgba(248, 113, 113, 0.12)",
                        display: "flex",
                        alignItems: "center",
                        justifyContent: "center",
                        color: slot.color,
                        flexShrink: 0,
                      }}
                    >
                      <Icon size={18} />
                    </div>
                    <div>
                      <div style={{ fontWeight: 600, fontSize: "0.9rem" }}>{slot.label}</div>
                      <div style={{ fontSize: "0.74rem", color: "var(--text-secondary)" }}>
                        {slot.category}
                      </div>
                    </div>
                  </div>
                  <div className="tabular-nums" style={{ fontWeight: 700, color: "var(--text-secondary)" }}>
                    {formatZeroMoney(currency)}
                  </div>
                </div>
              );
            })}
          </div>
        </section>
      )}

      {/* BUDGETS & ACCOUNTS TAB */}
      {tab === "budgets" && (
        <section className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 14 }}>
          <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", flexWrap: "wrap", gap: 8 }}>
            <div>
              <h2 style={{ margin: 0, fontSize: "1.08rem" }}>
                Monthly Budgets ({isBusiness ? "Business" : "Personal"})
              </h2>
              <div style={{ fontSize: "0.78rem", color: "var(--text-secondary)", marginTop: 2 }}>
                Budget controls and custom categories unlock in Stage 3
              </div>
            </div>
            <span className="badge badge-emerald">0% Used</span>
          </div>

          <div className="grid-2">
            {budgetList.map((name) => (
              <div key={name} className="card-elevated" style={{ padding: 14, display: "flex", flexDirection: "column", gap: 8 }}>
                <div style={{ display: "flex", justifyContent: "space-between", fontSize: "0.86rem" }}>
                  <span style={{ fontWeight: 600 }}>{name}</span>
                  <span className="tabular-nums" style={{ color: "var(--text-secondary)" }}>
                    {formatZeroMoney(currency)} / {formatZeroMoney(currency)}
                  </span>
                </div>
                <div className="progress-track">
                  <div className="progress-fill-purple" style={{ width: "0%" }} />
                </div>
              </div>
            ))}
          </div>
        </section>
      )}

      {/* Floating Gradient Action Pill */}
      {tab !== "add" && (
        <div
          style={{
            position: "fixed",
            right: 18,
            bottom: 84,
            zIndex: 25,
          }}
        >
          <button
            type="button"
            className="floating-cta-btn"
            onClick={() => setTab("add")}
          >
            <Plus size={18} />
            <span>Add Transaction</span>
          </button>
        </div>
      )}
    </div>
  );
}

export default function FinancePage() {
  return (
    <Suspense fallback={<div className="skeleton" style={{ height: 280 }} />}>
      <FinanceContent />
    </Suspense>
  );
}
