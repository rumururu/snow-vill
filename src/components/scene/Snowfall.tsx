"use client";

import { useSyncExternalStore } from "react";
import { FLAKE_COUNT, makeFlakes, snowLevel, type SnowLevel } from "@/lib/weather";

/**
 * Today's snowfall over the scene (src/lib/weather.ts): light, steady or heavy, the same for everyone that day.
 * Pure CSS transforms; hidden entirely when prefers-reduced-motion is set. The static page renders steady
 * snow and switches to today's level once it runs in the browser.
 */
const FLAKES: Record<SnowLevel, ReturnType<typeof makeFlakes>> = {
  0: makeFlakes(FLAKE_COUNT[0]),
  1: makeFlakes(FLAKE_COUNT[1]),
  2: makeFlakes(FLAKE_COUNT[2], true),
};

const noop = () => () => {};

export function Snowfall({ level }: { level?: SnowLevel }) {
  const today = useSyncExternalStore(noop, () => snowLevel(new Date()), () => 1 as SnowLevel);
  const lv = level ?? today;
  return (
    <div aria-hidden data-snow={lv} className="sv-snowfall pointer-events-none absolute inset-0 overflow-hidden">
      {FLAKES[lv].map((f, i) => (
        <span
          key={i}
          className="sv-flake absolute top-0"
          style={{ left: `${f.left}%`, animationDuration: `${f.duration}s`, animationDelay: `${f.delay}s` }}
        >
          <span
            className="sv-sway block rounded-full bg-white"
            style={{
              width: f.size,
              height: f.size,
              opacity: f.opacity,
              ["--sway" as string]: `${f.sway}px`,
              animationDuration: `${f.swayPeriod}s`,
            }}
          />
        </span>
      ))}
    </div>
  );
}
