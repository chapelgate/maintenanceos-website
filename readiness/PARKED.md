# PARKED.md - Council Minutes G-Cloud Document Pack

## Legal Sign-Off (deferred)

Legal sign-off for the G-Cloud document pack (SUPPORT-MODEL.md, SERVICE-DEFINITION.md, DPIA-TEMPLATE.md, PRIVACY-NOTICE.md, RETENTION-SCHEDULE.md, UK-RESIDENCY.md) is parked here per BRIEF.md rule: "legal sign-off goes to PARKED.md". No signing, publishing, or submitting was performed.

### Parked items

| Item | File | Reason |
|------|------|--------|
| Legal sign-off | All 6 pack files | Requires review by a qualified solicitor before use |
| Pricing | SUPPORT-MODEL.md | Pricing determined per G-Cloud call-off contract |
| Support hours | SUPPORT-MODEL.md | Not documented in estate files |
| Out-of-hours contact | SUPPORT-MODEL.md | Via council DPIA on-call rota (PARKED row) |
| DPO contact | PRIVACY-NOTICE.md | Not documented in estate files |
| DPIA sign-off | DPIA-TEMPLATE.md | DPO advice provider/acceptance not documented |

### Free route around parked items

Each document is marked as DRAFT and states "requires review by a qualified solicitor before use." GAP markers identify items not documented in estate files. Pack proceeds to council review with GAPs noted; legal sign-off remains parked until solicitor review.- 2026-12-03 08:03 RELEASE: Claude hold lifted by Andy direct (t3767u). omniroute claude conn e3fb319a is_active=1 (router_ops apply_changes, snapshot combo-snapshots/omniroute-20261203-080241.json). lane-failover.sh chain adds opus then sonnet. omniroute-b's claude token has expired, so B stays dead for claude until it is re-signed.
- 2026-12-03 08:45 CYBER-SECURITY-OWNER | Dell firewall is OFF (ufw ENABLED=no). Needs sudo, so it's Andy's. Proposal: `sudo ufw default deny incoming && sudo ufw allow from 192.168.1.0/24 to any port 20140 proto tcp && sudo ufw enable` (keeps the OmniRoute front proxy reachable from the LAN only; Tailscale is userspace, so it's unaffected). Also Andy: confirm the home router has no port forwards to 192.168.1.141.
- 2026-12-03 08:50 GMT eggbot: Claude off failover chain until 13:00 GMT (out of credits, Andy 08:45 via CEO; probe 429). state/claude-off-until; 3 job MODELs grok-4.7 until 13:00, timer eggbot-claude-restore-1300 restores.
- 2026-12-03 09:00 CYBER-SECURITY-OWNER | Quantum-Readiness Check service (readiness/quantum-readiness-service-outline.md): before client use, Andy needs professional indemnity insurance (spend) and a client scanning-authorisation letter or contract template (legal). Draft only; no outreach.
- 2026-12-03 09:1x rootcause-.job-cso-fix-maintenanceos-phone-line-canary-20261121-20261203: PARKED — implement the focus3-gate.sh fix from factory-tasks/rootcause-.job-cso-fix-maintenanceos-phone-line-canary-20261121-20261203/out/GATE-FIX.md (explicit MERGED_SHA label, realsha() must search the task ./repo, MERGED-ON-GITHUB validation on MERGED_SHA, council GOs bound to MERGED_SHA, fail-closed) plus its regression test, via a separate council-reviewed PR; no resume of the unit job until that lands.

- golden line digest email send needs app password or Entra app (Andy item); cleaned copies left in outbox

## Citizen Agent A5 availability soak (gate-a-citizen-agent-20261202)

Parked 2026-12-03: 72h soak / 99.6% availability is Andy-only production soak. BRIEF forbids prod deploy; synthetic-only. Evidence: factory-tasks/gate-a-citizen-agent-20261202/out/raw/A5-park-20261203-120013-output.log at SHA 2fd466b2781e9c5f327bc1a3aef65daa48bd9134.
- 2026-12-03 16:00 GMT eggbot: lane-failover.sh claude skip is now credential-driven (zf_claude_ok: cached 10-min OmniRoute probe + reset_at), replacing the 13:00 clock. Claude 429 until 17:59 UTC. council-v2-build, control-plane-p2, chief-teardown MODEL=xai/grok-4.7.
- 2026-12-03 16:05 GMT eggbot: SuperGrok xai lane out of credits (spending-limit). Spend, so parked as ANDY-REGISTER B-SUPERGROK-CREDITS. Free route: estate-coding/cursor-api.

- 2026-12-03 16:35 GMT rootcause-.job-fix-findings-information-rights-complaints-20261123: PARKED — implement the focus3-gate.sh fix from factory-tasks/rootcause-.job-fix-findings-information-rights-complaints-20261123-20261203/out/GATE-FIX.md (explicit MERGED_SHA label, realsha() must search the task ./repo, MERGED-ON-GITHUB validation on MERGED_SHA, council GOs bound to MERGED_SHA, fail-closed) plus its regression test, via a separate council-reviewed PR; no resume of the unit job .job-fix-findings-information-rights-complaints-20261123 until that lands.

## python-script-bot disk_guard.py (parked-duplicate) — 2026-12-03

- Item: estate-scripts/disk_guard.py adopt into a live timer
- Reason: duplicates existing user timers disk-guard.timer (10 min), disk-alert.timer (15 min), estate-disk-monitor.timer (15 min). Raw capture: factory-tasks/python-script-bot/out/raw/disk-timers-20261202-163221.txt (list-timers + systemctl --user cat of those three units).
- Decision: PARKED as parked-duplicate. Keep the script for read-only/consolidate reports; do NOT install a fourth timer. Free route: rely on the three existing timers; optional ADOPT-PROPOSALS later only if those timers are retired.
- Never deletes; no live wiring by python-script-bot.
- [ ] 2026-12-03 17:52 GMT PARKED-CURSOR-QUOTA (spend): the OmniRoute cursor-api lane (auto-intelligence and auto) returns "Cursor returned an empty turn (often usage/quota exhausted)". Raising Cursor limits is spend, so Andy decides. The free route around it: claude (from 17:59Z), estate-coding (nemotron-ultra) and mac gpt-oss. (dr eggbot)

## 2026-12-03 — Cyber Security Owner — MaintenanceOS Website public history leak (MOSW-F103)
Andy decision needed: purge factory-tasks/ estate job logs from chapelgate/maintenanceos-website PUBLIC git history (git filter-repo + force-push, rewrites every SHA; breaks open PRs/forks) OR make repo private. Key rotation goes to eggbot regardless. Evidence: factory-tasks/cso-fix-maintenanceos-website-open-findings-20261121-20261203/out/TRIAGE-MOSW-F101-F102-20261203-181708.md

- [ ] 2026-12-03 18:27 GMT · MOSW-F103 (maintenanceos-website, PUBLIC): the live OmniRoute key and estate job logs are in git history. A history purge (filter-repo + force-push) and/or making the repo private needs Andy. Free route: rotation (factory-tasks/council-omniroute-key-rotation-mosw-f103-20261203) makes the leaked value dead, and PR #727 stops new factory-tasks/ files being tracked. Triage: factory-tasks/cso-fix-maintenanceos-website-open-findings-20261121-20261203/out/TRIAGE-MOSW-F101-F102-20261203-181708.md

## 2026-12-03 21:15 uploader-check: list new Instagram account tism.maxxing (from reel DfghxaLt3Ey)
- Why parked: the Dell holds no Composio key, and listing spends against the $1 total Composio cap (ledger dell-services/uploader-check/composio-spend.tsv).
- Route-around: dr eggbot lists it through Composio ScrapeCreators on its next wake within the cap, appends reel-list.tsv/uploaders.tsv and restarts reel-bulk-scrape. Free fallback: the reel itself is already processed by video-intake.

## 2026-12-03 21:15 uploader-check: list new Instagram account networkchuck (from reel DgPpZYGhchu)
- Why parked: the Dell holds no Composio key, and listing spends against the $1 total Composio cap (ledger dell-services/uploader-check/composio-spend.tsv).
- Route-around: dr eggbot lists it through Composio ScrapeCreators on its next wake within the cap, appends reel-list.tsv/uploaders.tsv and restarts reel-bulk-scrape. Free fallback: the reel itself is already processed by video-intake.

## 2026-12-03 21:15 uploader-check: list new Instagram account elder_plinius (from reel DgQ6pEVT6oo)
- Why parked: the Dell holds no Composio key, and listing spends against the $1 total Composio cap (ledger dell-services/uploader-check/composio-spend.tsv).
- Route-around: dr eggbot lists it through Composio ScrapeCreators on its next wake within the cap, appends reel-list.tsv/uploaders.tsv and restarts reel-bulk-scrape. Free fallback: the reel itself is already processed by video-intake.
- 2026-12-04 00:41 GMT [eggbot, CEO 00:42 relay of Andy voice order] Extra NVIDIA API keys or accounts created to get round rate limits: legal risk (provider terms), parked. Free route in use: per-job fair-share token budgets on the one shared key (module 12, readiness/PYTHON-CONVERSION-PROGRAMME.md).

## B-A5-CM moved (4 Dec 01:50 GMT, dr eggbot)
B-A5-CM is no longer parked: dell soak, andy t854u ("can you not host it on the Dell?", CEO chat 01:42 GMT). The 72h soak runs on the Dell as unit cm-soak-dell, tailnet-only (no funnel, no dns, no spend), at the frozen sha in factory-tasks/cm-release-head-20261204/out/CM-RELEASE-HEAD.md. Proof is readiness/CM-SOAK-72H.md.

- [ ] 2026-12-04 04:32 UTC · MOSW-F103 OmniRoute key rotation needs omniroute restart: plan at /home/andy/chapelgate/factory-tasks/council-omniroute-key-rotation-mosw-f103-20261203/out/ROTATION-PLAN.md. The old key is the OMNIROUTE_API_KEY env (master key) of both NEVER-TOUCH containers omniroute and omniroute-b, not an /api/keys store key, so the allowed key API cannot revoke it. It needs an env change plus recreate of both containers (Andy only). Evidence: out/CONSUMERS.md, out/raw/omniroute-container-env-match.log. (dr eggbot job)

## 4 Dec 08:50 GMT, dr eggbot (public chief 08:15 CSO adds)
- **chapelgatehome.uk TLS expired** at 22:55 GMT on 2 Dec. This covers both the bare domain and www. The issuer is Let's Encrypt YR2.
  - The site is externally hosted on 20i/StackCP shared hosting: 185.151.30.169 / 2a07:7800::169, NS ns1-4.stackdns.com, Apache. It is not on any estate machine, so no bot can run ACME for it.
  - Likely root cause: `http://chapelgatehome.uk/.well-known/acme-challenge/test` returns **403**, not 404. An .htaccess or security rule is blocking the HTTP-01 challenge path, so the host's free auto-renew fails. There is no CAA record, so that is not the cause.
  - Free route, which needs the StackCP portal login:
    1. In StackCP, go to Manage Hosting > chapelgatehome.uk > SSL/TLS and reissue the free Let's Encrypt SSL.
    2. If it fails again, remove or allow-list the /.well-known/acme-challenge/ block in .htaccess, then retry.
  - £0, no DNS change. Proof after the fix: `openssl s_client -connect chapelgatehome.uk:443 -servername chapelgatehome.uk` and the same for www, showing a notAfter in the future.
- **MT 2-test failure, "Errno 107 /home/andy/.cache/huggingface/hub"**: this is not a separate mount. ~/.cache/huggingface is a symlink to /mnt/d/caches/dell-root-moved-20261126/huggingface, so it is the same dead /mnt/d FUSE mount as ANDY-REGISTER A-MNTD-REMOUNT.
  - Exact fix (root): `sudo umount -l /mnt/d && sudo mount /mnt/d`.
  - There is no free route without root. Re-pointing HF_HOME would mean re-downloading the models and touching the MT loop, which is frozen.
  - Proof after the remount: `ls ~/.cache/huggingface/hub`, then rerun the 2 MT tests raw.
2026-12-01 job-council-commercial-viability failed: PREFLIGHT FAIL taskdir does not exist: factory-tasks/council-commercial-viability-20261123, unit exited status=2/INVALIDARGUMENT (no relaunch, public chief teardown)
2026-12-01 job-restore-drill failed: PREFLIGHT FAIL taskdir does not exist: factory-tasks/restore-drill-20261120, unit exited status=2/INVALIDARGUMENT (no relaunch, public chief teardown)
2026-12-01 job-rootcause-rt15-05-legal-case-management failed: PREFLIGHT FAIL taskdir does not exist: factory-tasks/rootcause-rt15-05-legal-case-management-20261123, unit exited status=2/INVALIDARGUMENT (no relaunch, public chief teardown)
2026-12-01 rh-test-test-8oclock failed: Routine Hub test/test-8oclock exited status=2/INVALIDARGUMENT at 2026-12-01 08:00 (later run 10:51 finished) (no relaunch, public chief teardown)
2026-12-01 rt15-10-business-evidence-wallet failed: PREFLIGHT FAIL taskdir does not exist: factory-tasks/redteam15-20261113/10-business-evidence-wallet, unit exited status=2/INVALIDARGUMENT (no relaunch, public chief teardown)
2026-12-01 rt15-12-information-rights-complaints failed: PREFLIGHT FAIL taskdir does not exist: factory-tasks/redteam15-20261113/12-information-rights-complaints, unit exited status=2/INVALIDARGUMENT (no relaunch, public chief teardown)

## 2026-12-04 10:40 GMT - Hermes Handoff Test BLOCKED
- **Test**: Dell to Hermes and back harmless no-op handoff test per BRIEF.md step 3
- **Agent**: Hermes
- **Expected**: Hermes writes HANDOFF-TEST-HERMES-<UTC>.md in readiness/handoffs/from-hermes/ with hostname and date
- **Blocked**: No Hermes service/process found on Dell (no systemd units, no running processes, no reachable API/queue)
- **Reach paths checked**: systemd user units, ps aux, dell-services/, jobs-work-dell/readiness/
- **Andy item**: Hermes not deployed/accessible from this Dell — requires Andy decision on Hermes deployment or reachability

## 04 Dec 2026 22:40 GMT — focus3-gate.sh defect fix (from rootcause-job-fix-findings-chapelgate-multilingual-transcribe-20261202-20261204, disposition b)
- **Agent**: estate gate owner (rootcause job wrote out/GATE-FIX.md at /home/andy/chapelgate/factory-tasks/rootcause-job-fix-findings-chapelgate-multilingual-transcribe-20261202-20261204/out/GATE-FIX.md; NOT applied by that job)
- **Expected**: done gate should accept the merged unit (PR #748, merge ed75bb5b... on GitHub main)
- **Blocked**: focus3-gate.sh realsha() scans only repos/*, jobs-work-dell, estate-scripts globs (misses factory-tasks/**/repo/.git clones), demands a readiness/MERGED-ON-GITHUB.tsv row the unit BRIEF never mandates, and cross-checks councils against the merge SHA while the BRIEF mandated councils at exact head SHA f6efe756...
- **Reach paths checked**: gate source lines 8/12/16/20-24; live gate output re-run; fail-closed fix simulated in out/raw/gatefix-simulation-20261204-221446-output.log (real SHA accept, invented SHA reject)
- **Andy item**: approve + apply the fail-closed gate fix in GATE-FIX.md (estate gate owner territory). No spend, no deletes, no unit code touched; the stopped unit stays stopped.
- [ ] 5 Dec 2026 PentAGI terminals 14-22 on 0.0.0.0:28028-28045 likely LAN-reachable: firewall deny in DOCKER-USER + rebind to 127.0.0.1 needs root, Andy's yes. Spec: readiness/PENTAGI-EXPOSURE-20261205.md
  - 6 Dec 00:53 GMT: the 9 containers (pentagi-terminal-14..22) are STOPPED on Andy's own yes (CSO card answer 'stop the 9 containers now', relayed 00:52). Stop only, nothing removed; ss shows no listeners on 28028-28045. STILL PARKED: the DOCKER-USER drop (needs root) and the rebind to 127.0.0.1 (pentagi spawns terminals on 0.0.0.0).
  - 6 Dec 01:08 GMT: root cause fixed. pentagi recreated with DOCKER_PUBLIC_IP=127.0.0.1 (old container renamed pentagi-bak-eggbot-20261206-0118, not removed); all terminals now bind 127.0.0.1. Only the DOCKER-USER drop (root) stays parked, as belt and braces.
- [ ] 6 Dec 2026 rehearsal F002/F003: TLS certificates EXPIRED on chapelgatehome.uk and www.chapelgatehome.uk. Renewal is in the hosting panel (Andy's login); after renewal re-run cyber-ceo check_tls_crypto.py. (Andy go 01:05 via CSO, parked: needs his hosting login)
- [ ] 6 Dec 2026 MT-DAST-01 (multilingual transcribe, patched-reverify) not queued: the MT freeze stays.

## 2026-12-06 - Council DR Host (dr-councils-20261124)
- Item: council DR host, for Andy
- Reason: BRIEF.md item 4 - any extra host or spend goes in PARKED.md as "council DR host, for Andy"
- Nothing bought

