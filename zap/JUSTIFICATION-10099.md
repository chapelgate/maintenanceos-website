# ZAP 10099 IGNORE — Source Code Disclosure - SQL on /integrations/

## Verdict
FALSE POSITIVE. No SQL source or schema is disclosed.

## Matched evidence (ZAP alert 10099)
- Plugin: 10099 Source Code Disclosure - SQL
- URI: `/integrations/`
- Evidence string returned by ZAP: `revoke control on `
- Origin CSO finding: `cso-redteam-mos-website-main-20261215` FINDINGS.md M3

## Source file:line (marketing HTML, not SQL)
```166:166:src/app/integrations/page.tsx
            <li>No revoke control on this page today — connectors are coming soon</li>
```

```195:195:src/app/integrations/[provider]/page.tsx
            <li>No revoke control on this page today — connector is coming soon</li>
```

## Why ZAP fired
Rule 10099 looks for SQL privilege / DDL phrasing such as `REVOKE … ON`. The
marketing sentence about OAuth-style "revoke control" collides with that
pattern. There is no database statement, connection string, or schema dump on
the page.

## Triage (7Q)
- Q1 attacker use: cannot exfiltrate SQL or DB data from this string → kill finding
- Impact: none (static marketing copy)

## Config
`zap/baseline.conf` sets `10099 IGNORE`. Estate scans must pass
`-c /zap/wrk/baseline.conf` (file copied into the zap-run wrkdir).

## Related note (out of this ignore)
L1 Server banner `SimpleHTTP/...` is local python http.server only, not
production Next/Cloudflare headers.
