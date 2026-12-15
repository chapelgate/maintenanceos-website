# Test

- `npm audit`: vulnerabilities high=0 critical=0 total=0.
- `node --test scripts/static-export-serve.test.mjs`: headers match DESIRED_HTTP_HEADERS / CONTENT_SECURITY_POLICY_HTTP; live fetch returns X-Frame-Options DENY and CSP frame-ancestors.
- `npm run lint`, `npm run typecheck`, `npm run build`, `npm test` green.
- M3: grep integrations page for "No revoke control on this page today"; ZAP evidence was that phrase, not SQL.

Verdict: verified
