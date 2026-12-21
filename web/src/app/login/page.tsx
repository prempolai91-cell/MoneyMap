"use client";

import React, { useEffect, useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { ArrowLeft, ArrowRight, Lock, ShieldCheck } from "lucide-react";

import { BrandLogo } from "@/components/BrandLogo";
import { useAuth } from "@/context/AuthContext";
import { ApiError } from "@/lib/api";

export default function LoginPage() {
  const { user, login } = useAuth();
  const router = useRouter();

  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [submitting, setSubmitting] = useState(false);

  useEffect(() => {
    if (user) {
      router.replace("/home");
    }
  }, [user, router]);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setSubmitting(true);
    try {
      await login({ email, password });
      router.push("/home");
    } catch (err) {
      if (err instanceof ApiError) {
        setError(err.detail);
      } else {
        setError("Unable to reach MoneyMap API. Verify the backend server is running.");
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
          <span className="badge badge-purple" style={{ alignSelf: "flex-start", background: "rgba(139,92,246,0.24)", color: "#DDD6FE", borderColor: "rgba(167,139,250,0.45)" }}>
            Dual-Profile Architecture
          </span>
          <h1 style={{ margin: 0, fontSize: "2.25rem", lineHeight: 1.15, color: "#FFFFFF" }}>
            One account. Two completely isolated financial ledgers.
          </h1>
          <p style={{ margin: 0, color: "#CBD5E1", lineHeight: 1.6 }}>
            Manage your Personal wealth and Business cash flow separately with transparent formulas,
            INR default precision, and multi-currency tracking.
          </p>
        </div>
        <div style={{ display: "flex", alignItems: "center", gap: 8, color: "#94A3B8", fontSize: "0.85rem" }}>
          <ShieldCheck size={16} color="#42D69A" />
          <span>Protected by Argon2id hashing and JWT session isolation</span>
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

          <div style={{ marginBottom: 24 }}>
            <h2 style={{ margin: 0, fontSize: "1.5rem" }}>Sign in to MoneyMap</h2>
            <p style={{ margin: "6px 0 0", color: "var(--text-secondary)", fontSize: "0.9rem" }}>
              Access your Personal and Business financial profiles
            </p>
          </div>

          {error && (
            <div className="alert-error" role="alert" style={{ marginBottom: 16 }}>
              {error}
            </div>
          )}

          <form className="form-stack" onSubmit={handleSubmit}>
            <div className="field">
              <label className="field-label" htmlFor="login-email">
                Email Address
              </label>
              <input
                id="login-email"
                type="email"
                className="input"
                placeholder="you@example.com"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                required
                autoComplete="email"
              />
            </div>

            <div className="field">
              <label className="field-label" htmlFor="login-password">
                Password
              </label>
              <input
                id="login-password"
                type="password"
                className="input"
                placeholder="Enter your password"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                required
                autoComplete="current-password"
              />
            </div>

            <button type="submit" className="btn btn-primary" disabled={submitting}>
              <Lock size={16} />
              <span>{submitting ? "Signing in..." : "Sign In"}</span>
              {!submitting && <ArrowRight size={16} />}
            </button>
          </form>

          <p style={{ margin: "20px 0 0", fontSize: "0.875rem", color: "var(--text-secondary)", textAlign: "center" }}>
            New to MoneyMap?{" "}
            <Link href="/register" style={{ color: "#059669", fontWeight: 700 }}>
              Create your account
            </Link>
          </p>
        </div>
      </section>
    </div>
  );
}
