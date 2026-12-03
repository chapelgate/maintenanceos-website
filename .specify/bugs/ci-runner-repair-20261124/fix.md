# Fix

Call a same-repo reusable workflow, `.github/workflows/estate-gate-reusable.yml`, copied from the pinned private gate at f75cc1e1f81da8aafd6229bf8528cd7172f11e1d. The public caller must not reference agent-skills. The bootstrap check accepts only `uses: ./.github/workflows/estate-gate-reusable.yml` and still rejects `run` or `secrets` in the caller. Pull request body stays in `PR_BODY` env, not interpolated into the shell script. Fork jobs stay refused. Runner stays `[self-hosted, estate]`.

Start the static export with `python3 -m http.server` bound to 127.0.0.1:3000, which is already on the runner, and fail the job if it is not ready. Lighthouse is pinned to 13.6.0 and uses `--throttling-method=provided` because `lighthouse@latest` scored performance 78 with `FCP All Frames not implemented in lantern` (run 47026149102). Exclude `playwright-webkit-a11y.config.ts` from the Next.js typecheck so a test-config syntax error cannot fail the production build.

Rollback: restore `.github/workflows/estate-gate.yml` to the previous caller pin and revert the server lines. That rollback brings back the instant estate-gate failure on this public repo, so it is a known-bad rollback, not a silent one.
