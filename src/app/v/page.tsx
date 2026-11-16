import { Suspense } from "react";
import { VillageRoute } from "@/components/village/VillageRoute";

export const metadata = {
  // Generic, photo-free preview. Never include participant photos or names here.
  title: "Snow Village — 겨울 마을에 초대받았어요 · You're invited to a winter village",
  description: "빈 집에 불을 켜고 친구들의 겨울 마을에 함께해요. · Light up an empty house and join your friends' winter village.",
  // Villages are private spaces: never in search results.
  robots: { index: false, follow: false },
  openGraph: {
    type: "website",
    siteName: "Snow Village",
    title: "겨울 마을에 초대받았어요 ❄️",
    description: "빈 집에 불을 켜고 친구들의 겨울 마을에 함께해요.",
    images: [{ url: "/og.jpg", width: 1200, height: 630, alt: "눈 덮인 작은 겨울 마을" }],
  },
};

/** S03 — village main scene. Invite links land here directly: /v/?id=<village id>. */
export default function VillagePage() {
  return (
    <Suspense fallback={null}>
      <VillageRoute />
    </Suspense>
  );
}
