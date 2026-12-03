#!/bin/bash
# Run by dell-keepalive-index.service (ExecStartPost drop-in) every keepalive cycle. Read-only, no secrets.
T=$(dirname "$(readlink -f "$0")"); E=$T/../exposure
"$T/host-exposure-check.sh" "$E/HOST-LATEST.txt"; rc=$?
echo "$(date -Is) $(tail -1 "$E/HOST-LATEST.txt") $(grep -E '^(EXPOSED|DOCKER-WILDCARD)' "$E/HOST-LATEST.txt" | tr '\n' ';')" >> "$E/HOST-HISTORY.log"
exit $rc
