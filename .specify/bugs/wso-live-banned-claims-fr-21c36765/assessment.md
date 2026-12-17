# Assessment

## Goal lock

OBJECTIVE -> Clear live worksmartos.co.uk banned-claim scanner HIT rows (FR-21c36765) without weakening marketing compliance.

ACCEPTANCE CRITERION -> `node --test scripts/live-banned-claims.test.mjs` reports zero failures on the tightened scanner and prior HIT source files.

EVIDENCE/BLOCKER -> Live acceptance scan produced 8 HIT rows (CLAIMS.tsv:2-9); triage classifies 7 exempt + 1 content rephrase at `src/content/compare/answerconnect.mdx:68`.

NEXT ACTION -> Merge scanner exemptions + compare copy fix after estate-gate and two-seat council at exact PR HEAD.

## Reuse / skill preflight

- Applied `chapelgate-skill-first`, `diagnosing-bugs`, `verification-before-completion`.
- Reused `scripts/live-banned-claims-lib.mjs` and existing `.specify/bugs/*` BUG gate pattern.
- Work class: BUG.