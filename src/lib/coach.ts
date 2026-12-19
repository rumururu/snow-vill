"use client";

import { useSyncExternalStore } from "react";
import type { Village } from "./village";

/**
 * First-visit guide: each step rings the one thing to tap next on the real screen.
 * A step ends when the person does that thing; "skip" ends them all. Kept in this browser (localStorage).
 * Same steps and order as the app (mobile/lib/state/coach.dart).
 */
export const COACH_STEPS = ["create", "claim", "invite", "frame"] as const;
export type CoachStep = (typeof COACH_STEPS)[number];

export const COACH_KEY = "snow-village:coach:v1";

type Store = Pick<Storage, "getItem" | "setItem">;

function storage(): Store | null {
  try {
    return typeof window === "undefined" ? null : window.localStorage;
  } catch {
    return null;
  }
}

function read(s: Store | null): string[] | null {
  try {
    const raw = s?.getItem(COACH_KEY);
    if (raw == null) return null;
    const list = JSON.parse(raw) as unknown;
    return Array.isArray(list) ? list.filter((x): x is string => typeof x === "string") : [];
  } catch {
    return null;
  }
}

// Without storage (private mode) the guide still works for this page, in memory.
let memory: string[] = [];
let snapshot = "";
const listeners = new Set<() => void>();

function save(list: string[], s: Store | null = storage()) {
  memory = list;
  try {
    s?.setItem(COACH_KEY, JSON.stringify(list));
  } catch {
    /* storage full or blocked: memory only */
  }
  listeners.forEach((l) => l());
}

/**
 * Once, when the browser's saved villages are restored: someone who used the site before the guide existed is
 * not a first visitor, so the guide starts finished. A first visitor gets an empty list now, so villages they open
 * later do not make them look like an old user.
 */
export function settleCoach(hasHistory: boolean, s: Store | null = storage()) {
  const saved = read(s);
  if (saved) {
    memory = saved;
    return;
  }
  save(hasHistory ? [...COACH_STEPS] : [], s);
}

function current(): string[] {
  return read(storage()) ?? memory;
}

export function coachDone(step: CoachStep) {
  const list = current();
  if (!list.includes(step)) save([...list, step]);
}

export function coachSkipAll() {
  save([...COACH_STEPS]);
}

function getSnapshot(): string {
  const next = [...current()].sort().join(",");
  if (next !== snapshot) snapshot = next;
  return snapshot;
}

// The server render (and the first client render) shows no guide: every step counts as done.
const SERVER_SNAPSHOT = [...COACH_STEPS].sort().join(",");

/** Steps already done (or skipped) in this browser. */
export function useCoachDone(): Set<CoachStep> {
  const s = useSyncExternalStore(
    (l) => (listeners.add(l), () => listeners.delete(l)),
    getSnapshot,
    () => SERVER_SNAPSHOT,
  );
  return new Set(s.split(",").filter(Boolean) as CoachStep[]);
}

/**
 * The guide step for a village, or null: build my house first, then invite, then open a house.
 * A step that cannot be done here (no free lot, no house yet) is passed over, not marked done.
 */
export function coachStepFor(
  village: Village,
  {
    hasHouse,
    canClaim,
    canInvite = true,
    done,
  }: { hasHouse: boolean; canClaim: boolean; /** The invite button is on screen (the web hides it in a full village). */ canInvite?: boolean; done: Set<CoachStep> },
): CoachStep | null {
  if (village.locked) return null;
  if (!hasHouse && canClaim && !done.has("claim")) return "claim";
  if (hasHouse && canInvite && !done.has("invite")) return "invite";
  if (village.houses.length > 0 && !done.has("frame")) return "frame";
  return null;
}

/** The house the frame step rings: a neighbor's if there is one (their photo is the point), else my own. */
export function coachHouseSlot(village: Village, myHouseId: string | null, blocked: string[] | undefined): number | null {
  const shown = village.houses.filter((h) => !blocked?.includes(h.id));
  return (shown.find((h) => h.id !== myHouseId) ?? shown[0])?.slot ?? null;
}
