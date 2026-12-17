# Assessment: MOSW-F100 cross-spawn 7.0.6 (GHSA-ghv9-86vm-4v8m)

- Class: BUG (security dependency, dev-only).
- Defect: package-lock.json resolved `cross-spawn@7.0.6`, which is affected by GHSA-ghv9-86vm-4v8m (CSO finding MOSW-F100, critical, dev dependency).
- Scope: `node_modules/cross-spawn` only. No runtime/shipped code path changes; the static export is unaffected.
- Second defect found during council (2026-12-04): the first fix commit (a9bc5fe5) changed the lockfile but left
  `docs/THIRD_PARTY_RELEASE_EVIDENCE.md` (lock SHA-256 and row 213) and `scripts/licence-evidence.test.mjs` (LOCK_HASH)
  describing 7.0.6, so `npm test` failed 2 of 909 (tests 522 and 524).
