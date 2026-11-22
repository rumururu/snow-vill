import { describe, expect, it, vi } from "vitest";
import { RemoteError, type RemoteApi } from "@/lib/remote";
import type { House, Village } from "@/lib/village";
import { createVillageStore, IDENTITY_KEY, STORAGE_KEY } from "./villageStore";

function memoryStorage() {
  const map = new Map<string, string>();
  return {
    getItem: (k: string) => map.get(k) ?? null,
    setItem: (k: string, v: string) => void map.set(k, v),
    removeItem: (k: string) => void map.delete(k),
    map,
  };
}

let n = 0;
const make = (storage = memoryStorage()) => createVillageStore({ storage, idGen: () => `id${++n}` });

describe("simulated (local) village store", () => {
  it("creates a village owned by this browser", async () => {
    const store = make();
    const r = await store.createVillage("우리 마을");
    expect(r.ok).toBe(true);
    if (!r.ok) return;
    expect(store.getState().villages[r.id].name).toBe("우리 마을");
    expect(store.getState().ownedVillages).toContain(r.id);
    expect(store.isLocal(r.id)).toBe(true);
  });

  it("rejects an invalid village name", async () => {
    expect((await make().createVillage(" ")).ok).toBe(false);
  });

  it("resolves a slot collision: the second claimant gets SLOT_TAKEN", async () => {
    const store = make();
    const r = await store.createVillage("마을");
    if (!r.ok) throw new Error();
    expect(store.simulateFriendClaim(r.id, 3).ok).toBe(true);
    expect(await store.claimHouse(r.id, 3, { nickname: "나", style: "sage" })).toEqual({ ok: false, reason: "SLOT_TAKEN" });
    expect(store.getState().myHouses[r.id]).toBeUndefined();
    expect((await store.claimHouse(r.id, 4, { nickname: "나", style: "sage" })).ok).toBe(true);
  });

  it("allows one house per village per browser", async () => {
    const store = make();
    const r = await store.createVillage("마을");
    if (!r.ok) throw new Error();
    expect((await store.claimHouse(r.id, 0, { nickname: "나", style: "wood" })).ok).toBe(true);
    expect(await store.claimHouse(r.id, 1, { nickname: "나2", style: "wood" })).toEqual({ ok: false, reason: "ALREADY_JOINED" });
  });

  it("free village stops at 6; each (simulated) expansion opens 3 lots of a chosen district, up to 60", async () => {
    const store = make();
    const r = await store.createVillage("마을");
    if (!r.ok) throw new Error();
    for (let i = 0; i < 6; i++) expect(store.simulateFriendClaim(r.id).ok).toBe(true);
    expect(store.simulateFriendClaim(r.id).ok).toBe(false);
    expect(await store.claimHouse(r.id, 6, { nickname: "나", style: "wood" })).toEqual({ ok: false, reason: "VILLAGE_FULL" });
    expect(store.upgradeVillage(r.id, 2)).toEqual({ ok: true });
    expect(store.getState().villages[r.id].capacity).toBe(9);
    expect(await store.claimHouse(r.id, 7, { nickname: "나", style: "wood" })).toMatchObject({ ok: false });
    expect(store.simulateFriendClaim(r.id).ok).toBe(true);
    expect((await store.claimHouse(r.id, 13, { nickname: "나", style: "bakery", direction: 3 })).ok).toBe(true);
    expect(store.simulateFriendClaim(r.id).ok).toBe(true);
    expect(store.simulateFriendClaim(r.id).ok).toBe(false);
    expect(store.getState().villages[r.id].houses).toHaveLength(9);
    expect(store.upgradeVillage(r.id, 0).ok).toBe(false); // district 0 is already open
    for (let d = 1; d < 10; d++) for (let h = 0; h < 2; h++) store.upgradeVillage(r.id, d);
    expect(store.getState().villages[r.id].capacity).toBe(60);
    expect(store.upgradeVillage(r.id, 3).ok).toBe(false);
  });

  it("real (remote) villages are upgraded in the app, not on the web", () => {
    const store = createVillageStore({ remote: fakeApi() });
    store.getState().villages.abcdefghjk = { id: "abcdefghjk", name: "x", createdAt: "x", houses: [], capacity: 6, openHalves: 3 };
    expect(store.upgradeVillage("abcdefghjk", 1)).toEqual({ ok: false, message: expect.stringContaining("앱") });
  });

  it("returns NOT_FOUND for unknown villages and marks them missing on load", async () => {
    const store = make();
    expect(await store.claimHouse("nope", 0, { nickname: "a", style: "wood" })).toEqual({ ok: false, reason: "NOT_FOUND" });
    await store.loadVillage("nope");
    expect(store.getState().status.nope).toBe("missing");
  });

  it("removing my house frees the slot and my membership", async () => {
    const store = make();
    const r = await store.createVillage("마을");
    if (!r.ok) throw new Error();
    const claim = await store.claimHouse(r.id, 0, { nickname: "나", style: "wood" });
    if (!claim.ok) throw new Error();
    expect(await store.removeHouse(r.id, claim.house.id)).toEqual({ ok: true });
    expect(store.getState().villages[r.id].houses).toHaveLength(0);
    expect(store.getState().myHouses[r.id]).toBeUndefined();
  });

  it("mirrors state to session storage and restores it", async () => {
    const storage = memoryStorage();
    const r = await make(storage).createVillage("저장 마을");
    if (!r.ok) throw new Error();
    expect(storage.map.has(STORAGE_KEY)).toBe(true);
    expect(make(storage).getState().villages[r.id]?.name).toBe("저장 마을");
  });

  it("survives corrupt storage and quota errors", async () => {
    const storage = memoryStorage();
    storage.setItem(STORAGE_KEY, "{not json");
    const store = make(storage);
    expect(store.getState().villages.demo).toBeDefined();
    storage.setItem = () => {
      throw new DOMException("quota", "QuotaExceededError");
    };
    expect((await store.createVillage("마을")).ok).toBe(true);
    expect(store.getState().persistWarning).not.toBeNull();
  });
});

