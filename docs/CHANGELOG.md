# AJNETWORKS — Change Log

All notable changes to the AJNETWORKS platform will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [Unreleased]

### Added
- Replaced the founder portrait and updated the founder's portfolio and direct email links.
- Added consent-gated Metricool website analytics, CSP permission for its tracker script, and a privacy-policy disclosure.

### Changed
- Updated Astro from 7.4 to 7.5 and Nodemailer from 8.0 to 10.6.
- Updated technical architecture documentation to reflect Astro 7.

## [2.0.0] - 2026-10-30

### Added
- Migrated frontend build architecture to **Astro** (`output: 'static'`, `build.format: 'file'`) shipping 0 KB of client framework JavaScript.
- Created `src/layouts/BaseLayout.astro` and reusable components (`Header.astro`, `Footer.astro`, `CookieConsent.astro`, `RwandaBanner.astro`), consolidating 25 duplicated HTML shells into a single source of truth.
- Implemented Zod-validated Astro Content Collections (`src/content.config.ts`) across `caseStudies`, `services`, `company`, `insights`, and `system` collections (`src/content/`).
- Replaced 309 KB of legacy jQuery plugins (`jquery.min.js`, `owl.carousel.min.js`, `jquery.isotope.min.js`, `jquery.magnific-popup.min.js`, `scripts.js`, `header-mobile.js`) with a lightweight, dependency-free Vanilla ES6+ controller (`public/js/site-ui.js`) and Vanilla ES6+ `public/js/contact-form.js`.
- Authored dedicated, regulatory-compliant content for `/404`, `/privacy` (Kenya DPA 2019, Rwanda Law No. 058/2021, GDPR), `/terms`, and `/responsible-disclosure`.
- Added local Vite middleware in `astro.config.mjs` mirroring `vercel.json` clean-URL rewrites and redirects during `astro dev` and `astro preview`.
- Added deterministic migration and modernization scripts (`execution/migrate_to_astro.py`, `execution/modernize_astro_site.py`) and Node gate test suite `tests/astro-build.test.js`.
- Completed the 6-Document Gate with `docs/BACKEND_SCHEMA.md`, `docs/IMPLEMENTATION_PLAN.md`, `docs/DECISIONS.md` (ADR-001 & ADR-002), and root `README.md`.

### Changed
- Fixed broken Bootstrap `.col-lg-6` grid nesting on `/about-us` (`src/content/company/about-us.json`), replaced legacy stock template counters (`330+ active Clients`, `850+ projects done`, `10+ Glorious Years`) and progress bars with authentic AJNETWORKS delivery metrics (`20+ Production Systems`, `5 Core Practice Pillars`, `2 East African Hubs`, `100% Security-First Delivery`), removed commented-out dummy team members, and corrected founder portrait aspect ratio and link styling.
- Updated `execution/test_brand_links.py`, `execution/eval_brand_seo.py`, and `execution/comprehensive_audit.py` to evaluate the compiled `dist/` directory.
- Updated `.github/workflows/ci.yml` to build the Astro site and run both Node and Python gate test and eval suites in CI.

## [1.2.0] - 2026-08-16

### Added
- Created Sanity Headless CMS content architecture in `services/cms/` with schemas for `post`, `caseStudy`, `service`, `teamMember`, and `siteSettings`.
- Created comprehensive non-technical editorial and operations guide in `services/cms/README.md`.
- Added honeypot bot trap (`bot_field`) and in-memory IP rate limiting to `/api/contact.js` and `company/book-consultation.html`.
- Added automated audit and verification script `execution/optimize_scripts_and_tracking.py`.
- Added new Contact API test suite covering Honeypot bot mitigation and invalid email validation in `api/contact.test.js`.

### Changed
- Fixed `package.json` dev script recursion issue by providing direct static serving and test/audit commands.
- Removed duplicate placeholder `G-XXXXXXXXXX` tracking tag across all 21 HTML pages, ensuring clean Google Consent Mode v2 execution.
- Guarded LinkedIn Insight tag against invalid placeholder partner ID executions.
- Pruned unreferenced legacy JavaScript plugins (`easypiechart.min.js`, `jquery.countdown.min.js`, `jquery.singlePageNav.js`, `rev-script-2.js`, `rev-script-3.js`, `Drift.min.js`, `royal_preloader.min.js`).

## [1.1.0] - 2026-07-19

### Added
- Created GitHub Actions CI workflow (`.github/workflows/ci.yml`) for automated gate testing and SEO evaluation on PRs and pushes.
- Established official 6-document documentation suite under `docs/` (`PRD.md`, `TRD.md`, `APP_FLOW.md`, `UI_UX.md`, `ARCHITECTURE.md`, `CHANGELOG.md`).
- Added asset minification script `execution/build_minified_assets.py` producing `style.min.css`.
- Added Vercel serverless contact API handler `api/contact.js`.
- Configured security headers (CSP, HSTS, X-Frame-Options, X-Content-Type-Options) in `vercel.json` and `.htaccess`.

### Changed
- Standardized all social links to official company handles (`Facebook`, `LinkedIn`, `YouTube`, `Pinterest`).
- Unified JSON-LD structured data (`Organization`, `WebSite`, `BreadcrumbList`) across all 21 HTML pages.
- Updated core HTML templates to reference `style.min.css` in production.

## [1.0.0] - 2026-05-19
- Initial release of AJNETWORKS enterprise platform site.
