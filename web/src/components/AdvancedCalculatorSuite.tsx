"use client";

import { useMemo, useState } from "react";
import {
  Briefcase,
  Calculator,
  Delete,
  Landmark,
  Percent,
  PiggyBank,
  RotateCcw,
  ShieldCheck,
  TrendingUp,
} from "lucide-react";
import {
  Area,
  AreaChart,
  CartesianGrid,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts";

type SuiteTab = "sip" | "emi" | "tax" | "emergency" | "breakeven" | "keypad";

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

/**
 * Deterministic recursive-descent arithmetic parser supporting +, -, *, /, ^, %, and ().
 * Avoids eval/Function completely.
 */
function evaluateMathExpression(raw: string): number | null {
  const cleaned = raw.replace(/\s+/g, "").replace(/×/g, "*").replace(/÷/g, "/").replace(/−/g, "-");
  if (!cleaned) return null;

  let pos = 0;

  const peek = (): string => cleaned[pos] ?? "";
  const consume = (): string => {
    const ch = cleaned[pos] ?? "";
    pos += 1;
    return ch;
  };

  function parseExpression(): number {
    let left = parseTerm();
    while (peek() === "+" || peek() === "-") {
      const op = consume();
      const right = parseTerm();
      left = op === "+" ? left + right : left - right;
    }
    return left;
  }

  function parseTerm(): number {
    let left = parsePower();
    while (peek() === "*" || peek() === "/" || peek() === "%") {
      const op = consume();
      const right = parsePower();
      if (op === "*") left *= right;
      else if (op === "/") {
        if (right === 0) throw new Error("Division by zero");
        left /= right;
      } else {
        left = left * (right / 100);
      }
    }
    return left;
  }

  function parsePower(): number {
    const base = parseUnary();
    if (peek() === "^") {
      consume();
      const exp = parsePower();
      return Math.pow(base, exp);
    }
    return base;
  }

  function parseUnary(): number {
    if (peek() === "-") {
      consume();
      return -parseUnary();
    }
    if (peek() === "+") {
      consume();
      return parseUnary();
    }
    return parsePrimary();
  }

  function parsePrimary(): number {
    if (peek() === "(") {
      consume();
      const inner = parseExpression();
      if (consume() !== ")") throw new Error("Unmatched parenthesis");
      return inner;
    }

    const start = pos;
    let hasDot = false;
    while ((peek() >= "0" && peek() <= "9") || (peek() === "." && !hasDot)) {
      if (peek() === ".") hasDot = true;
      consume();
    }
    if (start === pos) throw new Error("Unexpected token");
    const num = Number.parseFloat(cleaned.slice(start, pos));
    if (!Number.isFinite(num)) throw new Error("Invalid number");
    return num;
  }

  try {
    const value = parseExpression();
    if (pos !== cleaned.length || !Number.isFinite(value)) return null;
    return value;
  } catch {
    return null;
  }
}

export function AdvancedCalculatorSuite({
  currencyCode = "INR",
}: {
  currencyCode?: string;
}) {
  const [activeTab, setActiveTab] = useState<SuiteTab>("sip");

  // 1. SIP & Compound Wealth State
  const [lumpSum, setLumpSum] = useState("50000");
  const [monthlySip, setMonthlySip] = useState("15000");
  const [sipRate, setSipRate] = useState("12");
  const [sipYears, setSipYears] = useState("10");
  const [stepUpPct, setStepUpPct] = useState("5");
  const [inflationPct, setInflationPct] = useState("6");

  // 2. EMI & Amortization State
  const [loanPrincipal, setLoanPrincipal] = useState("1000000");
  const [loanRate, setLoanRate] = useState("8.75");
  const [loanYears, setLoanYears] = useState("10");
  const [extraPrepay, setExtraPrepay] = useState("2500");

  // 3. Tax & Net Take-Home State
  const [annualGross, setAnnualGross] = useState("1200000");
  const [deductions, setDeductions] = useState("75000");
  const [taxMode, setTaxMode] = useState<"india_new" | "custom">("india_new");
  const [customTaxRate, setCustomTaxRate] = useState("15");

  // 4. Emergency Runway State
  const [monthlyNeeds, setMonthlyNeeds] = useState("40000");
  const [currentReserve, setCurrentReserve] = useState("90000");
  const [targetMonths, setTargetMonths] = useState("6");
  const [monthlySaveCap, setMonthlySaveCap] = useState("15000");

  // 5. Business Break-Even State
  const [fixedCosts, setFixedCosts] = useState("120000");
  const [unitPrice, setUnitPrice] = useState("1500");
  const [unitVarCost, setUnitVarCost] = useState("650");
  const [currentUnits, setCurrentUnits] = useState("220");

  // 6. Precision Keypad State
  const [expr, setExpr] = useState("15000 * 12");
  const [memoryVal, setMemoryVal] = useState<number>(0);
  const [history, setHistory] = useState<Array<{ expr: string; result: number }>>([]);

  // --- Deterministic Computations ---

  const sipProjection = useMemo(() => {
    const p0 = Math.max(0, Number.parseFloat(lumpSum) || 0);
    const pmt0 = Math.max(0, Number.parseFloat(monthlySip) || 0);
    const annualR = Math.max(0, Number.parseFloat(sipRate) || 0) / 100;
    const years = Math.max(1, Math.min(40, Math.round(Number.parseFloat(sipYears) || 1)));
    const stepUp = Math.max(0, Number.parseFloat(stepUpPct) || 0) / 100;
    const inflation = Math.max(0, Number.parseFloat(inflationPct) || 0) / 100;
    const monthlyR = annualR / 12;

    let balance = p0;
    let invested = p0;
    let currentMonthly = pmt0;
    const chartData: Array<{ year: string; invested: number; wealth: number }> = [];

    for (let y = 1; y <= years; y += 1) {
      for (let m = 0; m < 12; m += 1) {
        balance = (balance + currentMonthly) * (1 + monthlyR);
        invested += currentMonthly;
      }
      chartData.push({
        year: `Y${y}`,
        invested: Math.round(invested),
        wealth: Math.round(balance),
      });
      currentMonthly *= 1 + stepUp;
    }

    const gains = Math.max(0, balance - invested);
    const realValue = balance / Math.pow(1 + inflation, years);
    const multiple = invested > 0 ? balance / invested : 0;
    return { balance, invested, gains, realValue, multiple, chartData, years };
  }, [lumpSum, monthlySip, sipRate, sipYears, stepUpPct, inflationPct]);

  const emiProjection = useMemo(() => {
    const principal = Math.max(0, Number.parseFloat(loanPrincipal) || 0);
    const annual = Math.max(0, Number.parseFloat(loanRate) || 0);
    const totalMonths = Math.max(1, Math.min(360, Math.round((Number.parseFloat(loanYears) || 1) * 12)));
    const prepay = Math.max(0, Number.parseFloat(extraPrepay) || 0);
    const r = annual / 12 / 100;

    let baseEmi = 0;
    if (r === 0) {
      baseEmi = principal / totalMonths;
    } else {
      const factor = Math.pow(1 + r, totalMonths);
      baseEmi = (principal * r * factor) / (factor - 1);
    }

    const baseTotalPayable = baseEmi * totalMonths;
    const baseTotalInterest = Math.max(0, baseTotalPayable - principal);

    // Simulate amortization with extra prepayment
    let rem = principal;
    let actualInterest = 0;
    let actualMonths = 0;
    const schedule: Array<{ year: number; principalPaid: number; interestPaid: number; closingBalance: number }> = [];
    let yearPrin = 0;
    let yearInt = 0;

    for (let m = 1; m <= totalMonths && rem > 0.01; m += 1) {
      const interest = rem * r;
      let principalPaid = baseEmi + prepay - interest;
      if (principalPaid > rem) principalPaid = rem;
      rem -= principalPaid;
      actualInterest += interest;
      actualMonths = m;
      yearPrin += principalPaid;
      yearInt += interest;

      if (m % 12 === 0 || rem <= 0.01) {
        schedule.push({
          year: Math.ceil(m / 12),
          principalPaid: yearPrin,
          interestPaid: yearInt,
          closingBalance: Math.max(0, rem),
        });
        yearPrin = 0;
        yearInt = 0;
      }
    }

    const interestSaved = Math.max(0, baseTotalInterest - actualInterest);
    const monthsSaved = Math.max(0, totalMonths - actualMonths);
    return {
      baseEmi,
      baseTotalInterest,
      actualInterest,
      interestSaved,
      monthsSaved,
      actualMonths,
      schedule: schedule.slice(0, 6),
    };
  }, [loanPrincipal, loanRate, loanYears, extraPrepay]);

  const taxProjection = useMemo(() => {
    const gross = Math.max(0, Number.parseFloat(annualGross) || 0);
    const ded = Math.max(0, Number.parseFloat(deductions) || 0);
    const taxable = Math.max(0, gross - ded);

    let tax = 0;
    if (taxMode === "india_new") {
      // Deterministic India New Regime slabs (with 4% cess)
      const slabs: Array<[number, number]> = [
        [400000, 0.0],
        [400000, 0.05],
        [400000, 0.1],
        [400000, 0.15],
        [400000, 0.2],
        [400000, 0.25],
        [Infinity, 0.3],
      ];
      let remaining = taxable;
      for (const [width, rate] of slabs) {
        if (remaining <= 0) break;
        const chunk = Math.min(remaining, width);
        tax += chunk * rate;
        remaining -= chunk;
      }
      if (taxable <= 1200000) {
        tax = 0;
      } else {
        tax *= 1.04; // 4% Health & Education Cess
      }
    } else {
      const rate = Math.max(0, Math.min(80, Number.parseFloat(customTaxRate) || 0)) / 100;
      tax = taxable * rate;
    }

    const netAnnual = Math.max(0, gross - tax);
    const monthlyInHand = netAnnual / 12;
    const effectiveRate = gross > 0 ? (tax / gross) * 100 : 0;
    return { taxable, tax, netAnnual, monthlyInHand, effectiveRate };
  }, [annualGross, deductions, taxMode, customTaxRate]);

  const emergencyProjection = useMemo(() => {
    const needs = Math.max(0, Number.parseFloat(monthlyNeeds) || 0);
    const reserve = Math.max(0, Number.parseFloat(currentReserve) || 0);
    const months = Math.max(1, Math.round(Number.parseFloat(targetMonths) || 6));
    const saveCap = Math.max(0, Number.parseFloat(monthlySaveCap) || 0);

    const targetFund = needs * months;
    const gap = Math.max(0, targetFund - reserve);
    const currentRunway = needs > 0 ? reserve / needs : 0;
    const pct = targetFund > 0 ? Math.min(100, (reserve / targetFund) * 100) : 0;
    const monthsToGoal = saveCap > 0 ? Math.ceil(gap / saveCap) : null;
    return { targetFund, gap, currentRunway, pct, monthsToGoal };
  }, [monthlyNeeds, currentReserve, targetMonths, monthlySaveCap]);

  const breakEvenProjection = useMemo(() => {
    const fixed = Math.max(0, Number.parseFloat(fixedCosts) || 0);
    const price = Math.max(0, Number.parseFloat(unitPrice) || 0);
    const varCost = Math.max(0, Number.parseFloat(unitVarCost) || 0);
    const units = Math.max(0, Number.parseFloat(currentUnits) || 0);

    const marginPerUnit = price - varCost;
    const marginRatio = price > 0 ? (marginPerUnit / price) * 100 : 0;
    const breakEvenUnits = marginPerUnit > 0 ? Math.ceil(fixed / marginPerUnit) : null;
    const breakEvenRevenue = breakEvenUnits !== null ? breakEvenUnits * price : null;
    const operatingProfit = units * marginPerUnit - fixed;
    return { marginPerUnit, marginRatio, breakEvenUnits, breakEvenRevenue, operatingProfit };
  }, [fixedCosts, unitPrice, unitVarCost, currentUnits]);

  const liveEval = useMemo(() => evaluateMathExpression(expr), [expr]);

  const handleKeypadPress = (token: string) => {
    if (token === "AC") {
      setExpr("");
      return;
    }
    if (token === "DEL") {
      setExpr((prev) => prev.slice(0, -1));
      return;
    }
    if (token === "=") {
      if (liveEval !== null) {
        const rounded = Math.round(liveEval * 10000) / 10000;
        setHistory((prev) => [{ expr, result: rounded }, ...prev].slice(0, 6));
        setExpr(String(rounded));
      }
      return;
    }
    if (token === "+18%GST") {
      if (liveEval !== null) setExpr(String(Math.round(liveEval * 1.18 * 100) / 100));
      return;
    }
    if (token === "×12") {
      if (liveEval !== null) setExpr(String(Math.round(liveEval * 12 * 100) / 100));
      return;
    }
    if (token === "÷12") {
      if (liveEval !== null) setExpr(String(Math.round((liveEval / 12) * 100) / 100));
      return;
    }
    setExpr((prev) => `${prev}${token}`);
  };

  return (
    <section
      className="card card-glass"
      style={{
        padding: 24,
        display: "flex",
        flexDirection: "column",
        gap: 20,
      }}
    >
      {/* Header */}
      <div
        style={{
          display: "flex",
          alignItems: "center",
          justifyContent: "space-between",
          flexWrap: "wrap",
          gap: 12,
        }}
      >
        <div style={{ display: "flex", alignItems: "center", gap: 12 }}>
          <div
            style={{
              width: 42,
              height: 42,
              borderRadius: 12,
              background: "linear-gradient(125deg, #7EE8FA 0%, #A78BFA 52%, #F472B6 100%)",
              color: "#0F172A",
              display: "flex",
              alignItems: "center",
              justifyContent: "center",
              flexShrink: 0,
            }}
          >
            <Calculator size={21} />
          </div>
          <div>
            <h2 style={{ margin: 0, fontSize: "1.15rem", fontWeight: 800 }}>
              Advanced Financial Calculator Suite
            </h2>
            <div style={{ fontSize: "0.8rem", color: "var(--text-secondary)", marginTop: 2 }}>
              Six deterministic modeling &amp; precision tools · Active Currency:{" "}
              <strong>{currencyCode}</strong>
            </div>
          </div>
        </div>

        <span className="badge badge-emerald">
          <ShieldCheck size={13} /> Zero AI · Exact Formulas
        </span>
      </div>

      {/* 6 Mode Tabs */}
      <div
        className="pill-scroll"
        style={{
          padding: 5,
          borderRadius: 14,
          background: "var(--bg-elevated)",
          border: "1px solid var(--border-color)",
        }}
        role="tablist"
        aria-label="Financial calculator modes"
      >
        {(
          [
            { id: "sip", label: "SIP & Wealth" },
            { id: "emi", label: "EMI & Amortization" },
            { id: "tax", label: "Tax & Take-Home" },
            { id: "emergency", label: "Emergency Runway" },
            { id: "breakeven", label: "Business Break-Even" },
            { id: "keypad", label: "Precision Keypad" },
          ] as const
        ).map((tab) => (
          <button
            key={tab.id}
            type="button"
            role="tab"
            aria-selected={activeTab === tab.id}
            onClick={() => setActiveTab(tab.id)}
            className={`segmented-tab ${activeTab === tab.id ? "segmented-tab-active" : ""}`}
            style={{ padding: "9px 14px", fontSize: "0.83rem", flexShrink: 0, whiteSpace: "nowrap" }}
          >
            {tab.label}
          </button>
        ))}
      </div>

      {/* 1. SIP & COMPOUND WEALTH */}
      {activeTab === "sip" && (
        <div className="grid-bento-main" style={{ gap: 20 }}>
          <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
            <div className="grid-3" style={{ gap: 12 }}>
              <div className="field">
                <label className="field-label" htmlFor="adv-sip-lump">Initial ({currencyCode})</label>
                <input id="adv-sip-lump" type="number" min="0" className="input" value={lumpSum} onChange={(e) => setLumpSum(e.target.value)} />
              </div>
              <div className="field">
                <label className="field-label" htmlFor="adv-sip-monthly">Monthly SIP</label>
                <input id="adv-sip-monthly" type="number" min="0" className="input" value={monthlySip} onChange={(e) => setMonthlySip(e.target.value)} />
              </div>
              <div className="field">
                <label className="field-label" htmlFor="adv-sip-rate">Return (% p.a.)</label>
                <input id="adv-sip-rate" type="number" step="0.5" min="0" className="input" value={sipRate} onChange={(e) => setSipRate(e.target.value)} />
              </div>
              <div className="field">
                <label className="field-label" htmlFor="adv-sip-years">Tenure (Years)</label>
                <input id="adv-sip-years" type="number" min="1" max="40" className="input" value={sipYears} onChange={(e) => setSipYears(e.target.value)} />
              </div>
              <div className="field">
                <label className="field-label" htmlFor="adv-sip-stepup">Annual Step-Up %</label>
                <input id="adv-sip-stepup" type="number" min="0" max="50" className="input" value={stepUpPct} onChange={(e) => setStepUpPct(e.target.value)} />
              </div>
              <div className="field">
                <label className="field-label" htmlFor="adv-sip-inf">Inflation % p.a.</label>
                <input id="adv-sip-inf" type="number" step="0.5" min="0" max="25" className="input" value={inflationPct} onChange={(e) => setInflationPct(e.target.value)} />
              </div>
            </div>

            <div className="grid-2-compact">
              <div className="card card-hero-networth" style={{ padding: 16 }}>
                <div style={{ fontSize: "0.75rem", color: "#CBD5E1" }}>Projected Maturity ({sipProjection.years}Y)</div>
                <div className="tabular-nums" style={{ fontSize: "1.45rem", fontWeight: 800, marginTop: 4 }}>
                  {formatMoney(sipProjection.balance, currencyCode)}
                </div>
                <div style={{ fontSize: "0.74rem", color: "#6EE7B7", marginTop: 4 }}>
                  {sipProjection.multiple.toFixed(2)}× total invested
                </div>
              </div>

              <div className="card-elevated" style={{ padding: 16 }}>
                <div style={{ fontSize: "0.75rem", color: "var(--text-secondary)" }}>Inflation-Adjusted Real Value</div>
                <div className="tabular-nums" style={{ fontSize: "1.45rem", fontWeight: 800, marginTop: 4, color: "#6D28D9" }}>
                  {formatMoney(sipProjection.realValue, currencyCode)}
                </div>
                <div style={{ fontSize: "0.74rem", color: "var(--text-secondary)", marginTop: 4 }}>
                  Invested: {formatMoney(sipProjection.invested, currencyCode)} · Gains: {formatMoney(sipProjection.gains, currencyCode)}
                </div>
              </div>
            </div>
          </div>

          <div className="card-elevated" style={{ padding: 16, display: "flex", flexDirection: "column", gap: 10 }}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
              <span style={{ fontSize: "0.84rem", fontWeight: 700, display: "inline-flex", alignItems: "center", gap: 6 }}>
                <TrendingUp size={15} color="#059669" /> Wealth Growth Curve
              </span>
              <span className="badge badge-emerald">Invested vs Total</span>
            </div>
            <div style={{ width: "100%", height: 220 }}>
              <ResponsiveContainer width="100%" height="100%">
                <AreaChart data={sipProjection.chartData}>
                  <defs>
                    <linearGradient id="advWealthGrad" x1="0" y1="0" x2="0" y2="1">
                      <stop offset="5%" stopColor="#10B981" stopOpacity={0.38} />
                      <stop offset="95%" stopColor="#10B981" stopOpacity={0} />
                    </linearGradient>
                    <linearGradient id="advInvGrad" x1="0" y1="0" x2="0" y2="1">
                      <stop offset="5%" stopColor="#8B5CF6" stopOpacity={0.28} />
                      <stop offset="95%" stopColor="#8B5CF6" stopOpacity={0} />
                    </linearGradient>
                  </defs>
                  <CartesianGrid stroke="#E2E8F0" strokeDasharray="3 3" />
                  <XAxis dataKey="year" stroke="#64748B" fontSize={12} />
                  <YAxis stroke="#64748B" fontSize={11} width={58} />
                  <Tooltip />
                  <Area type="monotone" dataKey="wealth" name="Projected Value" stroke="#10B981" strokeWidth={2} fill="url(#advWealthGrad)" />
                  <Area type="monotone" dataKey="invested" name="Total Invested" stroke="#8B5CF6" strokeWidth={2} fill="url(#advInvGrad)" />
                </AreaChart>
              </ResponsiveContainer>
            </div>
          </div>
        </div>
      )}

      {/* 2. EMI & AMORTIZATION ENGINE */}
      {activeTab === "emi" && (
        <div className="grid-bento-main" style={{ gap: 20 }}>
          <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
            <div className="grid-2-compact" style={{ gap: 12 }}>
              <div className="field">
                <label className="field-label" htmlFor="adv-emi-p">Loan Principal ({currencyCode})</label>
                <input id="adv-emi-p" type="number" min="0" className="input" value={loanPrincipal} onChange={(e) => setLoanPrincipal(e.target.value)} />
              </div>
              <div className="field">
                <label className="field-label" htmlFor="adv-emi-r">Interest Rate (% p.a.)</label>
                <input id="adv-emi-r" type="number" step="0.05" min="0" className="input" value={loanRate} onChange={(e) => setLoanRate(e.target.value)} />
              </div>
              <div className="field">
                <label className="field-label" htmlFor="adv-emi-y">Tenure (Years)</label>
                <input id="adv-emi-y" type="number" min="1" max="30" className="input" value={loanYears} onChange={(e) => setLoanYears(e.target.value)} />
              </div>
              <div className="field">
                <label className="field-label" htmlFor="adv-emi-prep">Extra Monthly Prepay</label>
                <input id="adv-emi-prep" type="number" min="0" className="input" value={extraPrepay} onChange={(e) => setExtraPrepay(e.target.value)} />
              </div>
            </div>

            <div className="grid-2-compact">
              <div className="card card-hero-networth" style={{ padding: 16 }}>
                <div style={{ fontSize: "0.75rem", color: "#CBD5E1" }}>Base Monthly EMI</div>
                <div className="tabular-nums" style={{ fontSize: "1.45rem", fontWeight: 800, marginTop: 4 }}>
                  {formatMoney(emiProjection.baseEmi, currencyCode)}
                </div>
                <div style={{ fontSize: "0.74rem", color: "#6EE7B7", marginTop: 4 }}>
                  Payoff in {emiProjection.actualMonths} months ({emiProjection.monthsSaved} mo saved)
                </div>
              </div>

              <div className="card-elevated" style={{ padding: 16 }}>
                <div style={{ fontSize: "0.75rem", color: "var(--text-secondary)" }}>Interest Saved via Prepayment</div>
                <div className="tabular-nums" style={{ fontSize: "1.45rem", fontWeight: 800, marginTop: 4, color: "#059669" }}>
                  {formatMoney(emiProjection.interestSaved, currencyCode)}
                </div>
                <div style={{ fontSize: "0.74rem", color: "var(--text-secondary)", marginTop: 4 }}>
                  Actual Interest: {formatMoney(emiProjection.actualInterest, currencyCode)}
                </div>
              </div>
            </div>
          </div>

          <div className="card-elevated" style={{ padding: 16, display: "flex", flexDirection: "column", gap: 10 }}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
              <span style={{ fontSize: "0.84rem", fontWeight: 700, display: "inline-flex", alignItems: "center", gap: 6 }}>
                <Landmark size={15} color="#7C3AED" /> Yearly Amortization Schedule
              </span>
              <span className="badge badge-purple">First 6 Years</span>
            </div>
            <div style={{ overflowX: "auto" }}>
              <table style={{ width: "100%", borderCollapse: "collapse", fontSize: "0.8rem" }}>
                <thead>
                  <tr style={{ color: "var(--text-secondary)", borderBottom: "1px solid var(--border-color)", textAlign: "left" }}>
                    <th style={{ padding: "8px 6px" }}>Year</th>
                    <th style={{ padding: "8px 6px" }}>Principal</th>
                    <th style={{ padding: "8px 6px" }}>Interest</th>
                    <th style={{ padding: "8px 6px" }}>Balance</th>
                  </tr>
                </thead>
                <tbody>
                  {emiProjection.schedule.map((row) => (
                    <tr key={row.year} style={{ borderBottom: "1px solid var(--border-color)" }}>
                      <td style={{ padding: "8px 6px", fontWeight: 700 }}>Y{row.year}</td>
                      <td className="tabular-nums" style={{ padding: "8px 6px", color: "#059669" }}>
                        {formatMoney(row.principalPaid, currencyCode)}
                      </td>
                      <td className="tabular-nums" style={{ padding: "8px 6px", color: "#B91C1C" }}>
                        {formatMoney(row.interestPaid, currencyCode)}
                      </td>
                      <td className="tabular-nums" style={{ padding: "8px 6px", fontWeight: 600 }}>
                        {formatMoney(row.closingBalance, currencyCode)}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        </div>
      )}

      {/* 3. TAX & TAKE-HOME */}
      {activeTab === "tax" && (
        <div className="grid-2" style={{ gap: 20 }}>
          <div style={{ display: "flex", flexDirection: "column", gap: 14 }}>
            <div className="segmented-tabs">
              <button
                type="button"
                onClick={() => setTaxMode("india_new")}
                className={`segmented-tab ${taxMode === "india_new" ? "segmented-tab-active" : ""}`}
                style={{ padding: "8px 10px", fontSize: "0.82rem" }}
              >
                India New Slabs (4% Cess)
              </button>
              <button
                type="button"
                onClick={() => setTaxMode("custom")}
                className={`segmented-tab ${taxMode === "custom" ? "segmented-tab-active" : ""}`}
                style={{ padding: "8px 10px", fontSize: "0.82rem" }}
              >
                Custom Flat Rate (%)
              </button>
            </div>

            <div className="grid-3" style={{ gap: 12 }}>
              <div className="field">
                <label className="field-label" htmlFor="adv-tax-gross">Annual Gross ({currencyCode})</label>
                <input id="adv-tax-gross" type="number" min="0" className="input" value={annualGross} onChange={(e) => setAnnualGross(e.target.value)} />
              </div>
              <div className="field">
                <label className="field-label" htmlFor="adv-tax-ded">Exempt / Std Deduction</label>
                <input id="adv-tax-ded" type="number" min="0" className="input" value={deductions} onChange={(e) => setDeductions(e.target.value)} />
              </div>
              {taxMode === "custom" && (
                <div className="field">
                  <label className="field-label" htmlFor="adv-tax-rate">Tax Rate (%)</label>
                  <input id="adv-tax-rate" type="number" min="0" max="80" step="0.5" className="input" value={customTaxRate} onChange={(e) => setCustomTaxRate(e.target.value)} />
                </div>
              )}
            </div>
          </div>

          <div className="grid-2-compact" style={{ gap: 14 }}>
            <div className="card card-hero-networth" style={{ padding: 18 }}>
              <div style={{ fontSize: "0.78rem", color: "#CBD5E1" }}>Monthly Take-Home</div>
              <div className="tabular-nums" style={{ fontSize: "1.6rem", fontWeight: 800, marginTop: 6 }}>
                {formatMoney(taxProjection.monthlyInHand, currencyCode)}
              </div>
              <div style={{ fontSize: "0.75rem", color: "#6EE7B7", marginTop: 6 }}>
                Annual Net: {formatMoney(taxProjection.netAnnual, currencyCode)}
              </div>
            </div>

            <div className="card-elevated" style={{ padding: 18 }}>
              <div style={{ fontSize: "0.78rem", color: "var(--text-secondary)", display: "inline-flex", alignItems: "center", gap: 6 }}>
                <Percent size={14} color="#7C3AED" /> Estimated Annual Tax
              </div>
              <div className="tabular-nums" style={{ fontSize: "1.55rem", fontWeight: 800, marginTop: 6, color: "#B91C1C" }}>
                {formatMoney(taxProjection.tax, currencyCode)}
              </div>
              <div style={{ fontSize: "0.75rem", color: "var(--text-secondary)", marginTop: 6 }}>
                Effective Rate: <strong>{taxProjection.effectiveRate.toFixed(2)}%</strong> · Taxable:{" "}
                {formatMoney(taxProjection.taxable, currencyCode)}
              </div>
            </div>
          </div>
        </div>
      )}

      {/* 4. EMERGENCY RUNWAY */}
      {activeTab === "emergency" && (
        <div className="grid-2" style={{ gap: 20 }}>
          <div className="grid-2-compact" style={{ gap: 12 }}>
            <div className="field">
              <label className="field-label" htmlFor="adv-em-needs">Monthly Essentials ({currencyCode})</label>
              <input id="adv-em-needs" type="number" min="0" className="input" value={monthlyNeeds} onChange={(e) => setMonthlyNeeds(e.target.value)} />
            </div>
            <div className="field">
              <label className="field-label" htmlFor="adv-em-res">Current Liquid Reserve</label>
              <input id="adv-em-res" type="number" min="0" className="input" value={currentReserve} onChange={(e) => setCurrentReserve(e.target.value)} />
            </div>
            <div className="field">
              <label className="field-label" htmlFor="adv-em-months">Target Months (3–12)</label>
              <input id="adv-em-months" type="number" min="1" max="24" className="input" value={targetMonths} onChange={(e) => setTargetMonths(e.target.value)} />
            </div>
            <div className="field">
              <label className="field-label" htmlFor="adv-em-save">Monthly Savings Capacity</label>
              <input id="adv-em-save" type="number" min="0" className="input" value={monthlySaveCap} onChange={(e) => setMonthlySaveCap(e.target.value)} />
            </div>
          </div>

          <div className="card-elevated" style={{ padding: 20, display: "flex", flexDirection: "column", justifyContent: "space-between", gap: 12 }}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", flexWrap: "wrap", gap: 8 }}>
              <span style={{ fontWeight: 700, display: "inline-flex", alignItems: "center", gap: 6 }}>
                <PiggyBank size={17} color="#059669" /> Target Emergency Reserve
              </span>
              <strong className="tabular-nums" style={{ fontSize: "1.4rem", color: "#059669" }}>
                {formatMoney(emergencyProjection.targetFund, currencyCode)}
              </strong>
            </div>

            <div className="progress-track" style={{ height: 10 }}>
              <div className="progress-fill-emerald" style={{ width: `${emergencyProjection.pct}%` }} />
            </div>

            <div style={{ display: "flex", justifyContent: "space-between", flexWrap: "wrap", gap: 8, fontSize: "0.8rem", color: "var(--text-secondary)" }}>
              <span>
                Current Runway: <strong style={{ color: "var(--text-primary)" }}>{emergencyProjection.currentRunway.toFixed(1)} mo</strong>
              </span>
              <span>
                Funding Gap: <strong style={{ color: "#B45309" }}>{formatMoney(emergencyProjection.gap, currencyCode)}</strong>
              </span>
              <span>
                ETA:{" "}
                <strong style={{ color: "#6D28D9" }}>
                  {emergencyProjection.monthsToGoal !== null ? `${emergencyProjection.monthsToGoal} months` : "—"}
                </strong>
              </span>
            </div>
          </div>
        </div>
      )}

      {/* 5. BUSINESS BREAK-EVEN & UNIT ECONOMICS */}
      {activeTab === "breakeven" && (
        <div className="grid-2" style={{ gap: 20 }}>
          <div className="grid-2-compact" style={{ gap: 12 }}>
            <div className="field">
              <label className="field-label" htmlFor="adv-be-fixed">Monthly Fixed Costs ({currencyCode})</label>
              <input id="adv-be-fixed" type="number" min="0" className="input" value={fixedCosts} onChange={(e) => setFixedCosts(e.target.value)} />
            </div>
            <div className="field">
              <label className="field-label" htmlFor="adv-be-price">Selling Price / Unit</label>
              <input id="adv-be-price" type="number" min="0" className="input" value={unitPrice} onChange={(e) => setUnitPrice(e.target.value)} />
            </div>
            <div className="field">
              <label className="field-label" htmlFor="adv-be-var">Variable Cost / Unit</label>
              <input id="adv-be-var" type="number" min="0" className="input" value={unitVarCost} onChange={(e) => setUnitVarCost(e.target.value)} />
            </div>
            <div className="field">
              <label className="field-label" htmlFor="adv-be-units">Current Monthly Units</label>
              <input id="adv-be-units" type="number" min="0" className="input" value={currentUnits} onChange={(e) => setCurrentUnits(e.target.value)} />
            </div>
          </div>

          <div className="grid-2-compact" style={{ gap: 14 }}>
            <div className="card card-hero-networth" style={{ padding: 18 }}>
              <div style={{ fontSize: "0.78rem", color: "#CBD5E1", display: "inline-flex", alignItems: "center", gap: 6 }}>
                <Briefcase size={14} color="#6EE7B7" /> Break-Even Volume
              </div>
              <div className="tabular-nums" style={{ fontSize: "1.55rem", fontWeight: 800, marginTop: 6 }}>
                {breakEvenProjection.breakEvenUnits !== null ? `${breakEvenProjection.breakEvenUnits} units` : "N/A"}
              </div>
              <div style={{ fontSize: "0.75rem", color: "#6EE7B7", marginTop: 6 }}>
                Revenue Target:{" "}
                {breakEvenProjection.breakEvenRevenue !== null
                  ? formatMoney(breakEvenProjection.breakEvenRevenue, currencyCode)
                  : "Price must exceed cost"}
              </div>
            </div>

            <div className="card-elevated" style={{ padding: 18 }}>
              <div style={{ fontSize: "0.78rem", color: "var(--text-secondary)" }}>Projected Operating Profit</div>
              <div
                className="tabular-nums"
                style={{
                  fontSize: "1.55rem",
                  fontWeight: 800,
                  marginTop: 6,
                  color: breakEvenProjection.operatingProfit >= 0 ? "#059669" : "#DC2626",
                }}
              >
                {formatMoney(breakEvenProjection.operatingProfit, currencyCode)}
              </div>
              <div style={{ fontSize: "0.75rem", color: "var(--text-secondary)", marginTop: 6 }}>
                Unit Margin: {formatMoney(breakEvenProjection.marginPerUnit, currencyCode)} ({breakEvenProjection.marginRatio.toFixed(1)}%)
              </div>
            </div>
          </div>
        </div>
      )}

      {/* 6. PRECISION KEYPAD CALCULATOR */}
      {activeTab === "keypad" && (
        <div className="grid-2" style={{ gap: 20 }}>
          <div style={{ display: "flex", flexDirection: "column", gap: 12 }}>
            <div className="card card-hero-networth" style={{ padding: 18 }}>
              <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", fontSize: "0.75rem", color: "#94A3B8" }}>
                <span>EXPRESSION PAD · M = {memoryVal}</span>
                <div style={{ display: "flex", gap: 6 }}>
                  <button
                    type="button"
                    className="badge"
                    style={{ cursor: "pointer" }}
                    onClick={() => {
                      if (liveEval !== null) setMemoryVal((m) => m + liveEval);
                    }}
                  >
                    M+
                  </button>
                  <button
                    type="button"
                    className="badge"
                    style={{ cursor: "pointer" }}
                    onClick={() => setExpr((prev) => `${prev}${memoryVal}`)}
                  >
                    MR
                  </button>
                  <button
                    type="button"
                    className="badge"
                    style={{ cursor: "pointer" }}
                    onClick={() => setMemoryVal(0)}
                  >
                    MC
                  </button>
                </div>
              </div>

              <input
                type="text"
                aria-label="Calculator expression"
                value={expr}
                onChange={(e) => setExpr(e.target.value)}
                className="tabular-nums"
                style={{
                  width: "100%",
                  marginTop: 10,
                  background: "transparent",
                  border: "none",
                  outline: "none",
                  color: "#FFFFFF",
                  fontSize: "1.45rem",
                  fontWeight: 700,
                  textAlign: "right",
                }}
              />
              <div className="tabular-nums" style={{ textAlign: "right", fontSize: "1rem", color: "#6EE7B7", marginTop: 6 }}>
                = {liveEval !== null ? formatMoney(liveEval, currencyCode) : "Invalid expression"}
              </div>
            </div>

            <div style={{ display: "grid", gridTemplateColumns: "repeat(4, minmax(0, 1fr))", gap: 8 }}>
              {[
                "AC", "(", ")", "DEL",
                "7", "8", "9", "/",
                "4", "5", "6", "*",
                "1", "2", "3", "-",
                "0", ".", "%", "+",
                "×12", "÷12", "+18%GST", "=",
              ].map((key) => {
                const isEquals = key === "=";
                const isOp = ["/", "*", "-", "+", "%", "^"].includes(key);
                return (
                  <button
                    key={key}
                    type="button"
                    onClick={() => handleKeypadPress(key)}
                    className={isEquals ? "btn iridescent-pill" : "btn btn-secondary"}
                    style={{
                      minHeight: 44,
                      padding: "8px 6px",
                      fontSize: "0.86rem",
                      fontWeight: 700,
                      color: isEquals ? "#0F172A" : isOp ? "#6D28D9" : "var(--text-primary)",
                    }}
                  >
                    {key === "DEL" ? <Delete size={16} /> : key === "AC" ? <RotateCcw size={15} /> : key}
                  </button>
                );
              })}
            </div>
          </div>

          <div className="card-elevated" style={{ padding: 18, display: "flex", flexDirection: "column", gap: 10 }}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
              <span style={{ fontWeight: 700, fontSize: "0.9rem" }}>Calculation Tape</span>
              {history.length > 0 && (
                <button
                  type="button"
                  onClick={() => setHistory([])}
                  className="badge"
                  style={{ cursor: "pointer" }}
                >
                  Clear
                </button>
              )}
            </div>

            {history.length === 0 ? (
              <div style={{ color: "var(--text-secondary)", fontSize: "0.82rem", padding: "24px 0", textAlign: "center" }}>
                Press <strong>=</strong> to save calculations to the tape. Click any entry to reuse it.
              </div>
            ) : (
              <div style={{ display: "flex", flexDirection: "column", gap: 8 }}>
                {history.map((item, idx) => (
                  <button
                    key={`${item.expr}-${idx}`}
                    type="button"
                    onClick={() => setExpr(String(item.result))}
                    className="card"
                    style={{
                      padding: "10px 12px",
                      display: "flex",
                      justifyContent: "space-between",
                      alignItems: "center",
                      cursor: "pointer",
                      textAlign: "left",
                    }}
                  >
                    <span style={{ fontSize: "0.8rem", color: "var(--text-secondary)" }}>{item.expr}</span>
                    <strong className="tabular-nums" style={{ fontSize: "0.88rem", color: "#059669" }}>
                      {formatMoney(item.result, currencyCode)}
                    </strong>
                  </button>
                ))}
              </div>
            )}
          </div>
        </div>
      )}
    </section>
  );
}
