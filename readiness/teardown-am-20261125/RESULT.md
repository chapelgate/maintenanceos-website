# teardown-am-20261125 RESULT (free-only, doc-only) — 26 Nov 2026

Commit SHA: 536bd748c959559781553805d92aa0f305de7d43 (jobs-work-dell, doc-only commit of readiness/teardown-am-20261125/ output docs; verified `git cat-file -e`, saved in out/raw/SHA)

Items closed: 6/6 (BRIEF.md items A-F, each with raw proof path):
- A) D462 root cause + sha check: out/D462-ROOTCAUSE.md, out/raw/sha-check.txt (rt sha-check-full-20261126-121522, exit 0; 7da828855c34f1de27bc865f83dd2c540066bf3d EXISTS in repos/chapelgate-council-minutes)
- B) PSCA 2ab9fa62 / LCM 16447413 status + relaunch list: out/RELAUNCH.md
- C) D460 green CI run: out/raw/green-run.txt (rt green-run-20261126-121753, exit 0; run 45576376986 head f9e77cf2bfe6e1f567f6c6782ee287c5d29faad2 success; newest green 45758167921 head efa7c6d1b52dfba5b5216347c2c23dde649ab99f)
- D) D410 GTM 30 rows: out/raw/gtm-30.txt; D360 HCV at 732ccd5d: out/raw/hcv-732ccd5d-tests.txt (2047 pass / 123 fail / 2170 total, raw count)
- E) teardown.sh per-product video status section 1c: bash -n verified, out/raw/teardown-bashn-20261126-122655-output.log (exit 0); backup teardown.sh.bak-20261126-042739
- F) pr-cite-check 11->0 NOT FOUND: out/raw/pr-cite-check-final-20261126-044223-output.log (verified=71 notfound=0, exit 0); changelog-gen.service 203/EXEC fixed: out/raw/changelog-gen-test-20261126-122758-output.log (exit 0)

Pass counts (raw only): pr-cite-check verified=71 notfound=0 (out/raw/pr-cite-check-final-20261126-044223-output.log); HCV 2047 pass / 123 fail (out/raw/hcv-732ccd5d-tests.txt); GTM 30/30 rows DRAFT-or-GAP (out/raw/gtm-30.txt).

Council GO files (two families, at SHA 536bd748c959559781553805d92aa0f305de7d43, saved in out/council/):
- out/council/council-A-estate-coding.md — VERDICT: GO (family estate-coding)
- out/council/council-B-mac-gpt-oss-120b-6c26a277.md — VERDICT: GO (family mac/gpt-oss-120b)

Parked: none for this doc job. HCV full-green proof is tracked separately in hcv-gate-a1-a2-20261126 (due 18:00); teardown.sh video section folded into 26 Nov am teardown (due 17:00). No secrets, keys, golden/voice line, or production touched.
