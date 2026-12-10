#!/bin/bash
# Host exposure gate (CSO, 26 Nov 2026). Fails (exit 1) on ANY TCP listener or docker port bound to
# 0.0.0.0 / [::] / * that is not in host-exposure-allowlist.txt. Checks the HOST, not just the app port.
# Root cause it closes: dast-coverage-run.sh only ran `nmap -p $PORT $HOST` against the booted RC port,
# so containers like PentAGI (8443) and lcm-pentest-target (18092) were never in scope.
D=$(dirname "$(readlink -f "$0")"); AL=$D/host-exposure-allowlist.txt; OUT=${1:-/dev/stdout}; bad=0
{ echo "# host-exposure-check $(date -Is)"
  while read -r addr; do p=${addr##*:}
    if grep -qxE "^$p( .*)?$" "$AL" 2>/dev/null; then echo "ALLOWED $addr"; else echo "EXPOSED $addr"; bad=1; fi
  done < <(ss -tlnH | awk '{print $4}' | grep -E '^(0\.0\.0\.0|\[::\]|\*):' | sort -u)
  dw=$(docker ps --format '{{.Names}} {{.Ports}}' | grep -E '0\.0\.0\.0|\[::\]'); [ -n "$dw" ] && { echo "$dw" | sed 's/^/DOCKER-WILDCARD /'; bad=1; }
  echo "RESULT $([ $bad = 0 ] && echo PASS || echo FAIL)"; } > "$OUT"
exit $bad
