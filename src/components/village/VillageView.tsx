"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useCallback, useEffect, useRef, useState } from "react";
import { ClaimHouseSheet } from "@/components/house/ClaimHouseSheet";
import { PhotoFrameSheet } from "@/components/house/PhotoFrameSheet";
import { VillageMap } from "@/components/scene/VillageMap";
import { districtName, ITEM_ART, itemSpot, LOTS, SPRITES } from "@/lib/map";
import { InviteSheet } from "@/components/share/InviteSheet";
import { ShareSheet } from "@/components/share/ShareSheet";
import { BottomSheet } from "@/components/ui/BottomSheet";
import { SimulatedBadge } from "@/components/ui/SimulatedBadge";
import { villagePath } from "@/lib/share";
import { nextMilestone } from "@/lib/milestones";
import { hasNews, markSeen, takeNews, type VillageNews } from "@/lib/neighbors";
import { canUpgrade, claimableSlots, houseAt, isFull, ITEM_KINDS, ITEM_MAX, itemId, itemIndex, seatAt, lockedSlots, PATH_STYLES, remainingHouses, SAMPLE_VILLAGE_ID, type DecorSpots, type House, type ItemKind, type PathStyle, type VillageItem } from "@/lib/village";
import { UpgradeSheet } from "./UpgradeSheet";
import { SnowmanSheet } from "./SnowmanSheet";
import { LockedVillage, MembersSheet } from "./PrivateVillage";
import { SignInSheet } from "@/components/account/SignInSheet";
import { useT } from "@/lib/i18n/I18nProvider";
import { coachDone, coachHouseSlot, coachSkipAll, coachStepFor, useCoachDone } from "@/lib/coach";
import { CoachBubble } from "@/components/ui/CoachBubble";
import { useVillageState, useVillageStore } from "@/store/VillageStoreProvider";

/** "하늘님, 바다님이 새로 입주했어요" / "내 집 앞에 새 선물 2개" (blocked neighbors are counted, not named). */
export function newsParts(news: VillageNews, blocked: string[] | undefined, t: ReturnType<typeof useT>): string[] {
  const parts: string[] = [];
  const names = news.houses.filter((h) => !blocked?.includes(h.id)).map((h) => h.nickname);
  const total = news.houses.length;
  if (total > 0) {
    if (names.length === 0) parts.push(t("view.newNeighbors", { count: total }));
    else if (total === 1) parts.push(t("news.joinedOne", { name: names[0] }));
    else if (total === 2 && names.length === 2) parts.push(t("news.joinedTwo", { a: names[0], b: names[1] }));
    else parts.push(t("news.joinedMany", { name: names[0], count: total - 1 }));
  }
  if (news.gifts > 0) parts.push(t("news.gifts", { count: news.gifts }));
  return parts;
}

function prefersReducedMotion() {
  return typeof window !== "undefined" && window.matchMedia?.("(prefers-reduced-motion: reduce)").matches;
}

