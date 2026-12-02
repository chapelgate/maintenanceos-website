#!/usr/bin/env bash
# Roastroom Council runner
# Usage: run.sh "<question>" <outdir>
# Writes ROASTROOM-VERDICT.md to <outdir>

set -euo pipefail

# Same key loading as working dell-services (lane-health, rate-reroute, reel-review).
# Never print the key. Free-only models only (MODEL below).
WATCHMAN_ENV="${WATCHMAN_ENV:-$HOME/.config/chapelgate-watchman.env}"
if [[ -f "$WATCHMAN_ENV" ]]; then
    set -a
    # shellcheck source=/dev/null
    . "$WATCHMAN_ENV"
    set +a
fi
if [[ -z "${OMNIROUTE_API_KEY:-}" ]]; then
    echo "ERROR: OMNIROUTE_API_KEY unset after sourcing $WATCHMAN_ENV" >&2
    exit 2
fi

QUESTION="${1:-}"
OUTDIR="${2:-}"

if [[ -z "$QUESTION" || -z "$OUTDIR" ]]; then
    echo "Usage: $0 \"<question>\" <outdir>" >&2
    exit 1
fi

mkdir -p "$OUTDIR"
VERDICT_FILE="$OUTDIR/ROASTROOM-VERDICT.md"

TIMESTAMP=$(date -u +"%Y-%m-%d %H:%M:%S UTC")
MODEL="free-only"

# Read personas
PERSONAS_FILE="/home/andy/chapelgate/jobs-work-dell/councils/roastroom/PERSONAS.md"

# Build the full prompt
build_prompt() {
    local round="$1"
    local question="$2"
    local previous="${3:-}"
    
    cat <<EOF
$(cat "$PERSONAS_FILE")

QUESTION: $question
TIMESTAMP: $TIMESTAMP

EOF
    if [[ "$round" == "1" ]]; then
        cat <<EOF
ROUND 1 - DEBATE
Each of the 7 personas gives their opening position on the question.
Maximum 200 words per persona. Be distinct and in character.
Output each persona's response clearly labeled.
EOF
    elif [[ "$round" == "2" ]]; then
        cat <<EOF
ROUND 2 - REBUTTAL
Each of the 7 personas responds to at least two other personas' arguments.
Maximum 150 words per persona. Be sharp, specific, and in character.
Output each persona's response clearly labeled.

PREVIOUS ROUND:
$previous
EOF
    elif [[ "$round" == "3" ]]; then
        cat <<EOF
ROUND 3 - VOTE
Each of the 7 personas casts a vote: PASS / FAIL / ABSTAIN
With one-sentence rationale. Output clearly labeled.

PREVIOUS ROUNDS:
$previous
EOF
    fi
}

# Call OmniRoute API (default primary :20128; override with OMNIROUTE_BASE_URL e.g. front proxy :20140)
export OMNIROUTE_BASE_URL="${OMNIROUTE_BASE_URL:-http://127.0.0.1:20128}"
call_omniroute() {
    local prompt="$1"
    local temp_file=$(mktemp)
    local rc=0

    # Write prompt to temp file (avoid escaping issues)
    printf '%s' "$prompt" > "$temp_file"

    python3 -c "
import json, sys, os, time, urllib.request, urllib.error

with open('$temp_file', 'r') as f:
    prompt = f.read()

api_key = os.environ.get('OMNIROUTE_API_KEY', '')
base = os.environ.get('OMNIROUTE_BASE_URL', 'http://127.0.0.1:20128').rstrip('/')
url = base + '/v1/chat/completions'
headers = {
    'Authorization': 'Bearer ' + api_key,
    'Content-Type': 'application/json'
}
data = {
    'model': '$MODEL',
    'messages': [{'role': 'user', 'content': prompt}],
    'temperature': 0.7,
    'max_tokens': 8000
}
body = json.dumps(data).encode()

for attempt in range(1, 5):
    req = urllib.request.Request(url, data=body, headers=headers)
    try:
        with urllib.request.urlopen(req, timeout=600) as resp:
            code = getattr(resp, 'status', None) or resp.getcode()
            result = json.load(resp)
        msg = (result.get('choices') or [{}])[0].get('message') or {}
        content = msg.get('content') or msg.get('reasoning_content') or ''
        print(f'HTTP {code}', file=sys.stderr)
        print(content)
        break
    except urllib.error.HTTPError as e:
        print(f'HTTP {e.code} (attempt {attempt}/4)', file=sys.stderr)
        if e.code in (429, 502, 503, 504) and attempt < 4:
            time.sleep(60 * attempt)
            continue
        print(f'ERROR: HTTP Error {e.code}: {e.reason}', file=sys.stderr)
        sys.exit(1)
    except Exception as e:
        print(f'ERROR: {e}', file=sys.stderr)
        sys.exit(1)
" || rc=$?

    rm -f "$temp_file"
    return "$rc"
}

# Run rounds
echo "=== ROUND 1: DEBATE ===" >&2
ROUND1=$(call_omniroute "$(build_prompt 1 "$QUESTION")")
echo "$ROUND1"

echo "=== ROUND 2: REBUTTAL ===" >&2
ROUND2=$(call_omniroute "$(build_prompt 2 "$QUESTION" "$ROUND1")")
echo "$ROUND2"

echo "=== ROUND 3: VOTE ===" >&2
ROUND3=$(call_omniroute "$(build_prompt 3 "$QUESTION" "$ROUND1"$'\n\n'"$ROUND2")")
echo "$ROUND3"

# Build final verdict. Model output is written as data via printf, never expanded as shell text.
PASS_COUNT=$(echo "$ROUND3" | grep -i 'vote[^a-z]*PASS' | wc -l || true)
FAIL_COUNT=$(echo "$ROUND3" | grep -i 'vote[^a-z]*FAIL' | wc -l || true)
ABSTAIN_COUNT=$(echo "$ROUND3" | grep -i 'vote[^a-z]*ABSTAIN' | wc -l || true)

if [[ $PASS_COUNT -gt $FAIL_COUNT ]]; then
    FINAL_LINE="PASS - Roastroom council majority recommends proceeding."
elif [[ $FAIL_COUNT -gt $PASS_COUNT ]]; then
    FINAL_LINE="FAIL - Roastroom council majority recommends against."
else
    FINAL_LINE="SPLIT - Roastroom council evenly divided. Requires tie-break."
fi

{
    printf '%s\n' "# ROASTROOM COUNCIL VERDICT" "" \
        "**Question:** $QUESTION" \
        "**Timestamp:** $TIMESTAMP" \
        "**Model:** $MODEL" "" "---" "" \
        "## ROUND 1: DEBATE" ""
    printf '%s\n' "$ROUND1"
    printf '%s\n' "" "---" "" "## ROUND 2: REBUTTAL" ""
    printf '%s\n' "$ROUND2"
    printf '%s\n' "" "---" "" "## ROUND 3: VOTE" ""
    printf '%s\n' "$ROUND3"
    printf '%s\n' "" "---" "" "## VOTE TALLY" "" \
        "$PASS_COUNT PASS" "$FAIL_COUNT FAIL" "$ABSTAIN_COUNT ABSTAIN" "" \
        "---" "" "## FINAL VERDICT" "" "$FINAL_LINE"
} > "$VERDICT_FILE"

echo "Verdict written to: $VERDICT_FILE"
cat "$VERDICT_FILE"
