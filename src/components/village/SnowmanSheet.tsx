"use client";

import { useState } from "react";
import { SnowmanArt } from "@/components/scene/VillageMapArt";
import { BottomSheet } from "@/components/ui/BottomSheet";
import { useT } from "@/lib/i18n/I18nProvider";
import { SNOWMAN_DONE, snowmanStage, type Village } from "@/lib/village";

interface Props {
  village: Village;
  open: boolean;
  myHouseId: string | null;
  /** Houses blocked in this browser: left out of "rolled today". */
  blocked: string[];
  onClose: () => void;
  /** Resolves to an error message, or null when rolled (or already rolled today). */
  onRoll: () => Promise<string | null>;
}

/** The village snowman everyone builds together: its stage, who rolled today, and one roll a day per resident. */
export function SnowmanSheet({ village, open, myHouseId, blocked, onClose, onRoll }: Props) {
  const t = useT();
  const [rolling, setRolling] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const snowman = village.snowman ?? { rolls: 0, today: [] };
  const stage = snowmanStage(snowman.rolls);
  const hasHouse = Boolean(myHouseId && village.houses.some((h) => h.id === myHouseId));
  const rolledToday = Boolean(myHouseId && snowman.today.some((x) => x.house === myHouseId));
  const names = snowman.today.filter((x) => !blocked.includes(x.house)).map((x) => x.name);

  const roll = async () => {
    setRolling(true);
    setError(null);
    const message = await onRoll();
    setRolling(false);
    if (message) setError(message);
  };

  return (
    <BottomSheet
      open={open}
      onClose={() => {
        setError(null);
        onClose();
      }}
      title={t("snowman.title")}
      footer={
        <button
          type="button"
          data-testid="snowman-roll"
          disabled={!hasHouse || rolledToday || rolling}
          onClick={roll}
          className="min-h-12 w-full rounded-2xl bg-night font-bold text-ivory disabled:bg-night/15 disabled:text-night/60"
        >
          {!hasHouse ? t("snowman.needHouse") : rolledToday ? t("snowman.rolled") : `⛄ ${t("snowman.roll")}`}
        </button>
      }
    >
      <div className="grid place-items-center rounded-2xl bg-[#DDE3F5] py-3">
        <svg viewBox={stage <= 1 ? "-45 -60 90 70" : stage >= 3 ? "-70 -150 140 160" : "-60 -125 120 135"} className="h-36 w-36" aria-hidden data-testid="snowman-preview">
          <SnowmanArt stage={stage} />
        </svg>
      </div>
      <p className="mt-3 text-center text-base font-semibold text-night" data-testid="snowman-progress">
        {stage >= 5 ? t("snowman.done", { count: snowman.rolls }) : t("snowman.progress", { count: snowman.rolls, left: SNOWMAN_DONE - snowman.rolls })}
      </p>
      <p className="mt-1 text-center text-sm text-night/70" data-testid="snowman-today">
        {names.length > 0 ? t("snowman.today", { names: names.join(", ") }) : t("snowman.nobodyToday")}
      </p>
      <p className="mt-3 text-sm leading-relaxed text-night/70">{t("snowman.lead")}</p>
      {error && (
        <p role="alert" className="mt-2 rounded-xl bg-[#F8E6DD] px-3 py-2 text-sm text-night">
          {error}
        </p>
      )}
    </BottomSheet>
  );
}