export function VillageView({ villageId, isNew = false, seatCode = null }: { villageId: string; isNew?: boolean; seatCode?: string | null }) {
  const router = useRouter();
  const t = useT();
  const store = useVillageStore();
  const state = useVillageState();
  const village = state.villages[villageId];
  const status = state.status[villageId];
  const simulated = store.isLocal(villageId);
  const [refreshFailed, setRefreshFailed] = useState(false);
  const [deleteOpen, setDeleteOpen] = useState(false);
  const [upgradeOpen, setUpgradeOpenState] = useState(false);
  const [upgradeDistrict, setUpgradeDistrict] = useState<number | null>(null);
  const setUpgradeOpen = (open: boolean, district: number | null = null) => {
    setUpgradeDistrict(district);
    setUpgradeOpenState(open);
  };
  const [deleting, setDeleting] = useState(false);
  const [deleteError, setDeleteError] = useState<string | null>(null);

  // After creation (?new=1), prompt the owner to claim the first house (slot 0).
  const [claimSlot, setClaimSlot] = useState<number | null>(isNew ? 0 : null);
  const [claimIntro, setClaimIntro] = useState(isNew);
  const [frameHouseId, setFrameHouseId] = useState<string | null>(null);
  const [inviteOpen, setInviteOpen] = useState(false);
  const [shareOpen, setShareOpen] = useState(false);
  const [igniteSlot, setIgniteSlot] = useState<number | null>(null);
  const [toast, setToast] = useState<string | null>(null);
  // Village look being edited (owner): draft path style + moved decorations + placed items; null = not editing.
  const [look, setLook] = useState<{ pathStyle: PathStyle; decor: DecorSpots; items: VillageItem[]; selected: string | null } | null>(null);
  const [savingLook, setSavingLook] = useState(false);
  const [membersOpen, setMembersOpen] = useState(false);
  const [signInOpen, setSignInOpen] = useState(false);
  const toastTimer = useRef<ReturnType<typeof setTimeout> | undefined>(undefined);
  // Personal link (?seat=): the lot the owner kept for this friend, looked up once the village is here.
  const [seatInfo, setSeatInfo] = useState<{ code: string; slot: number; name: string } | null>(null);
  const seatChecked = useRef(false);
  // What happened since this browser last looked (new neighbors glow on the map while it shows).
  const [news, setNews] = useState<VillageNews | null>(null);
  const newsTimer = useRef<ReturnType<typeof setTimeout> | undefined>(undefined);
  const [snowmanOpen, setSnowmanOpen] = useState(false);
  const [snowmanRollKey, setSnowmanRollKey] = useState(0);
  const knockRef = useRef<((slot: number) => void) | null>(null);

  const myHouseId = state.myHouses[villageId] ?? null;
  const myHouse = village?.houses.find((h) => h.id === myHouseId) ?? null;
  const isOwner = state.ownedVillages.includes(villageId);
  const canEditLook = store.canEditLook(villageId);
  const frameHouse = village?.houses.find((h) => h.id === frameHouseId) ?? null;
  const signedIn = Boolean(state.account);
  const isPrivate = village?.visibility === "private";
  const remoteOwner = isOwner && !simulated && !village?.isSample && !village?.locked;
  const pendingCount = (state.members[villageId] ?? []).filter((m) => m.status === "pending").length;
  const coachDoneSteps = useCoachDone();

  function notify(message: string) {
    setToast(message);
    clearTimeout(toastTimer.current);
    toastTimer.current = setTimeout(() => setToast(null), 3200);
  }
  useEffect(() => () => (clearTimeout(toastTimer.current), clearTimeout(newsTimer.current)), []);

  const refresh = useCallback(() => {
    store
      .loadVillage(villageId)
      .then(() => {
        setRefreshFailed(false);
        // Signed-in owner: keep the join-request count fresh.
        const s = store.getState();
        if (s.account && s.ownedVillages.includes(villageId)) void store.loadMembers(villageId);
      })
      .catch(() => setRefreshFailed(true));
  }, [store, villageId]);

  // Load once, then keep friends' new houses in view: refetch on focus and every 20s while visible.
  useEffect(() => {
    if (!state.hydrated) return;
    refresh();
    if (simulated) return;
    const onVisible = () => document.visibilityState === "visible" && refresh();
    const timer = setInterval(onVisible, 20_000);
    window.addEventListener("focus", onVisible);
    document.addEventListener("visibilitychange", onVisible);
    return () => {
      clearInterval(timer);
      window.removeEventListener("focus", onVisible);
      document.removeEventListener("visibilitychange", onVisible);
    };
  }, [state.hydrated, refresh, simulated]);

  // Returning owner/neighbor: who moved in and how many gifts arrived since this browser last looked.
  const seenChecked = useRef<string | null>(null);
  const houseCount = village?.houses.length ?? 0;
  const involved = isOwner || Boolean(myHouse);
  useEffect(() => {
    if (!village || simulated || village.isSample || !involved || status !== "ready") return;
    const storage = typeof window === "undefined" ? null : window.localStorage;
    if (seenChecked.current !== villageId) {
      seenChecked.current = villageId;
      const n = takeNews(storage, village, myHouseId, new Date());
      if (hasNews(n)) {
        newsTimer.current = setTimeout(() => {
          setNews(n); // after the scene settles
          newsTimer.current = setTimeout(() => setNews(null), 20_000);
        }, 600);
      }
    } else {
      markSeen(storage, villageId, new Date()); // houses that arrive while looking count as seen
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps -- run on load and when the house count changes
  }, [villageId, status, houseCount, involved, simulated]);

  const ready = status === "ready" && Boolean(village) && !village?.locked;
  useEffect(() => {
    if (!seatCode || !ready || seatChecked.current || simulated) return;
    seatChecked.current = true;
    if (myHouseId) return; // already lives here
    void store.lookupSeat(villageId, seatCode).then((found) => {
      if (!found) {
        notify(t("seat.gone"));
        return;
      }
      setSeatInfo({ code: seatCode, ...found });
      setClaimIntro(false);
      setClaimSlot(found.slot);
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps -- once per visit, when the village has loaded
  }, [seatCode, ready, myHouseId, simulated]);

  // Drop ?new=1 so a reload does not re-open the first-claim prompt.
  useEffect(() => {
    if (isNew) router.replace(villagePath(villageId), { scroll: false });
  }, [isNew, router, villageId]);

  if (!state.hydrated || (!village && (status === undefined || status === "loading"))) return <VillageSkeleton />;

  if (!village && status === "error") {
    return (
      <main className="mx-auto flex min-h-dvh w-full max-w-[480px] flex-col items-center justify-center gap-4 px-6 text-center">
        <p className="text-5xl" aria-hidden>
          📡
        </p>
        <h1 className="text-xl font-bold text-night">{t("common.loadFailed")}</h1>
        <p className="text-sm text-night/70">{t("view.checkConnection")}</p>
        <button type="button" onClick={refresh} className="min-h-12 w-full rounded-2xl bg-night font-bold text-ivory">
          {t("common.retry")}
        </button>
      </main>
    );
  }

  if (!village) {
    return (
      <main className="mx-auto flex min-h-dvh w-full max-w-[480px] flex-col items-center justify-center gap-4 px-6 text-center">
        <p className="text-5xl" aria-hidden>
          🌨️
        </p>
        <h1 className="text-xl font-bold text-night">{t("common.villageNotFound")}</h1>
        <p className="text-sm leading-relaxed text-night/70">
          {t("view.notFoundBody")}
          {simulated && ` ${t("view.notFoundSimulated")}`}
        </p>
        <div className="flex w-full flex-col gap-2">
          <Link href="/create" className="flex min-h-12 items-center justify-center rounded-2xl bg-night font-bold text-ivory">
            {t("common.createVillage")}
          </Link>
          <Link href={villagePath(SAMPLE_VILLAGE_ID)} className="flex min-h-12 items-center justify-center rounded-2xl bg-white font-semibold text-night">
            {t("common.browseSample")}
          </Link>
        </div>
      </main>
    );
  }

  if (village.locked) return <LockedVillage village={village} />;

  const full = isFull(village);
  // The friend's own kept lot counts only while the village still has it (taken or released → plain visit).
  const activeSeat = seatInfo && seatAt(village, seatInfo.slot) ? seatInfo : null;
  const free = claimableSlots(village, activeSeat?.slot ?? null);
  if (activeSeat) free.sort((a, b) => (a === activeSeat.slot ? -1 : b === activeSeat.slot ? 1 : a - b));
  const upgradable = full && canUpgrade(village);
  const milestone = nextMilestone(village.houses.length, village.capacity);
  // First-visit guide: the one thing to tap next (hidden while decorating).
  const coach = look ? null : coachStepFor(village, { hasHouse: Boolean(myHouse), canClaim: free.length > 0, canInvite: !full, done: coachDoneSteps });
  const coachSlot = coach === "frame" ? coachHouseSlot(village, myHouseId, state.blocked) : null;

  function openFrame(id: string) {
    coachDone("frame");
    setFrameHouseId(id);
  }
  function openInvite() {
    coachDone("invite");
    setInviteOpen(true);
  }

  function openSlot(slot: number) {
    const house = houseAt(village!, slot);
    if (house) {
      openFrame(house.id);
      return;
    }
    if (lockedSlots(village!).includes(slot)) {
      setUpgradeOpen(true, LOTS[slot]?.district ?? null);
      return;
    }
    const kept = seatAt(village!, slot);
    if (kept && slot !== activeSeat?.slot) {
      // The owner manages kept lots from the invite sheet; everyone else is told whose lot it is.
      if (isOwner && !simulated) openInvite();
      else notify(t("seat.reservedFor", { name: kept.name }));
      return;
    }
    if (myHouse) {
      notify(t("view.alreadyHaveHouse"));
      return;
    }
    setClaimIntro(false);
    setClaimSlot(slot);
  }

  function onClaimed(house: House, photoError?: string) {
    coachDone("claim");
    setClaimSlot(null);
    setIgniteSlot(house.slot);
    notify(
      photoError
        ? t("view.claimedPhotoFailed", { error: photoError })
        : t("view.claimed", { name: house.nickname }),
    );
    setTimeout(() => setIgniteSlot(null), 1200);
    const after = store.getState().villages[villageId];
    if (after && isFull(after)) setTimeout(() => setShareOpen(true), prefersReducedMotion() ? 0 : 900);
  }

  function startEditLook() {
    setLook({ pathStyle: village!.pathStyle ?? "dirt", decor: { ...(village!.decor ?? {}) }, items: [...(village!.items ?? [])], selected: null });
  }
  function addItem(k: ItemKind) {
    if (!look || look.items.length >= ITEM_MAX) return;
    const at = itemSpot({ openHalves: village!.openHalves, decor: look.decor, items: look.items });
    if (!at) {
      notify(t("look.itemNoRoom"));
      return;
    }
    setLook({ ...look, items: [...look.items, { k, at }], selected: itemId(look.items.length) });
  }
  function removeItem(id: string) {
    const n = itemIndex(id);
    setLook((l) => (l && n >= 0 ? { ...l, items: l.items.filter((_, k) => k !== n), selected: null } : l));
  }
  function moveLook(id: string, at: [number, number]) {
    const n = itemIndex(id);
    setLook((l) =>
      !l ? l : n >= 0 ? { ...l, items: l.items.map((it, k) => (k === n ? { ...it, at } : it)) } : { ...l, decor: { ...l.decor, [id]: at } },
    );
  }
  async function saveLook() {
    if (!look) return;
    setSavingLook(true);
    const r = await store.setVillageLook(villageId, look.pathStyle, look.decor, look.items);
    setSavingLook(false);
    if (!r.ok) {
      notify(r.message);
      return;
    }
    setLook(null);
    notify(t("view.lookSaved"));
  }

  async function togglePrivate() {
    const r = await store.setVisibility(villageId, isPrivate ? "public" : "private");
    if (r.ok) return;
    if ("signIn" in r) setSignInOpen(true);
    else notify(r.message);
  }

  function simulateFriend() {
    const result = store.simulateFriendClaim(villageId);
    if (result.ok) {
      setIgniteSlot(result.house.slot);
      setTimeout(() => setIgniteSlot(null), 1200);
      notify(t("view.simFriendJoined", { name: result.house.nickname }));
      const after = store.getState().villages[villageId];
      if (after && isFull(after)) setTimeout(() => setShareOpen(true), prefersReducedMotion() ? 0 : 900);
    } else notify(t("view.noEmptyHouse"));
  }

  return (
    <>
      <div className="mx-auto flex min-h-dvh w-full max-w-[480px] flex-col">
        <header className="flex items-center gap-1 px-2 pt-[max(0.5rem,env(safe-area-inset-top))]">
          <Link
            href="/"
            aria-label={t("common.home")}
            className="grid h-11 w-11 place-items-center rounded-full text-xl text-night hover:bg-night/5"
          >
            ←
          </Link>
          <h1 className="min-w-0 flex-1 truncate text-center text-lg font-bold text-night">{village.name}</h1>
          <OverflowMenu
            // A share card carries the name and houses outside the app: not for private villages.
            onShareCard={isPrivate ? undefined : () => setShareOpen(true)}
            onSimulateFriend={full || !simulated ? undefined : simulateFriend}
            onResetSample={village.isSample ? () => (store.resetSample(), notify(t("view.sampleReset"))) : undefined}
            onDeleteVillage={isOwner && !village.isSample ? () => setDeleteOpen(true) : undefined}
            onUpgrade={canUpgrade(village) ? () => setUpgradeOpen(true) : undefined}
            onEditLook={canEditLook && !look ? startEditLook : undefined}
            privateOn={remoteOwner ? isPrivate : undefined}
            onTogglePrivate={remoteOwner ? togglePrivate : undefined}
            onMembers={remoteOwner && signedIn ? () => setMembersOpen(true) : undefined}
            pendingCount={remoteOwner && signedIn ? pendingCount : 0}
          />
        </header>

        <div className="flex items-center justify-between gap-2 px-4 pt-1">
          <p className="flex items-center gap-2 text-sm font-semibold text-night" aria-live="polite">
            <span className="rounded-full bg-white px-3 py-1 shadow-sm">
              <span className="sr-only">{t("view.housesSr")} </span>
              {village.houses.length}/{village.capacity}
            </span>
            {canUpgrade(village) && (
              <button
                type="button"
                onClick={() => setUpgradeOpen(true)}
                aria-label={t("common.expand")}
                data-testid="expand-plus"
                className="-ml-1 grid h-8 w-8 place-items-center rounded-full bg-white text-lg font-bold leading-none text-night shadow-sm"
              >
                <span aria-hidden>+</span>
              </button>
            )}
            {isPrivate && (
              <span className="rounded-full bg-white px-2 py-1 text-xs shadow-sm" role="img" aria-label={t("private.badge")}>
                🔒
              </span>
            )}
            <span className="font-normal text-night/70">
              {full ? t("view.complete") : village.houses.length === 0 ? t("view.lightFirst") : t("view.remaining", { count: remainingHouses(village) })}
            </span>
          </p>
          <div className="flex items-center gap-1.5">
            {canEditLook && !look && (
              <button type="button" onClick={startEditLook} className="min-h-9 rounded-full bg-white px-3 text-xs font-semibold text-night shadow-sm">
                {t("view.decorate")}
              </button>
            )}
            {simulated && <SimulatedBadge />}
          </div>
        </div>

        {news && (
          <div role="status" data-testid="village-news" className="sv-fade-in mx-3 mt-2 flex items-start gap-2 rounded-2xl bg-white px-3 py-2 text-sm text-night shadow-sm">
            <span aria-hidden className="pt-0.5">✨</span>
            <p className="min-w-0 flex-1">
              <span className="font-bold">{t("news.since")}</span>
              {newsParts(news, state.blocked, t).map((part) => (
                <span key={part} className="block">
                  {part}
                </span>
              ))}
            </p>
            <button
              type="button"
              aria-label={t("common.close")}
              onClick={() => (clearTimeout(newsTimer.current), setNews(null))}
              className="-my-1 -mr-1 grid h-9 w-9 shrink-0 place-items-center rounded-full text-night/60 hover:bg-night/5"
            >
              ✕
            </button>
          </div>
        )}

        <main className="flex flex-1 flex-col gap-1 px-1">
          <div className="relative flex min-h-[360px] flex-1 flex-col">
          <VillageMap
            village={village}
            coachSlot={coachSlot}
            myHouseId={myHouseId}
            blocked={state.blocked}
            igniteSlot={igniteSlot}
            freshIds={news?.houses.map((h) => h.id)}
            onSelectSlot={openSlot}
            onSelectDistrict={(d) => setUpgradeOpen(true, d)}
            onSelectSnowman={village.locked ? undefined : () => setSnowmanOpen(true)}
            snowmanRollKey={snowmanRollKey}
            knockRef={knockRef}
            events
            edit={
              look
                ? {
                    pathStyle: look.pathStyle,
                    decor: look.decor,
                    items: look.items,
                    selected: look.selected,
                    onMove: moveLook,
                    onSelect: (id) => setLook((l) => (l ? { ...l, selected: id } : l)),
                    onRemove: removeItem,
                  }
                : undefined
            }
            fill
            className="min-h-[360px] flex-1 rounded-3xl"
          />
          {/* Opening a house: the ring is on the map; the line sits at the top (the bottom has the map buttons). */}
          {coach === "frame" && coachSlot !== null && (
            <CoachBubble text={t("coach.frame")} onSkip={coachSkipAll} className="absolute inset-x-2 top-2 z-10" />
          )}
          </div>
          {milestone && (
            <p className="mx-4 mb-1 rounded-xl bg-glow/25 px-3 py-1.5 text-center text-xs font-semibold text-night" data-testid="milestone">
              {t("view.milestone", { count: milestone.remaining, label: t(milestone.label) })}
            </p>
          )}
          {refreshFailed && (
            <p role="status" className="mx-4 mt-2 rounded-xl bg-[#F8E6DD] px-3 py-2 text-xs text-night">
              {t("view.unstable")}
            </p>
          )}
          {state.persistWarning && simulated && (
            <p role="alert" className="mx-4 mt-2 rounded-xl bg-[#F8E6DD] px-3 py-2 text-xs text-night">
              {state.persistWarning}
            </p>
          )}
          {(village.isSample || (myHouse && !isOwner)) && !look && (
            <Link
              href="/create"
              data-testid="own-village-cta"
              className="mx-4 mt-2 flex min-h-11 items-center justify-center rounded-2xl border border-night/15 bg-white/80 px-3 text-sm font-semibold text-night"
            >
              {village.isSample ? t("landing.cta") : t("share.newVillage")}
            </Link>
          )}
        </main>

        {look ? (
          <LookEditor
            pathStyle={look.pathStyle}
            moved={Object.keys(look.decor).length + look.items.length}
            items={look.items.length}
            selectedItem={look.selected && look.items[itemIndex(look.selected)] ? look.items[itemIndex(look.selected)].k : null}
            saving={savingLook}
            onPathStyle={(ps) => setLook({ ...look, pathStyle: ps })}
            onAddItem={addItem}
            onRemoveItem={() => look.selected && removeItem(look.selected)}
            onResetDecor={() => setLook({ ...look, decor: {}, items: [], selected: null })}
            onCancel={() => setLook(null)}
            onSave={saveLook}
          />
        ) : (
        <nav
          aria-label={t("view.actions")}
          className="sticky bottom-0 grid grid-cols-2 gap-2 bg-gradient-to-t from-sky via-sky to-sky/0 px-4 pt-4 pb-[max(1rem,env(safe-area-inset-bottom))]"
        >
          {/* A button below to tap next: the line sits right above it, the arrow on that button. */}
          {(coach === "claim" || coach === "invite") && (
            <CoachBubble
              text={t(coach === "claim" ? "coach.claim" : "coach.invite")}
              arrow="down"
              arrowAt={coach === "claim" ? 0.25 : 0.75}
              onSkip={coachSkipAll}
              className="col-span-2 -mb-1"
            />
          )}
          {full ? (
            <>
              {!isPrivate && (
                <button type="button" onClick={() => setShareOpen(true)} className="min-h-12 rounded-2xl bg-night font-bold text-ivory">
                  {t("view.makeShareCard")}
                </button>
              )}
              {upgradable ? (
                <button
                  type="button"
                  onClick={() => setUpgradeOpen(true)}
                  className={`min-h-12 rounded-2xl bg-glow font-bold text-night shadow-sm ${isPrivate ? "col-span-2" : ""}`}
                >
                  {t("common.expand")}
                </button>
              ) : (
                <Link href="/create" className={`flex min-h-12 items-center justify-center rounded-2xl bg-white font-semibold text-night ${isPrivate ? "col-span-2" : ""}`}>
                  {t("common.createVillage")}
                </Link>
              )}
            </>
          ) : (
            <>
              {myHouse ? (
                <button
                  type="button"
                  onClick={() => openFrame(myHouse.id)}
                  className="min-h-12 rounded-2xl bg-white font-semibold text-night shadow-sm"
                >
                  {t("view.myHouse")}
                </button>
              ) : (
                <button
                  type="button"
                  onClick={() => (free.length > 0 ? openSlot(free[0]) : notify(t("view.noEmptyHouse")))}
                  data-testid="claim-button"
                  className={`min-h-12 rounded-2xl bg-night font-bold text-ivory shadow-sm ${coach === "claim" ? "sv-coach-ring" : ""}`}
                >
                  {t("common.claim")}
                </button>
              )}
              <button
                type="button"
                onClick={openInvite}
                data-testid="invite-button"
                className={`min-h-12 rounded-2xl font-bold shadow-sm ${myHouse ? "bg-night text-ivory" : "bg-white text-night"} ${coach === "invite" ? "sv-coach-ring" : ""}`}
              >
                {t("view.invite")}
              </button>
            </>
          )}
        </nav>
        )}
      </div>

      <div
        role="status"
        aria-live="polite"
        className={`pointer-events-none fixed inset-x-0 bottom-24 z-40 flex justify-center px-4 transition-opacity motion-reduce:transition-none ${
          toast ? "opacity-100" : "opacity-0"
        }`}
      >
        {toast && <p className="max-w-[440px] rounded-2xl bg-night/90 px-4 py-2 text-center text-sm text-ivory shadow-lg">{toast}</p>}
      </div>

      <ClaimHouseSheet
        village={village}
        slot={claimSlot}
        intro={claimIntro ? t("view.newIntro") : activeSeat && claimSlot === activeSeat.slot ? t("seat.welcome", { name: activeSeat.name }) : undefined}
        seat={activeSeat}
        onClose={() => setClaimSlot(null)}
        onClaimed={onClaimed}
        onChangeSlot={setClaimSlot}
      />
      <PhotoFrameSheet
        villageId={villageId}
        house={frameHouse}
        isMine={Boolean(frameHouse && frameHouse.id === myHouseId)}
        isVillageOwner={isOwner}
        onClose={() => setFrameHouseId(null)}
        onKnock={(h) => {
          setFrameHouseId(null);
          // After the sheet slides away, so the knock is seen on the map.
          window.setTimeout(() => knockRef.current?.(h.slot), 260);
        }}
        onRemove={async (h) => {
          const result = await store.removeHouse(villageId, h.id);
          if (!result.ok) return result.message;
          setFrameHouseId(null);
          notify(t("view.houseRemoved", { name: h.nickname }));
          return null;
        }}
      />
      <SnowmanSheet
        village={village}
        open={snowmanOpen}
        myHouseId={myHouseId}
        blocked={state.blocked}
        onClose={() => setSnowmanOpen(false)}
        onRoll={async () => {
          const r = await store.rollSnowman(villageId);
          if (!r.ok) return r.message;
          if (!r.already) setSnowmanRollKey((k) => k + 1);
          return null;
        }}
      />
      <MembersSheet villageId={villageId} open={membersOpen} onClose={() => setMembersOpen(false)} />
      <SignInSheet
        open={signInOpen}
        onClose={() => setSignInOpen(false)}
        onSignedIn={() => {
          // Signed in from the private switch: finish what the owner asked for.
          if (store.getState().ownedVillages.includes(villageId)) void togglePrivate();
        }}
      />
      <InviteSheet village={village} open={inviteOpen} onClose={() => setInviteOpen(false)} canKeepSeats={remoteOwner && !isPrivate} />
      <ShareSheet village={village} open={shareOpen} onClose={() => setShareOpen(false)} />
      <UpgradeSheet
        village={village}
        open={upgradeOpen}
        district={upgradeDistrict}
        simulated={simulated}
        onClose={() => setUpgradeOpen(false)}
        onSimulatedUpgrade={(d) => {
          const r = store.upgradeVillage(villageId, d);
          setUpgradeOpen(false);
          notify(r.ok ? t("view.simUpgraded", { district: districtName(d, t.locale) }) : r.message);
        }}
      />
      <BottomSheet
        open={deleteOpen}
        onClose={() => {
          setDeleteOpen(false);
          setDeleteError(null);
        }}
        title={t("view.deleteTitle")}
        footer={
          <button
            type="button"
            disabled={deleting}
            onClick={async () => {
              setDeleting(true);
              const result = await store.deleteVillage(villageId);
              setDeleting(false);
              if (!result.ok) {
                setDeleteError(result.message);
                return;
              }
              setDeleteOpen(false);
              router.push("/");
            }}
            className="min-h-12 w-full rounded-2xl bg-[#B5523B] font-bold text-white disabled:opacity-60"
          >
            {deleting ? t("view.deleting") : t("view.deleteConfirm")}
          </button>
        }
      >
        <p className="text-sm leading-relaxed text-night">
          {t("view.deleteBody", { name: village.name, count: village.houses.length })}
        </p>
        {deleteError && (
          <p role="alert" className="mt-2 rounded-xl bg-[#F8E6DD] px-3 py-2 text-sm text-night">
            {deleteError}
          </p>
        )}
      </BottomSheet>
    </>
  );
}

function OverflowMenu({
  onShareCard,
  onSimulateFriend,
  onResetSample,
  onDeleteVillage,
  onUpgrade,
  onEditLook,
  privateOn,
  onTogglePrivate,
  onMembers,
  pendingCount = 0,
}: {
  privateOn?: boolean;
  onTogglePrivate?: () => void;
  onMembers?: () => void;
  pendingCount?: number;
  onShareCard?: () => void;
  onEditLook?: () => void;
  onUpgrade?: () => void;
  onSimulateFriend?: () => void;
  onResetSample?: () => void;
  onDeleteVillage?: () => void;
}) {
  const t = useT();
  const [open, setOpen] = useState(false);
  const wrapRef = useRef<HTMLDivElement>(null);
  const buttonRef = useRef<HTMLButtonElement>(null);
  const menuId = "village-overflow-menu";

  useEffect(() => {
    if (!open) return;
    function onPointer(e: PointerEvent) {
      if (!wrapRef.current?.contains(e.target as Node)) setOpen(false);
    }
    function onKey(e: KeyboardEvent) {
      if (e.key === "Escape") {
        setOpen(false);
        buttonRef.current?.focus();
      }
    }
    document.addEventListener("pointerdown", onPointer);
    document.addEventListener("keydown", onKey);
    return () => {
      document.removeEventListener("pointerdown", onPointer);
      document.removeEventListener("keydown", onKey);
    };
  }, [open]);

  const run = (fn: () => void) => () => {
    setOpen(false);
    fn();
  };
  const item = "flex min-h-11 w-full items-center rounded-lg px-3 text-left text-sm text-night hover:bg-night/5";
  return (
    <div ref={wrapRef} className="relative">
      <button
        ref={buttonRef}
        type="button"
        aria-label={t("menu.label")}
        aria-expanded={open}
        aria-controls={menuId}
        onClick={() => setOpen((o) => !o)}
        className="relative grid h-11 w-11 place-items-center rounded-full text-xl text-night hover:bg-night/5"
      >
        ⋯
        {pendingCount > 0 && (
          <span
            data-testid="menu-badge"
            className="absolute right-1 top-1 grid h-4 min-w-4 place-items-center rounded-full bg-[#B5523B] px-1 text-[10px] font-bold leading-none text-white"
          >
            {pendingCount}
          </span>
        )}
      </button>
      {open && (
        <div id={menuId} className="absolute right-0 z-30 mt-1 w-60 rounded-2xl bg-ivory p-1.5 shadow-xl ring-1 ring-night/10">
          {onShareCard && (
            <button type="button" className={item} onClick={run(onShareCard)}>
              {t("menu.shareCard")}
            </button>
          )}
          {onEditLook && (
            <button type="button" className={item} onClick={run(onEditLook)}>
              {t("menu.editLook")}
            </button>
          )}
          {onTogglePrivate && (
            <button type="button" role="switch" aria-checked={Boolean(privateOn)} className={`${item} justify-between`} onClick={run(onTogglePrivate)}>
              <span>🔒 {t("menu.private")}</span>
              <span aria-hidden className={`relative h-6 w-10 rounded-full transition-colors motion-reduce:transition-none ${privateOn ? "bg-night" : "bg-night/20"}`}>
                <span className={`absolute top-0.5 h-5 w-5 rounded-full bg-white shadow transition-[left] motion-reduce:transition-none ${privateOn ? "left-[18px]" : "left-0.5"}`} />
              </span>
            </button>
          )}
          {onMembers && (
            <button type="button" className={`${item} justify-between`} onClick={run(onMembers)}>
              <span>{t("menu.members")}</span>
              {pendingCount > 0 && (
                <span
                  className="grid h-5 min-w-5 place-items-center rounded-full bg-[#B5523B] px-1.5 text-xs font-bold text-white"
                  aria-label={t("home.pendingSr", { count: pendingCount })}
                >
                  {pendingCount}
                </span>
              )}
            </button>
          )}
          {onUpgrade && (
            <button type="button" className={item} onClick={run(onUpgrade)}>
              {t("common.expand")}
            </button>
          )}
          {onSimulateFriend && (
            <button type="button" className={item} onClick={run(onSimulateFriend)}>
              {t("menu.simFriend")}
            </button>
          )}
          {onResetSample && (
            <button type="button" className={item} onClick={run(onResetSample)}>
              {t("menu.resetSample")}
            </button>
          )}
          <Link href="/create" className={item}>
            {t("common.createVillage")}
          </Link>
          {onDeleteVillage && (
            <button type="button" className={`${item} text-[#B5523B]`} onClick={run(onDeleteVillage)}>
              {t("menu.delete")}
            </button>
          )}
        </div>
      )}
    </div>
  );
}

/** Owner's look editor (replaces the bottom actions while editing): path style, reset, cancel / save. */
function LookEditor({
  pathStyle,
  moved,
  items,
  selectedItem,
  saving,
  onPathStyle,
  onAddItem,
  onRemoveItem,
  onResetDecor,
  onCancel,
  onSave,
}: {
  pathStyle: PathStyle;
  /** Moved decorations + placed items (enables the reset). */
  moved: number;
  /** Placed items. */
  items: number;
  /** Kind of the selected item, if any. */
  selectedItem: ItemKind | null;
  saving: boolean;
  onPathStyle: (ps: PathStyle) => void;
  onAddItem: (k: ItemKind) => void;
  onRemoveItem: () => void;
  onResetDecor: () => void;
  onCancel: () => void;
  onSave: () => void;
}) {
  const full = items >= ITEM_MAX;
  const t = useT();
  return (
    <section
      aria-label={t("look.title")}
      data-testid="look-editor"
      className="sticky bottom-0 flex flex-col gap-2 bg-gradient-to-t from-sky via-sky to-sky/0 px-4 pt-4 pb-[max(1rem,env(safe-area-inset-bottom))]"
    >
      <div className="flex items-center justify-between">
        <h2 className="text-sm font-bold text-night">{t("look.pathStyle")}</h2>
        <button type="button" onClick={onResetDecor} disabled={moved === 0} className="min-h-9 rounded-full px-2 text-xs font-semibold text-night/70 underline disabled:opacity-40">
          {t("look.resetDecor")}
        </button>
      </div>
      <div role="radiogroup" aria-label={t("look.pathStyle")} className="grid grid-cols-4 gap-1.5">
        {PATH_STYLES.map((ps) => (
          <button
            key={ps}
            type="button"
            role="radio"
            aria-checked={pathStyle === ps}
            onClick={() => onPathStyle(ps)}
            className={`min-h-11 rounded-xl text-sm font-semibold shadow-sm ${pathStyle === ps ? "bg-night text-ivory" : "bg-white text-night"}`}
          >
            {t(`path.${ps}`)}
          </button>
        ))}
      </div>
      <div className="flex items-center justify-between">
        <h2 className="text-sm font-bold text-night">
          {t("look.items")} <span className="font-semibold text-night/60">{items}/{ITEM_MAX}</span>
        </h2>
        {selectedItem && (
          <button
            type="button"
            onClick={onRemoveItem}
            aria-label={t("map.removeItem", { name: t(`item.${selectedItem}`) })}
            data-testid="item-remove"
            className="min-h-9 rounded-full bg-white px-3 text-xs font-semibold text-[#C2412C] shadow-sm"
          >
            {t("look.removeItem")}
          </button>
        )}
      </div>
      <ul aria-label={t("look.items")} data-testid="item-palette" className="-mx-4 flex gap-1.5 overflow-x-auto px-4 pb-1">
        {ITEM_KINDS.map((k) => (
          <li key={k} className="shrink-0">
            <button
              type="button"
              onClick={() => onAddItem(k)}
              disabled={full}
              data-item-kind={k}
              className="flex min-h-11 w-[4.5rem] flex-col items-center gap-0.5 rounded-xl bg-white px-1 py-1.5 text-[11px] font-semibold leading-tight text-night shadow-sm disabled:opacity-40"
            >
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img src={SPRITES[ITEM_ART[k].sprite].src} alt="" aria-hidden className="h-9 w-9 object-contain" />
              <span className="text-center">{t(`item.${k}`)}</span>
            </button>
          </li>
        ))}
      </ul>
      {full && (
        <p role="status" className="text-center text-xs font-semibold text-night/80">
          {t("look.itemsFull", { max: ITEM_MAX })}
        </p>
      )}
      <p className="text-center text-xs text-night/70">{t("look.hint")}</p>
      <div className="grid grid-cols-2 gap-2">
        <button type="button" onClick={onCancel} disabled={saving} className="min-h-12 rounded-2xl bg-white font-semibold text-night shadow-sm">
          {t("common.cancel")}
        </button>
        <button type="button" onClick={onSave} disabled={saving} className="min-h-12 rounded-2xl bg-night font-bold text-ivory shadow-sm disabled:opacity-60">
          {saving ? t("common.saving") : t("common.save")}
        </button>
      </div>
    </section>
  );
}

function VillageSkeleton() {
  const t = useT();
  return (
    <main
      aria-busy="true"
      aria-label={t("view.loading")}
      className="mx-auto flex min-h-dvh w-full max-w-[480px] flex-col gap-3 px-4 pt-4"
    >
      <div className="mx-auto h-6 w-40 animate-pulse rounded-full bg-white/80 motion-reduce:animate-none" />
      <div className="h-6 w-24 animate-pulse rounded-full bg-white/80 motion-reduce:animate-none" />
      <div className="aspect-square w-full animate-pulse rounded-3xl bg-white/70 motion-reduce:animate-none" />
      <span className="sr-only">{t("view.loadingSr")}</span>
    </main>
  );
}
