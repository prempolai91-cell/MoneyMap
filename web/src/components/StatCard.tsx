"use client";

import React from "react";

interface StatCardProps {
  title: string;
  value: string;
  subtitle: string;
  badgeText?: string;
  badgeTone?: "purple" | "emerald" | "neutral";
  icon?: React.ReactNode;
}

export function StatCard({
  title,
  value,
  subtitle,
  badgeText,
  badgeTone = "neutral",
  icon,
}: StatCardProps) {
  const badgeClass =
    badgeTone === "purple"
      ? "badge badge-purple"
      : badgeTone === "emerald"
        ? "badge badge-emerald"
        : "badge";

  return (
    <div className="card" style={{ display: "flex", flexDirection: "column", gap: 12 }}>
      <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", gap: 8 }}>
        <span style={{ fontSize: "0.85rem", color: "var(--text-secondary)", fontWeight: 600 }}>
          {title}
        </span>
        {icon}
      </div>
      <div style={{ fontSize: "1.6rem", fontWeight: 700, letterSpacing: "-0.02em" }}>{value}</div>
      <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", gap: 8, flexWrap: "wrap" }}>
        <span style={{ fontSize: "0.8rem", color: "var(--text-secondary)" }}>{subtitle}</span>
        {badgeText && <span className={badgeClass}>{badgeText}</span>}
      </div>
    </div>
  );
}
