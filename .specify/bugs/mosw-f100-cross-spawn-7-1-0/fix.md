# Fix

1. `package.json` overrides `cross-spawn: 7.1.0`; `package-lock.json` entry `node_modules/cross-spawn` -> 7.1.0 (commit a9bc5fe5).
2. Licence evidence re-recorded for the new lock: SHA-256 `4fbd51295d1a735396e15265bcc0f43bac7c1ec1d3a990af50e4f30696e9d9ef`,
   row 213 `node_modules/cross-spawn 7.1.0 MIT`, and the matching `LOCK_HASH` in `scripts/licence-evidence.test.mjs`.
   No test was weakened: the same hash/row binding assertions now hold for the patched lock.

Rollback: revert this PR's merge commit (restores cross-spawn 7.0.6 and the old evidence hash together).
