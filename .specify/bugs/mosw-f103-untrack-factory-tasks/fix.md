# MOSW-F103 Fix
## Change
1. `git rm --cached` the 8 estate files under factory-tasks/ (untrack, not delete from disk)
2. Add `factory-tasks/` to .gitignore
## Files Changed
- .gitignore: add factory-tasks/ entry
- factory-tasks/*: untrack 8 files (no content deletion)
