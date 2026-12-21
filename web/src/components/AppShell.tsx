"use client";

import React, { useEffect } from "react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import {
  Home,
  LogOut,
  TrendingUp,
  Trophy,
  UserCircle2,
  Wallet,
} from "lucide-react";

import { BrandLogo } from "@/components/BrandLogo";
import { InstallAppBanner } from "@/components/InstallAppBanner";
import { ProfileSwitcher } from "@/components/ProfileSwitcher";
import { useAuth } from "@/context/AuthContext";

const NAV_ITEMS = [
  { href: "/home", label: "Home", icon: Home },
  { href: "/finance", label: "Finance", icon: Wallet },
  { href: "/growth", label: "Growth", icon: TrendingUp },
  { href: "/community", label: "Community", icon: Trophy },
  { href: "/profile", label: "Profile", icon: UserCircle2 },
] as const;

export function AppShell({ children }: { children: React.ReactNode }) {
  const pathname = usePathname();
  const router = useRouter();
  const { user, loading, logout } = useAuth();

  useEffect(() => {
    if (!loading && !user) {
      router.replace("/login");
    }
  }, [loading, user, router]);

  if (loading || !user) {
    return (
      <div
        style={{
          minHeight: "100vh",
          padding: 32,
          maxWidth: 1360,
          margin: "0 auto",
          display: "flex",
          flexDirection: "column",
          gap: 20,
        }}
      >
        <div className="skeleton" style={{ height: 56, maxWidth: 360 }} />
        <div className="grid-4">
          <div className="skeleton" style={{ height: 130 }} />
          <div className="skeleton" style={{ height: 130 }} />
          <div className="skeleton" style={{ height: 130 }} />
          <div className="skeleton" style={{ height: 130 }} />
        </div>
      </div>
    );
  }

  const handleLogout = async () => {
    await logout();
    router.push("/login");
  };

  return (
    <div className="app-shell">
      <div className="main-area">
        <header className="top-header">
          <div className="top-header-inner">
            {/* Mobile compact brand + full-width profile switcher */}
            <div
              className="mobile-brand-only"
              style={{ width: "100%", flexDirection: "column", gap: 10 }}
            >
              <div
                style={{
                  width: "100%",
                  display: "flex",
                  alignItems: "center",
                  justifyContent: "space-between",
                }}
              >
                <BrandLogo compact />
                <button
                  type="button"
                  onClick={handleLogout}
                  aria-label="Logout"
                  className="btn btn-ghost"
                  style={{ padding: "8px 12px", minHeight: 38, fontSize: "0.78rem" }}
                >
                  <LogOut size={15} />
                  <span>Logout</span>
                </button>
              </div>
              <ProfileSwitcher fullWidth />
            </div>

            {/* Desktop full-width top navigation bar (no sidebar) */}
            <div className="desktop-top-left">
              <Link href="/home" aria-label="MoneyMap Home">
                <BrandLogo />
              </Link>
            </div>

            <nav className="desktop-top-nav" aria-label="Primary navigation">
              {NAV_ITEMS.map((item) => {
                const Icon = item.icon;
                const isActive = pathname === item.href;
                return (
                  <Link
                    key={item.href}
                    href={item.href}
                    className={`top-nav-pill ${isActive ? "top-nav-pill-active" : ""}`}
                  >
                    <Icon size={16} />
                    <span>{item.label}</span>
                  </Link>
                );
              })}
            </nav>

            <div className="desktop-switcher-wrap">
              <ProfileSwitcher />
              <button
                type="button"
                onClick={handleLogout}
                title={`Signed in as ${user.full_name} — Logout`}
                className="btn btn-ghost"
                style={{ padding: "8px 12px", minHeight: 40, borderRadius: 999, fontSize: "0.82rem" }}
              >
                <LogOut size={15} />
                <span>Logout</span>
              </button>
            </div>
          </div>
        </header>

        <main className="page-content">
          <InstallAppBanner />
          {children}
        </main>
      </div>

      <nav className="mobile-bottom-nav" aria-label="Mobile navigation">
        {NAV_ITEMS.map((item) => {
          const Icon = item.icon;
          const isActive = pathname === item.href;
          return (
            <Link
              key={item.href}
              href={item.href}
              className={`mobile-nav-item ${isActive ? "mobile-nav-item-active" : ""}`}
            >
              <Icon size={18} />
              <span>{item.label}</span>
            </Link>
          );
        })}
      </nav>
    </div>
  );
}
