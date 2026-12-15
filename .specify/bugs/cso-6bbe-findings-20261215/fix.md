# Fix

1. H1: no further dependency change; confirm `npm audit` reports high=0 / total=0 on current lock with overrides.cross-spawn 7.1.2.
2. S1: retain nosemgrep justification on create-partial-scan-browser.mjs fetch to local origin.
3. M1/M2: add scripts/static-export-serve.mjs (bind 127.0.0.1) applying CSP with frame-ancestors 'none' and X-Frame-Options DENY; point package.json `start` at it; document under docs/security/static-security-baseline.md Local/RC section; assert parity with src/lib/static-security-headers.ts in tests.
4. M3: triage as FP with evidence (phrase + ZAP alert 10099); no copy change required.

Rollback: revert this PR merge commit.
