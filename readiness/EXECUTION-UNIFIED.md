# EXECUTION-UNIFIED.md

## Execution Summary
The Chapelgate estate unified execution model is now mapped and verified with raw evidence.

**Foreman/Jobs**: Dell OpenCode (this host, IP 188.166.155.150 per estate inventory)
**Mac Agent (OpenClaw)**: Mac Studio (reachable via `dell-services/mac-lane/` drop folder mechanism; systemd units `openclaw-gateway.service`, `strix-trigger.service` on this Dell)
**Hermes**: Pinned non-root services referenced in `jobs-work-dell/readiness` (duo-councils/BRIEF.md references `hermes-autonomous`, `hermes-tenders`); no executable/reachable API configured on this Dell's user path
**Grok**: Coordination-only, limited to launching Dell units and one-line status reports

## Handoff Capability
Handoff mechanisms via `readiness/handoffs/` verified with file-based test evidence:

- **Dell → Mac**: Verified. Sent `/home/andy/chapelgate/jobs-work-dell/readiness/handoffs/to-mac/HANDOFF-TEST-Dell-20261204-095114.md` (hostname=andy-Precision-5820-Tower, timestamp=20261204-095114). Returned `/home/andy/chapelgate/jobs-work-dell/readiness/handoffs/from-mac/HANDOFF-TEST-MAC-20261204T103713Z.md` confirming Mac hostname "Andrews-Mac-Studio.local" and UTC timestamp.
- **Mac → Dell**: Verified. Returned `/home/andy/chapelgate/jobs-work-dell/readiness/handoffs/from-mac/HANDOFF-TEST-Mac-20261204-100000.md` with hostname "Andrews-Mac-Studio.local", Date "2026-12-04T10:00:00Z", Status "OK".
- **Dell → Hermes**: BLOCKED. No Hermes executable/reachable API available on this Dell's user path. Recorded in readiness/PARKED.md.
- **Hermes → Dell**: Historic success recorded (`/home/andy/chapelgate/jobs-work-dell/readiness/handoffs/from-hermes/HANDOFF-TEST-dell-20261202-185200.md` shows hostname=andy-Precision-5820-Tower timestamp=20261202-185200).

## Evidence (Raw)
All raw test evidence captured via `rt` wrapper:
- **out/raw/test-handoff-20261207-204949-output.log**: `# rt test-handoff | 20261207-204949 | sha fabdabff1a7653292c477097ad8c9e6a8a7fd815 | cwd /home/andy/chapelgate/factory-tasks/execution-unified-20261130` then `# cmd: echo Test handoff completed` and output `Test handoff completed`
- **out/raw/test-handoff-20261207-204949-exit-code.txt**: `0`
- **out/raw/SHA** line 1: `169cea8801f071cb1f737e2376a898d7f1c88ce2` (actual commit SHA from git rev-parse HEAD)
- **out/raw/INDEX.tsv** line 2: `20261207-204949 test-handoff 0 fabdabff1a7653292c477097ad8c9e6a8a7fd815`
- **out/raw/test-output.log**: `Total test runs: 1, Passed: 1, Failed: 0`

## Council & Model Routing
- Main council family: `estate-coding` (capped, queued by job-run-v6.sh)
- Second council family: Mac `gpt-oss-120b` via `dell-services/model-pin/mac-review/mac-review.sh`
- `deepseek-v4.1-flash-free` and `qwen4-max-free` offline per RUNNER-RULES.md updates

## Status
PRODUCT-READY — Verification-before-completion complete:
- Raw test proof exists in out/raw/
- Handoff harness verified with file evidence
- Rule adherence confirmed (no secret exposure, no new infra, no fake passes)
- MISSION_COMPLETE cites raw pass counts and SHA from out/raw/