/**
 * Per-village link preview (KakaoTalk, Instagram, X …): chat apps read only the static HTML, which says
 * "you're invited" for every village. For their crawlers the Worker swaps in the village's name, how many
 * houses are still empty and a picture of a village with that many lights on. Never photos, nicknames or
 * messages. Private villages keep the generic preview.
 */
export interface PreviewVillage {
  name: string;
  visibility?: string;
  locked?: boolean;
  capacity?: number;
  houses?: unknown[];
}

export interface Preview {
  title: string;
  description: string;
  image: string;
}

const CRAWLER = /kakaotalk-scrap|facebookexternalhit|facebot|twitterbot|slackbot|discordbot|telegrambot|linkedinbot|whatsapp|skypeuripreview|line-poker|yeti|daum|applebot|google-inspectiontool|pinterest|embedly|iframely|redditbot/i;
export const isCrawler = (ua: string | null) => Boolean(ua && CRAWLER.test(ua));
export const VILLAGE_ID = /^[a-km-z2-9]{10}$/;

export function villagePreview(v: PreviewVillage, origin: string): Preview | null {
  if (v.locked || v.visibility === "private" || !v.name) return null;
  const houses = Array.isArray(v.houses) ? v.houses.length : 0;
  const capacity = typeof v.capacity === "number" && v.capacity > 0 ? v.capacity : 6;
  const empty = Math.max(0, capacity - houses);
  const name = v.name.replace(/\s+/g, " ").trim().slice(0, 20);
  // Pictures exist for the free village (6 lots); bigger villages use the closest one.
  const lit = Math.round((Math.min(houses, capacity) / capacity) * 6);
  return {
    title: empty > 0 ? `${name} · 빈집 ${empty}채 남았어요 ❄️` : `${name} · 마을이 완성됐어요 ❄️`,
    description: empty > 0 ? `친구 ${houses}명이 입주했어요. 빈 집에 불을 켜고 함께 살아요.` : `친구 ${houses}명이 모여 사는 겨울 마을이에요.`,
    image: `${origin}/og/v${lit}.jpg`,
  };
}
