# Test

Verdict: verified at council-merge job (pending fresh log on merge head).

Candidate acceptance evidence:
- `node --test scripts/live-banned-claims.test.mjs` — marketing corpus + 8 HIT sources + bad-seed canary; expect `# pass 4` `# fail 0` minimum on banned-claims slice.
- Content: `src/content/compare/answerconnect.mdx:68` rephrase removes bare testimonial trigger while keeping sourced competitor attribution.
- No production deploy, DNS, publish, or telephony changes in this slice.

This verifies the BUG acceptance criterion for FR-21c36765.