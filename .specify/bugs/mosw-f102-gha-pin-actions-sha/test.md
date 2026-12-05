# Test

- `gh api repos/<owner>/<repo>/git/ref/tags/<tag>` per pinned action: MATCH for all pins
  (raw: out/raw/C-pin-verify.log, out/raw/C-pin-verify-726-4379163a-040335.log).
- `semgrep scan` at 4379163a: 0 findings / 260 rules / 2456 targets
  (raw: factory-tasks/cso-fix-.../out/raw/semgrep-53609d42-FINAL-20261204-082314-output.log).
- Workflow YAML parses (validate job green on the PR head run).
- `npm test` unaffected: the touched src files only gained comments; sanitize/inline-script tests still pass.

Verdict: verified
