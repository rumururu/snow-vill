import { describe, expect, it } from "vitest";
import { daysSince, hasNews, takeNews } from "./neighbors";
import type { Gift, House, Village } from "./village";

function mem() {
  const m = new Map<string, string>();
  return { getItem: (k: string) => m.get(k) ?? null, setItem: (k: string, v: string) => void m.set(k, v) };
}
const h = (id: string, createdAt: string, gifts: Gift[] = []) =>
  ({ id, slot: 0, nickname: id, style: "wood", direction: 0, photo: null, hasPhoto: false, message: "", createdAt, gifts }) as House;
const v = (houses: House[]) => ({ id: "abcdefghjk", name: "마을", createdAt: "2026-12-01T00:00:00Z", houses, capacity: 6, openHalves: 3 }) as Village;

describe("news since the last visit", () => {
  it("is quiet on the first visit, then lists other people's new houses oldest first", () => {
    const s = mem();
    expect(hasNews(takeNews(s, v([h("mine", "2026-12-01T01:00:00Z")]), "mine", new Date("2026-12-01T02:00:00Z")))).toBe(false);
    const later = v([h("mine", "2026-12-01T01:00:00Z"), h("b", "2026-12-02T00:00:00Z"), h("a", "2026-12-01T05:00:00Z")]);
    const n = takeNews(s, later, "mine", new Date("2026-12-03T00:00:00Z"));
    expect(n.houses.map((x) => x.id)).toEqual(["a", "b"]);
    expect(hasNews(takeNews(s, later, "mine", new Date("2026-12-03T00:01:00Z")))).toBe(false);
  });

  it("counts only gifts at my door left after the last visit", () => {
    const s = mem();
    const gift = (from: string, at: string): Gift => ({ kind: "cocoa", from, fromHouse: from, at });
    takeNews(s, v([h("mine", "2026-12-01T01:00:00Z")]), "mine", new Date("2026-12-02T00:00:00Z"));
    const later = v([
      h("mine", "2026-12-01T01:00:00Z", [gift("a", "2026-12-01T12:00:00Z"), gift("b", "2026-12-02T03:00:00Z"), gift("c", "2026-12-02T04:00:00Z")]),
      h("a", "2026-11-30T00:00:00Z", [gift("mine", "2026-12-02T05:00:00Z")]),
    ]);
    const n = takeNews(s, later, "mine", new Date("2026-12-03T00:00:00Z"));
    expect(n).toEqual({ houses: [], gifts: 2 });
  });
});

describe("days since a spot was kept", () => {
  it("counts calendar days", () => {
    expect(daysSince("2026-12-03T00:30:00", new Date("2026-12-03T23:00:00"))).toBe(0);
    expect(daysSince("2026-12-01T23:30:00", new Date("2026-12-03T00:10:00"))).toBe(2);
    expect(daysSince("garbage", new Date())).toBe(0);
  });
});
