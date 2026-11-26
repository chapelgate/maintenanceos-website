# Evidence — teardown-am-20261125 (26 Nov 2026)

Commit SHA: fa98a31f7203ee740b897b00cccbb084eac585d2 (doc-only, jobs-work-dell readiness/teardown-am-20261125/; `git cat-file -e` OK; out/raw/SHA)
Items: 6/6 closed (A-F). Council GO at that SHA: out/council/council-A-estate-coding.md (GO), out/council/council-B-mac-gpt-oss-120b-6c26a277.md (GO).

- A D462: out/D462-ROOTCAUSE.md; out/raw/sha-check.txt + sha-check-full-20261126-121522-output.log (exit 0 in sha-check-full-20261126-121522-exit-code.txt) — git cat-file -e in repos/chapelgate-council-minutes for every cited SHA; 7da828855c34f1de27bc865f83dd2c540066bf3d EXISTS, 1 row in MERGED-ON-GITHUB.tsv.
- B relaunch: out/RELAUNCH.md (PSCA 2ab9fa62 stalled, LCM 16447413 stalled -> dr eggbot relaunch).
- C D460: out/raw/green-run.txt + green-run-20261126-121753-output.log (exit 0) — runners 29 online/28 offline; green run 45576376986 head f9e77cf2bfe6e1f567f6c6782ee287c5d29faad2 success; newest green 45758167921 head efa7c6d1b52dfba5b5216347c2c23dde649ab99f.
- D D410/D360: out/raw/gtm-30.txt (30/30 DRAFT-or-GAP); out/raw/hcv-732ccd5d-tests.txt (2047 pass / 123 fail / 2170 total at 732ccd5d82ce22c3aa543329ed5417ae5b0006b1).
- E teardown.sh: section 1c per-product video status (read-only); bash -n exit 0 out/raw/teardown-bashn-20261126-122655-output.log; backup teardown.sh.bak-20261126-042739; output TEARDOWN-2026-11-26-am.md lines 119-120.
- F: pr-cite-check-final-20261126-044223-output.log (verified=71 notfound=0, exit 0 in -exit-code.txt); changelog-gen-test-20261126-122758-output.log (exit 0, changelog latest.json written).
