"use client";

import { Briefcase, User as UserIcon } from "lucide-react";

import { useAuth } from "@/context/AuthContext";

export function ProfileSwitcher({ fullWidth = false }: { fullWidth?: boolean }) {
  const { user, activeProfileType, setActiveProfileType, personalProfile, businessProfile } =
    useAuth();

  const isBusiness = activeProfileType === "business";
  const activeCurrency = isBusiness
    ? businessProfile?.base_currency ?? "INR"
    : personalProfile?.base_currency ?? "INR";

  const initials = (user?.full_name ?? "MM")
    .split(" ")
    .filter(Boolean)
    .slice(0, 2)
    .map((part) => part[0]?.toUpperCase())
    .join("");

  const toggleProfile = () => {
    setActiveProfileType(isBusiness ? "personal" : "business");
  };

  return (
    <button
      type="button"
      onClick={toggleProfile}
      className={`profile-pill-toggle ${fullWidth ? "profile-pill-full" : ""}`}
      aria-label={`Switch financial profile. Currently ${isBusiness ? "Business" : "Personal"}`}
      aria-pressed={isBusiness}
    >
      <div style={{ display: "flex", alignItems: "center", gap: 10, minWidth: 0 }}>
        <div
          style={{
            width: 30,
            height: 30,
            borderRadius: "50%",
            background: isBusiness
              ? "linear-gradient(135deg, #42D69A, #1B8F63)"
              : "linear-gradient(135deg, #9878FF, #6747D6)",
            color: isBusiness ? "#062116" : "#FFFFFF",
            display: "flex",
            alignItems: "center",
            justifyContent: "center",
            fontWeight: 700,
            fontSize: "0.75rem",
            flexShrink: 0,
          }}
        >
          {initials || "MM"}
        </div>

        <div style={{ display: "flex", alignItems: "center", gap: 6, minWidth: 0 }}>
          {isBusiness ? (
            <Briefcase size={14} color="#42D69A" />
          ) : (
            <UserIcon size={14} color="#9878FF" />
          )}
          <span
            style={{
              fontWeight: 600,
              fontSize: "0.86rem",
              color: "var(--text-primary)",
              whiteSpace: "nowrap",
              overflow: "hidden",
              textOverflow: "ellipsis",
            }}
          >
            {isBusiness ? "Business Profile" : "Personal Profile"}
          </span>
          <span style={{ fontSize: "0.74rem", color: "var(--text-secondary)" }}>
            ({activeCurrency})
          </span>
        </div>
      </div>

      <span
        className={`toggle-track ${isBusiness ? "toggle-track-business" : "toggle-track-personal"}`}
        aria-hidden="true"
      >
        <span className={`toggle-thumb ${isBusiness ? "toggle-thumb-right" : ""}`} />
      </span>
    </button>
  );
}
