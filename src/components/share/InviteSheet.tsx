"use client";

import { useRef, useState, useSyncExternalStore } from "react";
import { BottomSheet } from "@/components/ui/BottomSheet";
import { daysSince } from "@/lib/neighbors";
import { copyText, inviteUrl, seatUrl, shareOrCopy } from "@/lib/share";
import { claimableSlots, NICKNAME_MAX, remainingHouses, type Village } from "@/lib/village";
import { snowLevel, WEATHER_KEY, type SnowLevel } from "@/lib/weather";
import { useVillageStore } from "@/store/VillageStoreProvider";
import { useT } from "@/lib/i18n/I18nProvider";

const noopSubscribe = () => () => {};

/** `canKeepSeats`: the owner of a public server village may keep lots for named friends (personal links). */
export function InviteSheet({ village, open, onClose, canKeepSeats = false }: { village: Village; open: boolean; onClose: () => void; canKeepSeats?: boolean }) {
  const t = useT();
  const inputRef = useRef<HTMLInputElement>(null);
  const simulated = useVillageStore().isLocal(village.id);
  const [status, setStatus] = useState<string | null>(null);
  const origin = useSyncExternalStore(noopSubscribe, () => window.location.origin, () => "");
  const canNativeShare = useSyncExternalStore(
    noopSubscribe,
    () => typeof navigator.share === "function",
    () => false,
  );
  const weather = t(WEATHER_KEY[useSyncExternalStore(noopSubscribe, () => snowLevel(new Date()), () => 1 as SnowLevel)]);
  const url = origin ? inviteUrl(origin, village.id) : "";
  const left = remainingHouses(village);

  async function copy() {
    if (await copyText(url)) setStatus(t("invite.copied"));
    else {
      inputRef.current?.select();
      setStatus(t("invite.copyManual"));
    }
  }

  async function share() {
    const outcome = await shareOrCopy({
      title: `${village.name} — Snow Village`,
      text: `${weather}\n${t("invite.shareText")}`,
      url: inviteUrl(origin, village.id, "share"),
    });
    if (outcome === "copied") setStatus(t("invite.shareCopied"));
    else if (outcome === "failed") setStatus(t("common.shareFailed"));
    else setStatus(null);
  }

  return (
    <BottomSheet
      open={open}
      onClose={() => {
        setStatus(null);
        onClose();
      }}
      title={t("invite.title")}
    >
      <p className="mb-2 rounded-xl bg-night px-3 py-2 text-sm font-semibold text-ivory" data-testid="weather-line">
        {weather}
      </p>
      <p className="text-base text-night">
        {t("invite.lead")}{" "}
        <span className="text-night/70">{left > 0 ? t("invite.left", { count: left }) : t("invite.allTaken")}</span>
      </p>
      <label htmlFor="invite-url" className="mt-4 block text-sm font-semibold text-night">
        {t("invite.link")}
      </label>
      <div className="mt-1 flex gap-2">
        <input
          ref={inputRef}
          id="invite-url"
          readOnly
          value={url}
          onFocus={(e) => e.currentTarget.select()}
          className="min-h-12 min-w-0 flex-1 rounded-xl border border-night/20 bg-white px-3 text-sm text-night"
        />
        <button type="button" onClick={copy} className="min-h-12 shrink-0 rounded-xl bg-night px-4 font-bold text-ivory">
          {t("invite.copy")}
        </button>
      </div>
      {canNativeShare && (
        <button
          type="button"
          onClick={share}
          className="mt-2 min-h-12 w-full rounded-xl border border-night/20 bg-white font-semibold text-night"
        >
          {t("invite.shareOther")}
        </button>
      )}
      {status && (
        <p role="status" className="mt-2 text-sm font-medium text-night">
          {status}
        </p>
      )}
      {canKeepSeats && !simulated && <KeepSeats village={village} origin={origin} />}
      {simulated ? (
        <p className="mt-4 rounded-xl border border-dashed border-night/25 px-3 py-2 text-xs leading-relaxed text-night/70">
          {t("invite.simNote")}
        </p>
      ) : (
        <p className="mt-4 rounded-xl bg-sky px-3 py-2 text-xs leading-relaxed text-night/75">
          {t("invite.publicNote")}
        </p>
      )}
    </BottomSheet>
  );
}

