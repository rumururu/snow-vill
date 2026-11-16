"use client";

import { useEffect } from "react";
import { useVillageStore } from "@/store/VillageStoreProvider";

/** Reads `?src=` from the address once per page load so channel links can be counted (docs/growth). */
export function SourceTag() {
  const store = useVillageStore();
  useEffect(() => {
    store.noteSource(new URLSearchParams(window.location.search).get("src"));
  }, [store]);
  return null;
}
