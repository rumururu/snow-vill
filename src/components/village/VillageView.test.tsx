import { act, fireEvent, screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { itemSpot, LOTS, project } from "@/lib/map";
import type { RemoteApi } from "@/lib/remote";
import { SEEN_KEY } from "@/lib/neighbors";
import { routerMock, renderWithStore } from "@/test/render";
import { createVillageStore } from "@/store/villageStore";
import { VillageView } from "./VillageView";

function slotButton(slot: number) {
  const el = document.querySelector<SVGPolygonElement>(`polygon[role="button"][data-slot="${slot}"]`);
  if (!el) throw new Error(`slot ${slot} button missing`);
  return el;
}

describe("VillageView (sample village)", () => {
  it("renders a hotspot per lot (15 + 3 locked) and the 7/15 occupancy", () => {
    renderWithStore(<VillageView villageId="demo" />);
    expect(screen.getAllByRole("button", { name: /번 (집|빈 집터|집터 \(잠김\))/ })).toHaveLength(18);
    expect(document.querySelectorAll('polygon[data-state="occupied"]')).toHaveLength(7);
    expect(document.querySelectorAll('polygon[data-state="locked"]')).toHaveLength(3);
    expect(document.querySelectorAll('polygon[data-state="empty"]')).toHaveLength(8);
    expect(screen.getByText("7/15")).toBeInTheDocument();
    expect(screen.getAllByText("시뮬레이션 데이터").length).toBeGreaterThan(0);
  });

  it("invites a sample-village visitor to make their own village", () => {
    renderWithStore(<VillageView villageId="demo" />);
    expect(screen.getByTestId("own-village-cta")).toHaveAttribute("href", "/create");
  });

  it("empty house opens the claim sheet; Esc closes it and returns focus", async () => {
    const user = userEvent.setup();
    renderWithStore(<VillageView villageId="demo" />);
    const trigger = slotButton(6);
    await user.click(trigger);
    const dialog = screen.getByRole("dialog", { name: "7번 집터에 내 집 만들기" });
    expect(dialog).toHaveAttribute("aria-modal", "true");
    expect(within(dialog).getByLabelText(/닉네임/)).toHaveFocus();
    expect(document.getElementById("app-root")).toHaveAttribute("inert");

    await user.keyboard("{Escape}");
    expect(screen.queryByRole("dialog")).not.toBeInTheDocument();
    expect(trigger).toHaveFocus();
    expect(document.getElementById("app-root")).not.toHaveAttribute("inert");
  });

  it("occupied house opens the photo-frame sheet with fallback illustration", async () => {
    const user = userEvent.setup();
    renderWithStore(<VillageView villageId="demo" />);
    await user.click(slotButton(0));
    const dialog = screen.getByRole("dialog", { name: /하늘의/ });
    expect(within(dialog).getByRole("img", { name: "하늘님의 기본 프로필 그림" })).toBeInTheDocument();
    expect(within(dialog).getByText(/올해도 고마웠어/)).toBeInTheDocument();
    expect(within(dialog).getByRole("button", { name: "부적절한 내용 신고하기" })).toBeInTheDocument();

    await user.click(within(dialog).getByRole("button", { name: "닫기" }));
    expect(screen.queryByRole("dialog")).not.toBeInTheDocument();
    expect(slotButton(0)).toHaveFocus();
  });

  it("blocking a house hides its name, message and photo until unblocked", async () => {
    const user = userEvent.setup();
    const { store } = renderWithStore(<VillageView villageId="demo" />);
    await user.click(slotButton(0));
    await user.click(within(screen.getByRole("dialog", { name: /하늘의/ })).getByRole("button", { name: "차단하기" }));
    const blocked = screen.getByRole("dialog", { name: "차단한 집" });
    expect(within(blocked).queryByText(/올해도 고마웠어/)).toBeNull();
    expect(slotButton(0)).toHaveAccessibleName(/차단한 집/);
    const id = store.getState().villages.demo.houses.find((h) => h.slot === 0)!.id;
    expect(store.getState().blocked).toContain(id);
    await user.click(within(blocked).getByRole("button", { name: "차단 해제" }));
    expect(within(screen.getByRole("dialog", { name: /하늘의/ })).getByText(/올해도 고마웠어/)).toBeInTheDocument();
    expect(store.getState().blocked).not.toContain(id);
  });

  it("a neighbor leaves a gift: shown on the house sheet and next to the name; changing it keeps one per neighbor", async () => {
    const user = userEvent.setup();
    const { store } = renderWithStore(<VillageView villageId="demo" />);
    // Without a house of one's own there is nothing to give.
    await user.click(slotButton(0));
    expect(within(screen.getByRole("dialog")).queryByRole("button", { name: /눈사람/ })).toBeNull();
    await user.keyboard("{Escape}");
    await act(async () => void (await store.claimHouse("demo", 6, { nickname: "나", style: "wood" })));
    await user.click(slotButton(0));
    const dialog = screen.getByRole("dialog", { name: /하늘의/ });
    await user.click(within(dialog).getByRole("button", { name: /눈사람/ }));
    expect(within(dialog).getByText("하늘님 집 앞에 두고 왔어요!")).toBeInTheDocument();
    expect(within(within(dialog).getByTestId("house-gifts")).getByText(/나/)).toBeInTheDocument();
    await user.click(within(dialog).getByRole("button", { name: /코코아/ }));
    const house = store.getState().villages.demo.houses.find((h) => h.slot === 0)!;
    expect(house.gifts?.map((g) => g.kind)).toEqual(["cocoa"]);
    expect(within(dialog).getByRole("button", { name: /코코아/ })).toHaveAttribute("aria-pressed", "true");
    expect(document.body.textContent).toContain("하늘 🎁");
  });

  it("backdrop click closes the sheet", async () => {
    const user = userEvent.setup();
    renderWithStore(<VillageView villageId="demo" />);
    await user.click(slotButton(0));
    await user.click(screen.getByTestId("sheet-backdrop"));
    expect(screen.queryByRole("dialog")).not.toBeInTheDocument();
  });

  it("validates nickname and the 60-character message inline", async () => {
    const user = userEvent.setup();
    renderWithStore(<VillageView villageId="demo" />);
    await user.click(slotButton(6));
    const dialog = screen.getByRole("dialog");
    await user.click(within(dialog).getByLabelText(/한마디/));
    await user.paste("눈".repeat(61));
    expect(within(dialog).getByText("61/60")).toBeInTheDocument();
    await user.click(screen.getByRole("button", { name: "내 집 완성하기" }));
    expect(await within(dialog).findByText("닉네임을 입력해 주세요.")).toBeInTheDocument();
    expect(within(dialog).getByText("메시지는 60자 이내로 적어 주세요.")).toBeInTheDocument();
    expect(within(dialog).getByLabelText(/닉네임/)).toHaveFocus();
  });

  it("claims a house end-to-end and updates the scene", async () => {
    const user = userEvent.setup();
    const { store } = renderWithStore(<VillageView villageId="demo" />);
    await user.click(slotButton(6));
    await user.type(screen.getByLabelText(/닉네임/), "눈사람");
    await user.click(screen.getByRole("radio", { name: "풍차 집" }));
    await user.click(screen.getByRole("radio", { name: /오른쪽 뒤/ }));
    await user.click(screen.getByRole("button", { name: "내 집 완성하기" }));
    await waitFor(() => expect(screen.queryByRole("dialog")).not.toBeInTheDocument());
    expect(slotButton(6)).toHaveAttribute("data-state", "occupied");
    expect(screen.getByText("8/15")).toBeInTheDocument();
    expect(screen.getByText("내 집 · 눈사람")).toBeInTheDocument();
    const mine = store.getState().villages.demo.houses.find((h) => h.slot === 6);
    expect([mine?.style, mine?.direction]).toEqual(["windmill", 2]);
    expect(document.querySelector('[data-slot="6"][data-house-style="windmill"][data-direction="2"]')).not.toBeNull();
    // Already joined: primary action becomes "내 집 보기".
    expect(screen.getByRole("button", { name: "내 집 보기" })).toBeInTheDocument();
  });

  it("keeps the draft and offers another slot after a simulated collision", async () => {
    const user = userEvent.setup();
    renderWithStore(<VillageView villageId="demo" />);
    await user.click(slotButton(6));
    await user.type(screen.getByLabelText(/닉네임/), "늦은친구");
    await user.click(screen.getByText("테스트용 시뮬레이션 (프로토타입)"));
    await user.click(screen.getByLabelText("제출 직전에 다른 친구가 이 집터를 차지하기"));
    await user.click(screen.getByRole("button", { name: "내 집 완성하기" }));
    expect(await screen.findByText(/다른 친구가 이 집터에 먼저 입주했어요/)).toBeInTheDocument();
    expect(screen.getByLabelText(/닉네임/)).toHaveValue("늦은친구");
    await user.click(screen.getByRole("button", { name: /번 빈 집터로 옮기기/ }));
    expect(screen.getByRole("dialog", { name: /번 집터에 내 집 만들기/ })).toBeInTheDocument();
  });

  it("full village hides house creation and offers share + new village", () => {
    const store = createVillageStore({ storage: null });
    for (let i = 0; i < 8; i++) store.simulateFriendClaim("demo");
    renderWithStore(<VillageView villageId="demo" />, store);
    expect(screen.getByText("15/15")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "내 집 만들기" })).not.toBeInTheDocument();
    expect(screen.getByRole("button", { name: "공유 카드 만들기" })).toBeInTheDocument();
    // A full village that can still grow offers the expansion next to the share card.
    expect(screen.getAllByRole("button", { name: "마을 넓히기" })).toHaveLength(2); // the + by the occupancy and the big button
  });

  it("free village: district 0 only; expanding opens 3 lots of the district the buyer picks", async () => {
    const user = userEvent.setup();
    const store = createVillageStore({ storage: null });
    const r = await store.createVillage("무료 마을");
    if (!r.ok) throw new Error();
    renderWithStore(<VillageView villageId={r.id} />, store);
    expect(document.querySelectorAll('polygon[data-state="empty"]')).toHaveLength(6);
    expect(document.querySelectorAll('polygon[data-state="closed"]')).toHaveLength(9);
    expect(screen.queryByTestId("own-village-cta")).toBeNull(); // the owner already has one
    for (let i = 0; i < 6; i++) act(() => void store.simulateFriendClaim(r.id));
    expect(screen.getByText("6/6")).toBeInTheDocument();
    // Tap the closed Santa district on the map → the sheet opens with it selected.
    await user.click(document.querySelector('polygon[data-district="2"]')!);
    const sheet = screen.getByRole("dialog", { name: "마을 넓히기" });
    expect(within(sheet).getByRole("radio", { name: /산타 동네/ })).toBeChecked();
    // Only the choice: no price ladder or explanations; each card shows its district's landmark.
    expect(within(sheet).queryByText(/→/)).toBeNull();
    expect(within(within(sheet).getByRole("radio", { name: /산타 동네/ }).closest("label")!).getByRole("presentation", { hidden: true }).getAttribute("src")).toContain("landmark_santa");
    await user.click(within(sheet).getByRole("button", { name: "산타 동네 열기 (시뮬레이션)" }));
    expect(screen.getByText("6/9")).toBeInTheDocument();
    expect(Array.from(document.querySelectorAll('polygon[data-state="empty"]')).map((n) => n.getAttribute("data-slot")).sort()).toEqual(["12", "13", "14"]);
    expect(document.querySelector('[data-facility="landmark_santa"]')).not.toBeNull();
    // The Santa district's second half stays locked until it is opened too.
    expect(document.querySelectorAll('polygon[data-state="locked"]')).toHaveLength(3);
  });

  it("the + next to the occupancy opens the expand sheet before the village is full", async () => {
    const user = userEvent.setup();
    const store = createVillageStore({ storage: null });
    const r = await store.createVillage("무료 마을");
    if (!r.ok) throw new Error();
    renderWithStore(<VillageView villageId={r.id} />, store);
    expect(screen.getByText("0/6")).toBeInTheDocument();
    await user.click(screen.getByTestId("expand-plus"));
    expect(screen.getByRole("dialog", { name: "마을 넓히기" })).toBeInTheDocument();
  });

  it("facilities come with their districts", () => {
    const store = createVillageStore({ storage: null });
    renderWithStore(<VillageView villageId="demo" />, store);
    const ids = () => Array.from(document.querySelectorAll("[data-facility]")).map((n) => n.getAttribute("data-facility")!).filter((x) => !x.startsWith("prop_")).sort();
    // Sample: districts 0 (the Christmas tree), 1 (rink) and half of 2 (Santa) are open; the plaza has the cathedral and its tree.
    expect(ids()).toEqual(["cathedral", "landmark_rink", "landmark_santa", "tree", "tree_complete"]);
    expect(document.querySelector("[data-aurora]")).toBeNull();
  });

  it("shows a not-found state for unknown villages", () => {
    renderWithStore(<VillageView villageId="missing" />);
    expect(screen.getByRole("heading", { name: "마을을 찾을 수 없어요" })).toBeInTheDocument();
  });

  it("opens the first-claim prompt after creation and cleans the URL", async () => {
    const store = createVillageStore({ storage: null });
    const r = await store.createVillage("새 마을");
    if (!r.ok) throw new Error();
    renderWithStore(<VillageView villageId={r.id} isNew />, store);
    expect(screen.getByRole("dialog", { name: "1번 집터에 내 집 만들기" })).toBeInTheDocument();
    expect(screen.getByText(/마을이 생겼어요!/)).toBeInTheDocument();
    expect(routerMock.replace).toHaveBeenCalledWith(`/v/?id=${r.id}`, { scroll: false });
  });

  it("invite sheet shows the invite URL with a non-PII source token", async () => {
    const user = userEvent.setup();
    renderWithStore(<VillageView villageId="demo" />);
    await user.click(screen.getByRole("button", { name: "친구 초대" }));
    const dialog = screen.getByRole("dialog", { name: "친구 초대" });
    expect(within(dialog).getByLabelText("초대 링크")).toHaveValue("http://localhost:3000/v/?id=demo&src=invite_copy");
    await user.click(within(dialog).getByRole("button", { name: "복사" }));
    expect(await within(dialog).findByRole("status")).toHaveTextContent(/복사/);
  });
});

