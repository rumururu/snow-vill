import type { House, Village } from "./village";

/** Per-browser "last looked at this village" times, so a returning owner/neighbor hears who moved in. */
export const SEEN_KEY = "snow-village:seen:v1";
type KV = Pick<Storage, "getItem" | "setItem">;

function read(storage: KV | null): Record<string, string> {
  try {
    return JSON.parse(storage?.getItem(SEEN_KEY) ?? "{}") as Record<string, string>;
  } catch {
    return {};
  }
}

/** Marks the village as seen now. */
export function markSeen(storage: KV | null, villageId: string, now: Date) {
  const seen = read(storage);
  seen[villageId] = now.toISOString();
  try {
    storage?.setItem(SEEN_KEY, JSON.stringify(Object.fromEntries(Object.entries(seen).slice(-100))));
  } catch {
    /* private mode */
  }
}

/** What happened while this browser was away: other people's new houses (oldest first) and new gifts at my door. */
export interface VillageNews {
  houses: House[];
  gifts: number;
}

/** News since the last visit, then marks the village seen. Empty on a first visit. */
export function takeNews(storage: KV | null, village: Village, myHouseId: string | null, now: Date): VillageNews {
  const since = read(storage)[village.id];
  markSeen(storage, village.id, now);
  if (!since) return { houses: [], gifts: 0 };
  const houses = village.houses
    .filter((h) => h.id !== myHouseId && h.createdAt > since)
    .sort((a, b) => a.createdAt.localeCompare(b.createdAt));
  const mine = village.houses.find((h) => h.id === myHouseId);
  const gifts = (mine?.gifts ?? []).filter((g) => g.at !== undefined && g.at > since).length;
  return { houses, gifts };
}

export const hasNews = (n: VillageNews) => n.houses.length > 0 || n.gifts > 0;

/** Whole days since `iso` (local calendar days, 0 = today). */
export function daysSince(iso: string, now: Date): number {
  const a = new Date(iso);
  if (Number.isNaN(a.getTime())) return 0;
  const day = (d: Date) => Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()) / 86_400_000;
  return Math.max(0, Math.round(day(now) - day(a)));
}
