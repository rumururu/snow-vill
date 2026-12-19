"use client";

import Link from "next/link";
import { useT } from "@/lib/i18n/I18nProvider";
import { coachDone, coachSkipAll, useCoachDone } from "@/lib/coach";
import { CoachBubble } from "@/components/ui/CoachBubble";
import { myVillageList } from "@/store/villageStore";
import { useVillageState } from "@/store/VillageStoreProvider";
import { AccountButton } from "@/components/account/AccountButton";
import { LandingHero } from "@/components/landing/LandingHero";
import { MyVillages } from "@/components/landing/MyVillages";
import { StoreLinks } from "@/components/ui/StoreLinks";
import { remoteConfig } from "@/lib/remote";
import { villagePath } from "@/lib/share";
import { SAMPLE_VILLAGE_ID } from "@/lib/village";

/** S01 — landing (rendered by src/app/page.tsx). Invite links (/v/?id=…) bypass this page. */
export default function LandingPage() {
  const t = useT();
  const online = Boolean(remoteConfig());
  const state = useVillageState();
  const done = useCoachDone();
  // First visit with no village yet: ring the create button.
  const coachCreate = state.hydrated && !done.has("create") && myVillageList(state).length === 0;
  return (
    <main className="mx-auto flex min-h-dvh w-full max-w-[480px] flex-col px-5 pt-[max(1.25rem,env(safe-area-inset-top))] pb-[max(1.25rem,env(safe-area-inset-bottom))]">
      <header className="flex items-center gap-2">
        <span aria-hidden className="text-2xl">❄️</span>
        <span className="text-lg font-extrabold tracking-tight text-night">Snow Village</span>
        {online ? (
          <span className="ml-auto" />
        ) : (
          <span className="ml-auto rounded-full border border-dashed border-night/40 px-2.5 py-1 text-[11px] font-semibold text-night/70">
            {t("landing.simulation")}
          </span>
        )}
        <AccountButton />
      </header>

      <section className="mt-6" aria-labelledby="hero-title">
        <h1 id="hero-title" className="text-[28px] font-extrabold leading-tight text-night min-[400px]:text-[32px]">
          {t("landing.titleLine1")}
          <br />
          {t("landing.titleLine2")}
        </h1>
      </section>

      <LandingHero />

      <ol className="mt-4 grid grid-cols-3 gap-2 text-center text-[13px] leading-snug text-night/80" data-testid="how-it-works">
        {(["landing.step1", "landing.step2", "landing.step3"] as const).map((k, i) => (
          <li key={k} className="rounded-xl bg-white/60 px-2 py-2.5">
            <span className="mb-1 block text-xs font-bold text-sage">{i + 1}</span>
            {t(k)}
          </li>
        ))}
      </ol>

      <div className="mt-6 space-y-3">
        {coachCreate && <CoachBubble text={t("coach.create")} arrow="down" arrowAt={0.5} onSkip={coachSkipAll} className="-mb-1" />}
        <Link
          href="/create"
          onClick={() => coachDone("create")}
          data-testid="landing-create"
          className={`flex min-h-14 items-center justify-center rounded-2xl bg-night text-lg font-bold text-ivory shadow-md ${coachCreate ? "sv-coach-ring" : ""}`}
        >
          {t("landing.cta")}
        </Link>
        <p className="text-center text-sm text-night/70">{t("landing.noSignup")}</p>
        <Link
          href={villagePath(SAMPLE_VILLAGE_ID)}
          className="flex min-h-12 items-center justify-center rounded-2xl bg-white/80 text-base font-semibold text-night"
        >
          {t("common.browseSample")}
        </Link>
      </div>

      <MyVillages />

      {online && (
        <section className="mt-7 text-center" aria-labelledby="also-app">
          <p id="also-app" className="mb-2 text-sm font-semibold text-night/70">
            {t("landing.alsoApp")}
          </p>
          <StoreLinks />
        </section>
      )}

      <div className="mt-6">
        <p className="text-center text-[11px] leading-relaxed text-night/55">
          <Link href="/privacy/" className="underline underline-offset-2">
            {t("common.privacy")}
          </Link>
          {!online && ` · ${t("landing.footerOffline")}`}
        </p>
      </div>
    </main>
  );
}
