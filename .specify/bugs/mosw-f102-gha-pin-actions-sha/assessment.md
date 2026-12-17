# Assessment: MOSW-F102 mutable GitHub Action tags + semgrep app-gate scoping

- Class: BUG (supply-chain hardening, CI workflows + semgrep gate scoping).
- Defect 1: 9 action references used mutable tags (`actions/checkout@v4`, `actions/setup-node@v4`,
  `actions/upload-pages-artifact@v3`, `actions/deploy-pages@v4`, `anomalyco/opencode@latest`, etc.)
  across `lighthouse.yml`, `opencode.yml`, `pages.yml` — semgrep `github-actions-mutable-action-tag` x9.
- Defect 2 (semgrep follow-up at 4379163a): 6 `react-dangerouslysetinnerhtml` / `react-insecure-request`
  findings were FPs whose real sanitizers sit in shared libs, and 2 ignore entries needed justification.
- Scope: `.github/workflows/*.yml`, `.semgrepignore`, 5 src files with `// nosemgrep` justifications only
  (no sanitizer weakened). No runtime behavior change; static export unchanged.
