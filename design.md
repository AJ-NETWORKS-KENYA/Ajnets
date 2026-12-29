# AJNETWORKS — Design System & Technical Reference

> **Version:** 2.0.0  
> **Maintained by:** AJNETWORKS Engineering  
> **Last Audited:** 2026-12-29  
> **Status:** Reconciled against live production (`https://www.ajnetworks.co/`) and repository commit `55b2f6e`  
> **Scope:** Authoritative visual, technical, asset, SEO, and architecture reference for `ajnets` — the AJNETWORKS Astro 7 static site.

---

## 1. Document Metadata & Version History

| Version | Date | Summary |
| --- | --- | --- |
| **2.0.0** | 2026-12-29 | Full reconciliation against live production (`https://www.ajnetworks.co/`) and Astro 7 SSG repository. Documented actual stylesheet loading order, zero-jQuery `site-ui.js`, 25-page content architecture, `vercel.json` clean-URL rewrites/redirects, 3 competing `:root` color blocks, Metricool consent-gated tracking, new 1200×630 Open Graph PNG, live `www` redirect discrepancy, and broken `.webp` favicon links. |
| **1.0.0** | 2026-05-19 | Initial static-HTML design reference documenting Brand Book palette, Bootstrap 4 grid, Owl Carousel client strip, and legacy root-level HTML file layout. |

**Authority Order Used for This Audit:**
1. Live production site (`https://www.ajnetworks.co/`, HTTP 200 on Vercel)
2. Repository source (`src/`, `public/`, `astro.config.mjs`, `vercel.json`, `tests/`)
3. Repository brand/image/font assets (`public/images/`, `public/fonts/`)
4. Previous `design.md` (v1.0.0 — reconciled, not assumed)
5. Related docs (`docs/`, `data.md`)

---

## 2. Brand Identity

| Property | Value | Source |
| --- | --- | --- |
| **Official Brand / Site Name** | **`AJNETWORKS`** (all uppercase, no space — enforced by `.agents/rules/brand-identity.md`) | `BaseLayout.astro`, `Header.astro`, `Footer.astro`, live HTML |
| **Social / OG Tagline (Homepage)** | `Technology decisions that move businesses forward` | `src/content/system/index.json` (`ogDescription`, `twitterDescription`), live `<meta>` |
| **SEO `<title>` (Homepage)** | `AJNETWORKS - Technology Consulting & Engineering Delivery` | `src/content/system/index.json` |
| **OG Image Alt / Brand Pillars** | `AJNETWORKS — Connectivity, Innovation, Technology` | `src/layouts/BaseLayout.astro` |
| **Organization Schema Description** | `AJNETWORKS is an enterprise technology consultancy delivering strategic advisory, software engineering, cybersecurity, and IT infrastructure solutions across East Africa.` | `src/layouts/BaseLayout.astro` |
| **Primary Region** | Nairobi, Kenya (HQ) · Rwanda regional operations | `Footer.astro`, `RwandaBanner.astro`, `BaseLayout.astro` |
| **Business Hours** | Mon – Sat: 8:00 AM – 7:00 PM | `Header.astro`, `Footer.astro` |
| **Aesthetic & Tone** | Strategic, corporate, data-driven, modern, outcome-focused | Historical brand spec (consistent with copy) |

> **Discrepancy Note:** v1.0.0 listed the tagline as *"Engineering technology that accelerates business growth"*. Current production social metadata uses **`Technology decisions that move businesses forward`**.

---

## 3. Official Domain & Contact Information

### Domain Configuration

| Property | Value | Verification |
| --- | --- | --- |
| **Live Serving URL** | `https://www.ajnetworks.co/` | HTTP `200 OK` on Vercel |
| **Apex Domain** | `https://www.ajnetworks.co/` | Returns HTTP `301 Moved Permanently` → `https://www.ajnetworks.co/` |
| **Configured `site` / Canonical Base** | `https://www.ajnetworks.co` | `astro.config.mjs`, `BaseLayout.astro`, `public/sitemap.xml`, `public/robots.txt`, all 25 content JSON files |

> **Resolved:** Vercel 301-redirects apex `ajnetworks.co` → `www.ajnetworks.co`, and all canonical URLs, `og:url`, `og:image`, `sitemap.xml`, and `robots.txt` now emit `https://www.ajnetworks.co/...` consistently. An explicit host-based permanent redirect rule is also declared in `vercel.json`.

### Verified Contact Details

| Channel | Value | Verified Where |
| --- | --- | --- |
| **General Inquiries** | `hello@ajnetworks.co` | `Header.astro`, `Footer.astro`, `BaseLayout.astro` JSON-LD |
| **Founder / Leadership Email** | `abraham@ajnetworks.co` | `src/content/company/about-us.json`, asserted in `tests/astro-build.test.js` |
| **Telephone** | `+254 758 238 617` (`+254758238617`) | `BaseLayout.astro` JSON-LD, `src/content/company/book-consultation.json`, `LICENSE` |
| **HQ Location** | Nairobi, Kenya (`addressLocality: "Nairobi"`, `addressCountry: "KE"`) | `Footer.astro`, `BaseLayout.astro` JSON-LD |
| **Founder Portfolio** | `https://aj.ajnetworks.co` | `tests/astro-build.test.js` assertion on About Us |

