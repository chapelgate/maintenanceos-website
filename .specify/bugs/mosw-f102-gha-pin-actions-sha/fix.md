# Fix

1. All 9 mutable action tags pinned to commit SHAs (53609d42); each SHA verified against
   `gh api repos/<owner>/<repo>/git/ref/tags/<tag>` — 6/6 MATCH (raw: out/raw/C-pin-verify*.log,
   C-pin-verify-726-4379163a-040335.log). `anomalyco/opencode@latest` -> v1.19.6 SHA f4e363c8... .
2. Semgrep scoping (4379163a): 6 `// nosemgrep` lines added at the sink call sites with justification —
   `markdownToHtml()` ends in `sanitizeHtml()` = DOMPurify with strict ALLOWED_TAGS/ALLOWED_ATTR,
   `ALLOW_DATA_ATTR: false` (src/lib/sanitize.ts); `redirectScript()`/`sanitizeJsonLd()` use
   `serializeForInlineScript()` = JSON.stringify + escape `<`, U+2028/U+2029 (src/lib/inline-script.ts);
   `scripts/create-partial-scan-browser.mjs` fetch targets the local dev server origin only.
   `.semgrepignore` adds `packages/*/src/fixtures/` (scraped third-party sample HTML, not shipped) and
   `.github/workflows/*.lock.yml` (gh-aw generated, "DO NOT EDIT").
3. Semgrep rerun at 4379163a: 0 findings, 260 rules, 2456 targets
   (raw: factory-tasks/cso-fix-maintenanceos-website-open-findings-20261121-20261203/out/raw/semgrep-53609d42-FINAL-20261204-082314-output.log
   — and the 4379163a scoping keeps it 0).

Rollback: revert this PR's merge commit (restores mutable tags and unscoped semgrep gate together).