/** Owner: keep an empty lot for a named friend and hand out that friend's own link. */
function KeepSeats({ village, origin }: { village: Village; origin: string }) {
  const t = useT();
  const store = useVillageStore();
  const [name, setName] = useState("");
  const [busy, setBusy] = useState(false);
  const [status, setStatus] = useState<{ text: string; url?: string } | null>(null);
  const seats = village.seats ?? [];

  async function hand(slot: number, who: string) {
    setBusy(true);
    const r = await store.setSeat(village.id, slot, who);
    setBusy(false);
    if (!r.ok) {
      setStatus({ text: r.message });
      return false;
    }
    const link = seatUrl(origin, village.id, r.code);
    // The message and the link together, ready to paste into a chat.
    if (await copyText(`${t("seat.shareText", { name: who })}\n${link}`)) setStatus({ text: t("seat.copied", { name: who }) });
    else setStatus({ text: t("seat.copyManual", { name: who }), url: link });
    return true;
  }

  async function keep() {
    const who = name.trim();
    if (!who) return;
    const slot = claimableSlots(village)[0];
    if (slot === undefined) {
      setStatus({ text: t("seat.noFree") });
      return;
    }
    if (await hand(slot, who)) setName("");
  }

  async function release(slot: number) {
    setBusy(true);
    const r = await store.clearSeat(village.id, slot);
    setBusy(false);
    setStatus(r.ok ? null : { text: r.message });
  }

  return (
    <section className="mt-5 rounded-2xl bg-white/70 p-3" aria-labelledby="keep-seats-title" data-testid="keep-seats">
      <h3 id="keep-seats-title" className="text-sm font-bold text-night">
        🔖 {t("seat.title")}
      </h3>
      <p className="mt-1 text-xs leading-relaxed text-night/70">{t("seat.lead")}</p>
      <form
        className="mt-2 flex gap-2"
        onSubmit={(e) => {
          e.preventDefault();
          void keep();
        }}
      >
        <label htmlFor="seat-name" className="sr-only">
          {t("seat.name")}
        </label>
        <input
          id="seat-name"
          value={name}
          maxLength={NICKNAME_MAX}
          onChange={(e) => setName(e.target.value)}
          placeholder={t("seat.namePlaceholder")}
          className="min-h-11 min-w-0 flex-1 rounded-xl border border-night/20 bg-white px-3 text-sm text-night"
        />
        <button type="submit" disabled={busy || !name.trim()} className="min-h-11 shrink-0 rounded-xl bg-glow px-3 text-sm font-bold text-night disabled:opacity-50">
          {t("seat.reserve")}
        </button>
      </form>
      {seats.length > 0 && (
        <ul className="mt-2 space-y-1.5">
          {seats.map((st) => {
            // How long the friend has not come: "오늘 맡아 뒀어요" / "아직 안 왔어요 · 기다린 지 3일" (then "다시 보내기").
            const days = st.since ? daysSince(st.since, new Date()) : null;
            return (
              <li key={st.slot} className="flex items-center gap-2 rounded-xl bg-sky px-3 py-1.5 text-sm text-night" data-seat-row={st.slot}>
                <span className="min-w-0 flex-1">
                  <span className="block truncate font-semibold">{t("seat.chip", { name: st.name })}</span>
                  {days !== null && (
                    <span className="block truncate text-xs text-night/70" data-testid="seat-waiting">
                      {days === 0 ? t("seat.waitingToday") : t("seat.waiting", { count: days })}
                    </span>
                  )}
                </span>
                <button type="button" disabled={busy} onClick={() => void hand(st.slot, st.name)} className="min-h-9 shrink-0 rounded-lg bg-night px-2.5 text-xs font-bold text-ivory">
                  {days !== null && days > 0 ? t("seat.resend") : t("seat.copyLink")}
                </button>
                <button type="button" disabled={busy} onClick={() => void release(st.slot)} className="min-h-9 rounded-lg px-2 text-xs font-semibold text-night/70 underline">
                  {t("seat.release")}
                </button>
              </li>
            );
          })}
        </ul>
      )}
      {status && (
        <div role="status" className="mt-2 text-xs font-medium text-night">
          <p>{status.text}</p>
          {status.url && <input readOnly value={status.url} onFocus={(e) => e.currentTarget.select()} className="mt-1 min-h-10 w-full rounded-lg border border-night/20 bg-white px-2" />}
        </div>
      )}
    </section>
  );
}