// ---------------- remote mode with a fake API ----------------

function house(over: Partial<House> = {}): House {
  return { id: "h1", slot: 0, nickname: "하늘", style: "wood", direction: 0, photo: null, hasPhoto: false, message: "", createdAt: "2026-12-01T00:00:00Z", ...over };
}

function fakeApi(over: Partial<RemoteApi> = {}): RemoteApi {
  const villages = new Map<string, Village>();
  return {
    createVillage: vi.fn(async (_i: string, name: string) => {
      villages.set("abcdefghjk", { id: "abcdefghjk", name, createdAt: "2026-12-01T00:00:00Z", houses: [], capacity: 6, openHalves: 3 });
      return { id: "abcdefghjk", ownerSecret: "owner-secret" };
    }),
    getVillage: vi.fn(async (id: string) => villages.get(id) ?? null),
    claimHouse: vi.fn(async () => ({ ok: true as const, house: house(), claimSecret: "claim-secret" })),
    report: vi.fn(async () => undefined),
    uploadPhoto: vi.fn(async () => undefined),
    photoUrl: vi.fn(async () => "https://example.test/signed.jpg"),
    removeHouse: vi.fn(async () => undefined),
    deleteVillage: vi.fn(async () => undefined),
    setVillageLook: vi.fn(async () => ({ ok: true as const })),
    noteSource: vi.fn(async () => undefined),
    ...over,
  } as RemoteApi;
}

const JPEG_DATA_URL = "data:image/jpeg;base64,/9j/4AAQ";

