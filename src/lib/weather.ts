/**
 * Today's snow over the village. Every viewer sees the same weather on the same calendar day (their local
 * date): a light flurry, steady snow or heavy snow. Mirrors mobile/lib/scene/weather.dart.
 */
export type SnowLevel = 0 | 1 | 2;

/** Flakes on screen per level (light, steady, heavy). */
export const FLAKE_COUNT: Record<SnowLevel, number> = { 0: 50, 1: 90, 2: 150 };

/** Message keys for "today it is snowing like this in our village" (invite sheet, share text). */
export const WEATHER_KEY = ["weather.light", "weather.steady", "weather.heavy"] as const;

export function snowLevel(date: Date): SnowLevel {
  return snowLevelOn(date.getFullYear(), date.getMonth(), date.getDate());
}

/** Level for a calendar day (month 0–11). The link-preview Worker passes the Korean date. */
export function snowLevelOn(year: number, month: number, day0: number): SnowLevel {
  const day = Math.floor(Date.UTC(year, month, day0) / 86_400_000);
  const r = (((day * 37) % 10) + 10) % 10;
  return r < 3 ? 0 : r < 7 ? 1 : 2;
}

export interface Flake {
  /** Start across the box, 0–100 %. */
  left: number;
  /** Diameter in px. */
  size: number;
  /** Seconds to fall the whole height. */
  duration: number;
  /** Negative start offset (s) so the sky is already full when the page opens. */
  delay: number;
  /** Side-to-side sway in px and its period in s. */
  sway: number;
  swayPeriod: number;
  opacity: number;
}

/** Deterministic flakes (same order every render): far ones are small, faint and slow; near ones big and quick. */
export function makeFlakes(count: number, heavy = false): Flake[] {
  let s = 0x5eed;
  const rnd = () => {
    s = (s + 0x6d2b79f5) | 0;
    let t = Math.imul(s ^ (s >>> 15), 1 | s);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
  return Array.from({ length: count }, () => {
    const near = rnd();
    const duration = 14 - near * 7 + rnd() * 2;
    return {
      left: rnd() * 100,
      size: Math.round((2.5 + near * (heavy ? 6 : 4.5)) * 10) / 10,
      duration: Math.round(duration * 10) / 10,
      delay: -Math.round(rnd() * duration * 10) / 10,
      sway: Math.round(6 + rnd() * 14),
      swayPeriod: Math.round((2.5 + rnd() * 2.5) * 10) / 10,
      opacity: Math.round((0.45 + near * 0.5) * 100) / 100,
    };
  });
}
