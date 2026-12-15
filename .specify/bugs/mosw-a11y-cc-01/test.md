# MOSW-A11Y-CC-01 Test

## Commands
```
npm run build
npm run lint
npm run typecheck
npm test
pa11y http://127.0.0.1:18493/{,features/,compare/,pricing/,create/,contact/,demo/} -c out/pa11y.json -r json
```

## Raw Evidence
- Before scan: `out/raw/pa11y-before-home-20261215-143558-output.log` (3 color-contrast errors on `/`)
- After scans (all `[]`, exit 0):
  - `out/raw/pa11y-after-c2-home-20261215-150859-output.log`
  - `out/raw/pa11y-after-c2-features-20261215-150904-output.log`
  - `out/raw/pa11y-after-c2-compare-20261215-150908-output.log`
  - `out/raw/pa11y-after-c2-pricing-20261215-150912-output.log`
  - `out/raw/pa11y-after-c2-create-20261215-150915-output.log`
  - `out/raw/pa11y-after-c2-contact-20261215-150918-output.log`
  - `out/raw/pa11y-after-c2-demo-20261215-150922-output.log`
- Build: `out/raw/build-c2-20261215-150835-output.log` (exit 0, 103 static pages)
- Lint: `out/raw/lint-c2-20261215-150918-output.log` (exit 0, 0 errors)
- Typecheck: `out/raw/typecheck-c2-20261215-150931-output.log` (exit 0)
- Tests: `out/raw/test-c2-20261215-150934-output.log` (`# pass 655`, `# fail 0`, exit 0)

## Results
- `pa11y` (axe, WCAG2AA) returns `[]` (exit 0) across all 7 sampled routes (`/`, `/features/`, `/compare/`, `/pricing/`, `/create/`, `/contact/`, `/demo/`).
- Mobile CLS (`412x823`) measured `0` across `/`, `/pricing/`, `/create/`, `/contact/` with cookie consent banner mounted.
- Build, lint, typecheck, and all 655 unit/contract tests pass with exit 0.

## Verdict
verified
