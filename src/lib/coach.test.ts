import { describe, expect, it } from "vitest";
import { COACH_KEY, COACH_STEPS, coachHouseSlot, coachStepFor, settleCoach, type CoachStep } from "./coach";
import type { House, Village } from "./village";

function mem() {
  const m = new Map<string, string>();
  return { getItem: (k: string) => m.get(k) ?? null, setItem: (k: string, v: string) => void m.set(k, v) };
}
const h = (id: string, slot: number) =>
  ({ id, slot, nickname: id, style: "wood", direction: 0, photo: null, hasPhoto: false, message: "", createdAt: "2026-12-01T00:00:00Z" }) as House;
const v = (houses: House[], extra: Partial<Village> = {}) =>
  ({ id: "abcdefghjk", name: "마을", createdAt: "2026-12-01T00:00:00Z", houses, capacity: 6, openHalves: 3, ...extra }) as Village;
const done = (...s: CoachStep[]) => new Set<CoachStep>(s);

describe("first-visit guide: village step", () => {
  it("a visitor without a house is shown the make-my-house button first", () => {
    expect(coachStepFor(v([h("friend", 0)]), { hasHouse: false, canClaim: true, done: done() })).toBe("claim");
  });

  it("after building: invite, then open a house, then nothing", () => {
    const village = v([h("me", 0)]);
    expect(coachStepFor(village, { hasHouse: true, canClaim: true, done: done("claim") })).toBe("invite");
    expect(coachStepFor(village, { hasHouse: true, canClaim: true, done: done("claim", "invite") })).toBe("frame");
    expect(coachStepFor(village, { hasHouse: true, canClaim: true, done: done(...COACH_STEPS) })).toBeNull();
  });

  it("skips what is not on screen: no free lot, no invite button, a locked village", () => {
    const full = v([h("a", 0), h("b", 1)]);
    expect(coachStepFor(full, { hasHouse: false, canClaim: false, done: done() })).toBe("frame");
    expect(coachStepFor(full, { hasHouse: true, canClaim: false, canInvite: false, done: done("claim") })).toBe("frame");
    expect(coachStepFor(v([], { locked: true } as Partial<Village>), { hasHouse: false, canClaim: true, done: done() })).toBeNull();
  });

  it("rings a neighbor's house before my own, never a blocked one", () => {
    const village = v([h("me", 0), h("blocked", 1), h("friend", 2)]);
    expect(coachHouseSlot(village, "me", ["blocked"])).toBe(2);
    expect(coachHouseSlot(village, "me", ["blocked", "friend"])).toBe(0);
    expect(coachHouseSlot(v([]), null, [])).toBeNull();
  });
});

describe("first-visit guide: kept in this browser", () => {
  it("a first visitor starts with every step open and stays a first visitor later", () => {
    const s = mem();
    settleCoach(false, s);
    expect(s.getItem(COACH_KEY)).toBe("[]");
    settleCoach(true, s); // next visit: villages remembered now, but the guide already started
    expect(s.getItem(COACH_KEY)).toBe("[]");
  });

  it("someone who used the site before the guide starts with it finished", () => {
    const s = mem();
    settleCoach(true, s);
    expect(JSON.parse(s.getItem(COACH_KEY)!)).toEqual([...COACH_STEPS]);
  });
});