describe("VillageView (friend who moved in)", () => {
  it("offers a friend their own village after moving into someone else's", async () => {
    const village = { id: "abcdefghjk", name: "친구 마을", createdAt: "2026-12-01T00:00:00Z", houses: [], capacity: 6, openHalves: 3 };
    const house = { id: "h1", slot: 0, nickname: "하늘", style: "wood" as const, direction: 0 as const, photo: null, hasPhoto: false, message: "", createdAt: "2026-12-01T00:00:00Z" };
    const remote = {
      getVillage: vi.fn(async () => village),
      claimHouse: vi.fn(async () => ({ ok: true as const, house, claimSecret: "s" })),
      noteSource: vi.fn(async () => undefined),
    } as unknown as RemoteApi;
    const store = createVillageStore({ storage: null, remote });
    await store.loadVillage(village.id);
    renderWithStore(<VillageView villageId={village.id} />, store);
    expect(screen.queryByTestId("own-village-cta")).toBeNull();
    await act(async () => void (await store.claimHouse(village.id, 0, { nickname: "하늘", style: "wood", message: "", direction: 0 })));
    expect(screen.getByTestId("own-village-cta")).toHaveTextContent("다른 친구들과 새 마을 만들기");
  });

  it("tells a returning neighbor who moved in and about new gifts at their door, and makes the new house glow", async () => {
    localStorage.setItem(SEEN_KEY, JSON.stringify({ zzzzzzzzzz: "2026-11-30T00:00:00Z" }));
    const friend = { id: "f1", slot: 1, nickname: "별", style: "sage" as const, direction: 0 as const, photo: null, hasPhoto: false, message: "", createdAt: "2026-12-01T05:00:00Z" };
    const village = { id: "zzzzzzzzzz", name: "다시 온 마을", createdAt: "2026-11-29T00:00:00Z", houses: [friend], capacity: 6, openHalves: 3 };
    const mine = {
      ...friend, id: "m1", slot: 0, nickname: "하늘", createdAt: "2026-11-29T01:00:00Z",
      gifts: [
        { kind: "cocoa" as const, from: "별", fromHouse: "f1", at: "2026-12-01T06:00:00Z" },
        { kind: "star" as const, from: "옛친구", fromHouse: "f0", at: "2026-11-29T06:00:00Z" },
      ],
    };
    const remote = {
      getVillage: vi.fn(async () => village),
      claimHouse: vi.fn(async () => ({ ok: true as const, house: mine, claimSecret: "s" })),
      noteSource: vi.fn(async () => undefined),
    } as unknown as RemoteApi;
    const store = createVillageStore({ storage: null, remote });
    await store.loadVillage(village.id);
    renderWithStore(<VillageView villageId={village.id} />, store);
    await act(async () => void (await store.claimHouse(village.id, 0, { nickname: "하늘", style: "wood", message: "", direction: 0 })));
    const news = await screen.findByTestId("village-news", undefined, { timeout: 2000 });
    expect(news).toHaveTextContent("지난번 이후");
    expect(news).toHaveTextContent("별님이 새로 입주했어요");
    expect(news).toHaveTextContent("내 집 앞에 새 선물 1개");
    expect(document.querySelector('[data-fresh="1"]')).not.toBeNull();
    await userEvent.setup().click(within(news).getByRole("button", { name: "닫기" }));
    expect(screen.queryByTestId("village-news")).toBeNull();
    expect(document.querySelector("[data-fresh]")).toBeNull();
    localStorage.removeItem(SEEN_KEY);
  });
});

