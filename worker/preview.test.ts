import { describe, expect, it } from "vitest";
import { isCrawler, koreaSnowLevel, villagePreview } from "./preview";

const O = "https://snow.mkideabox.com";
describe("per-village link preview", () => {
  it("shows the name, empty houses and a matching picture", () => {
    expect(villagePreview({ name: "우리 마을", capacity: 6, houses: [1, 2] }, O)).toEqual({
      title: "우리 마을 · 빈집 4채 남았어요 ❄️",
      description: "오늘 눈이 소복소복 내려요. 친구 2명이 입주했어요. 빈 집에 불을 켜고 함께 살아요.",
      image: `${O}/og/v2.jpg`,
    });
    expect(villagePreview({ name: "꽉 찬 마을", capacity: 9, houses: Array(9).fill(0) }, O)?.title).toBe("꽉 찬 마을 · 마을이 완성됐어요 ❄️");
    expect(villagePreview({ name: "큰 마을", capacity: 12, houses: Array(6).fill(0) }, O)?.image).toBe(`${O}/og/v3.jpg`);
  });
  it("names the friend on a personal link and says today's snow", () => {
    expect(villagePreview({ name: "우리 마을", capacity: 6, houses: [1] }, O, { seatName: "하늘", level: 2 })).toEqual({
      title: "하늘님 자리를 맡아 뒀어요 ❄️",
      description: "우리 마을 · 오늘 함박눈이 펑펑 내려요. 와서 네 집에 불을 켜 줘!",
      image: `${O}/og/v1.jpg`,
    });
    expect(villagePreview({ name: "우리 마을", capacity: 6, houses: [1] }, O, { level: 0 })?.description.startsWith("오늘 눈발이 날려요.")).toBe(true);
    expect(villagePreview({ name: "빈 마을", capacity: 6, houses: [] }, O, { level: 1 })?.description).toBe("오늘 눈이 소복소복 내려요. 첫 집에 불을 켜고 함께 살아요.");
  });
  it("uses the Korean date for the weather", () => {
    // 2026-11-19 20:00 UTC is already 11-20 in Korea (heavy snow day; 11-19 is light).
    expect(koreaSnowLevel(Date.UTC(2026, 10, 19, 20))).toBe(2);
    expect(koreaSnowLevel(Date.UTC(2026, 10, 19, 10))).toBe(0);
  });
  it("keeps private villages generic", () => {
    expect(villagePreview({ name: "비밀", visibility: "private", locked: true }, O)).toBeNull();
  });
  it("only rewrites for link-preview crawlers", () => {
    expect(isCrawler("Mozilla/5.0 (compatible; kakaotalk-scrap/1.0; +https://devtalk.kakao.com/)")).toBe(true);
    expect(isCrawler("facebookexternalhit/1.1")).toBe(true);
    expect(isCrawler("Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 Mobile/15E148 KAKAOTALK 10.8.0")).toBe(false);
  });
});
