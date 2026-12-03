# Assessment

Symptom: every Chapelgate Estate Gate run on chapelgate/maintenanceos-website fails in the same second with no jobs and referenced_workflows empty. WebKit accessibility jobs on the self-hosted runner fail the ready wait with connection refused and an empty serve log. Lighthouse `next build` typechecks `playwright-webkit-a11y.config.ts`, so a syntax error in that test config fails the production build, and the Lighthouse ready loop does not exit non-zero if the server never listens.

Cause: maintenanceos-website is public and calls `chapelgate/agent-skills/.github/workflows/estate-gate.yml@f75cc1e1f81da8aafd6229bf8528cd7172f11e1d`. agent-skills is private. GitHub does not let a public repository call a private reusable workflow, so the run never starts. WebKit starts `npx --yes serve@14.2.4` inside the 90s ready loop; serve is not a project dependency, so the download can consume the whole wait before anything listens. Evidence: run 46814656605 and run 47010326052 (`updated_at` equals `created_at`, `referenced_workflows: []`); `gh api repos/chapelgate/agent-skills` reports `private: true`; webkit log `out/raw/webkit-fail-latest-20261203T004214.txt`.

Not a runner registration failure. `andy-Precision-5820-Tower` is online for this repository. No new registration token is required.
