"use client";

import { useSyncExternalStore } from "react";
import { APP_STORE_URL, PLAY_STORE_URL, storePlatform } from "@/lib/inapp";

const noop = () => () => {};

/** App Store / Google Play links; on a phone only its own store is shown. */
export function StoreLinks({ className = "" }: { className?: string }) {
  const platform = useSyncExternalStore(noop, () => storePlatform(navigator.userAgent), () => null);
  const links = [
    { href: APP_STORE_URL, label: "App Store", show: platform !== "android" },
    { href: PLAY_STORE_URL, label: "Google Play", show: platform !== "ios" },
  ].filter((l) => l.show);
  return (
    <div className={`flex justify-center gap-2 ${className}`} data-testid="store-links">
      {links.map((l) => (
        <a
          key={l.label}
          href={l.href}
          target="_blank"
          rel="noopener"
          className="flex min-h-11 items-center justify-center rounded-xl bg-night/90 px-4 text-sm font-semibold text-ivory"
        >
          {l.label}
        </a>
      ))}
    </div>
  );
}
