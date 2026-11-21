// "A friend moved in" push to the village owner (migrations/20261117100000_snowvill_push.sql) and
// ("moved into the spot you saved" when it came through a kept spot) and "a neighbor left a gift" push to the receiving house (migrations/20261119100000_snowvill_gifts.sql).
// Called only by the snowvill_houses_push trigger through pg_net: Authorization must equal SNOWVILL_PUSH_HOOK
// (same value as Vault secret snowvill_push_hook). verify_jwt off.
//   Android: FCM HTTP v1 with the snowvill-push service account (SNOWVILL_FCM_SA, send-only role)
//   iOS:     APNs directly with the topic-restricted production key (SNOWVILL_APNS_KEY_P8 / _KEY_ID)
// Tokens the services reject as gone are deleted. The message holds the village name and the friend's
// nickname only (never photos or messages).
const URL_BASE = Deno.env.get("SUPABASE_URL")!;
const SERVICE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const TEAM_ID = "3SAMRT9KZD";
const TOPIC = "com.mkideabox.snowvillage";
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

const BODY: Record<string, (n: string) => string> = {
  ko: (n) => `${n}님이 우리 마을에 입주했어요! 🏠`,
  en: (n) => `${n} just moved into your village! 🏠`,
  ja: (n) => `${n}さんが村に引っ越してきました！🏠`,
  zh: (n) => `${n} 搬进了你的村庄！🏠`,
  es: (n) => `¡${n} se mudó a tu pueblo! 🏠`,
  fr: (n) => `${n} vient d’emménager dans ton village ! 🏠`,
  de: (n) => `${n} ist in dein Dorf eingezogen! 🏠`,
  pt: (n) => `${n} se mudou para a sua vila! 🏠`,
  ru: (n) => `${n} заселился в вашу деревню! 🏠`,
  id: (n) => `${n} baru pindah ke desamu! 🏠`,
};

// A friend moved into the lot the owner kept for them.
const SEAT_BODY: Record<string, (n: string) => string> = {
  ko: (n) => `${n}님이 맡아 둔 자리에 입주했어요! 🏠`,
  en: (n) => `${n} moved into the spot you saved! 🏠`,
  ja: (n) => `${n}さんがとっておいた場所に引っ越してきました！🏠`,
  zh: (n) => `${n} 搬进了你为TA留的位置！🏠`,
  es: (n) => `¡${n} se mudó al lugar que le guardaste! 🏠`,
  fr: (n) => `${n} a emménagé à la place que tu lui gardais ! 🏠`,
  de: (n) => `${n} ist auf den Platz gezogen, den du freigehalten hast! 🏠`,
  pt: (n) => `${n} se mudou para o lugar que você guardou! 🏠`,
  ru: (n) => `${n} заселился на место, которое вы придержали! 🏠`,
  id: (n) => `${n} pindah ke tempat yang kamu simpan! 🏠`,
};

// "{friend} left a {gift} at your door" — gift names per language.
const GIFT: Record<string, Record<string, string>> = {
  ko: { snowman: "눈사람을", gift: "선물상자를", cocoa: "따뜻한 코코아를", star: "반짝이 별을" },
  en: { snowman: "a snowman", gift: "a present", cocoa: "a hot cocoa", star: "a twinkling star" },
  ja: { snowman: "雪だるま", gift: "プレゼント", cocoa: "あったかココア", star: "きらきら星" },
  zh: { snowman: "雪人", gift: "礼物", cocoa: "热可可", star: "闪亮的星星" },
  es: { snowman: "un muñeco de nieve", gift: "un regalo", cocoa: "un chocolate caliente", star: "una estrella brillante" },
  fr: { snowman: "un bonhomme de neige", gift: "un cadeau", cocoa: "un chocolat chaud", star: "une étoile scintillante" },
  de: { snowman: "einen Schneemann", gift: "ein Geschenk", cocoa: "einen heißen Kakao", star: "einen funkelnden Stern" },
  pt: { snowman: "um boneco de neve", gift: "um presente", cocoa: "um chocolate quente", star: "uma estrela brilhante" },
  ru: { snowman: "снеговика", gift: "подарок", cocoa: "горячее какао", star: "сияющую звезду" },
  id: { snowman: "boneka salju", gift: "hadiah", cocoa: "cokelat panas", star: "bintang berkilau" },
};
const GIFT_BODY: Record<string, (n: string, g: string) => string> = {
  ko: (n, g) => `${n}님이 내 집 앞에 ${g} 두고 갔어요 🎁`, // object particle is part of the gift name
  en: (n, g) => `${n} left ${g} at your door 🎁`,
  ja: (n, g) => `${n}さんがあなたの家の前に${g}を置いていきました 🎁`,
  zh: (n, g) => `${n} 在你家门口放了${g} 🎁`,
  es: (n, g) => `${n} dejó ${g} en tu puerta 🎁`,
  fr: (n, g) => `${n} a déposé ${g} devant ta porte 🎁`,
  de: (n, g) => `${n} hat ${g} vor deine Tür gestellt 🎁`,
  pt: (n, g) => `${n} deixou ${g} na sua porta 🎁`,
  ru: (n, g) => `${n} оставил(а) ${g} у вашей двери 🎁`,
  id: (n, g) => `${n} meninggalkan ${g} di depan rumahmu 🎁`,
};

