import type { Village } from "./village";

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

/** Houses (other than mine) that moved in since the last visit, then marks the village seen. 0 on a first visit. */
export function takeNewNeighbors(storage: KV | null, village: Village, myHouseId: string | null, now: Date): number {
  const since = read(storage)[village.id];
  markSeen(storage, village.id, now);
  if (!since) return 0;
  return village.houses.filter((h) => h.id !== myHouseId && h.createdAt > since).length;
}