### Verified Social Links

| Platform | URL | Used In |
| --- | --- | --- |
| **Facebook** | `https://web.facebook.com/ajnetworkskenya` | `Header.astro`, `Footer.astro`, `BaseLayout.astro` `sameAs` |
| **LinkedIn** | `https://linkedin.com/company/ajnetworks` | `Header.astro`, `Footer.astro`, `BaseLayout.astro` `sameAs` |
| **YouTube** | `https://www.youtube.com/@ajnets` | `Header.astro`, `Footer.astro`, `BaseLayout.astro` `sameAs` |
| **Pinterest** | `https://pinterest.com/ajnetworks` | `Header.astro`, `Footer.astro`, `BaseLayout.astro` `sameAs` |

> **Do Not Use:** Legacy domain `ajnetworkskenya.it.com`, deprecated founder email `abrahamjohn@ajnetworks.co`, or placeholder phone `+254700000000`. See [Section 19](#19-deprecated-patterns--legacy-references).

---

## 4. Logo & Brand Asset Catalogue

### Brand Book Logo Rules (from CSS tokens in `public/style.css`)

| Token | Value | Rule |
| --- | --- | --- |
| `--logo-clear-space` | `50px` | Maintain 50px clear space around brand mark edges where layout permits |
| `--logo-min-width` | `128px` | Brand-book minimum width; note mobile CSS overrides scale header logo down to `100px` at `≤ 480px` |

### Actual Brand, Favicon & Social Assets in `public/images/`

| Asset Path | Size / Dimensions | Current Production Usage | Status |
| --- | --- | --- | --- |
| `public/images/logo.svg` | 285,137 bytes | Primary header, mobile header, footer (`width="160" height="48"`), Organization JSON-LD | **Active** |
| `public/images/logo-light.svg` | 52,847 bytes | Reverse/white logo variant on disk (not currently referenced by `Footer.astro`) | Present, unused in layout |
| `public/images/logo-transparent.svg` | 285,041 bytes | Transparent variant on disk | Present, unused in layout |
| `public/images/logo.png` / `logo.webp` | 72,387 / 15,156 bytes | Raster exports | Present |
| `public/images/og/ajnetworks-open-graph.png` | 259,135 bytes (`253.1 KB`, `1200×630` PNG) | **Default Open Graph & Twitter share image** (`HTTP 200 OK` live at `https://www.ajnetworks.co/images/og/ajnetworks-open-graph.png`) | **Active** |
| `public/images/og-home.svg` | — | Removed legacy SVG placeholder | **Deleted** |
| `public/images/favicon.svg` | 285,487 bytes | `<link rel="icon" type="image/svg+xml">` | **Active** |
| `public/images/favicon.ico` | 15,086 bytes | `<link rel="shortcut icon">` | **Active** |
| `public/images/favicon-96x96.png` | 5,861 bytes | `<link rel="icon" sizes="96x96" type="image/png">` | **Active** |
| `public/images/apple-touch-icon.png` | 9,279 bytes | `<link rel="apple-touch-icon" sizes="180x180">` | **Active** |
| `public/images/web-app-manifest-192x192.png` | 10,419 bytes | Referenced by `public/images/site.webmanifest` | **Active** |
| `public/images/web-app-manifest-512x512.png` | 46,109 bytes | Referenced by `public/images/site.webmanifest` | **Active** |
| `public/images/site.webmanifest` | 477 bytes | `<link rel="manifest" href="/images/site.webmanifest">` (`theme_color: "#0066cc"`) | **Active** |
| `public/images/abraham-john.jpg` | 102,885 bytes | Founder portrait on About Us page | **Active** |
| `public/images/slider/slide1-home1.webp` | 69,408 bytes | Homepage hero background (preloaded via `<link rel="preload">`) | **Active** |

### Logo Sizing Overrides (`public/css/logo-ajnetworks.css`)

| Selector | Max Width | Max Height | Breakpoint |
| --- | --- | --- | --- |
| `#site-logo img`, `.site-logo img` | `160px` | `75px` | Default (desktop) |
| `.footer-logo img`, `footer img[src*="logo"]` | `180px` | `80px` | Default |
| `.mobile-logo img` | `140px` | `60px` | Default |
| `#site-logo img`, `.site-logo img` | `140px` | `65px` | `max-width: 991px` |
| `#site-logo img`, `.site-logo img` | `120px` | `55px` | `max-width: 767px` |
| `.footer-logo img`, `footer img[src*="logo"]` | `150px` | `70px` | `max-width: 767px` |
| `#site-logo img`, `.site-logo img` | `100px` | `45px` | `max-width: 480px` |
| `.is-fixed #site-logo img` | `140px` | `60px` | Sticky header |

---

## 5. Colour System

`public/style.css` currently defines **three separate `:root` custom-property blocks**. Future UI work must be aware of which palette is actually rendered vs. the official brand book.

### 5.1 Official Brand Book Palette (`public/style.css` `:root` #1)

| Token | Hex | `style.css` Occurrences | Intended Role |
| --- | --- | --- | --- |
| `--color-blackberry-purple` | `#1e2132` | 1 | Deep navy/dark sections |
| `--color-pure-white` | `#ffffff` | — | Primary background / text on dark |
| `--color-maldives-teal` | `#43d9ad` | 2 | Success badges / teal highlights |
| `--color-capri-blue` | `#00a3ff` | 1 | Brand-book primary accent |
| `--color-twilight-blue` | `#2b3b85` | 2 | Rwanda regional banner, brand-book secondary |

### 5.2 Actual Production / Theme Palette (`public/style.css` `:root` #2)

These are the colors that dominate the live rendered CSS:

| Token | Hex | `style.css` Occurrences | Actual Usage |
| --- | --- | --- | --- |
| `--primary-blue` | `#43baff` | **136** | Primary buttons (`.octf-btn`, `.octf-btn-primary`), `.btn-details`, cookie accept button, links |
| `--secondary-purple` | `#7141b1` | **58** | Button hover states, secondary accents |
| `--dark-navy` | `#141d38` | — | Dark sections |
| `--heading-dark` | `#1b1d21` | **63** | `h1`–`h6` headings, `.octf-btn-dark` background |
| `--body-text` | `#6d6d6d` | **19** | Body text |
| `--muted-grey` | `#b5b5b5` | — | Placeholder / muted text |
| `--light-bg` | `#f8f8f8` | **18** | Light alternating section backgrounds |
| `--input-bg` | `#f6f6f6` | **8** | Form inputs |
| `--border-grey` | `#eeeeee` | — | Subtle borders / dividers |

### 5.3 `--ajn-*` Token Block (`public/style.css` `:root` #3)

| Token | Value |
| --- | --- |
| `--ajn-navy` | `#1A1A2E` |
| `--ajn-blue` | `#2B3B85` |
| `--ajn-accent` | `#43D9AD` |
| `--ajn-light` | `#E0E0E0` |
| `--ajn-white` | `#FFFFFF` |

### 5.4 Component-Specific / Hardcoded Colors

| Context | Color | File |
| --- | --- | --- |
| Rwanda banner background / link | `#2b3b85` / `#ff9900` | `src/components/RwandaBanner.astro` |
| Hero dark overlay | `rgba(10, 18, 30, 0.68)` | `src/content/system/index.json` |
| Trust strip border / hover / title | `#edf2f7` / `#f7fafc` / `#718096` | `public/css/trust-strip.css` |
| Contact form focus ring / manifest theme | `#0066cc` | `public/css/contact-form.css`, `public/images/site.webmanifest` |
| Contact form success / error states | `#28a745` / `#dc3545` / `#f8d7da` / `#721c24` | `public/css/contact-form.css` |
| Cookie banner accept hover / text | `#1a9ce6` / `#1a1a1a` / `#666` | `public/css/cookie-consent.css` |

---

## 6. Typography

### Font Imports (`public/style.css` `@import` statements)

Loaded from Google Fonts inside `public/style.css`:
- `Montserrat` (weights 100–900, normal & italic) — **Primary display & heading font** (`--font-primary`, `--font-display`)
- `Nunito Sans` (weights 200+) — **Primary body & UI font** (`--font-secondary`, `--font-body`)
- Also imported in `style.css`: `Nunito`, `Poppins`, `Inter`, `Gothic A1`, `Sora`, `Epilogue` (legacy theme imports — performance audit candidate).
- Local icon fonts (`public/fonts/`): **Font Awesome 5** (`fa-brands-400.*`, `fa-regular-400.*`, `fa-solid-900.*`) and **Flaticon** (`Flaticon.*`).
- `public/css/cookie-consent.css` uses `'Nunito Sans', sans-serif` (consistent with body font import).

### Fluid Heading Scale (`public/style.css`)

```css
h1, h2, h3, h4, h5, h6 {
  font-family: "Montserrat", sans-serif;
  font-weight: 800;
  line-height: 1.2;
  margin: 0 0 20px;
  color: #1b1d21;
}
h1 { font-size: clamp(2.25rem, 5vw, 3rem); }     /* 36px – 48px */
h2 { font-size: clamp(1.75rem, 4vw, 2.25rem); }  /* 28px – 36px */
h3 { font-size: clamp(1.5rem, 3vw, 1.875rem); }  /* 24px – 30px */
h4 { font-size: clamp(1.25rem, 2vw, 1.5rem); font-weight: bold; }     /* 20px – 24px */
h5 { font-size: clamp(1.125rem, 1.5vw, 1.25rem); font-weight: bold; } /* 18px – 20px */
h6 { font-size: 1rem; font-weight: bold; }       /* 16px */
```

---

## 7. Spacing & Layout

### Grid & Container (`public/css/bootstrap.min.css`)

Uses **Bootstrap 4** 12-column grid with `.container` max-widths:
- `540px` (`sm`)
- `720px` (`md`)
- `960px` (`lg`)
- `1140px` (`xl`)
- `.container-fluid` for full-width header bar

### Section Padding Utilities (`public/style.css`)

- `.section-padd` (lines 538, 15347, 15518 — overridden twice at bottom of `style.css`)
- `.section-padd-bot` (line 542)
- `.section-padd-top` (line 546)
- `.section-padd-top70` (line 550)

### Defined Spacing Scale Tokens (`public/style.css` `:root` #3)

`--spacing-16: 16px`, `--spacing-24: 24px`, `--spacing-32: 32px`, `--spacing-48: 48px`, `--spacing-64: 64px`, `--spacing-96: 96px`, `--spacing-128: 128px`.

---

## 8. Responsive Design

Most frequent media-query breakpoints verified in `public/style.css` (85 total `@media` blocks):
- `max-width: 1440px`, `1265px`, `1200px`, `1199px`
- `max-width: 1024px` (tablet landscape)
- `max-width: 992px` / `991px` (Bootstrap `lg` threshold; also `logo-ajnetworks.css`, `trust-strip.css`, and `site-ui.js` carousel grid switch to 3 columns)
- `max-width: 768px` / `767px` (Bootstrap `md` threshold; `cookie-consent.css`, `contact-form.css`, `logo-ajnetworks.css`, `site-ui.js` carousel grid switch to 2 columns)
- `max-width: 600px`, `576px` (`trust-strip.css`), `480px` (`logo-ajnetworks.css`)

---

## 9. Buttons & Interaction States

Verified in `public/style.css`:

```css
.octf-btn {
  transition: all 0.3s linear;
  font-size: 14px;
  padding: 14px 30px;
  line-height: 1.42857143;
  display: inline-block;
  text-transform: uppercase;
  font-weight: bold;
  text-align: center;
  background: #43baff;
  color: #fff;
  border: 1px solid transparent;
  cursor: pointer;
}
.octf-btn-dark { color: #fff; background: #1b1d21; }
.octf-btn-primary {
  font-size: 13px; font-weight: 700; text-transform: uppercase;
  letter-spacing: 2px; padding: 15px 40px;
  background: var(--primary-blue); color: var(--white);
  border: none; border-radius: 0; transition: all 0.3s ease;
  font-family: "Montserrat", sans-serif;
}
.btn-details { font-size: 14px; font-weight: bold; color: #43baff; }
```

Additional verified button classes: `.octf-btn-primary-outline`, `.octf-btn-cta`, `.octf-btn-link`, `.octf-btn-third` (used in `Header.astro` `"Request Consultation"` CTA), and `.cookie-btn.accept` / `.cookie-btn.reject` in `public/css/cookie-consent.css`.

---

## 10. Navigation Architecture

Rendered centrally by `src/components/Header.astro` and `src/components/Footer.astro` (all clean URLs mapped by `vercel.json`):

### Header (`#site-header`)
- Skip link: `<a class="skip-link" href="#content">Skip to main content</a>`
- **Topbar (`.header-topbar`):** `hello@ajnetworks.co`, `Mon - Sat: 8.00 am - 7.00 pm`, advisory link (`/book-consultation`), 4 social icons (Facebook, LinkedIn, YouTube, Pinterest). *(No phone number or search icon.)*
- **Main Menu (`#site-navigation`):**
  1. Home → `/`
  2. Services → `/services` (dropdown: `/technology-strategy`, `/software-engineering`, `/cybersecurity`, `/networking`, `/performance-seo`)
  3. Client Success → `/client-success`
  4. Insights → `/insights`
  5. About → `/about-us`
  6. Contact → `/book-consultation`
- **Header CTA:** `Request Consultation` (`.octf-btn.octf-btn-third` → `/book-consultation`)
- **Mobile Header (`.header_mobile`):** `#mmenu_toggle button[aria-expanded]`, `.mobile_mainmenu#menu-main-menu` (controlled by vanilla `site-ui.js`).

### Footer (`#site-footer.site-footer.bg-gradient`)
- **4 Columns:**
  - *Company:* About (`/about-us`), Client Success (`/client-success`), Insights (`/insights`), Careers (`/about-us`), Contact (`/book-consultation`)
  - *Services:* Technology Strategy, Software Engineering, Cybersecurity, Infrastructure, Performance
  - *Resources:* Privacy Policy (`/privacy`), Terms (`/terms`), Responsible Disclosure (`/responsible-disclosure`)
  - *Get In Touch:* `hello@ajnetworks.co`, `HQ: Nairobi, Kenya`, `Mon - Sat: 8:00 AM - 7:00 PM`, 4 social icons, `Book Strategy Call` CTA (`.octf-btn.octf-btn-primary`)
- **Bottom Bar:** `/images/logo.svg` (`width="160" height="48"`), `Copyright © 2026 AJNETWORKS. All Rights Reserved.`

---

## 11. Component Catalogue

| Component / Pattern | Location | Notes |
| --- | --- | --- |
| **Base HTML Shell** | `src/layouts/BaseLayout.astro` | Global `<head>`, stylesheets, JSON-LD, OG/Twitter tags, Consent Mode v2, shared Header/Footer/CookieConsent/RwandaBanner |
| **Header / Mobile Nav** | `src/components/Header.astro` | Sticky via `site-ui.js` (`.is-stuck`) |
| **Footer** | `src/components/Footer.astro` | 4-column Bootstrap grid + brand bar |
| **Rwanda Geo Banner** | `src/components/RwandaBanner.astro` | `#rwanda-banner`; shown on homepage only (`showRwandaBanner: true`); queries `https://ipapi.co/json/` via `requestIdleCallback` with 2.5s abort timeout |
| **Cookie Consent Banner** | `src/components/CookieConsent.astro` + `public/js/cookie-consent.js` + `public/css/cookie-consent.css` | `#cookie-consent-banner`; opt-in persisted in `localStorage.consentChoice` (`granted` / `denied`); gates GA4 and Metricool |
| **Homepage Static Hero** | `src/content/system/index.json` | `.static-hero` with `/images/slider/slide1-home1.webp` and `rgba(10, 18, 30, 0.68)` overlay |
| **Client Trust Strip** | `public/css/trust-strip.css` + `src/content/system/index.json` | Flexbox strip (NOT Owl Carousel!) with **5** grayscale-to-color WebP logos: `rotaract-nyali.webp`, `bli-global.webp`, `sgss-mombasa.webp`, `sgss-medical-fund.webp`, `visa-portal-solutions.webp` |
| **Section Heading** | `.ot-heading` (`public/style.css:3488`) | Eyebrow `<span>` with `//` prefix + `<h2>` |
| **Accordions / Tabs / Counters / Progress / Filter** | `public/js/site-ui.js` | Zero-jQuery vanilla ES6+ handlers for `.ot-accordions`, `.ot-tabs`, `.ot-counter`/`.ot-counter2`, `.ot-progress`, `.project_filters`, `.owl-carousel` (CSS Grid replacement), `.message-box` |
| **Contact Form** | `public/css/contact-form.css` + `public/js/contact-form.js` + `api/contact.js` | Client validation + Vercel serverless handler (`nodemailer` + honeypot) |

---

## 12. Page & Content Architecture (Complete 25-Page Inventory)

All pages are generated statically by **Astro 7** (`output: 'static'`, `build.format: 'file'`, `trailingSlash: 'never'`) from 5 Zod-validated JSON Content Collections defined in `src/content.config.ts`.

| Collection / File | Slug | `og:type` | Canonical URL | In `sitemap.xml` | Clean Rewrite |
| --- | --- | --- | --- | --- | --- |
| `system/index.json` | `index` | `website` | `https://www.ajnetworks.co/` | Yes | `/` (direct) |
| `system/404.json` | `404` | `website` | `https://www.ajnetworks.co/404` | No | `/404.html` |
| `system/elements.json` | `elements` | `website` | `https://www.ajnetworks.co/elements` | No | No rewrite |
| `company/about-us.json` | `about-us` | `website` | `https://www.ajnetworks.co/about-us` | Yes | `/about-us` |
| `company/book-consultation.json` | `book-consultation` | `website` | `https://www.ajnetworks.co/book-consultation` | Yes | `/book-consultation`, `/contact` |
| `company/faq.json` | `faq` | `website` | `https://www.ajnetworks.co/faq` | Yes | `/faq` |
| `company/privacy.json` | `privacy` | `website` | `https://www.ajnetworks.co/privacy` | Yes | `/privacy` |
| `company/responsible-disclosure.json` | `responsible-disclosure` | `website` | `https://www.ajnetworks.co/responsible-disclosure` | Yes | `/responsible-disclosure` |
| `company/terms.json` | `terms` | `website` | `https://www.ajnetworks.co/terms` | Yes | `/terms` |
| `services/services.json` | `services` | `website` | `https://www.ajnetworks.co/services` | Yes | `/services` |
| `services/technology-strategy.json` | `technology-strategy` | `website` | `https://www.ajnetworks.co/technology-strategy` | Yes | `/technology-strategy` |
| `services/software-engineering.json` | `software-engineering` | `website` | `https://www.ajnetworks.co/software-engineering` | Yes | `/software-engineering` |
| `services/cybersecurity.json` | `cybersecurity` | `website` | `https://www.ajnetworks.co/cybersecurity` | Yes | `/cybersecurity` |
| `services/networking.json` | `networking` | `website` | `https://www.ajnetworks.co/networking` | Yes | `/networking` |
| `services/performance-seo.json` | `performance-seo` | `website` | `https://www.ajnetworks.co/performance-seo` | Yes | `/performance-seo` |
| `caseStudies/client-success.json` | `client-success` | `website` | `https://www.ajnetworks.co/client-success` | Yes | `/client-success` |
| `caseStudies/case-study-audiophile.json` | `case-study-audiophile` | `article` | `https://www.ajnetworks.co/case-study-audiophile` | Yes | `/case-study-audiophile` |
| `caseStudies/case-study-bada.json` | `case-study-bada` | `article` | `https://www.ajnetworks.co/case-study-bada` | Yes | `/case-study-bada` |
| `caseStudies/case-study-crappo.json` | `case-study-crappo` | `article` | `https://www.ajnetworks.co/case-study-crappo` | Yes | `/case-study-crappo` |
| `caseStudies/case-study-greenremedies.json` | `case-study-greenremedies` | `article` | `https://www.ajnetworks.co/case-study-greenremedies` | Yes | `/case-study-greenremedies` |
| `caseStudies/case-study-racnyali.json` | `case-study-racnyali` | `article` | `https://www.ajnetworks.co/case-study-racnyali` | Yes | `/case-study-racnyali` |
| `caseStudies/case-study-sgss.json` | `case-study-sgss` | `article` | `https://www.ajnetworks.co/case-study-sgss` | Yes | `/case-study-sgss` |
| `caseStudies/case-study-transitflow.json` | `case-study-transitflow` | `article` | `https://www.ajnetworks.co/case-study-transitflow` | Yes | `/case-study-transitflow` |
| `insights/insights.json` | `insights` | `website` | `https://www.ajnetworks.co/insights` | Yes | `/insights`, `/blog` |
| `insights/post.json` | `post` | `website` | `https://www.ajnetworks.co/post` | Yes | `/post` |

*Totals: 25 content entries built to `dist/`, 23 URLs in `public/sitemap.xml`, 24 rewrites and 11 permanent redirects (including apex `ajnetworks.co` → `www.ajnetworks.co`) in `vercel.json`.*

---

## 13. Asset Directory Structure

```text
ajnets/
├── astro.config.mjs             # Astro 7 SSG config + Vite dev/preview Vercel rewrite middleware
├── package.json                 # Node 24.x, astro ^7.5.2, nodemailer ^10.6.7
├── vercel.json                  # Clean URLs, 24 rewrites, 10 redirects, security headers & CSP
├── design.md                    # This document (v2.0.0)
├── data.md                      # Structured copy reference
├── api/
│   ├── contact.js               # Vercel serverless contact form handler
│   └── contact.test.js          # Contact API unit tests
├── src/
│   ├── content.config.ts        # Zod schemas for 5 Astro Content Collections
│   ├── layouts/BaseLayout.astro # Shared HTML shell, CSS, JSON-LD, OG/Twitter tags
│   ├── components/              # Header, Footer, CookieConsent, RwandaBanner
│   ├── pages/                   # index, 404, elements/elements, [slug] routes for 4 collections
│   └── content/                 # 25 JSON content files (system, company, services, caseStudies, insights)
├── public/
│   ├── style.css                # Source master stylesheet (345,843 bytes, 15,581 lines)
│   ├── style.min.css            # Loaded master stylesheet (258,631 bytes)
│   ├── sitemap.xml              # 23 canonical URLs
│   ├── robots.txt               # Crawl rules pointing to https://www.ajnetworks.co/sitemap.xml
│   ├── css/                     # bootstrap.min, font-awesome.min, flaticon, logo-ajnetworks,
│   │                            # cookie-consent, trust-strip, contact-form
│   ├── js/                      # site-ui.js (vanilla ES6+), cookie-consent.js, contact-form.js
│   ├── fonts/                   # Font Awesome 5 + Flaticon webfont binaries
│   └── images/
│       ├── og/ajnetworks-open-graph.png  # 1200×630 default OG/Twitter PNG (253.1 KB)
│       ├── client-logos/        # 5 active trust-strip WebP logos + legacy variants
│       ├── slider/              # Hero imagery (slide1-home1.webp active)
│       ├── projects/, blog/, background/, clients/, product/
│       └── logo.svg, logo-light.svg, favicon.*, apple-touch-icon.png, site.webmanifest
├── tests/
│   ├── astro-build.test.js      # Build, rewrite, CSP, founder & OG metadata gate tests
│   └── cookie-consent.test.js   # Consent-gated Metricool tracking tests
├── docs/                        # PRD, TRD, APP_FLOW, UI_UX, BACKEND_SCHEMA, IMPLEMENTATION_PLAN,
│                                # ARCHITECTURE, DECISIONS, CHANGELOG
├── execution/                   # Deterministic maintenance/migration Python scripts
└── .agents/rules/brand-identity.md # Canonical AJNETWORKS naming rule
```

---

## 14. CSS & JavaScript Architecture

### Exact Stylesheet Load Order (`src/layouts/BaseLayout.astro`)
1. `/css/bootstrap.min.css` (Bootstrap 4 grid)
2. `/css/font-awesome.min.css` (Font Awesome 5)
3. `/css/flaticon.css` (Flaticon icon glyphs)
4. `/style.min.css` (Minified master stylesheet)
5. `/css/logo-ajnetworks.css` (Logo sizing overrides)
6. `/css/cookie-consent.css` (Consent banner)
7. `/css/trust-strip.css` (Client trust strip)
8. Optional page-specific `extraHeadStyles` inline styles

*(Note: `owl.carousel.min.css`, `owl.theme.css`, and `magnific-popup.css` are **not** loaded and no longer exist in `public/css/`.)*

### Exact JavaScript Load Order
1. `/js/cookie-consent.js` (`defer`, in `<head>`) — gates GA4 and Metricool
2. Inline Google Consent Mode v2 (`gtag('consent', 'default', ...)`) + `gtag('config', 'G-2E6LLT0TT7')`
3. Consent-gated analytics loaded dynamically by `/js/cookie-consent.js` only after `consentChoice === 'granted'`: GA4 (`G-2E6LLT0TT7`), Metricool (`https://tracker.metricool.com/resources/be.js`), and LinkedIn Insight Tag (`11642785`, `https://snap.licdn.com/li.lms-analytics/insight.min.js`)
4. `/js/site-ui.js` (`defer`, end of body) — zero-jQuery UI controller
5. Optional page-specific `extraFooterScripts`

---

## 15. SEO & Metadata Conventions

Centralized in `src/layouts/BaseLayout.astro` with optional per-page overrides in `src/content.config.ts`:
- `toAbsoluteHttpsUrl()` normalizes relative or `http://` inputs to absolute `https://www.ajnetworks.co/...` URLs.
- **Emitted tags (zero duplicates, validated across all 25 pages by `tests/astro-build.test.js`):**
  - `<link rel="canonical">`
  - `og:type` (`website` default; `article` on the 7 case studies)
  - `og:url`, `og:title`, `og:description`
  - `og:image` (default `https://www.ajnetworks.co/images/og/ajnetworks-open-graph.png`)
  - `og:image:width` (`1200`), `og:image:height` (`630`)
  - `og:image:alt` (`AJNETWORKS — Connectivity, Innovation, Technology`)
  - `og:site_name` (`AJNETWORKS`)
  - `twitter:card` (`summary_large_image`), `twitter:title`, `twitter:description`, `twitter:image`, `twitter:image:alt`
- **Homepage values:** `og:title` / `twitter:title` = `AJNETWORKS`; `og:description` / `twitter:description` = `Technology decisions that move businesses forward`.
- **JSON-LD:** Global `Organization` schema in `BaseLayout.astro` (`AJNETWORKS`, `https://www.ajnetworks.co`, `hello@ajnetworks.co`, `+254758238617`, Nairobi, KE, 4 `sameAs` links), plus optional per-page `extraJsonLd`.

---

## 16. Analytics & Integrations

| Integration | ID / Endpoint | Gating / Status |
| --- | --- | --- |
| **Google Analytics 4** | `G-2E6LLT0TT7` | Consent Mode v2 deny-by-default; `gtag/js` loaded only after `consentChoice === 'granted'` |
| **Metricool Tracker** | `https://tracker.metricool.com/resources/be.js` | Loaded only after `consentChoice === 'granted'` in `public/js/cookie-consent.js` (hash configured inside script) |
| **Meta Domain Verification** | `r5liwwbty07nhozk87d1uwkz4fyp70` | `<meta name="facebook-domain-verification">` in `BaseLayout.astro` |
| **LinkedIn Insight Tag** | `11642785` | Consent-gated in `public/js/cookie-consent.js` (loads only after `consentChoice === 'granted'`; withdrawal clears partner IDs and disables future `lintrk` calls; duplicate script loads prevented) |
| **Geolocation (Rwanda Banner)** | `https://ipapi.co/json/` | Homepage only; idle-loaded, 2.5s abort timeout |

---

## 17. Accessibility Requirements

Verified conventions currently implemented:
- Skip-to-main-content link (`.skip-link` → `#content`) in `Header.astro`
- Semantic `<header>`, `<nav id="site-navigation" aria-label="Main Menu">`, `<footer>`
- Mobile toggle `<button aria-expanded="false" aria-label="Open navigation menu">` updated dynamically by `site-ui.js`
- Social icon links include explicit `aria-label` and `rel="noopener" target="_blank"`
- `tests/astro-build.test.js` guards build structure, shared landmarks, and metadata

---

## 18. Deployment Architecture

| Property | Value |
| --- | --- |
| **Host / Platform** | Vercel (Static SSG + Serverless Function `api/contact.js`) |
| **Runtime** | Node.js `24.x` (`package.json` `engines.node`) |
| **Build Command** | `astro build` → outputs 25 HTML files to `dist/` |
| **Clean URLs & Routing** | `vercel.json`: `cleanUrls: true`, `trailingSlash: false`, 24 rewrites, 10 permanent redirects |
| **Security Headers** | HSTS (`max-age=31536000; includeSubDomains; preload`), `X-Frame-Options: SAMEORIGIN`, `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin`, `Permissions-Policy`, `X-XSS-Protection`, strict `Content-Security-Policy` allowing GA, Metricool, LinkedIn, Google Fonts, cdnjs, and Google Maps iframe |
| **Legacy Hosting Files** | `.htaccess` and `.renderignore` remain in repo (not used by Vercel) |

---

## 19. Deprecated Patterns & Legacy References

### Active Site (`src/`, `public/`, `dist/`, `vercel.json`)
- **Zero** occurrences of `ajnetworkskenya.it.com`.
- **Zero** occurrences of `og-home.webp` or `og-home.jpg`.
- **Zero** occurrences of `abrahamjohn@ajnetworks.co`.
- **Unused legacy file still on disk:** `public/images/og-home.svg` (592-byte placeholder — safe to delete in a separate cleanup task).

### Historical / Non-Production Remnants (Found by `git grep`)
- **`ajnetworkskenya.it.com`:** `LICENSE:66` (`hello&#64;ajnetworkskenya.it.com`), plus 7 legacy scripts in `execution/` (`apply_p3_fixes.py`, `apply_priority_fixes.py`, `global_replace.py`, `run_audit.py`, `test_brand_links.py`, `update_brand_links.py`, `update_emails.py`).
- **`og-home`:** 6 legacy scripts in `execution/` (`apply_p3_fixes.py`, `apply_priority_fixes.py`, `inject_json_ld.py`, `migrate_to_astro.py`, `rebuild_case_studies.py`, `standardize_nav.py`).
- **`+254700000000` placeholder:** `docs/BACKEND_SCHEMA.md:80` and `execution/inject_json_ld.py:12`.
- **`abrahamjohn@ajnetworks.co`:** Historical crawl dump `teamwork_audit/CRAWL_DATA.json` (and negative assertion in `tests/astro-build.test.js`).
- **Deprecated URLs (handled by `vercel.json` 301/308 redirects):** `/web-development`, `/mobile-development`, `/solutions`, `/portfolio-details-1`, `/portfolio-details-2`.

---

## 20. Outstanding Inconsistencies & Recommendations

Prioritized technical follow-ups (intentionally **not** modified during this documentation-only audit):

| Priority | Issue | Evidence | Recommended Fix |
| --- | --- | --- | --- |
| **P1** | **Broken favicon & Apple touch icon (404)** | **Fixed** | `BaseLayout.astro` updated from `.webp` to `.png` + regression test added |
| **P1** | **Apex vs. `www` canonical 301 mismatch** | **Fixed** | Unified on `https://www.ajnetworks.co` across `astro.config.mjs`, `BaseLayout.astro`, `sitemap.xml`, `robots.txt`, and all 25 content JSONs; explicit apex → `www` permanent redirect added to `vercel.json` + regression test |
| **P2** | **Homepage hero `<img>` LCP conflict** | **Fixed** | Removed `loading="lazy"` from above-the-fold `static-hero` `<img>` + regression test added |
| **P2** | **`404.json` canonical URL bug** | **Fixed** | Updated `canonicalUrl` to `https://www.ajnetworks.co/404` + regression test added |
| **P2** | **3 competing `:root` color palettes** | Open | Consolidate to one canonical CSS token block in a dedicated design pass |
| **P3** | **Excessive Google Fonts `@import`s** | Open (`cookie-consent.css` **Fixed**) | `cookie-consent.css` switched to `'Nunito Sans'`; trimming unused `@import`s remains |
| **P3** | **Legacy `LICENSE` email & unused `og-home.svg`** | **Fixed** | `LICENSE:66` updated to `hello@ajnetworks.co`; `public/images/og-home.svg` deleted |
| **P3** | **LinkedIn Insight Tag placeholder** | **Fixed** | Moved Partner ID `11642785` into `public/js/cookie-consent.js` behind opt-in consent gate with withdrawal & duplicate prevention + regression tests |
| **P3** | **`AGENTS.md` size cap (> 24 KB)** | **Fixed** | Trimmed to `22,077` bytes (`1,923` bytes headroom under `24,000`-byte cap) |

---

_This document (`design.md` v2.0.0) is the authoritative technical and visual reference for AJNETWORKS web properties. Update it whenever routes, brand tokens, assets, or analytics integrations change._
