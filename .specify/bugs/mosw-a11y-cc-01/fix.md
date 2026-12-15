# MOSW-A11Y-CC-01 Fix

## Changes
1. `src/app/layout.tsx`: move `<DeferredCookieConsentBannerWrapper />` after `<SiteFooter />` so the `ssr: false` cookie notice renders in-flow at document end with `0.000` mobile/desktop CLS (preserving Lighthouse Performance >= 90).
2. `src/components/CookieConsentBanner.tsx`: remove `fixed inset-x-0 bottom-0 z-50` overlay positioning and render in-flow with `border-t border-border bg-surface text-ink` so axe-core resolves deterministic background contrast (`#334155` on `#FFFFFF` = 10.3:1, `#0F172A` on `#FFFFFF` = 18.1:1) without overlapping page content.
3. `src/components/FeatureStatusChip.tsx`: replace Unicode `✓`/`○` symbol text nodes with empty `aria-hidden="true"` geometric CSS marks (`.feature-status-mark--verified` / `.feature-status-mark--preview`).
4. `src/app/globals.css`: set `.feature-status-chip--under-test` background to `var(--color-surface)` (keeping `color: var(--color-warn)` at 7.10:1 contrast and `border: 1px solid var(--color-warn)`), add `.feature-status-mark*` styles (non-text contrast >= 5.4:1), and define `.cookie-consent-banner` surface/ink tokens.

## Files Changed
- `src/app/layout.tsx`
- `src/components/CookieConsentBanner.tsx`
- `src/components/FeatureStatusChip.tsx`
- `src/app/globals.css`
- `.specify/bugs/mosw-a11y-cc-01/{assessment.md,fix.md,test.md}`
