"use client";

import React from "react";
import Link from "next/link";
import { ArrowRight, Layers } from "lucide-react";

interface StagePlaceholderProps {
  section: string;
  stageNumber: string;
  description: string;
  plannedCapabilities: string[];
  activeProfileLabel: string;
}

export function StagePlaceholder({
  section,
  stageNumber,
  description,
  plannedCapabilities,
  activeProfileLabel,
}: StagePlaceholderProps) {
  return (
    <div className="card" style={{ display: "flex", flexDirection: "column", gap: 20 }}>
      <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", flexWrap: "wrap", gap: 12 }}>
        <div style={{ display: "flex", alignItems: "center", gap: 12 }}>
          <div
            style={{
              width: 44,
              height: 44,
              borderRadius: 12,
              background: "var(--accent-purple-soft)",
              color: "var(--accent-purple)",
              display: "flex",
              alignItems: "center",
              justifyContent: "center",
            }}
          >
            <Layers size={22} />
          </div>
          <div>
            <h1 style={{ margin: 0, fontSize: "1.35rem" }}>{section}</h1>
            <p style={{ margin: "4px 0 0", color: "var(--text-secondary)", fontSize: "0.875rem" }}>
              Active Ledger: <strong style={{ color: "var(--text-primary)" }}>{activeProfileLabel}</strong>
            </p>
          </div>
        </div>
        <span className="badge badge-purple">{stageNumber}</span>
      </div>

      <p style={{ margin: 0, color: "var(--text-secondary)", lineHeight: 1.6 }}>{description}</p>

      <div className="card-elevated">
        <div style={{ fontWeight: 600, marginBottom: 12, fontSize: "0.92rem" }}>
          Scheduled Modules for {section}
        </div>
        <div className="grid-2">
          {plannedCapabilities.map((item) => (
            <div
              key={item}
              style={{
                display: "flex",
                alignItems: "center",
                gap: 10,
                fontSize: "0.875rem",
                color: "var(--text-secondary)",
              }}
            >
              <span
                style={{
                  width: 8,
                  height: 8,
                  borderRadius: "50%",
                  background: "var(--accent-emerald)",
                  flexShrink: 0,
                }}
              />
              <span>{item}</span>
            </div>
          ))}
        </div>
      </div>

      <div>
        <Link href="/home" className="btn btn-secondary">
          <span>Return to Home Overview</span>
          <ArrowRight size={16} />
        </Link>
      </div>
    </div>
  );
}