describe("VillageView (a spot kept for a friend)", () => {
  const base = { id: "seatvillag", name: "자리 마을", createdAt: "2026-12-01T00:00:00Z", capacity: 6, openHalves: 3 };
  const house = (slot: number, nickname: string) => ({ id: `h${slot}`, slot, nickname, style: "wood" as const, direction: 0 as const, photo: null, hasPhoto: false, message: "", createdAt: "2026-12-01T00:00:00Z" });

  it("opens the friend's own lot from the personal link, with their name filled in, and moves in with the code", async () => {
    const user = userEvent.setup();
    const village = { ...base, houses: [house(0, "주인")], seats: [{ slot: 2, name: "하늘" }] };
    const remote = {
      getVillage: vi.fn(async () => village),
      seatLookup: vi.fn(async () => ({ slot: 2, name: "하늘" })),
      claimHouse: vi.fn(async () => ({ ok: true as const, house: house(2, "하늘"), claimSecret: "s" })),
      noteSource: vi.fn(async () => undefined),
    } as unknown as RemoteApi;
    const store = createVillageStore({ storage: null, remote });
    await store.loadVillage(village.id);
    renderWithStore(<VillageView villageId={village.id} seatCode="abcdefgh" />, store);
    const dialog = await screen.findByRole("dialog", { name: "3번 집터에 내 집 만들기" });
    expect(within(dialog).getByText("하늘님 자리를 맡아 뒀어요! 이름은 바꿔도 돼요.")).toBeInTheDocument();
    expect(within(dialog).getByLabelText(/닉네임/)).toHaveValue("하늘");
    await user.click(screen.getByRole("button", { name: "내 집 완성하기" }));
    await waitFor(() => expect(remote.claimHouse).toHaveBeenCalled());
    expect((vi.mocked(remote.claimHouse).mock.calls[0] as unknown[])[4]).toBe("abcdefgh");
  });

  it("shows the name tag to others, keeps them off the lot and skips it for 'move in'", async () => {
    const user = userEvent.setup();
    const village = { ...base, houses: [house(0, "주인")], seats: [{ slot: 1, name: "하늘" }] };
    const remote = { getVillage: vi.fn(async () => village), noteSource: vi.fn(async () => undefined) } as unknown as RemoteApi;
    const store = createVillageStore({ storage: null, remote });
    await store.loadVillage(village.id);
    renderWithStore(<VillageView villageId={village.id} />, store);
    expect(screen.getByText("하늘 자리")).toBeInTheDocument();
    expect(slotButton(1)).toHaveAccessibleName("2번 집터 — 하늘님 자리");
    await user.click(slotButton(1));
    expect(await screen.findByText("하늘님 자리로 맡아 둔 집터예요. 다른 빈 집터를 골라 주세요.")).toBeInTheDocument();
    expect(screen.queryByRole("dialog")).toBeNull();
    await user.click(screen.getByRole("button", { name: "내 집 만들기" }));
    expect(await screen.findByRole("dialog", { name: "3번 집터에 내 집 만들기" })).toBeInTheDocument();
  });

  it("lets the owner keep a lot for a friend from the invite sheet and copies that friend's link", async () => {
    const user = userEvent.setup();
    const village = { ...base, houses: [house(0, "주인")], seats: [] as { slot: number; name: string }[] };
    const remote = {
      createVillage: vi.fn(async () => ({ id: base.id, ownerSecret: "owner" })),
      getVillage: vi.fn(async () => village),
      setSeat: vi.fn(async (_i: string, _v: string, _s: string, slot: number, name: string) => ({ ok: true as const, slot, name, code: "kkkkkkkk" })),
      noteSource: vi.fn(async () => undefined),
    } as unknown as RemoteApi;
    const store = createVillageStore({ storage: null, remote });
    await store.createVillage("자리 마을");
    await store.loadVillage(village.id);
    const writeText = vi.fn<(text: string) => Promise<void>>(async () => undefined);
    Object.defineProperty(navigator, "clipboard", { value: { writeText }, configurable: true });
    renderWithStore(<VillageView villageId={village.id} />, store);
    await user.click(screen.getByRole("button", { name: "친구 초대" }));
    const sheet = within(screen.getByTestId("keep-seats"));
    await user.type(sheet.getByLabelText("친구 이름"), "하늘");
    await user.click(sheet.getByRole("button", { name: "자리 맡기" }));
    await waitFor(() => expect(remote.setSeat).toHaveBeenCalledWith(expect.any(String), base.id, "owner", 1, "하늘"));
    expect(writeText.mock.calls[0][0]).toMatch(/하늘, 우리 겨울 마을에 네 자리를 맡아 뒀어[\s\S]*\/v\/\?id=seatvillag&seat=kkkkkkkk&src=invite_seat$/);
    expect(await sheet.findByText("하늘님 링크를 복사했어요. 그 친구에게 보내 주세요.")).toBeInTheDocument();
    expect(sheet.getByText("하늘 자리")).toBeInTheDocument();
    expect(screen.getByTestId("weather-line")).toHaveTextContent(/오늘 우리 마을엔/);
  });

  it("shows the owner how long a kept spot has waited and offers to send the link again", async () => {
    const user = userEvent.setup();
    const since = new Date(Date.now() - 3 * 86_400_000).toISOString();
    const village = { ...base, houses: [house(0, "주인")], seats: [{ slot: 1, name: "하늘", since }, { slot: 2, name: "바다", since: new Date().toISOString() }] };
    const remote = {
      createVillage: vi.fn(async () => ({ id: base.id, ownerSecret: "owner" })),
      getVillage: vi.fn(async () => village),
      noteSource: vi.fn(async () => undefined),
    } as unknown as RemoteApi;
    const store = createVillageStore({ storage: null, remote });
    await store.createVillage("자리 마을");
    await store.loadVillage(village.id);
    renderWithStore(<VillageView villageId={village.id} />, store);
    await user.click(screen.getByRole("button", { name: "친구 초대" }));
    const sheet = within(screen.getByTestId("keep-seats"));
    const rows = sheet.getAllByRole("listitem");
    expect(rows[0]).toHaveTextContent("아직 안 왔어요 · 기다린 지 3일");
    expect(within(rows[0]).getByRole("button", { name: "다시 보내기" })).toBeInTheDocument();
    expect(rows[1]).toHaveTextContent("오늘 맡아 뒀어요");
    expect(within(rows[1]).getByRole("button", { name: "링크 복사" })).toBeInTheDocument();
  });
});

