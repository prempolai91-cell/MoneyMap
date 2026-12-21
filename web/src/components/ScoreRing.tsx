"use client";

import { useEffect, useState } from "react";
import { Edit3, ShieldCheck } from "lucide-react";

interface ScoreRingProps {
  title: string;
  score: number | null;
  rankLabel: string;
  confidenceLabel: string;
  accent?: "purple" | "emerald";
}

const CIBIL_STORAGE_KEY = "moneymap_self_reported_cibil";

function getCibilBand(value: number | null): {
  label: string;
  color: string;
  badgeClass: string;
} {
  if (value === null) {
    return { label: "Not Recorded", color: "#64748B", badgeClass: "badge" };
  }
  if (value >= 750) {
    return { label: "Excellent", color: "#059669", badgeClass: "badge badge-emerald" };
  }
  if (value >= 650) {
    return { label: "Good", color: "#0891B2", badgeClass: "badge badge-cyan" };
  }
  if (value >= 550) {
    return { label: "Average", color: "#D97706", badgeClass: "badge badge-amber" };
  }
  return { label: "Needs Work", color: "#DC2626", badgeClass: "badge badge-danger" };
}

export function ScoreRing({
  title,
  score,
  rankLabel,
  confidenceLabel,
}: ScoreRingProps) {
  const [cibilScore, setCibilScore] = useState<number | null>(null);
  const [editingCibil, setEditingCibil] = useState(false);
  const [cibilInput, setCibilInput] = useState("");
  const [inputError, setInputError] = useState<string | null>(null);

  useEffect(() => {
    if (typeof window === "undefined") return;
    const saved = window.localStorage.getItem(CIBIL_STORAGE_KEY);
    if (saved) {
      const parsed = Number.parseInt(saved, 10);
      if (Number.isInteger(parsed) && parsed >= 300 && parsed <= 900) {
        setCibilScore(parsed);
        setCibilInput(String(parsed));
      }
    }
  }, []);

  const radius = 104;
  const circumference = 2 * Math.PI * radius;
  const normalizedCibil =
    cibilScore === null ? 0 : Math.max(0, Math.min(1, (cibilScore - 300) / 600));
  const strokeDashoffset = circumference - normalizedCibil * circumference;
  const band = getCibilBand(cibilScore);

  const handleSaveCibil = (e: React.FormEvent) => {
    e.preventDefault();
    const trimmed = cibilInput.trim();
    if (!trimmed) {
      setCibilScore(null);
      if (typeof window !== "undefined") {
        window.localStorage.removeItem(CIBIL_STORAGE_KEY);
      }
      setInputError(null);
      setEditingCibil(false);
      return;
    }
    const parsed = Number.parseInt(trimmed, 10);
    if (!Number.isInteger(parsed) || parsed < 300 || parsed > 900) {
      setInputError("Enter a valid CIBIL score between 300 and 900.");
      return;
    }
    setCibilScore(parsed);
    if (typeof window !== "undefined") {
      window.localStorage.setItem(CIBIL_STORAGE_KEY, String(parsed));
    }
    setInputError(null);
    setEditingCibil(false);
  };

  return (
    <div
      style={{
        display: "flex",
        flexDirection: "column",
        justifyContent: "center",
        alignItems: "center",
        textAlign: "center",
        gap: 12,
        padding: "8px 4px",
        background: "transparent",
        border: "none",
      }}
    >
      {/* Floating 3D Circular Orb Hovering Directly in Air (No Square Box) */}
      <div className="floating-score-orb-stage">
        <div
          className="floating-score-orb"
          aria-label="Floating CIBIL and MoneyMap Score Circle"
        >
          <svg
            width="240"
            height="240"
            viewBox="0 0 240 240"
            style={{
              position: "absolute",
              inset: 4,
              transform: "rotate(-90deg)",
              pointerEvents: "none",
            }}
          >
            <defs>
              <linearGradient id="cibilOrbGrad" x1="0%" y1="0%" x2="100%" y2="100%">
                <stop offset="0%" stopColor="#EF4444" />
                <stop offset="35%" stopColor="#F59E0B" />
                <stop offset="70%" stopColor="#06B6D4" />
                <stop offset="100%" stopColor="#10B981" />
              </linearGradient>
            </defs>

            <circle
              cx="120"
              cy="120"
              r={113}
              fill="none"
              stroke="rgba(139, 92, 246, 0.25)"
              strokeWidth="2"
              strokeDasharray="2 7"
            />

            <circle
              cx="120"
              cy="120"
              r={radius}
              fill="none"
              stroke="#E2E8F0"
              strokeWidth="10"
            />

            {cibilScore === null ? (
              <circle
                cx="120"
                cy="120"
                r={radius}
                fill="none"
                stroke="url(#cibilOrbGrad)"
                strokeOpacity="0.34"
                strokeDasharray="7 8"
                strokeWidth="10"
                strokeLinecap="round"
              />
            ) : (
              <circle
                cx="120"
                cy="120"
                r={radius}
                fill="none"
                stroke="url(#cibilOrbGrad)"
                strokeWidth="10"
                strokeLinecap="round"
                strokeDasharray={circumference}
                strokeDashoffset={strokeDashoffset}
                style={{ transition: "stroke-dashoffset 0.55s ease" }}
              />
            )}
          </svg>

          {/* Content Inside the Floating Circle */}
          <div
            style={{
              position: "relative",
              zIndex: 2,
              display: "flex",
              flexDirection: "column",
              alignItems: "center",
              justifyContent: "center",
              gap: 5,
              padding: "0 20px",
            }}
          >
            <span
              style={{
                fontSize: "0.68rem",
                fontWeight: 800,
                letterSpacing: "0.08em",
                color: "#64748B",
                textTransform: "uppercase",
              }}
            >
              CIBIL SCORE
            </span>

            <div style={{ display: "flex", alignItems: "baseline", gap: 3 }}>
              <span
                className="tabular-nums"
                style={{
                  fontSize: "2.5rem",
                  fontWeight: 800,
                  lineHeight: 1.05,
                  color: cibilScore === null ? "#0F172A" : band.color,
                }}
              >
                {cibilScore === null ? "—" : cibilScore}
              </span>
              <span style={{ fontSize: "0.9rem", color: "#64748B", fontWeight: 600 }}>
                / 900
              </span>
            </div>

            <span className={band.badgeClass} style={{ fontSize: "0.72rem", padding: "3px 10px" }}>
              {band.label}
            </span>

            <div
              style={{
                marginTop: 4,
                fontSize: "0.73rem",
                color: "#475569",
                fontWeight: 600,
              }}
            >
              {title.replace(" Financial Score", "")}: {score === null ? "—" : score}/100 ({rankLabel})
            </div>
          </div>
        </div>

        {/* Soft Breathing Ground Shadow */}
        <div className="floating-orb-shadow" aria-hidden="true" />
      </div>

      {/* Compact Floating Pills Beneath the Circle (No Box) */}
      {editingCibil ? (
        <form
          onSubmit={handleSaveCibil}
          style={{
            width: "100%",
            maxWidth: 320,
            display: "flex",
            flexDirection: "column",
            gap: 8,
          }}
        >
          <div style={{ display: "flex", gap: 8 }}>
            <input
              type="number"
              min={300}
              max={900}
              placeholder="300–900 (blank clears)"
              value={cibilInput}
              onChange={(e) => setCibilInput(e.target.value)}
              className="input"
              style={{ padding: "8px 12px", fontSize: "0.85rem" }}
            />
            <button type="submit" className="btn iridescent-pill" style={{ padding: "8px 14px", fontSize: "0.82rem" }}>
              Save
            </button>
            <button
              type="button"
              className="btn btn-secondary"
              style={{ padding: "8px 12px", fontSize: "0.82rem" }}
              onClick={() => {
                setEditingCibil(false);
                setInputError(null);
              }}
            >
              Cancel
            </button>
          </div>
          {inputError && (
            <div style={{ fontSize: "0.76rem", color: "#DC2626" }}>{inputError}</div>
          )}
        </form>
      ) : (
        <div
          style={{
            display: "flex",
            alignItems: "center",
            justifyContent: "center",
            flexWrap: "wrap",
            gap: 8,
          }}
        >
          <span
            className="badge"
            title="MoneyMap 0–100 score is deterministic; CIBIL reference is self-reported."
            style={{ fontSize: "0.74rem", padding: "6px 11px", background: "#FFFFFF" }}
          >
            <ShieldCheck size={13} color="#10B981" />
            <span>{confidenceLabel}</span>
          </span>

          <button
            type="button"
            onClick={() => setEditingCibil(true)}
            className="badge badge-purple"
            style={{ cursor: "pointer", padding: "6px 12px", fontSize: "0.74rem" }}
          >
            <Edit3 size={12} />
            <span>{cibilScore === null ? "Set CIBIL Score" : "Edit CIBIL Score"}</span>
          </button>
        </div>
      )}
    </div>
  );
}
