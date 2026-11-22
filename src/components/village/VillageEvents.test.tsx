import { act, fireEvent, screen, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, describe, expect, it, vi } from "vitest";
import type { RemoteApi } from "@/lib/remote";
import { seasonalEvent } from "@/lib/events";
import { snowmanStage } from "@/lib/village";
import { renderWithStore } from "@/test/render";
import { createVillageStore } from "@/store/villageStore";
import { VillageMap } from "@/components/scene/VillageMap";
import { VillageView } from "./VillageView";

const village = (snowman?: { rolls: number; today: { house: string; name: string }[] }) => ({
  id: "abcdefghjk",
  name: "눈 마을",
  createdAt: "2026-12-01T00:00:00Z",
  capacity: 6,
  openHalves: 3,
  houses: [
    { id: "h1", slot: 0, nickname: "하늘", style: "wood" as const, direction: 0 as const, photo: null, hasPhoto: false, message: "", createdAt: "2026-12-01T00:00:00Z" },
    { id: "h2", slot: 1, nickname: "바다", style: "brick" as const, direction: 1 as const, photo: null, hasPhoto: false, message: "", createdAt: "2026-12-01T00:00:00Z" },
  ],
  ...(snowman ? { snowman } : {}),
});

async function remoteStore(v: ReturnType<typeof village>, extra: Partial<Record<keyof RemoteApi, unknown>> = {}, mine = true) {
  const remote = {
    getVillage: vi.fn(async () => v),
    claimHouse: vi.fn(async () => ({ ok: true as const, house: v.houses[0], claimSecret: "s1" })),
    noteSource: vi.fn(async () => undefined),
    ...extra,
  } as unknown as RemoteApi;
  const store = createVillageStore({ storage: null, remote });
  await store.loadVillage(v.id);
  if (mine) await store.claimHouse(v.id, 0, { nickname: "하늘", style: "wood", message: "", direction: 0 });
  return { store, remote };
}

afterEach(() => localStorage.clear());

