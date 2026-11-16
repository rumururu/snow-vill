import { describe, expect, it } from "vitest";
import { takeNewNeighbors } from "./neighbors";
import type { House, Village } from "./village";

function mem() {
  const m = new Map<string, string>();
  return { getItem: (k: string) => m.get(k) ?? null, setItem: (k: string, v: string) => void m.set(k, v) };
}
const h = (id: string, createdAt: string) => ({ id, slot: 0, nickname: id, style: "wood", direction: 0, photo: null, hasPhoto: false, message: "", createdAt }) as House;
const v = (houses: House[]) => ({ id: "abcdefghjk", name: "마을", createdAt: "2026-12-01T00:00:00Z", houses, capacity: 6, openHalves: 3 }) as Village;

describe("new neighbors since the last visit", () => {
  it("is quiet on the first visit, then counts other people's new houses", () => {
    const s = mem();
    expect(takeNewNeighbors(s, v([h("mine", "2026-12-01T01:00:00Z")]), "mine", new Date("2026-12-01T02:00:00Z"))).toBe(0);
    const later = v([h("mine", "2026-12-01T01:00:00Z"), h("a", "2026-12-01T05:00:00Z"), h("b", "2026-12-02T00:00:00Z")]);
    expect(takeNewNeighbors(s, later, "mine", new Date("2026-12-03T00:00:00Z"))).toBe(2);
    expect(takeNewNeighbors(s, later, "mine", new Date("2026-12-03T00:01:00Z"))).toBe(0);
  });
});
