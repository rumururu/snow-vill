"use client";

import { createContext, useContext, useState, useSyncExternalStore, type ReactNode } from "react";
import { createAuth } from "@/lib/auth";
import { settleCoach } from "@/lib/coach";
import { createRemoteApi, remoteConfig } from "@/lib/remote";
import { createVillageStore, SERVER_STATE, type VillageState, type VillageStore } from "./villageStore";

const StoreContext = createContext<VillageStore | null>(null);

function browserStorage(kind: "sessionStorage" | "localStorage"): Storage | null {
  try {
    return typeof window === "undefined" ? null : window[kind];
  } catch {
    return null;
  }
}

function createBrowserStore(): VillageStore {
  const config = remoteConfig();
  const local = browserStorage("localStorage");
  const auth = config && typeof window !== "undefined" ? createAuth(config, { storage: local }) : null;
  const store = createVillageStore({
    storage: browserStorage("sessionStorage"),
    identityStorage: local,
    remote: config ? createRemoteApi(config, undefined, auth ? () => auth.accessToken() : undefined) : null,
    auth,
  });
  // First-visit guide: villages already remembered here mean someone who used the site before the guide.
  if (typeof window !== "undefined") {
    const s = store.getState();
    settleCoach(s.ownedVillages.length > 0 || Object.keys(s.myHouses).length > 0, local);
  }
  return store;
}

export function VillageStoreProvider({ children, store }: { children: ReactNode; store?: VillageStore }) {
  const [value] = useState(() => store ?? createBrowserStore());
  return <StoreContext.Provider value={value}>{children}</StoreContext.Provider>;
}

export function useVillageStore(): VillageStore {
  const store = useContext(StoreContext);
  if (!store) throw new Error("useVillageStore must be used inside VillageStoreProvider");
  return store;
}

export function useVillageState(): VillageState {
  const store = useVillageStore();
  return useSyncExternalStore(store.subscribe, store.getState, () => SERVER_STATE);
}
