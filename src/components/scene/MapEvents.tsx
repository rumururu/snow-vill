"use client";

/**
 * Event buttons over the village map (same rules in the app, docs: village events):
 * ❄️ a 10 s snow burst (3rd tap → blizzard), 🌙/🌅 deep night, 🔔 bell (Dec 24–25), 🎆 fireworks (Dec 31–Jan 1),
 * plus the effects layer for knocks on a house. Everything here is local to this viewer.
 * Under prefers-reduced-motion the moving effects become one soft flash (globals.css).
 */
import { useEffect, useRef, useState, useSyncExternalStore } from "react";
import { useT } from "@/lib/i18n/I18nProvider";
import { DISTRICTS, HOUSE_TILES, LOTS, PLAZA, plazaShown, project, TILE } from "@/lib/map";
import { playBell, playKnock, playPop, seasonalEvent } from "@/lib/events";
import type { Village } from "@/lib/village";
import { Snowfall } from "./Snowfall";

type View = [number, number, number, number];
type Effect =
  | { id: number; kind: "knock"; x: number; y: number; top: number }
  | { id: number; kind: "bell"; x: number; y: number }
  | { id: number; kind: "fireworks"; bursts: { x: number; y: number; delay: number; sparks: { dx: number; dy: number; color: string }[] }[] };

const SPARK_COLORS = ["#FFD36E", "#FF8FB1", "#7FE3F0", "#FFFFFF"];
const noopSub = () => () => {};
const BTN = "grid h-11 w-11 place-items-center rounded-full bg-ivory/90 text-lg shadow";

interface Props {
  village: Village;
  view: View;
  /** Show the buttons (the knock effects work either way). */
  buttons: boolean;
  night: boolean;
  onToggleNight: () => void;
  /** Filled with the knock function (long-press on the map, house sheet button). */
  knockRef: React.RefObject<((slot: number) => void) | null>;
  /** Today for the seasonal buttons (tests); the viewer's clock otherwise. */
  today?: Date;
}