const b64url = (b: Uint8Array | string) =>
  btoa(typeof b === "string" ? b : String.fromCharCode(...b)).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
const der = (pem: string) => Uint8Array.from(atob(pem.replace(/-----[^-]+-----/g, "").replace(/\s+/g, "")), (c) => c.charCodeAt(0));

async function rpc<T>(fn: string, args: Record<string, unknown>): Promise<T> {
  const res = await fetch(`${URL_BASE}/rest/v1/rpc/${fn}`, {
    method: "POST",
    headers: { apikey: SERVICE_KEY, Authorization: `Bearer ${SERVICE_KEY}`, "Content-Type": "application/json" },
    body: JSON.stringify(args),
  });
  if (!res.ok) throw new Error(`${fn} ${res.status}`);
  const text = await res.text();
  return (text ? JSON.parse(text) : null) as T;
}

let fcmCache: { token: string; exp: number } | null = null;
async function fcmAccessToken(sa: { client_email: string; private_key: string; token_uri: string }) {
  const now = Math.floor(Date.now() / 1000);
  if (fcmCache && fcmCache.exp > now + 60) return fcmCache.token;
  const key = await crypto.subtle.importKey("pkcs8", der(sa.private_key), { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" }, false, ["sign"]);
  const head = b64url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const claims = b64url(JSON.stringify({ iss: sa.client_email, scope: "https://www.googleapis.com/auth/firebase.messaging", aud: sa.token_uri, iat: now, exp: now + 3000 }));
  const sig = new Uint8Array(await crypto.subtle.sign("RSASSA-PKCS1-v1_5", key, new TextEncoder().encode(`${head}.${claims}`)));
  const res = await fetch(sa.token_uri, {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({ grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer", assertion: `${head}.${claims}.${b64url(sig)}` }),
  });
  if (!res.ok) throw new Error(`fcm oauth ${res.status}`);
  const { access_token, expires_in } = await res.json();
  fcmCache = { token: access_token, exp: now + (expires_in ?? 3000) };
  return access_token as string;
}

let apnsCache: { jwt: string; iat: number } | null = null;
async function apnsJwt() {
  const now = Math.floor(Date.now() / 1000);
  if (apnsCache && now - apnsCache.iat < 2400) return apnsCache.jwt;
  const pem = Deno.env.get("SNOWVILL_APNS_KEY_P8");
  const kid = Deno.env.get("SNOWVILL_APNS_KEY_ID");
  if (!pem || !kid) throw new Error("apns key not configured");
  const key = await crypto.subtle.importKey("pkcs8", der(pem), { name: "ECDSA", namedCurve: "P-256" }, false, ["sign"]);
  const head = b64url(JSON.stringify({ alg: "ES256", kid }));
  const claims = b64url(JSON.stringify({ iss: TEAM_ID, iat: now }));
  const sig = new Uint8Array(await crypto.subtle.sign({ name: "ECDSA", hash: "SHA-256" }, key, new TextEncoder().encode(`${head}.${claims}`)));
  apnsCache = { jwt: `${head}.${claims}.${b64url(sig)}`, iat: now };
  return apnsCache.jwt;
}

type Target = { token: string; platform: "ios" | "android"; lang: string };

/** Sends one notification. "gone": the service no longer knows the token, so it is deleted. */
async function send(t: Target, title: string, body: string, villageId: string): Promise<"ok" | "gone" | "failed"> {
  if (t.platform === "android") {
    const sa = JSON.parse(Deno.env.get("SNOWVILL_FCM_SA") ?? "null");
    if (!sa) throw new Error("fcm not configured");
    const res = await fetch(`https://fcm.googleapis.com/v1/projects/${sa.project_id}/messages:send`, {
      method: "POST",
      headers: { Authorization: `Bearer ${await fcmAccessToken(sa)}`, "Content-Type": "application/json" },
      body: JSON.stringify({
        message: {
          token: t.token,
          notification: { title, body },
          data: { village_id: villageId },
          android: { priority: "high" },
        },
      }),
    });
    if (res.ok) return "ok";
    const err = await res.text();
    console.log("fcm", res.status, err.slice(0, 200));
    return res.status === 404 || /UNREGISTERED|registration-token-not-registered|not a valid FCM registration token/.test(err) ? "gone" : "failed";
  }
  const res = await fetch(`https://api.push.apple.com/3/device/${t.token}`, {
    method: "POST",
    headers: { authorization: `bearer ${await apnsJwt()}`, "apns-topic": TOPIC, "apns-push-type": "alert", "apns-priority": "10" },
    body: JSON.stringify({ aps: { alert: { title, body }, sound: "default" }, village_id: villageId }),
  });
  if (res.ok) return "ok";
  const err = await res.text();
  console.log("apns", res.status, err.slice(0, 200));
  return res.status === 410 || /BadDeviceToken|Unregistered|DeviceTokenNotForTopic/.test(err) ? "gone" : "failed";
}

Deno.serve(async (req) => {
  if (req.method !== "POST") return new Response("method", { status: 405 });
  const expected = Deno.env.get("SNOWVILL_PUSH_HOOK");
  if (!expected || req.headers.get("authorization") !== expected) return new Response("unauthorized", { status: 401 });
  const { house_id, gift_id } = (await req.json().catch(() => ({}))) as { house_id?: string; gift_id?: number };
  type Targets = { village_id: string; village: string; nickname: string; kind?: string; seat?: boolean; tokens: Target[] };
  let t: Targets | null;
  let body: (x: Target, t: Targets) => string;
  if (typeof gift_id === "number" && Number.isSafeInteger(gift_id)) {
    t = await rpc<Targets | null>("snowvill_gift_push_targets", { p_gift_id: gift_id });
    body = (x, t) => {
      const lang = GIFT_BODY[x.lang] ? x.lang : "en";
      return GIFT_BODY[lang](t.nickname, GIFT[lang][t.kind ?? "gift"] ?? GIFT[lang].gift);
    };
  } else if (house_id && UUID.test(house_id)) {
    t = await rpc<Targets | null>("snowvill_push_targets", { p_house_id: house_id });
    body = (x, t) => ((t.seat ? SEAT_BODY : BODY)[x.lang] ?? (t.seat ? SEAT_BODY : BODY).en)(t.nickname);
  } else {
    return new Response("bad request", { status: 400 });
  }
  if (!t || t.tokens.length === 0) return Response.json({ sent: 0 });
  const gone: string[] = [];
  let sent = 0;
  await Promise.all(
    t.tokens.map(async (x) => {
      try {
        const r = await send(x, t!.village, body(x, t!), t!.village_id);
        if (r === "gone") gone.push(x.token);
        if (r === "ok") sent++;
      } catch (e) {
        console.log("send failed", x.platform, String(e).slice(0, 200));
      }
    }),
  );
  if (gone.length) await rpc("snowvill_drop_push_tokens", { p_tokens: gone });
  return Response.json({ sent, dropped: gone.length });
});
