# MOSW-F103 Test

## Commands
```
git ls-files factory-tasks
grep -n factory-tasks package.json || true
grep -rn factory-tasks .github/workflows || true
grep -n factory-tasks .gitignore
```

## Raw
factory-tasks/council-cso-sameday-mosw-f100-hlo-f019-20261203/out/raw/727-factory-tasks-check-20261210-*-output.log

## Results
- `git ls-files factory-tasks` empty (none tracked)
- no `factory-tasks` references in package.json scripts or .github/workflows
- `.gitignore` line 51: `factory-tasks/`
- BUG artifact present: assessment.md, fix.md, test.md

## Verdict
verified
