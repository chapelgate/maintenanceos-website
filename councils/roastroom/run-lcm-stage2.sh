#!/usr/bin/env bash
# Roastroom Council — LCM stage2 mutation testing PR branch fix/mutation-tests-auth-core head b9c20643
set -euo pipefail

QUESTION="legal-case-management stage2 mutation testing PR branch fix/mutation-tests-auth-core head b9c20643105b96788b413d4f80c6e3744bce544e. Adds targeted mutation tests (tests/pilot/test_auth_rate_limit.py, tests/pilot/test_core.py) targeting lcm_pilot/auth_limit.py and lcm_pilot/core.py plus annotated # pragma: no mutate on an equivalent default-arg line. Baseline domain tests pass; mutation score auth_limit.py 0% -> 100% (163/163 killed, 0 survived, zero auth/permissions survivors), core.py 0% -> ~79.5% (70/88 killed, 18 all equivalent). Test count 95 mutation tests (~45 + ~50). Question: should this PR be MERGED at exact head b9c20643105b96788b413d4f80c6e3744bce544e? Council A: MERGE (7 PASS). Council B: SPLIT 3 PASS / 3 FAIL / 1 ABSTAIN."

OUTDIR="/home/andy/chapelgate/factory-tasks/ai-stage2-legal-case-management-20261115/out/roastroom"
mkdir -p "$OUTDIR"
VERDICT_FILE="$OUTDIR/ROASTROOM-VERDICT.md"

TIMESTAMP=$(date -u +"%Y-%m-%d %H:%M:%S UTC")
MODEL="free-only"

PERSONAS_FILE="/home/andy/chapelgate/jobs-work-dell/councils/roastroom/PERSONAS.md"
cp "$PERSONAS_FILE" "$OUTDIR/PERSONAS.md"

ROUND1=$(python3 -c "
import json, os, urllib.request
personas = open('$PERSONAS_FILE').read()
prompt = personas + '\n\nQUESTION: $QUESTION\nTIMESTAMP: $TIMESTAMP\n\nTarget head SHA: b9c20643105b96788b413d4f80c6e3744bce544e (branch fix/mutation-tests-auth-core)\n\nROUND 1 - DEBATE\nEach of the 7 personas gives their opening position on the question.\nMaximum 200 words per persona. Be distinct and in character.\nOutput each persona's response clearly labeled.\n'
api_key = os.environ.get('OMNIROUTE_API_KEY', '')
url = 'http://127.0.0.1:20128/v1/chat/completions'
headers = {'Authorization': 'Bearer ' + api_key, 'Content-Type': 'application/json'}
data = {'model': '$MODEL', 'messages': [{'role': 'user', 'content': prompt}], 'temperature': 0.7, 'max_tokens': 8000}
req = urllib.request.Request(url, data=json.dumps(data).encode(), headers=headers)
with urllib.request.urlopen(req, timeout=120) as resp:
    result = json.load(resp)
print(result['choices'][0]['message']['content'])
")

ROUND2=$(python3 -c "
import json, os, urllib.request
personas = open('$PERSONAS_FILE').read()
prompt = personas + '\n\nQUESTION: $QUESTION\nTIMESTAMP: $TIMESTAMP\n\nROUND 2 - REBUTTAL\nEach of the 7 personas responds to at least two other personas' arguments.\nMaximum 150 words per persona.\n\nPREVIOUS ROUND:\n'$ROUND1'\n'
api_key = os.environ.get('OMNIROUTE_API_KEY', '')
url = 'http://127.0.0.1:20128/v1/chat/completions'
headers = {'Authorization': 'Bearer ' + api_key, 'Content-Type': 'application/json'}
data = {'model': '$MODEL', 'messages': [{'role': 'user', 'content': prompt}], 'temperature': 0.7, 'max_tokens': 8000}
req = urllib.request.Request(url, data=json.dumps(data).encode(), headers=headers)
with urllib.request.urlopen(req, timeout=120) as resp:
    result = json.load(resp)
print(result['choices'][0]['message']['content'])
")

ROUND3=$(python3 -c "
import json, os, urllib.request
personas = open('$PERSONAS_FILE').read()
prompt = personas + '\n\nQUESTION: $QUESTION\nTIMESTAMP: $TIMESTAMP\n\nROUND 3 - VOTE\nEach of the 7 personas casts a vote: PASS / FAIL / ABSTAIN\nWith one-sentence rationale. Output clearly labeled.\n\nPREVIOUS ROUNDS:\n'$ROUND1'\n\n'$ROUND2'\n'
api_key = os.environ.get('OMNIROUTE_API_KEY', '')
url = 'http://127.0.0.1:20128/v1/chat/completions'
headers = {'Authorization': 'Bearer ' + api_key, 'Content-Type': 'application/json'}
data = {'model': '$MODEL', 'messages': [{'role': 'user', 'content': prompt}], 'temperature': 0.7, 'max_tokens': 8000}
req = urllib.request.Request(url, data=json.dumps(data).encode(), headers=headers)
with urllib.request.urlopen(req, timeout=120) as resp:
    result = json.load(resp)
print(result['choices'][0]['message']['content'])
")

PASS_COUNT=$(echo "$ROUND3" | grep -icE 'PASS')
FAIL_COUNT=$(echo "$ROUND3" | grep -icE 'FAIL')
ABSTAIN_COUNT=$(echo "$ROUND3" | grep -icE 'ABSTAIN')

cat > "$VERDICT_FILE" <<EOF
# ROASTROOM COUNCIL VERDICT — LCM stage2 mutation testing

**Question:** $QUESTION
**Timestamp:** $TIMESTAMP
**Model:** $MODEL
**Target head SHA:** b9c20643105b96788b413d4f80c6e3744bce544e (branch fix/mutation-tests-auth-core)
**Context:** Council A MERGE (7 PASS). Council B SPLIT (3 PASS / 3 FAIL / 1 ABSTAIN).

---
ROUND 1: DEBATE

$ROUND1

---
ROUND 2: REBUTTAL

$ROUND2

---
ROUND 3: VOTE

$ROUND3

---
## VOTE TALLY
$PASS_COUNT PASS
$FAIL_COUNT FAIL
$ABSTAIN_COUNT ABSTAIN

---
## FINAL VERDICT
EOF

if [[ $PASS_COUNT -gt $FAIL_COUNT ]]; then
    echo "PASS - Roastroom council majority recommends proceeding at head b9c20643105b96788b413d4f80c6e3744bce544e." >> "$VERDICT_FILE"
elif [[ $FAIL_COUNT -gt $PASS_COUNT ]]; then
    echo "FAIL - Roastroom council majority recommends against at head b9c20643105b96788b413d4f80c6e3744bce544e." >> "$VERDICT_FILE"
else
    echo "SPLIT - Roastroom council evenly divided at head b9c20643105b96788b413d4f80c6e3744bce544e. Requires tie-break." >> "$VERDICT_FILE"
fi

echo "Verdict written to: $VERDICT_FILE"
