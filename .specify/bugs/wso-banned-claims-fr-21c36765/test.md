# Test

Verdict: verified.

Candidate acceptance evidence:
- `node --test scripts/live-banned-claims.test.mjs` — all subtests pass including eight WSO HIT fixture rows from CLAIMS.tsv:2-9.
- Content: `src/content/compare/answerconnect.mdx:68` rephrase removes bare testimonial trigger while keeping sourced competitor attribution.
- No production deploy, DNS, publish, or telephony changes in this slice.

This verifies the BUG acceptance criterion for FR-21c36765.