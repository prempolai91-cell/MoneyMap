"use client";

import { Compass } from "lucide-react";

export function BrandLogo({
  compact = false,
  centered = false,
  inverted = false,
}: {
  compact?: boolean;
  centered?: boolean;
  inverted?: boolean;
}) {
  return (
    <div
      style={{
        display: "flex",
        alignItems: "center",
        justifyContent: centered ? "center" : "flex-start",
        gap: compact ? 10 : 12,
      }}
    >
      <div
        style={{
          width: compact ? 34 : 40,
          height: compact ? 34 : 40,
          borderRadius: 12,
          background: "linear-gradient(125deg, #7EE8FA 0%, #A78BFA 52%, #F472B6 100%)",
          boxShadow: "0 6px 18px rgba(139, 92, 246, 0.25)",
          display: "flex",
          alignItems: "center",
          justifyContent: "center",
          color: "#0F172A",
          flexShrink: 0,
        }}
      >
        <Compass size={compact ? 19 : 22} strokeWidth={2.4} />
      </div>
      <div style={{ textAlign: "left" }}>
        <div
          style={{
            fontWeight: 800,
            fontSize: compact ? "1.05rem" : "1.18rem",
            letterSpacing: "0.04em",
            lineHeight: 1.1,
          }}
        >
          <span style={{ color: inverted ? "#42D69A" : "#059669" }}>MONEY</span>
          <span style={{ color: inverted ? "#F8FAFC" : "#0F172A" }}>MAP</span>
        </div>
        {!compact && (
          <div
            style={{
              fontSize: "0.72rem",
              color: inverted ? "#94A3B8" : "var(--text-secondary)",
              marginTop: 2,
            }}
          >
            Track Money. Measure Growth. Build Wealth.
          </div>
        )}
      </div>
    </div>
  );
}
