// "A friend moved in" push to the village owner (migrations/20261117100000_snowvill_push.sql).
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
  const { house_id } = (await req.json().catch(() => ({}))) as { house_id?: string };
  if (!house_id || !UUID.test(house_id)) return new Response("bad request", { status: 400 });

  const t = await rpc<{ village_id: string; village: string; nickname: string; tokens: Target[] } | null>("snowvill_push_targets", { p_house_id: house_id });
  if (!t || t.tokens.length === 0) return Response.json({ sent: 0 });
  const gone: string[] = [];
  let sent = 0;
  await Promise.all(
    t.tokens.map(async (x) => {
      try {
        const r = await send(x, t.village, (BODY[x.lang] ?? BODY.en)(t.nickname), t.village_id);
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
