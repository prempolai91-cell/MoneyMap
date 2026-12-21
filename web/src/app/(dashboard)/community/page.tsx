"use client";

import { Award, Calendar, Flame, Lock, Share2, ShieldCheck, Target, Trophy } from "lucide-react";

import { useAuth } from "@/context/AuthContext";

const CHALLENGE_PREVIEWS = [
  {
    title: "7-Day Logging Discipline",
    cadence: "Weekly Challenge",
    points: "+100 pts",
    rule: "Record daily income or expenses consistently for 7 consecutive days.",
    icon: Flame,
    color: "#42D69A",
  },
  {
    title: "Monthly Savings Consistency",
    cadence: "Monthly Challenge",
    points: "+250 pts",
    rule: "Complete scheduled savings contributions without unnecessary withdrawals.",
    icon: Award,
    color: "#9878FF",
  },
  {
    title: "Budget Adherence Week",
    cadence: "Weekly Challenge",
    points: "+120 pts",
    rule: "Keep every spending category within its planned monthly budget cap.",
    icon: Target,
    color: "#42D69A",
  },
  {
    title: "Zero-Debt-Increase Month",
    cadence: "Monthly Challenge",
    points: "+300 pts",
    rule: "Avoid adding new revolving debt while maintaining timely repayments.",
    icon: ShieldCheck,
    color: "#9878FF",
  },
];

export default function CommunityPage() {
  const { user } = useAuth();
  const isPublic = user?.settings?.public_profile_enabled ?? false;

  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
      {/* Privacy Shield Banner */}
      <section className="card card-hero-networth" style={{ display: "flex", flexDirection: "column", gap: 12 }}>
        <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", flexWrap: "wrap", gap: 10 }}>
          <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
            <div
              style={{
                width: 40,
                height: 40,
                borderRadius: 12,
                background: "rgba(66, 214, 154, 0.16)",
                color: "#42D69A",
                display: "flex",
                alignItems: "center",
                justifyContent: "center",
                flexShrink: 0,
              }}
            >
              <ShieldCheck size={20} />
            </div>
            <div>
              <h1 style={{ margin: 0, fontSize: "1.2rem", fontWeight: 700 }}>
                Community &amp; Discipline Challenges
              </h1>
              <div style={{ fontSize: "0.78rem", color: "#94A3B8", marginTop: 2 }}>
                Stage 8 · Privacy is always the default
              </div>
            </div>
          </div>

          <span className={`badge ${isPublic ? "badge-purple" : "badge-emerald"}`}>
            <Lock size={12} />
            {isPublic ? "Public Profile Enabled" : "Private Profile (Default)"}
          </span>
        </div>

        <p style={{ margin: 0, fontSize: "0.86rem", color: "#CBD5E1", lineHeight: 1.55 }}>
          Compete safely using <strong style={{ color: "#FFFFFF" }}>challenge points</strong>{" "}
          and <strong style={{ color: "#FFFFFF" }}>achievement badges</strong>. Private
          balances, income, expenses, debt, and net worth are never exposed to other users.
        </p>
      </section>

      {/* 4 Community Stats Bento */}
      <section className="grid-4-compact">
        <div className="card card-glass" style={{ padding: 14 }}>
          <div style={{ fontSize: "0.74rem", color: "var(--text-secondary)" }}>Challenge Points</div>
          <div className="tabular-nums" style={{ fontSize: "1.25rem", fontWeight: 800, marginTop: 4, color: "#059669" }}>
            0 pts
          </div>
        </div>
        <div className="card card-glass" style={{ padding: 14 }}>
          <div style={{ fontSize: "0.74rem", color: "var(--text-secondary)" }}>Badges Shared</div>
          <div className="tabular-nums" style={{ fontSize: "1.25rem", fontWeight: 800, marginTop: 4 }}>
            0 / 9
          </div>
        </div>
        <div className="card card-glass" style={{ padding: 14 }}>
          <div style={{ fontSize: "0.74rem", color: "var(--text-secondary)" }}>Active Challenges</div>
          <div className="tabular-nums" style={{ fontSize: "1.25rem", fontWeight: 800, marginTop: 4, color: "#6D28D9" }}>
            0
          </div>
        </div>
        <div className="card card-glass" style={{ padding: 14 }}>
          <div style={{ fontSize: "0.74rem", color: "var(--text-secondary)" }}>Public Consent</div>
          <div style={{ fontSize: "1rem", fontWeight: 800, marginTop: 6, color: "#059669" }}>
            {isPublic ? "Opted In" : "Private"}
          </div>
        </div>
      </section>

      {/* Weekly & Monthly Challenges */}
      <section className="grid-2">
        {CHALLENGE_PREVIEWS.map((item) => {
          const Icon = item.icon;
          return (
            <div key={item.title} className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 12 }}>
              <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", gap: 8 }}>
                <span className="badge badge-purple">
                  <Calendar size={12} />
                  {item.cadence}
                </span>
                <span className="badge badge-emerald">{item.points}</span>
              </div>

              <div style={{ display: "flex", alignItems: "center", gap: 12 }}>
                <div
                  style={{
                    width: 40,
                    height: 40,
                    borderRadius: 12,
                    background: "var(--bg-elevated)",
                    border: "1px solid var(--border-color)",
                    color: item.color,
                    display: "flex",
                    alignItems: "center",
                    justifyContent: "center",
                    flexShrink: 0,
                  }}
                >
                  <Icon size={19} />
                </div>
                <div>
                  <div style={{ fontWeight: 700, fontSize: "0.96rem" }}>{item.title}</div>
                  <div style={{ fontSize: "0.78rem", color: "var(--text-secondary)", marginTop: 3 }}>
                    {item.rule}
                  </div>
                </div>
              </div>
            </div>
          );
        })}
      </section>

      {/* Achievement Sharing & Leaderboard */}
      <section className="grid-2">
        <div className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 12 }}>
          <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between" }}>
            <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
              <Share2 size={17} color="#42D69A" />
              <h2 style={{ margin: 0, fontSize: "1.02rem" }}>Achievement Sharing</h2>
            </div>
            <span className="badge">Consent Required</span>
          </div>
          <div className="card-elevated" style={{ padding: 18, fontSize: "0.84rem", color: "var(--text-secondary)", lineHeight: 1.5 }}>
            No achievements shared yet. Once you opt in during Stage 8, only badge titles and
            public usernames are visible — financial figures remain strictly private.
          </div>
        </div>

        <div className="card card-glass" style={{ display: "flex", flexDirection: "column", gap: 12 }}>
          <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", flexWrap: "wrap", gap: 8 }}>
            <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
              <Trophy size={17} color="#9878FF" />
              <h2 style={{ margin: 0, fontSize: "1.02rem" }}>Financial Discipline Leaderboard</h2>
            </div>
            <span className="badge">Opt-In · Stage 8</span>
          </div>

          <div
            className="card-elevated"
            style={{
              padding: "20px 14px",
              textAlign: "center",
              borderStyle: "dashed",
              color: "var(--text-secondary)",
              fontSize: "0.84rem",
              lineHeight: 1.5,
            }}
          >
            No public participants yet. Community usernames, challenge enrollment, and
            points-based discipline rankings unlock in Stage 8.
          </div>
        </div>
      </section>
    </div>
  );
}