describe("remote village store", () => {
  it("keeps the sample village local and real villages remote", () => {
    const store = createVillageStore({ remote: fakeApi() });
    expect(store.isLocal("demo")).toBe(true);
    expect(store.isLocal("abcdefghjk")).toBe(false);
  });

  it("creates a village, stores the owner secret in local storage, and reuses the install id", async () => {
    const identityStorage = memoryStorage();
    const api = fakeApi();
    const store = createVillageStore({ remote: api, identityStorage });
    const r = await store.createVillage("  원격 마을 ");
    expect(r).toEqual({ ok: true, id: "abcdefghjk" });
    const saved = JSON.parse(identityStorage.getItem(IDENTITY_KEY)!);
    expect(saved.owners).toEqual({ abcdefghjk: "owner-secret" });
    expect(api.createVillage).toHaveBeenCalledWith(saved.installId, "원격 마을");
    // A new page load restores ownership from local storage.
    const again = createVillageStore({ remote: fakeApi(), identityStorage });
    expect(again.getState().ownedVillages).toContain("abcdefghjk");
  });

  it("records the first channel a browser came from, once, and retries an unsent one on the next load", async () => {
    const identityStorage = memoryStorage();
    const failing = fakeApi({ noteSource: vi.fn(async () => Promise.reject(new RemoteError("NETWORK"))) });
    const store = createVillageStore({ remote: failing, identityStorage });
    store.noteSource("Naver_Blog");
    store.noteSource("ruliweb_300034"); // later link: first touch wins
    store.noteSource("bad src!");
    await Promise.resolve();
    const saved = JSON.parse(identityStorage.getItem(IDENTITY_KEY)!);
    expect(saved).toMatchObject({ src: "naver_blog", srcSent: false });
    expect(failing.noteSource).toHaveBeenCalledWith(saved.installId, "naver_blog");
    const api = fakeApi();
    const again = createVillageStore({ remote: api, identityStorage });
    again.noteSource(null);
    await vi.waitFor(() => expect(JSON.parse(identityStorage.getItem(IDENTITY_KEY)!).srcSent).toBe(true));
    expect(api.noteSource).toHaveBeenCalledTimes(1);
    again.noteSource(null);
    expect(api.noteSource).toHaveBeenCalledTimes(1);
  });

  it("does not record a source in simulation mode", () => {
    const identityStorage = memoryStorage();
    createVillageStore({ identityStorage }).noteSource("naver_blog");
    expect(identityStorage.getItem(IDENTITY_KEY)).toBeNull();
  });

  it("village look: only the owner (secret held) may change it; the secret goes to the server", async () => {
    const api = fakeApi();
    const store = createVillageStore({ remote: api, identityStorage: memoryStorage() });
    await store.createVillage("꾸미기");
    expect(store.canEditLook("abcdefghjk")).toBe(true);
    expect(store.canEditLook("someoneelse")).toBe(false);
    const r = await store.setVillageLook("abcdefghjk", "brick", { "plaza-bench": [1.234, 2.5] });
    expect(r).toEqual({ ok: true });
    expect(api.setVillageLook).toHaveBeenCalledWith(expect.any(String), "abcdefghjk", "owner-secret", "brick", { "plaza-bench": [1.23, 2.5] }, []);
    expect(store.getState().villages.abcdefghjk).toMatchObject({ pathStyle: "brick", decor: { "plaza-bench": [1.23, 2.5] } });
    const denied = createVillageStore({ remote: fakeApi({ setVillageLook: vi.fn(async () => ({ ok: false as const, reason: "FORBIDDEN" as const })) }), identityStorage: memoryStorage() });
    await denied.createVillage("남의 마을");
    const d = await denied.setVillageLook("abcdefghjk", "snow", {});
    expect(d).toMatchObject({ ok: false });
  });

  it("village look: placed items are saved with the path style in one call (rounded, at most 12)", async () => {
    const api = fakeApi();
    const store = createVillageStore({ remote: api, identityStorage: memoryStorage() });
    await store.createVillage("아이템");
    const many = Array.from({ length: 14 }, (_, n) => ({ k: "lamp" as const, at: [8 + n * 0.111, 7.006] as [number, number] }));
    expect(await store.setVillageLook("abcdefghjk", "snow", {}, many)).toEqual({ ok: true });
    const sent = (api.setVillageLook as ReturnType<typeof vi.fn>).mock.calls[0][5];
    expect(sent).toHaveLength(12);
    expect(sent[1]).toEqual({ k: "lamp", at: [8.11, 7.01] });
    expect(store.getState().villages.abcdefghjk.items).toEqual(sent);
  });

  it("maps server failures to Korean messages", async () => {
    const store = createVillageStore({
      remote: fakeApi({ createVillage: vi.fn(async () => Promise.reject(new RemoteError("RATE_LIMITED", 429))) }),
    });
    expect(await store.createVillage("마을")).toEqual({ ok: false, error: expect.stringContaining("잠시 후") });
  });

  it("loads villages: ready, missing, and keeps stale data on refresh failure", async () => {
    const api = fakeApi();
    const store = createVillageStore({ remote: api });
    await store.createVillage("마을");
    await store.loadVillage("abcdefghjk");
    expect(store.getState().status.abcdefghjk).toBe("ready");
    await store.loadVillage("zzzzzzzzzz");
    expect(store.getState().status.zzzzzzzzzz).toBe("missing");
    (api.getVillage as ReturnType<typeof vi.fn>).mockRejectedValueOnce(new RemoteError("NETWORK"));
    await expect(store.loadVillage("abcdefghjk")).rejects.toThrow();
    expect(store.getState().villages.abcdefghjk).toBeDefined();
    expect(store.getState().status.abcdefghjk).toBe("ready");
  });

  it("claims a house, keeps the claim secret, and uploads the photo with it", async () => {
    const identityStorage = memoryStorage();
    const api = fakeApi();
    const store = createVillageStore({ remote: api, identityStorage });
    await store.createVillage("마을");
    const r = await store.claimHouse("abcdefghjk", 0, { nickname: "하늘", style: "wood", message: "", photo: JPEG_DATA_URL });
    expect(r).toMatchObject({ ok: true, house: { id: "h1", hasPhoto: true } });
    expect(api.uploadPhoto).toHaveBeenCalledWith(expect.any(String), "h1", "claim-secret", expect.any(Blob));
    expect(store.getState().myHouses.abcdefghjk).toBe("h1");
    expect(JSON.parse(identityStorage.getItem(IDENTITY_KEY)!).houses.abcdefghjk).toEqual({ houseId: "h1", secret: "claim-secret" });
  });

  it("reports a photo failure without losing the claimed house", async () => {
    const api = fakeApi({ uploadPhoto: vi.fn(async () => Promise.reject(new RemoteError("NETWORK"))) });
    const store = createVillageStore({ remote: api });
    await store.createVillage("마을");
    const r = await store.claimHouse("abcdefghjk", 0, { nickname: "하늘", style: "wood", photo: JPEG_DATA_URL });
    expect(r).toMatchObject({ ok: true, photoError: expect.stringContaining("연결") });
    expect(store.getState().myHouses.abcdefghjk).toBe("h1");
  });

  it("refreshes the village after SLOT_TAKEN so the taken slot shows up", async () => {
    const api = fakeApi({ claimHouse: vi.fn(async () => ({ ok: false as const, reason: "SLOT_TAKEN" as const })) });
    const store = createVillageStore({ remote: api });
    await store.createVillage("마을");
    expect(await store.claimHouse("abcdefghjk", 0, { nickname: "하늘", style: "wood" })).toEqual({ ok: false, reason: "SLOT_TAKEN" });
    // A guest sends the secrets it holds for this village (private villages need them).
    expect(api.getVillage).toHaveBeenCalledWith("abcdefghjk", ["owner-secret"]);
  });

  it("validates locally before calling the server", async () => {
    const api = fakeApi();
    const store = createVillageStore({ remote: api });
    const r = await store.claimHouse("abcdefghjk", 0, { nickname: "", style: "wood" });
    expect(r).toMatchObject({ ok: false, reason: "INVALID_INPUT" });
    expect(api.claimHouse).not.toHaveBeenCalled();
  });

  it("removes my house with the claim secret, someone else's with the owner secret", async () => {
    const api = fakeApi();
    const store = createVillageStore({ remote: api });
    await store.createVillage("마을");
    await store.claimHouse("abcdefghjk", 0, { nickname: "하늘", style: "wood" });
    await store.removeHouse("abcdefghjk", "h1");
    expect(api.removeHouse).toHaveBeenLastCalledWith(expect.any(String), "h1", "claim-secret");
    expect(store.getState().myHouses.abcdefghjk).toBeUndefined();
  });

  it("refuses owner actions without the owner secret", async () => {
    const api = fakeApi({
      getVillage: vi.fn(async () => ({ id: "otherxxxxx", name: "남의 마을", createdAt: "x", capacity: 6, openHalves: 3, houses: [house({ id: "h9" })] })),
    });
    const store = createVillageStore({ remote: api });
    await store.loadVillage("otherxxxxx");
    expect(await store.removeHouse("otherxxxxx", "h9")).toEqual({ ok: false, message: expect.any(String) });
    expect(await store.deleteVillage("otherxxxxx")).toEqual({ ok: false, message: expect.any(String) });
    expect(api.removeHouse).not.toHaveBeenCalled();
    expect(api.deleteVillage).not.toHaveBeenCalled();
  });

  it("fetches a signed URL only for houses that have a photo", async () => {
    const api = fakeApi();
    const store = createVillageStore({ remote: api });
    expect(await store.photoUrl("abcdefghjk", house({ hasPhoto: false }))).toBeNull();
    expect(await store.photoUrl("abcdefghjk", house({ hasPhoto: true }))).toBe("https://example.test/signed.jpg");
  });
});
