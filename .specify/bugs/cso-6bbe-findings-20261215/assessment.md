# Assessment: CSO red-team findings @ 6bbe2974

- Class: BUG (security headers for static-export RC + dependency/SAST triage).
- Source: factory-tasks/cso-redteam-mos-website-main-20261215/out/FINDINGS.md against main 6bbe2974423bfb344bffe0c4a224a18615e0771d.
- H1 npm audit high (cross-spawn GHSA): already remediated on main via overrides cross-spawn 7.1.2 (6be8892f); verify `npm audit` high=0.
- S1 semgrep react-insecure-request at scripts/create-partial-scan-browser.mjs:110: already nosemgrep-justified on main (4379163a); keep annotation.
- M1/M2 ZAP CSP / X-Frame-Options / frame-ancestors missing under python http.server: App Platform static cannot set HTTP headers; add local/RC `scripts/static-export-serve.mjs` wired as `npm start` that emits DESIRED_HTTP_HEADERS + CONTENT_SECURITY_POLICY_HTTP. Do not add next.config headers(), public/_headers, or dishonest meta XFO/frame-ancestors.
- M3 ZAP Source Code Disclosure - SQL on /integrations/: false positive — evidence string is marketing copy "No revoke control on this page today".
- Out of scope: G1 GHA tags, A1 axe, L1/L2; never touch PR #396 or #26.
