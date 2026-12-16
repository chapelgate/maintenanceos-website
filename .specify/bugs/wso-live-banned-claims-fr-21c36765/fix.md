# Fix

## Change
- Tighten `scripts/live-banned-claims-lib.mjs` exemptions (sourced competitor pricing, penalties, thresholds; frontmatter strip; compare table rows).
- Add regression tests in `scripts/live-banned-claims.test.mjs` and `fixtures/live-banned-claims/bad-seed.mdx`.
- Rephrase `src/content/compare/answerconnect.mdx:68` to remove bare testimonial trigger.

## Out of scope
No deploy, DNS, publish, telephony, or live Stripe changes.