describe("village events", () => {
  it("snowman stages follow the shared steps", () => {
    expect([0, 1, 2, 3, 4, 5, 6, 8, 9, 20].map(snowmanStage)).toEqual([0, 1, 2, 2, 3, 3, 4, 4, 5, 5]);
  });

  it("seasonal buttons only on their days", () => {
    const d = (m: number, day: number) => new Date(2026, m - 1, day);
    expect([d(12, 23), d(12, 24), d(12, 25), d(12, 26), d(12, 31), d(1, 1), d(1, 2)].map(seasonalEvent)).toEqual([
      null, "bell", "bell", null, "fireworks", "fireworks", null,
    ]);
  });

  it("shows the bell on Christmas Eve and the fireworks on New Year's Eve, nothing on an ordinary day", () => {
    const v = { ...village(), houses: [] };
    const { rerender } = renderWithStore(<VillageMap village={v} onSelectSlot={() => {}} events today={new Date(2026, 11, 24)} />);
    expect(screen.getByTestId("event-bell")).toBeInTheDocument();
    expect(screen.queryByTestId("event-fireworks")).toBeNull();
    rerender(<VillageMap village={v} onSelectSlot={() => {}} events today={new Date(2026, 11, 31)} />);
    expect(screen.getByTestId("event-fireworks")).toBeInTheDocument();
    expect(screen.queryByTestId("event-bell")).toBeNull();
    rerender(<VillageMap village={v} onSelectSlot={() => {}} events today={new Date(2026, 10, 21)} />);
    expect(screen.queryByTestId("event-bell")).toBeNull();
    expect(screen.queryByTestId("event-fireworks")).toBeNull();
    expect(screen.getByTestId("event-snow")).toBeInTheDocument();
  });

  it("snow button starts a burst; the third tap turns it into a blizzard", async () => {
    const user = userEvent.setup();
    renderWithStore(<VillageView villageId="demo" />);
    await user.click(screen.getByRole("button", { name: "눈 뿌리기" }));
    expect(document.querySelector("[data-burst]")).toHaveAttribute("data-burst", "snow");
    await user.click(screen.getByRole("button", { name: "눈 뿌리기" }));
    await user.click(screen.getByRole("button", { name: "눈 뿌리기" }));
    expect(document.querySelector("[data-burst]")).toHaveAttribute("data-burst", "blizzard");
  });

  it("deep night darkens the scene and is remembered", async () => {
    const user = userEvent.setup();
    const { unmount } = renderWithStore(<VillageView villageId="demo" />);
    expect(document.querySelector("[data-night]")).toHaveAttribute("data-night", "dusk");
    await user.click(screen.getByRole("button", { name: "깊은 밤으로" }));
    expect(document.querySelector("[data-night]")).toHaveAttribute("data-night", "deep");
    expect(screen.getByRole("button", { name: "저녁으로" })).toHaveAttribute("aria-pressed", "true");
    unmount();
    renderWithStore(<VillageView villageId="demo" />);
    expect(document.querySelector("[data-night]")).toHaveAttribute("data-night", "deep");
  });

  it("knocks on someone else's house from its sheet (smoke and a bubble on the map)", async () => {
    vi.useFakeTimers({ shouldAdvanceTime: true });
    const user = userEvent.setup({ advanceTimers: vi.advanceTimersByTime });
    const { store } = await remoteStore(village());
    renderWithStore(<VillageView villageId="abcdefghjk" />, store);
    await user.click(document.querySelector('polygon[data-slot="1"]')!);
    await user.click(within(screen.getByRole("dialog")).getByTestId("knock"));
    await act(async () => void vi.advanceTimersByTime(300));
    expect(document.querySelector('[data-effect="knock"]')).not.toBeNull();
    expect(screen.getByText("똑똑!")).toBeInTheDocument();
    vi.useRealTimers();
  });

  it("long-press on a neighbor's house knocks instead of opening it; my own house has no knock", async () => {
    vi.useFakeTimers({ shouldAdvanceTime: true });
    const { store } = await remoteStore(village());
    renderWithStore(<VillageView villageId="abcdefghjk" />, store);
    const other = document.querySelector('polygon[data-slot="1"]')!;
    fireEvent.pointerDown(other);
    await act(async () => void vi.advanceTimersByTime(550));
    fireEvent.pointerUp(other);
    fireEvent.click(other);
    expect(document.querySelector('[data-effect="knock"]')).not.toBeNull();
    expect(screen.queryByRole("dialog")).toBeNull();
    await act(async () => void vi.advanceTimersByTime(10));
    vi.useRealTimers();
    fireEvent.click(document.querySelector('polygon[data-slot="0"]')!);
    expect(within(screen.getByRole("dialog")).queryByTestId("knock")).toBeNull();
  });

  it("a resident rolls the snowman once a day and sees it grow", async () => {
    const user = userEvent.setup();
    const rollSnowman = vi.fn(async () => ({ ok: true, reason: null, rolls: 2 }));
    const { store } = await remoteStore(village({ rolls: 1, today: [{ house: "h2", name: "바다" }] }), { rollSnowman });
    renderWithStore(<VillageView villageId="abcdefghjk" />, store);
    expect(document.querySelector("[data-snowman-stage]")).toHaveAttribute("data-snowman-stage", "1");
    await user.click(screen.getByTestId("snowman"));
    const sheet = screen.getByRole("dialog", { name: "다 같이 만드는 눈사람" });
    expect(within(sheet).getByTestId("snowman-progress")).toHaveTextContent("눈덩이를 1번 굴렸어요 · 완성까지 8번");
    expect(within(sheet).getByTestId("snowman-today")).toHaveTextContent("오늘 굴린 이웃: 바다");
    await user.click(within(sheet).getByRole("button", { name: "⛄ 눈덩이 굴리기" }));
    expect(rollSnowman).toHaveBeenCalledWith(expect.any(String), "abcdefghjk", "s1");
    expect(within(sheet).getByTestId("snowman-progress")).toHaveTextContent("눈덩이를 2번 굴렸어요 · 완성까지 7번");
    expect(within(sheet).getByTestId("snowman-today")).toHaveTextContent("오늘 굴린 이웃: 바다, 하늘");
    expect(within(sheet).getByTestId("snowman-roll")).toBeDisabled();
    expect(within(sheet).getByTestId("snowman-roll")).toHaveTextContent("오늘은 굴렸어요");
    expect(document.querySelector("[data-snowman-stage]")).toHaveAttribute("data-snowman-stage", "2");
  });

  it("already rolled today (another device) just marks it rolled", async () => {
    const user = userEvent.setup();
    const rollSnowman = vi.fn(async () => ({ ok: false, reason: "ALREADY_TODAY", rolls: 4 }));
    const { store } = await remoteStore(village({ rolls: 4, today: [] }), { rollSnowman });
    renderWithStore(<VillageView villageId="abcdefghjk" />, store);
    await user.click(screen.getByTestId("snowman"));
    await user.click(screen.getByTestId("snowman-roll"));
    expect(screen.getByTestId("snowman-roll")).toHaveTextContent("오늘은 굴렸어요");
    expect(screen.queryByRole("alert")).toBeNull();
  });

  it("a visitor without a house can look but not roll; a finished snowman says so", async () => {
    const user = userEvent.setup();
    const { store } = await remoteStore(village({ rolls: 9, today: [] }), {}, false);
    renderWithStore(<VillageView villageId="abcdefghjk" />, store);
    await user.click(screen.getByTestId("snowman"));
    expect(screen.getByTestId("snowman-roll")).toBeDisabled();
    expect(screen.getByTestId("snowman-roll")).toHaveTextContent("입주하면 같이 굴릴 수 있어요");
    expect(screen.getByTestId("snowman-progress")).toHaveTextContent("눈사람이 완성됐어요!");
    expect(screen.getByTestId("snowman-today")).toHaveTextContent("오늘은 아직 아무도 굴리지 않았어요");
    // The finished snowman (with its scarf) is the stage-5 painting, in the sheet and on the map.
    expect(screen.getByTestId("snowman-preview").querySelector("[data-snowman-stage]")).toHaveAttribute("href", "/assets/v2/prop/snowman_s5.webp");
    expect(document.querySelector("[data-snowman] [data-snowman-stage]")).toHaveAttribute("href", "/assets/v2/prop/snowman_s5.webp");
  });
});
