import { describe, expect, it } from "vitest";
import { isCrawler, villagePreview } from "./preview";

const O = "https://snow.mkideabox.com";
describe("per-village link preview", () => {
  it("shows the name, empty houses and a matching picture", () => {
    expect(villagePreview({ name: "우리 마을", capacity: 6, houses: [1, 2] }, O)).toEqual({
      title: "우리 마을 · 빈집 4채 남았어요 ❄️",
      description: "친구 2명이 입주했어요. 빈 집에 불을 켜고 함께 살아요.",
      image: `${O}/og/v2.jpg`,
    });
    expect(villagePreview({ name: "꽉 찬 마을", capacity: 9, houses: Array(9).fill(0) }, O)?.title).toBe("꽉 찬 마을 · 마을이 완성됐어요 ❄️");
    expect(villagePreview({ name: "큰 마을", capacity: 12, houses: Array(6).fill(0) }, O)?.image).toBe(`${O}/og/v3.jpg`);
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
