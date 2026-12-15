# MOSW-A11Y-CC-01 Assessment

## Finding
Finding `MOSW-A11Y-CC-01` (medium) from `factory-tasks/goal-hcv-maintenanceos-website-next-in-the-releas-20261215/out/FINDINGS.tsv` (`out/raw/dast-20261215-1339/17-axe_.stdout`):
- `pa11y` (axe-core 4.13, WCAG2AA) reported 3 `color-contrast` errors (`impact: serious`, `needsFurtherReview: true`) on `/` and sampled routes:
  1. Cookie consent banner body paragraph `<p class="mt-1 text-muted">` inside `<section class="cookie-consent-banner fixed inset-x-0 bottom-0 z-50 ...">` — axe-core flagged `elmPartiallyObscuring` because the fixed overlay sat over varying underlying page elements across wrapped text lines.
  2. Two `FeatureStatusChip` decorative status glyphs `<span aria-hidden="true">○</span>` (and `✓` on `/features`) — axe-core flagged single-character symbol glyphs as `color-contrast` needing review.

## Impact
- Automated WCAG 2.2 AA accessibility scans (`pa11y`/axe) fail on `/`, `/features`, and sampled routes.
- Fixed bottom cookie overlay also risks obscuring focused elements below the fold (WCAG 2.2 SC 2.4.11) and must not introduce Cumulative Layout Shift (CLS) when deferred via `ssr: false`.

## Scope
- `src/app/layout.tsx`: place `<DeferredCookieConsentBannerWrapper />` after `<SiteFooter />` so the deferred banner mounts in-flow with zero CLS.
- `src/components/CookieConsentBanner.tsx`: render in-flow with solid `bg-surface` (`#FFFFFF`), `text-ink` (`#0F172A`, 18.1:1), and `text-muted` (`#334155`, 10.3:1).
- `src/components/FeatureStatusChip.tsx` & `src/app/globals.css`: replace Unicode `✓`/`○` glyphs with geometric CSS marks (`.feature-status-mark--verified` and `.feature-status-mark--preview`) and crisp `--color-surface` chip background (`#92400E` on `#FFFFFF` = 7.10:1).
- Untouched: CSP/header work (PR #730), PRs #396/#26, production/DNS/Stripe/legal/secrets.
