// Cloudflare Worker in front of the static export, for /v/* only (wrangler.jsonc run_worker_first).
// People get the static page untouched; link-preview crawlers get the village's own title and picture
// (worker/preview.ts). The village is read with the public anon key through snowvill_get_village, the same
// call the page makes, so private villages stay generic; a personal link (&seat=) adds the friend's name.
// Any failure falls back to the static page.
import { isCrawler, koreaSnowLevel, SEAT_CODE, VILLAGE_ID, villagePreview, type PreviewVillage } from "./preview";

interface Env {
  ASSETS: { fetch(req: Request): Promise<Response> };
  SUPABASE_URL: string;
  SUPABASE_ANON_KEY: string;
}

// Minimal HTMLRewriter typing (provided by the Workers runtime).
declare class HTMLRewriter {
  on(selector: string, handler: { element(e: { setAttribute(n: string, v: string): void; setInnerContent(c: string): void }): void }): HTMLRewriter;
  transform(res: Response): Response;
}

async function rpc<T>(env: Env, fn: string, body: object): Promise<T | null> {
  const ctl = new AbortController();
  const timer = setTimeout(() => ctl.abort(), 2500);
  try {
    const res = await fetch(`${env.SUPABASE_URL}/rest/v1/rpc/${fn}`, {
      method: "POST",
      headers: { apikey: env.SUPABASE_ANON_KEY, Authorization: `Bearer ${env.SUPABASE_ANON_KEY}`, "Content-Type": "application/json" },
      body: JSON.stringify(body),
      signal: ctl.signal,
    });
    return res.ok ? ((await res.json()) as T | null) : null;
  } catch {
    return null;
  } finally {
    clearTimeout(timer);
  }
}

export default {
  async fetch(req: Request, env: Env): Promise<Response> {
    const page = await env.ASSETS.fetch(req);
    const url = new URL(req.url);
    const id = url.searchParams.get("id") ?? "";
    if (!isCrawler(req.headers.get("user-agent")) || !VILLAGE_ID.test(id) || !env.SUPABASE_URL || !env.SUPABASE_ANON_KEY) return page;
    if (!(page.headers.get("content-type") ?? "").includes("text/html")) return page;
    const code = url.searchParams.get("seat") ?? "";
    const [village, seat] = await Promise.all([
      rpc<PreviewVillage>(env, "snowvill_get_village", { p_village_id: id }),
      SEAT_CODE.test(code) ? rpc<{ name?: string }>(env, "snowvill_seat_lookup", { p_village_id: id, p_seat: code }) : null,
    ]);
    const p = village && villagePreview(village, url.origin, { seatName: seat?.name ?? null, level: koreaSnowLevel(Date.now()) });
    if (!p) return page;
    const set = (attr: string, value: string) => ({ element: (e: { setAttribute(n: string, v: string): void }) => e.setAttribute(attr, value) });
    const out = new HTMLRewriter()
      .on("title", { element: (e) => e.setInnerContent(p.title) })
      .on('meta[property="og:title"]', set("content", p.title))
      .on('meta[name="twitter:title"]', set("content", p.title))
      .on('meta[property="og:description"]', set("content", p.description))
      .on('meta[name="twitter:description"]', set("content", p.description))
      .on('meta[name="description"]', set("content", p.description))
      .on('meta[property="og:image"]', set("content", p.image))
      .on('meta[name="twitter:image"]', set("content", p.image))
      .transform(page);
    const headers = new Headers(out.headers);
    headers.set("Cache-Control", "no-store");
    return new Response(out.body, { status: out.status, headers });
  },
};
