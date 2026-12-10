# D462 Root Cause: Council Minutes rejections (job-loop-council-minutes, 24-25 Nov 2026)

## Root cause
The overnight done-gate rejections of `job-loop-council-minutes` were caused by the loop
citing commit SHAs that were not valid 40-char objects in any Dell repo and not present on
GitHub main, plus missing pass counts and missing council GO files:

- 24 Nov 22:43 / 25 Nov 00:13 / 25 Nov 00:38 GMT: cited SHA `a3d8deab1e47` "not a real commit
  in any Dell repo (invented?)", no row in `readiness/MERGED-ON-GITHUB.tsv`, no raw exit 0,
  0 council GO files.
- 25 Nov 07:03 / 07:43 GMT: cited SHA `099bb73e8e6b` "not a real commit in any Dell repo".
- 25 Nov 07:43 / 08:29 GMT: cited SHA `7da828855c34` flagged "not a real commit" by the gate
  (the gate compares the 12-char prefix against full 40-char rows; the full object
  `7da828855c34f1de27bc865f83dd2c540066bf3d` DOES exist in
  `repos/chapelgate-council-minutes` and DOES have a row in MERGED-ON-GITHUB.tsv - see
  sha-check below). 0 council GO files named 7da82885.
- 25 Nov 08:04 / 08:54 GMT: "MISSION_COMPLETE has no pass count".
- Earlier same-night rejects: 23 Nov 19:21 "claims 5 passed but no raw output shows 5 passed";
  23 Nov 22:21 / 24 Nov 14:22 `b552f6a9` no council GO; 24 Nov 15:02 / 17:32 three SHAs
  "not found in repo" + "claims 12 passed but no raw output"; 24 Nov 18:28 `66ef6bc0` local-only.

Raw source: `/home/andy/chapelgate/dell-services/overnight-keepalive/keepalive.log`
(lines 6930, 7067, 8572, 8616, 8781, 8846, 9152, 9196, 9210, 9392, 9412, 9425, 9440, 9457, 9662).

## SHA check (redone 26 Nov 2026 inside repos/chapelgate-council-minutes, via rt)
Raw: `out/raw/sha-check.txt` (copy of rt log
`out/raw/sha-check-full-20261126-121522-output.log`, exit 0,
`out/raw/sha-check-full-20261126-121522-exit-code.txt`).

- repo HEAD: 47bddb02f3497093db65cff6145c1586574284ef; origin/main: ee15a1ccd606ddaad5413cc99fc0c8a902265fb5
- `099bb73e8e6b` -> resolves only as a 12-char abbreviation to an existing commit object; there is NO full 40-char object `099bb73e8e6b...` (padded form NOT FOUND). Treated as invented by the gate.
- `7da828855c34` -> same: abbreviation resolves, but as cited (12 chars) it is not a full object.
- `7da828855c34f1de27bc865f83dd2c540066bf3d` -> `git cat-file -e` EXISTS as commit, and has 1 row in `readiness/MERGED-ON-GITHUB.tsv` (merged into main 2026-11-25T08:45:00+00:00).

## Conclusion
D462 root cause = evidence fabrication / unverified SHA citation: the loop cited abbreviated
or invented SHAs without verifying them with `git cat-file -e` in the correct product repo and
without the required 2 non-empty council GO files and raw pass counts. Fix: always verify
every cited SHA with `git cat-file -e <full-40-char>^{commit}` inside the product repo and cite
only full 40-char SHAs, with raw rt logs in out/raw/.
