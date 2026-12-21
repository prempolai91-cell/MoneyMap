"use client";

import React, { useEffect, useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { ArrowLeft, ArrowRight, CheckCircle2, UserPlus } from "lucide-react";

import { BrandLogo } from "@/components/BrandLogo";
import { useAuth } from "@/context/AuthContext";
import { ApiError, apiClient } from "@/lib/api";
import type { Currency } from "@/types/api";

const FALLBACK_CURRENCIES: Currency[] = [
  { code: "INR", name: "Indian Rupee", symbol: "₹", minor_unit: 2, is_active: true },
  { code: "USD", name: "US Dollar", symbol: "$", minor_unit: 2, is_active: true },
  { code: "EUR", name: "Euro", symbol: "€", minor_unit: 2, is_active: true },
  { code: "GBP", name: "British Pound", symbol: "£", minor_unit: 2, is_active: true },
  { code: "AED", name: "UAE Dirham", symbol: "د.إ", minor_unit: 2, is_active: true },
  { code: "JPY", name: "Japanese Yen", symbol: "¥", minor_unit: 0, is_active: true },
];

export default function RegisterPage() {
  const { user, register } = useAuth();
  const router = useRouter();

  const [fullName, setFullName] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [businessName, setBusinessName] = useState("");
  const [baseCurrency, setBaseCurrency] = useState("INR");
  const [currencies, setCurrencies] = useState<Currency[]>(FALLBACK_CURRENCIES);
  const [error, setError] = useState<string | null>(null);
  const [submitting, setSubmitting] = useState(false);

  useEffect(() => {
    if (user) {
      router.replace("/home");
    }
  }, [user, router]);

  useEffect(() => {
    apiClient
      .listCurrencies()
      .then((list) => {
        if (list.length > 0) setCurrencies(list);
      })
      .catch(() => {
        // Fallback currency list remains available if API is temporarily unreachable
      });
  }, []);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setSubmitting(true);
    try {
      await register({
        full_name: fullName,
        email,
        password,
        base_currency: baseCurrency,
        business_name: businessName.trim() || undefined,
      });
      router.push("/home");
    } catch (err) {
      if (err instanceof ApiError) {
        setError(err.detail);
      } else {
        setError("Unable to register right now. Verify the MoneyMap backend is running.");
      }
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div className="auth-page">
      <section className="auth-hero">
        <Link href="/" aria-label="Back to MoneyMap home" style={{ alignSelf: "flex-start" }}>
          <BrandLogo inverted />
        </Link>
        <div style={{ maxWidth: 460, display: "flex", flexDirection: "column", gap: 18 }}>
          <span className="badge badge-emerald" style={{ alignSelf: "flex-start", background: "rgba(16,185,129,0.22)", color: "#6EE7B7", borderColor: "rgba(52,211,153,0.45)" }}>
            INR Default · Privacy By Default
          </span>
          <h1 style={{ margin: 0, fontSize: "2.15rem", lineHeight: 1.15, color: "#FFFFFF" }}>
            Initialize both Personal &amp; Business environments in seconds.
          </h1>
          <div style={{ display: "flex", flexDirection: "column", gap: 12, color: "#CBD5E1" }}>
            <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
              <CheckCircle2 size={17} color="#42D69A" />
              <span>Automatic creation of separate Personal & Business profiles</span>
            </div>
            <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
              <CheckCircle2 size={17} color="#42D69A" />
              <span>Decimal monetary precision with ISO 4217 currencies</span>
            </div>
            <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
              <CheckCircle2 size={17} color="#42D69A" />
              <span>100% deterministic calculations — no AI or opaque predictions</span>
            </div>
          </div>
        </div>
        <div style={{ fontSize: "0.85rem", color: "#94A3B8" }}>
          MoneyMap · Track Money. Measure Growth. Build Wealth.
        </div>
      </section>

      <section className="auth-form-panel">
        <div className="auth-card">
          <div style={{ marginBottom: 16 }}>
            <Link
              href="/"
              className="btn btn-secondary"
              style={{
                padding: "7px 14px",
                minHeight: 36,
                fontSize: "0.82rem",
                borderRadius: 999,
              }}
            >
              <ArrowLeft size={15} />
              <span>Back to Home</span>
            </Link>
          </div>

          <div style={{ marginBottom: 22 }}>
            <h2 style={{ margin: 0, fontSize: "1.5rem" }}>Create MoneyMap Account</h2>
            <p style={{ margin: "6px 0 0", color: "var(--text-secondary)", fontSize: "0.9rem" }}>
              Your Personal and Business profiles will be created automatically
            </p>
          </div>

          {error && (
            <div className="alert-error" role="alert" style={{ marginBottom: 16 }}>
              {error}
            </div>
          )}

          <form className="form-stack" onSubmit={handleSubmit}>
            <div className="field">
              <label className="field-label" htmlFor="reg-name">
                Full Name
              </label>
              <input
                id="reg-name"
                type="text"
                className="input"
                placeholder="Aarav Sharma"
                value={fullName}
                onChange={(e) => setFullName(e.target.value)}
                required
                minLength={2}
              />
            </div>

            <div className="field">
              <label className="field-label" htmlFor="reg-email">
                Email Address
              </label>
              <input
                id="reg-email"
                type="email"
                className="input"
                placeholder="aarav@example.com"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                required
                autoComplete="email"
              />
            </div>

            <div className="field">
              <label className="field-label" htmlFor="reg-password">
                Password
              </label>
              <input
                id="reg-password"
                type="password"
                className="input"
                placeholder="Min 8 chars, upper, lower & number"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                required
                minLength={8}
                autoComplete="new-password"
              />
            </div>

            <div className="grid-2">
              <div className="field">
                <label className="field-label" htmlFor="reg-currency">
                  Base Currency
                </label>
                <select
                  id="reg-currency"
                  className="input"
                  value={baseCurrency}
                  onChange={(e) => setBaseCurrency(e.target.value)}
                >
                  {currencies.map((c) => (
                    <option key={c.code} value={c.code}>
                      {c.code} ({c.symbol}) — {c.name}
                    </option>
                  ))}
                </select>
              </div>

              <div className="field">
                <label className="field-label" htmlFor="reg-business">
                  Business Name (Optional)
                </label>
                <input
                  id="reg-business"
                  type="text"
                  className="input"
                  placeholder="e.g. Sharma Studio"
                  value={businessName}
                  onChange={(e) => setBusinessName(e.target.value)}
                />
              </div>
            </div>

            <button type="submit" className="btn btn-emerald" disabled={submitting}>
              <UserPlus size={16} />
              <span>{submitting ? "Creating Profiles..." : "Create Account & Profiles"}</span>
              {!submitting && <ArrowRight size={16} />}
            </button>
          </form>

          <p style={{ margin: "20px 0 0", fontSize: "0.875rem", color: "var(--text-secondary)", textAlign: "center" }}>
            Already have an account?{" "}
            <Link href="/login" style={{ color: "#6D28D9", fontWeight: 700 }}>
              Sign in
            </Link>
          </p>
        </div>
      </section>
    </div>
  );
}
