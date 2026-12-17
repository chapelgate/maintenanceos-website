# Test

Verdict: verified.

Candidate acceptance evidence:
- `node --test scripts/live-banned-claims.test.mjs` — `# pass 4` `# fail 0` (`out/raw/live-banned-claims-20261216-055201-output.log` at merge job).
- Content: `src/content/compare/answerconnect.mdx:68` rephrase removes bare testimonial trigger while keeping sourced competitor attribution.
- No production deploy, DNS, publish, or telephony changes in this slice.

This verifies the BUG acceptance criterion for FR-21c36765.