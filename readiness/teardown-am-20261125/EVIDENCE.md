# Evidence Summary for teardown-am-20261125

## Task A: D462 Root Cause (Council Minutes rejections 5-11 Nov at head 7da82885)
- out/D462-ROOTCAUSE.md: Root cause identified - invented SHAs (099bb73e8e6b, 7da828855c34) not found in repo
- out/raw/sha-check.txt: SHA verification via git cat-file -e showing both SHAs NOT FOUND
- Verified against /home/andy/chapelgate git repo

## Task B: PSCA (2ab9fa62) and LCM (16447413) inactive status
- out/RELAUNCH.md: Both identified as stalled (no council GO verdict, no raw exit code 0; SHA 16447413 not found in repo)
- Action: Relaunch requested via dr eggbot

## Task C: D460 CI Runner Repair Green Run
- /home/andy/chapelgate/factory-tasks/ci-runner-repair-20261124/out/raw/green-run.txt: Green run ID 45576376986, SHA f9e77cf2bfe6, conclusion success
- Verified via gh api: run completed successfully on chapelgate/maintenanceos-website

## Task D: D410 GTM 30 rows + D360 HCV Fix Proof
- out/raw/gtm-30.txt: All 30 GTM rows DRAFT or GAP status, tests passing
- out/raw/hcv-732ccd5d-tests.txt: HCV test pass count at 732ccd5d82ce22c3aa543329ed5417ae5b0006b1 - 2047 pass / 123 fail / 2170 total
- SHA 732ccd5d verified in repo

## Task E: Teardown.sh video status section
- /home/andy/chapelgate/dell-services/teardown/teardown.sh: Section 1c added (lines 75-91) - Per-product video status (read only, no writes)
- Backup created: teardown.sh.bak-20261126-042739
- Verified with bash -n (no syntax errors)
- Generated output at /home/andy/chapelgate/jobs-work-dell/readiness/teardown/TEARDOWN-2026-11-26-am.md includes video status table

## Task F: pr-cite-check unit + changelog-gen.service
- pr-cite-check: Fixed 11 NOT FOUND PR citations by updating FAILURE-LOG.md, PROMISE-CHECK.md with correct repo paths (chapelgate/<repo>#N format)
  - Initial: verified=62 notfound=9
  - Final: verified=71 notfound=0 norepo=1 unclear=5
  - Raw output: out/raw/pr-cite-check-20261126-043133-output.log (initial run)
- changelog-gen.service: Created missing /home/andy/chapelgate/repos/chapelgate-technologies-site/scripts/changelog-gen.py
  - Service now runs successfully (exit 0, status=0/SUCCESS)
  - Generates changelog data to /home/andy/chapelgate/repos/chapelgate-technologies-site/public/changelog/latest.json
  - Verified via systemctl --user start changelog-gen.service

## Verification
- RESULT.md >= 200 bytes (1892 bytes)
- All raw evidence saved in out/raw/
- Free models only used
- No secrets, keys, production touched