import { describe, expect, it } from "vitest";
import { FLAKE_COUNT, makeFlakes, snowLevel } from "./weather";

describe("weather", () => {
  it("gives the same level for the same local day and matches the app", () => {
    // Same table as mobile/test/weather_test.dart.
    const table: [number, number, number, number][] = [
      [2026, 11, 19, 0], [2026, 11, 20, 2], [2026, 12, 24, 2], [2026, 12, 25, 1], [2027, 1, 1, 1],
    ];
    for (const [y, m, d, level] of table) {
      expect(snowLevel(new Date(y, m - 1, d, 0, 5))).toBe(level);
      expect(snowLevel(new Date(y, m - 1, d, 23, 55))).toBe(level);
    }
  });

  it("uses all three levels over ten days", () => {
    const seen = new Set(Array.from({ length: 10 }, (_, i) => snowLevel(new Date(2026, 11, 1 + i))));
    expect(seen).toEqual(new Set([0, 1, 2]));
  });

  it("makes stable flakes inside the box", () => {
    const a = makeFlakes(FLAKE_COUNT[2], true);
    expect(a).toEqual(makeFlakes(FLAKE_COUNT[2], true));
    expect(a).toHaveLength(150);
    for (const f of a) {
      expect(f.left).toBeGreaterThanOrEqual(0);
      expect(f.left).toBeLessThan(100);
      expect(f.delay).toBeLessThanOrEqual(0);
      expect(-f.delay).toBeLessThanOrEqual(f.duration);
    }
  });
});
