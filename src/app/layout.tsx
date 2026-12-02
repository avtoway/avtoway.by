import type { Metadata } from "next";
import { Geist, Geist_Mono } from "next/font/google";
import "@/di/composition-root";
import { SITE_URL } from "@/shared/config/site";
import { OrganizationSchema } from "@/shared/ui/json-ld";
import { getAnalyticsSettings } from "@/features/analytics/lib/get-settings";
import { getActiveServices } from "@/shared/lib/active-services.server";
import "./globals.css";

const geistSans = Geist({
  variable: "--font-geist-sans",
  subsets: ["latin", "cyrillic"],
  display: "swap",
  weight: ["400", "500", "700"],
});

const geistMono = Geist_Mono({
  variable: "--font-geist-mono",
  subsets: ["latin", "cyrillic"],
  display: "swap",
  weight: ["400", "500", "700"],
});

export async function generateMetadata(): Promise<Metadata> {
  const [settings, services] = await Promise.all([getAnalyticsSettings(), getActiveServices()]);
  const defaultTitle = settings?.seoTitle?.trim() || "АВТОWAY — автомобильные услуги в Минске";
  const serviceList = services.map(service => service.title).join(", ");
  const fallbackDescription = serviceList
    ? `АВТОWAY — ${serviceList} в Минске и Беларуси.`
    : "АВТОWAY — автомобильные услуги в Минске и Беларуси.";
  const defaultDescription = settings?.seoDescription?.trim() || fallbackDescription;
  const noindex = settings?.noindex ?? false;
  // Fallback so social previews always have an image, even when none is set in admin.
  const ogImage = settings?.ogImage?.trim() || "/og.jpg";

  const verification: Metadata["verification"] = {};
  if (settings?.googleVerification) verification.google = settings.googleVerification;
  if (settings?.yandexVerification) verification.yandex = settings.yandexVerification;

  return {
    metadataBase: new URL(SITE_URL),
    title: {
      default: defaultTitle,
      template: `%s | АВТОWAY`,
    },
    description: defaultDescription,
    alternates: {
      canonical: "/",
      languages: { ru: "/" },
    },
    robots: {
      index: !noindex,
      follow: !noindex,
    },
    verification,
    openGraph: {
      title: settings?.seoTitle?.trim() || "АВТОWAY",
      description: defaultDescription,
      siteName: "АВТОWAY",
      url: "/",
      locale: "ru_RU",
      type: "website",
      images: [{ url: ogImage, width: 1200, height: 630, alt: defaultTitle }],
    },
    twitter: {
      card: "summary_large_image",
      title: settings?.seoTitle?.trim() || "АВТОWAY",
      description: defaultDescription,
      images: [ogImage],
    },
  };
}

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html
      lang="ru"
      data-scroll-behavior="smooth"
      suppressHydrationWarning
      className={`${geistSans.variable} ${geistMono.variable} scroll-smooth`}
    >
      <head>
        {/* Если JS доступен, включаем анимации reveal. */}
        <script
          dangerouslySetInnerHTML={{
            __html: 'document.documentElement.classList.add("js")',
          }}
        />
      </head>
      <body className="min-h-dvh flex flex-col bg-background font-sans text-foreground antialiased">
        <OrganizationSchema />
        {children}
      </body>
    </html>
  );
}