describe("VillageView (decoration items in a free village)", () => {
  // jsdom has no SVG geometry: screen point = world point (identity transform).
  const realCTM = SVGSVGElement.prototype.getScreenCTM;
  beforeEach(() => {
    vi.stubGlobal(
      "DOMPoint",
      class {
        constructor(public x = 0, public y = 0) {}
        matrixTransform() {
          return { x: this.x, y: this.y };
        }
      },
    );
    SVGSVGElement.prototype.getScreenCTM = function () {
      return { inverse: () => ({}) } as unknown as DOMMatrix;
    };
  });
  afterEach(() => {
    vi.unstubAllGlobals();
    SVGSVGElement.prototype.getScreenCTM = realCTM;
  });

  async function freeVillage() {
    const user = userEvent.setup();
    const store = createVillageStore({ storage: null });
    const r = await store.createVillage("무료 마을");
    if (!r.ok) throw new Error();
    renderWithStore(<VillageView villageId={r.id} />, store);
    await user.click(screen.getByRole("button", { name: "🎨 꾸미기" }));
    const editor = screen.getByTestId("look-editor");
    return { user, store, id: r.id, editor, palette: within(screen.getByTestId("item-palette")) };
  }
  const placed = () => Array.from(document.querySelectorAll("image[data-item]")).map((n) => n.getAttribute("data-item"));
  /** Drag the handle of `id` to ground point `at` (at elevation 0). */
  function drag(name: string, at: [number, number]) {
    const handle = screen.getByRole("button", { name });
    const p = project(at[0], at[1], 0);
    fireEvent.pointerDown(handle, { pointerId: 7, clientX: 0, clientY: 0 });
    fireEvent.pointerMove(handle, { pointerId: 7, clientX: p.x, clientY: p.y });
    fireEvent.pointerUp(handle, { pointerId: 7, clientX: p.x, clientY: p.y });
  }

  it("the palette shows every item; tapping one places it on the map, selected, and Save stores it", async () => {
    const { user, store, id, editor, palette } = await freeVillage();
    expect(palette.getAllByRole("button")).toHaveLength(9);
    expect(within(editor).getByText("0/12")).toBeInTheDocument();
    await user.click(palette.getByRole("button", { name: "벤치" }));
    expect(placed()).toEqual(["item-0"]);
    expect(document.querySelector('[data-decor="item-0"]')).toHaveAttribute("data-state", "selected");
    expect(screen.getByTestId("item-remove-handle")).toBeInTheDocument();
    expect(within(editor).getByText("1/12")).toBeInTheDocument();
    expect(store.getState().villages[id].items ?? []).toEqual([]); // not saved yet
    await user.click(within(editor).getByRole("button", { name: "저장" }));
    expect(store.getState().villages[id].items).toEqual([{ k: "bench", at: itemSpot({ openHalves: 3 }) }]);
    expect(screen.queryByTestId("look-editor")).toBeNull();
    expect(placed()).toEqual(["item-0"]); // still on the map for everyone
  });

  it("Cancel discards placed items", async () => {
    const { user, store, id, editor, palette } = await freeVillage();
    await user.click(palette.getByRole("button", { name: "바위" }));
    await user.click(within(editor).getByRole("button", { name: "취소" }));
    expect(placed()).toEqual([]);
    expect(store.getState().villages[id].items ?? []).toEqual([]);
  });

  it("an item can be dragged to a free spot; a drop on a house lot snaps back", async () => {
    const { user, store, id, editor, palette } = await freeVillage();
    await user.click(palette.getByRole("button", { name: "가로등" }));
    const first = itemSpot({ openHalves: 3 })!;
    // A drop on lot 0 is refused.
    drag("가로등 옮기기", LOTS[0].at);
    const cx = () => Number(document.querySelector('[data-decor="item-0"] ellipse')!.getAttribute("cx"));
    expect(cx()).toBeCloseTo(project(first[0], first[1], 0).x, 1);
    // A free spot: where a second item would go.
    const target = itemSpot({ openHalves: 3, items: [{ k: "lamp", at: first }] })!;
    drag("가로등 옮기기", target);
    expect(cx()).toBeCloseTo(project(target[0], target[1], 0).x, 1);
    await user.click(within(editor).getByRole("button", { name: "저장" }));
    const at = store.getState().villages[id].items![0].at;
    expect(at[0]).toBeCloseTo(target[0], 2);
    expect(at[1]).toBeCloseTo(target[1], 2);
  });

  it("a selected item can be removed (editor button or the ✕ on its handle); reset removes all items", async () => {
    const { user, editor, palette } = await freeVillage();
    await user.click(palette.getByRole("button", { name: "썰매" }));
    await user.click(within(editor).getByRole("button", { name: "썰매 빼기" }));
    expect(placed()).toEqual([]);
    await user.click(palette.getByRole("button", { name: "덤불" }));
    await user.click(screen.getByTestId("item-remove-handle"));
    expect(placed()).toEqual([]);
    await user.click(palette.getByRole("button", { name: "이정표" }));
    await user.click(palette.getByRole("button", { name: "작은 전나무" }));
    expect(placed()).toEqual(["item-0", "item-1"]);
    await user.click(within(editor).getByRole("button", { name: "장식 처음 자리로" }));
    expect(placed()).toEqual([]);
    expect(within(editor).getByRole("button", { name: "장식 처음 자리로" })).toBeDisabled();
  });

  it("stops at 12 items: the palette is disabled with a short note", async () => {
    const { user, store, id, editor, palette } = await freeVillage();
    for (let n = 0; n < 12; n++) await user.click(palette.getAllByRole("button")[n % 9]);
    expect(placed()).toHaveLength(12);
    expect(within(editor).getByText("12/12")).toBeInTheDocument();
    for (const b of palette.getAllByRole("button")) expect(b).toBeDisabled();
    expect(within(editor).getByText("아이템은 12개까지 놓을 수 있어요.")).toBeInTheDocument();
    await user.click(within(editor).getByRole("button", { name: "저장" }));
    expect(store.getState().villages[id].items).toHaveLength(12);
  });
});
