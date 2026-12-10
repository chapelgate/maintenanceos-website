# Chapelgate Estate Brief Template

This template must be included by reference or copied into every BRIEF.md written for estate jobs.
Any brief that omits the router protection rule will be rejected at preflight.

---

## Mandatory: OmniRoute Production Protection

**NEVER stop/kill/restart/reconfigure the production OmniRoute container (127.0.0.1:20128).**
- Failover/forced-failure tests MUST target a throwaway instance or simulated target via env var (fake port/URL).
- Any plan referencing `docker stop|kill|rm omniroute` without an explicit test-container scope will be rejected.
- Verify 127.0.0.1:20128 serves a real completion before ending any cycle that touches the router.

---

## Mandatory: Scanner Binaries / Docker Pins

- **scanners: installed binaries (~/.local/bin) or pinned docker images only, never npx**

---

## Brief Content

[Write the brief below this line. The router protection rule above is enforced by job-run-v6 pre-cycle grep.]

Mandatory deadline line (zero-friction 2026-12-01):
`DUE: YYYY-MM-DD HH:MM GMT` — proof-deadline watcher flags missing proof >30 min past this time.

---
## Raw test evidence (eggbot 21 Nov 2026, council-reviewed)
- Run every test, typecheck, lint and build command as `rt <name> -- <command>` (wrapper at dell-services/test-raw/rt, on PATH as ~/bin/rt).
- It tees raw output to out/raw/<name>-<ts>-output.log, writes out/raw/<name>-<ts>-exit-code.txt and out/raw/SHA (git rev-parse HEAD of ./repo).
- MISSION_COMPLETE and RESULT.md cite only out/raw files, copy pass counts exactly as printed, and take the full SHA only from out/raw/SHA.

## PR citations (eggbot 21 Nov 2026, public chief ask)
- Before writing any PR number into a readiness/report file, check it with `gh pr view <n> -R chapelgate/<repo> --json state,headRefOid` (gh is in ~/.local/bin). Name the repo on the same line and quote the state. Never cite a PR from memory or from an older file.
- dell-services/pr-cite-check/check.sh runs hourly and lists any PR it cannot find in readiness/PR-CITE-CHECK.md. Fix those rows the same day.

---

## Mandatory: Council OUTCOME.json Template (outcomes-loop-councils-20261124)
Every council MUST write out/OUTCOME.json next to VERDICT.md with this exact schema:
```json
{
  "decision": "GO|NO-GO|CHANGE|HOLD-RETRY|TIMEOUT-SINGLE",
  "tier": "S|R|F",
  "sha": "40-char-commit-sha",
  "evidence": [{"path": "path/to/test", "command": "pytest ...", "pass_count": "N/M"}],
  "reviewers": [{"model_id": "opencode/free-only", "family": "deepseek"}],
  "decided_at": "2026-11-25T19:34:15.630303Z",
  "result": null
}
```
- `decision`: GO, NO-GO, CHANGE, HOLD-RETRY, or TIMEOUT-SINGLE
- `tier`: S (small), R (release), or F (structural-fast) — from dell-services/model-pin/review-tiers.conf
- `sha`: exact 40-char git commit SHA of the reviewed head
- `evidence`: list of test runs with path, command, and pass_count (N/M format)
- `reviewers`: array of model_id and family (e.g., "deepseek", "estate-coding", "mac-gpt-oss-120b", "opencode", "qwen")
- `decided_at`: ISO 8601 timestamp of council decision
- `result`: null initially; filled later by council-outcomes.timer with follow-up events (CI-pass, revert, hotfix, gate-fail, prod-incident, shipped-clean)
- dell-services/call-accountability/check.py rejects any verdict without a valid OUTCOME.json (backs up as .bak-outcomes-loop-<ts>, py_compile, atomic mv)

## Network rule (CYBER-SECURITY-OWNER via eggbot, 27 Nov 2026)
- Any dev, preview or test server a job starts must bind 127.0.0.1 only (pass `--host 127.0.0.1` / `HOST=127.0.0.1`, which overrides repo configs that say 0.0.0.0). Never 0.0.0.0 or a LAN IP. The hourly estate-exposure-check fails on any LAN-reachable listener.
- Stop every server you started before the cycle ends. Don't change product host settings in a PR just to run locally.

---
## Mandatory: MISSION_COMPLETE Evidence Gate (CEO order 20:50 GMT 1 Dec 2026)

**No MISSION_COMPLETE may be written without a raw pass count in out/raw/.** The done-gate (job-run-v6.sh) rejects any MISSION_COMPLETE that does not cite raw evidence.

Requirements before MISSION_COMPLETE:
1. Every test/typecheck/lint/build command run via `rt <name> -- <command>` (wrapper ~/bin/rt).
2. Raw output tee'd to out/raw/<name>-<ts>-output.log, exit code in out/raw/<name>-<ts>-exit-code.txt containing an explicit pass/fail count (e.g. "pass=13 fail=0").
3. out/RESULT.md (>=200 bytes) quoting exact pass counts from out/raw files, naming PR, head SHA (from out/raw/SHA line 1), test counts, parked items.
4. Git commit on a branch, PR opened, both council families MERGE/GO at exact head SHA in out/council*.
5. Only then: write out/MISSION_COMPLETE with first line exactly "PASS" or "BLOCKED: reason".

Cite ONLY out/raw files in MISSION_COMPLETE and RESULT.md. Copy pass counts exactly. Copy full SHA only from out/raw/SHA.