export function MapEvents({ village, view, buttons, night, onToggleNight, knockRef, today }: Props) {
  const t = useT();
  const clientDay = useSyncExternalStore(noopSub, () => new Date().toDateString(), () => "");
  const seasonal = today ? seasonalEvent(today) : clientDay ? seasonalEvent(new Date(clientDay)) : null;

  const seq = useRef(0);
  const [burst, setBurst] = useState<{ id: number; taps: number; fading: boolean } | null>(null);
  const burstTimers = useRef<number[]>([]);
  const [effects, setEffects] = useState<Effect[]>([]);

  useEffect(() => () => burstTimers.current.forEach((x) => window.clearTimeout(x)), []);

  const makeSnow = () => {
    burstTimers.current.forEach((x) => window.clearTimeout(x));
    const id = ++seq.current;
    setBurst((b) => (b && !b.fading ? { ...b, taps: b.taps + 1 } : { id, taps: 1, fading: false }));
    burstTimers.current = [
      window.setTimeout(() => setBurst((b) => (b ? { ...b, fading: true } : b)), 10_000),
      window.setTimeout(() => setBurst(null), 11_000),
    ];
  };

  const addEffect = (e: Effect, ms: number) => {
    setEffects((all) => [...all, e]);
    window.setTimeout(() => setEffects((all) => all.filter((x) => x.id !== e.id)), ms);
  };

  const knockOn = (slot: number) => {
    const house = village.houses.find((h) => h.slot === slot);
    const lot = LOTS[slot];
    if (!house || !lot) return;
    // From the house's ground point: smoke from the roof, the bubble just above its name tag (tag at 1.12 house heights).
    const c = project(lot.at[0], lot.at[1], lot.z);
    const h = TILE * HOUSE_TILES;
    addEffect({ id: ++seq.current, kind: "knock", x: c.x, y: c.y - h * 0.52, top: c.y - h * 1.12 - 22 }, 1800);
    playKnock();
  };
  useEffect(() => {
    knockRef.current = knockOn;
    return () => {
      knockRef.current = null;
    };
  });

  const ringBell = () => {
    const cathedral = PLAZA.find((f) => f.id === "cathedral");
    const d0 = DISTRICTS[0];
    const c = plazaShown(village.openHalves) && cathedral ? project(cathedral.at[0], cathedral.at[1], cathedral.z) : project(d0.at[0], d0.at[1], d0.z);
    addEffect({ id: ++seq.current, kind: "bell", x: c.x, y: c.y - 120 }, 2600);
    playBell();
  };

  const fireworks = () => {
    const bursts = [0, 0.5, 1.0].map((delay, b) => ({
      x: view[0] + view[2] * (0.22 + 0.28 * b + Math.random() * 0.1),
      y: view[1] + view[3] * (0.12 + Math.random() * 0.2),
      delay,
      sparks: Array.from({ length: 40 }, (_, k) => {
        const a = (k / 40) * Math.PI * 2;
        const s = (0.1 + Math.random() * 0.07) * view[2];
        return { dx: Math.cos(a) * s, dy: Math.sin(a) * s, color: SPARK_COLORS[(k + b) % SPARK_COLORS.length] };
      }),
    }));
    addEffect({ id: ++seq.current, kind: "fireworks", bursts }, 3000);
    bursts.forEach((b) => playPop(b.delay));
  };

  return (
    <>
      {burst && (
        <div aria-hidden data-burst={burst.taps >= 3 ? "blizzard" : "snow"} className="sv-burst pointer-events-none absolute inset-0" style={{ opacity: burst.fading ? 0 : 1 }}>
          <div key={burst.id} className="absolute inset-0">
            <Snowfall level={2} />
          </div>
          {burst.taps >= 3 && (
            <div className="sv-wind absolute inset-0">
              <Snowfall level={2} />
              <Snowfall level={2} />
            </div>
          )}
          <div key={`f${burst.id}-${burst.taps}`} className="sv-burst-flash absolute inset-0 bg-white" />
        </div>
      )}
      {effects.length > 0 && (
        <svg viewBox={view.join(" ")} className="pointer-events-none absolute inset-0 h-full w-full" aria-hidden data-effects>
          {effects.map((e) => {
            if (e.kind === "knock")
              return (
                <g key={e.id} data-effect="knock">
                  {[0, 1, 2].map((k) => (
                    <circle key={k} className="sv-smoke" cx={e.x + (k - 1) * 6} cy={e.y} r={16} fill="#EEF0F8"
                      style={{ animationDelay: `${k * 0.32}s`, ["--dx" as string]: `${(k - 1) * 18}px` }} />
                  ))}
                  <g className="sv-bubble">
                    <rect x={e.x - 78} y={e.top - 74} width={156} height={50} rx={25} fill="#FFFFFF" stroke="#1C284A" strokeWidth={3} />
                    <path d={`M ${e.x - 10} ${e.top - 26} l 10 16 l 10 -16 Z`} fill="#FFFFFF" stroke="#1C284A" strokeWidth={3} strokeLinejoin="round" />
                    <rect x={e.x - 12} y={e.top - 29} width={24} height={6} fill="#FFFFFF" />
                    <text x={e.x} y={e.top - 40} textAnchor="middle" fontSize={26} fontWeight={800} fill="#1C284A">
                      {t("knock.bubble")}
                    </text>
                  </g>
                </g>
              );
            if (e.kind === "bell")
              return (
                <g key={e.id} data-effect="bell">
                  {[0, 1, 2].map((k) => (
                    <circle key={k} className="sv-ring" cx={e.x} cy={e.y} r={420} fill="none" stroke="#FFD36E" strokeWidth={10} style={{ animationDelay: `${k * 0.35}s` }} />
                  ))}
                  <circle className="sv-burst-flash" cx={e.x} cy={e.y} r={600} fill="#FFD36E" opacity={0.35} />
                </g>
              );
            return (
              <g key={e.id} data-effect="fireworks">
                {e.bursts.map((b, k) => (
                  <g key={k}>
                    {b.sparks.map((s, n) => (
                      <circle key={n} className="sv-spark" cx={b.x} cy={b.y} r={view[2] / 140} fill={s.color}
                        style={{ animationDelay: `${b.delay}s`, ["--dx" as string]: `${s.dx}px`, ["--dy" as string]: `${s.dy}px` }} />
                    ))}
                    <circle className="sv-burst-flash" cx={b.x} cy={b.y} r={view[2] / 4} fill="#FFD36E" opacity={0.4} />
                  </g>
                ))}
              </g>
            );
          })}
        </svg>
      )}
      {buttons && (
        <div className="absolute bottom-2 left-2 flex gap-1" onPointerDown={(e) => e.stopPropagation()}>
          <button type="button" data-testid="event-snow" aria-label={t("events.snow")} title={t("events.snow")} className={BTN} onClick={makeSnow}>
            ❄️
          </button>
          <button type="button" data-testid="event-night" aria-pressed={night} aria-label={t(night ? "events.nightOff" : "events.nightOn")}
            title={t(night ? "events.nightOff" : "events.nightOn")} className={BTN} onClick={onToggleNight}>
            {night ? "🌅" : "🌙"}
          </button>
          {seasonal === "bell" && (
            <button type="button" data-testid="event-bell" aria-label={t("events.bell")} title={t("events.bell")} className={BTN} onClick={ringBell}>
              🔔
            </button>
          )}
          {seasonal === "fireworks" && (
            <button type="button" data-testid="event-fireworks" aria-label={t("events.fireworks")} title={t("events.fireworks")} className={BTN} onClick={fireworks}>
              🎆
            </button>
          )}
        </div>
      )}
    </>
  );
}
