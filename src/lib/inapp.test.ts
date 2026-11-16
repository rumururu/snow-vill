import { describe, expect, it } from "vitest";
import { externalOpenUrl, inAppBrowser, storePlatform } from "./inapp";

const KAKAO_IOS = "Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 KAKAOTALK 10.8.0";
const INSTA_ANDROID = "Mozilla/5.0 (Linux; Android 14; SM-S918N Build/UP1A; wv) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36 Instagram 310.0";
const SAFARI = "Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1";
const CHROME_ANDROID = "Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Mobile Safari/537.36";

describe("in-app browser", () => {
  it("detects KakaoTalk and other in-app browsers, not Safari or Chrome", () => {
    expect(inAppBrowser(KAKAO_IOS)).toBe("kakao");
    expect(inAppBrowser(INSTA_ANDROID)).toBe("other");
    expect(inAppBrowser(SAFARI)).toBeNull();
    expect(inAppBrowser(CHROME_ANDROID)).toBeNull();
  });
  it("reopens outside: Kakao scheme, Android intent, nothing on iOS Instagram", () => {
    const url = "https://snow.mkideabox.com/v/?id=abcdefghjk&src=invite_share";
    expect(externalOpenUrl("kakao", url, KAKAO_IOS)).toBe(`kakaotalk://web/openExternal?url=${encodeURIComponent(url)}`);
    expect(externalOpenUrl("other", url, INSTA_ANDROID)).toBe("intent://snow.mkideabox.com/v/?id=abcdefghjk&src=invite_share#Intent;scheme=https;end");
    expect(externalOpenUrl("other", url, "Mozilla/5.0 (iPhone) Instagram 310")).toBeNull();
  });
  it("picks the store by platform", () => {
    expect(storePlatform(SAFARI)).toBe("ios");
    expect(storePlatform(CHROME_ANDROID)).toBe("android");
    expect(storePlatform("Mozilla/5.0 (Macintosh; Intel Mac OS X 15_0)")).toBeNull();
  });
});
