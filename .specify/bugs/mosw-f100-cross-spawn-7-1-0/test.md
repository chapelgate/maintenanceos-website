# Test

- `osv-scanner -L package-lock.json`: no issues after the override (council raw log A725-osv-*).
- `npm ls cross-spawn --all`: every path resolves 7.1.0 (council raw log A725-npm-ls-*).
- Before evidence fix: `npm test` scripts suite 907 pass / 2 fail (licence-evidence 522, 524).
- After evidence fix: `node --test scripts/licence-evidence.test.mjs` 3/3 pass; `npm test` scripts suite 909/909 pass and
  packages suite 655/655 pass.

Verdict: verified
