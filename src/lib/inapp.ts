/**
 * In-app browsers (KakaoTalk, Instagram, …) open most invite links in Korea. Google blocks sign-in
 * inside embedded browsers, so the sign-in sheet offers to reopen the page in the phone's browser.
 */
export type InAppBrowser = "kakao" | "line" | "other";

export function inAppBrowser(ua: string): InAppBrowser | null {
  if (/KAKAOTALK/i.test(ua)) return "kakao";
  if (/\bLine\//.test(ua)) return "line";
  if (/Instagram|FBAN|FBAV|FB_IAB|NAVER\(inapp|DaumApps|everytimeApp|BAND\/|Snapchat|; wv\)/i.test(ua)) return "other";
  return null;
}

/** A URL that reopens `url` outside the in-app browser, or null when only copying works. */
export function externalOpenUrl(kind: InAppBrowser, url: string, ua: string): string | null {
  if (kind === "kakao") return `kakaotalk://web/openExternal?url=${encodeURIComponent(url)}`;
  if (kind === "line") return url + (url.includes("?") ? "&" : "?") + "openExternalBrowser=1";
  if (/Android/i.test(ua)) {
    const u = new URL(url);
    return `intent://${u.host}${u.pathname}${u.search}#Intent;scheme=https;end`;
  }
  return null;
}

export type StorePlatform = "ios" | "android" | null;

export function storePlatform(ua: string): StorePlatform {
  if (/iPhone|iPad|iPod/i.test(ua) || (/Macintosh/.test(ua) && /Mobile/.test(ua))) return "ios";
  if (/Android/i.test(ua)) return "android";
  return null;
}

export const APP_STORE_URL = "https://apps.apple.com/app/id6832823869";
export const PLAY_STORE_URL = "https://play.google.com/store/apps/details?id=com.mkideabox.snowvillage";
