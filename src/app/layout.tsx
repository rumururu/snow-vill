import type { Metadata, Viewport } from "next";
import { LocaleProvider } from "@/lib/i18n/I18nProvider";
import { SourceTag } from "@/components/ui/SourceTag";
import { VillageStoreProvider } from "@/store/VillageStoreProvider";
import "./globals.css";

export const metadata: Metadata = {
  title: "Snow Village — 친구들과 만드는 겨울 마을 · A winter village with friends",
  description: "친구들의 작은 순간이 모여 하나의 겨울 마을이 됩니다. · Little moments from friends become one winter village.",
  metadataBase: new URL("https://snow.mkideabox.com"),
  // Link previews (KakaoTalk, Instagram, …) use one illustration of the sample village: never participant photos.
  openGraph: {
    type: "website",
    siteName: "Snow Village",
    title: "Snow Village — 친구들과 만드는 겨울 마을",
    description: "마을을 만들고 링크를 보내면, 친구들이 한 집씩 들어와 살아요.",
    images: [{ url: "/og.jpg", width: 1200, height: 630, alt: "눈 덮인 작은 겨울 마을" }],
  },
  twitter: { card: "summary_large_image" },
};

export const viewport: Viewport = {
  width: "device-width",
  initialScale: 1,
  viewportFit: "cover",
  themeColor: "#EAF1F5",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="ko" className="h-full antialiased">
      <body className="min-h-full">
        <LocaleProvider>
          <VillageStoreProvider>
            <SourceTag />
            <div id="app-root" className="min-h-dvh">
              {children}
            </div>
          </VillageStoreProvider>
        </LocaleProvider>
      </body>
    </html>
  );
}
