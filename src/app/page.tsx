import type { Metadata } from "next";
import LandingPage from "@/components/landing/LandingPage";
import { APP_STORE_URL, PLAY_STORE_URL } from "@/lib/inapp";
import { LOCALES } from "@/lib/i18n/locales";

const SITE = "https://snow.mkideabox.com/";

// Only the landing page carries a canonical URL; other pages set their own (a canonical in the
// root layout would be inherited by every page and point them all at the landing page).
export const metadata: Metadata = {
  alternates: { canonical: "/" },
  // No openGraph here: a page-level openGraph replaces the layout's whole object (image, title) instead of merging.
};

// Structured data for search engines (schema.org WebApplication). Facts only: what the store listings say.
const jsonLd = {
  "@context": "https://schema.org",
  "@type": "WebApplication",
  name: "Snow Village",
  alternateName: "Snow Village - 친구와 짓는 겨울 마을",
  url: SITE,
  description:
    "링크 하나로 친구를 초대해 집을 한 채씩 짓는 겨울 마을. 집을 누르면 그 친구의 사진 액자가 열려요. 회원가입 없이 무료로 시작해요.",
  applicationCategory: "SocialNetworkingApplication",
  operatingSystem: "Web, iOS, Android",
  inLanguage: [...LOCALES],
  image: `${SITE}og.jpg`,
  offers: { "@type": "Offer", price: "0", priceCurrency: "KRW" },
  sameAs: [APP_STORE_URL, PLAY_STORE_URL],
  publisher: { "@type": "Organization", name: "mkideabox" },
};

export default function Page() {
  return (
    <>
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(jsonLd) }} />
      <LandingPage />
    </>
  );
}
