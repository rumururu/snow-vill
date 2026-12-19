"use client";

import { useT } from "@/lib/i18n/I18nProvider";

/**
 * One short line saying what to tap next, with "skip" for people who want to look around on their own.
 * `arrow` points at the ringed button below the bubble; omitted = no arrow (the ring alone shows the spot).
 */
export function CoachBubble({
  text,
  onSkip,
  arrow,
  arrowAt = 0.25,
  className = "",
}: {
  text: string;
  onSkip: () => void;
  arrow?: "down";
  /** Where the arrow sits across the bubble: 0 = left edge, 1 = right edge. */
  arrowAt?: number;
  className?: string;
}) {
  const t = useT();
  return (
    <div className={`sv-fade-in ${className}`} data-testid="coach-bubble">
      <div className="flex items-center gap-1 rounded-2xl bg-night py-1.5 pr-1 pl-3.5 shadow-lg">
        <p role="status" className="min-w-0 flex-1 text-[15px] font-bold leading-snug text-ivory">
          {text}
        </p>
        <button
          type="button"
          onClick={onSkip}
          data-testid="coach-skip"
          className="min-h-11 shrink-0 rounded-xl px-2.5 text-sm text-ivory/80 hover:bg-white/10"
        >
          {t("coach.skip")}
        </button>
      </div>
      {arrow && (
        <div className="relative h-2.5" aria-hidden>
          <span
            className="absolute top-0 h-0 w-0 -translate-x-1/2 border-x-[10px] border-t-[10px] border-x-transparent border-t-night"
            style={{ left: `${arrowAt * 100}%` }}
          />
        </div>
      )}
    </div>
  );
}
