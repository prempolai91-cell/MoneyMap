"use client";

import { useEffect, useState } from "react";
import { Download, Smartphone, X } from "lucide-react";

interface BeforeInstallPromptEvent extends Event {
  prompt: () => Promise<void>;
  userChoice: Promise<{ outcome: "accepted" | "dismissed"; platform: string }>;
}

export function InstallAppBanner() {
  const [deferredPrompt, setDeferredPrompt] = useState<BeforeInstallPromptEvent | null>(null);
  const [isIosHint, setIsIosHint] = useState(false);
  const [dismissed, setDismissed] = useState(false);

  useEffect(() => {
    if (typeof window === "undefined") return;
    const isStandalone =
      window.matchMedia("(display-mode: standalone)").matches ||
      (window.navigator as Navigator & { standalone?: boolean }).standalone === true;
    if (isStandalone) return;

    const ua = window.navigator.userAgent;
    const isIos = /iPad|iPhone|iPod/.test(ua);
    if (isIos) {
      setIsIosHint(true);
    }

    const handlePrompt = (event: Event) => {
      event.preventDefault();
      setDeferredPrompt(event as BeforeInstallPromptEvent);
    };

    window.addEventListener("beforeinstallprompt", handlePrompt);
    return () => window.removeEventListener("beforeinstallprompt", handlePrompt);
  }, []);

  if (dismissed || (!deferredPrompt && !isIosHint)) {
    return null;
  }

  const handleInstall = async () => {
    if (!deferredPrompt) return;
    await deferredPrompt.prompt();
    await deferredPrompt.userChoice;
    setDeferredPrompt(null);
  };

  return (
    <div
      className="card-elevated"
      style={{
        padding: "12px 16px",
        display: "flex",
        alignItems: "center",
        justifyContent: "space-between",
        gap: 12,
        flexWrap: "wrap",
        borderColor: "rgba(152, 120, 255, 0.35)",
      }}
    >
      <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
        <Smartphone size={18} color="#42D69A" />
        <div style={{ fontSize: "0.85rem", color: "var(--text-secondary)" }}>
          {deferredPrompt ? (
            <>
              <strong style={{ color: "var(--text-primary)" }}>Install MoneyMap App</strong> on your
              phone for full-screen mobile access.
            </>
          ) : (
            <>
              <strong style={{ color: "var(--text-primary)" }}>Add MoneyMap to Home Screen:</strong>{" "}
              tap Share then &ldquo;Add to Home Screen&rdquo; in Safari.
            </>
          )}
        </div>
      </div>

      <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
        {deferredPrompt && (
          <button type="button" onClick={handleInstall} className="btn btn-emerald" style={{ padding: "8px 14px", fontSize: "0.82rem" }}>
            <Download size={15} />
            <span>Install App</span>
          </button>
        )}
        <button
          type="button"
          aria-label="Dismiss install banner"
          onClick={() => setDismissed(true)}
          className="btn btn-ghost"
          style={{ padding: "8px", minHeight: 36 }}
        >
          <X size={16} />
        </button>
      </div>
    </div>
  );
}
