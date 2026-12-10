#!/bin/bash
export JOBRUN_ZEN=1  # v6.11 eggbot 23 Nov: this runner passes opencode/* models as-is
# v6.5 front-port (eggbot 16 Nov 2026): updated to use front port 20140 for router health gate
# and opencode model "omniroute/estate-coding" (which now points to 20140 via opencode.json)
# The front proxy handles failover: 20128 -> 20131 -> 11234
export OPENCODE_CONFIG="${OPENCODE_CONFIG:-/home/andy/chapelgate/dell-services/opencode-guard/opencode-guard.json}"  # eggbot 20 Nov: deny kills on live router ports (17:41 SIGKILL)
# eggbot 23 Nov D392: stall watchdog. kills a cycle whose log has not grown for STALL_S seconds (default 600), exit 125, logs STALL KILL
run_watched() {
  local log="$1"; shift
  # eggbot 23 Nov 20:40 public chief: cap estate-coding concurrent cycles (cap in model-pin/estate-coding.cap, default 12); over cap queues, never falls back to Zen
  if [[ "$MM" == *estate-coding ]]; then
    local cap q=0 n
    while :; do
      cap=$(cat /home/andy/chapelgate/dell-services/model-pin/estate-coding.cap 2>/dev/null || echo 12)
      n=$(for d in /proc/[0-9]*; do [ "$(cat $d/comm 2>/dev/null)" = opencode ] && tr '\0' ' ' < $d/cmdline 2>/dev/null | grep -q -- '-m omniroute/estate-coding' && echo x; done | wc -l)
      # eggbot 23 Nov 23:25 (public chief slot order): tier 1 councils+rootcause, 2 HCV+CSO-fix/fix-findings, 3 CM/CA/LCM, 4 other products, 5 GTM/financials/video.
      # each waiter touches model-pin/ec-wait/<tier>-<task>; a job proceeds only if a slot is free and no fresh (<90s) marker of a better tier exists.
      local EW=/home/andy/chapelgate/dell-services/model-pin/ec-wait tb=$(basename $T) tier=4 x better=0
      # eggbot 24 Nov 01:05 (Andy voice): tiers come from the single source of truth model-pin/priority-lanes.conf (first glob match wins, default 4)
      local PL=/home/andy/chapelgate/dell-services/model-pin/priority-lanes.conf pt pg
      if [ -r $PL ]; then while IFS=$'\t' read -r pt pg; do case "$pt" in [1-5]) ;; *) continue;; esac; [[ "$tb" == $pg ]] && { tier=$pt; break; }; done < $PL; fi
      # eggbot 24 Nov 01:15 (Andy voice): councils are never a bottleneck. Council-class jobs (council_globs in priority-lanes.conf) skip the build queue
      # and may use council_reserved_slots extra slots above the build cap; builds can never take those slots.
      local cg cres=4 isc=0
      if [ -r $PL ]; then cg=$(sed -n 's/^council_globs=//p' $PL | tail -1 | cut -d'#' -f1 | tr -d ' '); cres=$(sed -n 's/^council_reserved_slots=//p' $PL | tail -1 | cut -d'#' -f1 | tr -d ' '); fi
      local -a cga=(); IFS=, read -ra cga <<< "$cg"; for x in "${cga[@]}"; do [[ "$tb" == $x ]] && { isc=1; break; }; done
      local cx; cx=$(sed -n 's/^council_exclude_globs=//p' $PL 2>/dev/null | tail -1 | cut -d'#' -f1 | tr -d ' '); IFS=, read -ra cga <<< "$cx"; for x in "${cga[@]}"; do [[ "$tb" == $x ]] && isc=0; done
      if [ $isc -eq 1 ] && [ "$n" -lt $((cap+${cres:-4})) ]; then rm -f $EW/*-$tb; [ $q -eq 1 ] && echo "$(date -Iseconds) EC QUEUE: council fast lane, slot taken" >> $T/history.log; break; fi
      touch $EW/$tier-$tb
      # eggbot 26 Nov 17:00 (CEO 16:54 stale units): councils were counted against the BUILD cap, so 19 council holders >= cap 16 starved every build for 2-60h.
      # builds now need: non-council holders < cap AND all holders < cap+reserve. councils keep their own reserve as before.
      local nb=0 cu cm2 y; local -a cgl=(); IFS=, read -ra cgl <<< "$cg"
      for d in /proc/[0-9]*; do [ "$(cat $d/comm 2>/dev/null)" = opencode ] || continue; tr '\0' ' ' < $d/cmdline 2>/dev/null | grep -q -- '-m omniroute/estate-coding' || continue
        cu=$(grep -o 'job-[^/]*\.service' $d/cgroup 2>/dev/null | head -1); cu=${cu#job-}; cu=${cu%.service}; cm2=0
        for y in "${cgl[@]}"; do [ -n "$cu" ] && [[ "$cu" == $y ]] && { cm2=1; break; }; done; [ $cm2 -eq 0 ] && nb=$((nb+1)); done
      if [ "$nb" -lt "$cap" ] && [ "$n" -lt $((cap+${cres:-4})) ]; then
        # higher tiers go first, but never leave a slot idle: proceed if free slots exceed fresh higher-tier waiters
        better=0; for x in $(find $EW -type f -newermt '-90 seconds' -printf '%f\n' 2>/dev/null); do [ "${x%%-*}" -lt "$tier" ] 2>/dev/null && better=$((better+1)); done
        [ $((cap-nb)) -gt $better ] && { rm -f $EW/$tier-$tb; break; }
      fi
      [ $q -eq 0 ] && echo "$(date -Iseconds) EC QUEUE: estate-coding at $n/$cap (builds ${nb:-?}/$cap), waiting for a slot (tier=$tier)" >> $T/history.log; q=1; [ $isc -eq 1 ] && sleep 3 || sleep $((tier*6+4))
    done
  fi
  "$@" >> "$log" 2>&1 &
  local pid=$! last=-1 still=0 sz
  echo $pid > $T/out/.cycle.pid  # job's own PID file (replaces pgrep)
  while kill -0 $pid 2>/dev/null; do
    sleep 30
    sz=$(stat -c %s "$log" 2>/dev/null || echo 0)
    if [ "$sz" = "$last" ]; then still=$((still+30)); else still=0; last=$sz; fi
    if [ $still -ge ${STALL_S:-900} ]; then
      echo "$(date -Iseconds) STALL KILL: no log output for ${still}s, model $MM, pid $pid" >> $T/history.log
      pkill -TERM -P $pid 2>/dev/null; kill -TERM $pid 2>/dev/null; sleep 10; pkill -KILL -P $pid 2>/dev/null; kill -KILL $pid 2>/dev/null
      wait $pid 2>/dev/null; return 125
    fi
  done
  wait $pid
}
T0=$1; MAX=${2:-30}
pf_fail(){ echo "PREFLIGHT FAIL: $*" >&2; [ -n "$T0" ] && [ -d "$T0" ] && { mkdir -p "$T0/out"; echo "BLOCKED: preflight - $*" > "$T0/out/PREFLIGHT-FAIL"; echo "{\"cycle\":0,\"state\":\"BLOCKED: preflight - $*\",\"updated\":\"$(date -Iseconds)\"}" > "$T0/status.json"; }; exit 2; }
[ -n "$T0" ] || pf_fail "no taskdir given"
[ -d "$T0" ] || pf_fail "taskdir does not exist: $T0"
T0=$(realpath "$T0") || pf_fail "cannot resolve taskdir"
[ -s "$T0/BRIEF.md" ] || pf_fail "missing or empty BRIEF.md in $T0"
[ -x "$HOME/.opencode/bin/opencode" ] || pf_fail "opencode binary missing"
[[ "$MAX" =~ ^[0-9]+$ ]] || pf_fail "cycles not a number: $MAX"
mkdir -p "$T0/out" "$T0/repo" || pf_fail "cannot create out/ or repo/"
touch "$T0/out/.preflight-ok" || pf_fail "out/ not writable"
# eggbot 20 Nov 19:05/19:30: write-before-dispatch HARD GATE. Unknown jobs get a central job-db row (readiness/job-db) before any cycle runs.
_U=$(basename "$(cut -d: -f3 /proc/self/cgroup | head -1)" .service); _G=$(/home/andy/chapelgate/dell-services/job-db/gate.sh "$_U" "$T0") || pf_fail "job-db HARD GATE: $_G (Andy 20 Nov: register must be read and job written in before dispatch)"; echo "$_G" > "$T0/out/JOB-ID"  # HARD GATE J0051
rm -f "$T0/out/PREFLIGHT-FAIL"
T=$T0; ST=$T/status.json; TAG=$(basename $T)-v6-$(date +%H%M)
router_guard_plan_check(){
  local plan="$T/BRIEF.md"
  [ -s "$T/STEER.md" ] && plan="$plan $T/STEER.md"
  if grep -E -i 'docker\s+(stop|kill|rm)\s+omniroute\b' "$plan" 2>/dev/null; then
    echo "PREFLIGHT FAIL: plan references docker stop/kill/rm omniroute outside a test container" >&2
    mkdir -p "$T/out"; echo "BLOCKED: preflight - router guard plan violation" > "$T/out/PREFLIGHT-FAIL"
    echo "{\"cycle\":0,\"state\":\"BLOCKED: preflight - router guard plan violation\",\"updated\":\"$(date -Iseconds)\"}" > "$T/status.json"; exit 2
  fi
}

# v6.x FAILURE-LOG rule: prohibit docker stop on production OmniRoute port 20128
router_guard_production_check(){
  local plan="$T/BRIEF.md"
  [ -s "$T/STEER.md" ] && plan="$plan $T/STEER.md"
  if grep -E -i 'docker\s+(stop|kill|rm)\s+omniroute\b' "$plan" 2>/dev/null; then
    # Check if it's the production instance (port 20128)
    if grep -E -i '20128|production' "$plan" 2>/dev/null; then
      echo "PREFLIGHT FAIL: plan references docker stop/kill/rm on production OmniRoute (port 20128)" >&2
      mkdir -p "$T/out"; echo "BLOCKED: preflight - OmniRoute production protection" > "$T/out/PREFLIGHT-FAIL"
      echo "{\"cycle\":0,\"state\":\"BLOCKED: preflight - OmniRoute production protection\",\"updated\":\"$(date -Iseconds)\"}" > "$T/status.json"; exit 2
    fi
  fi
}
router_guard_production_check

router_guard_plan_check
# eggbot 24 Nov security-resilience-r1: injection scan hook (priority-lanes.conf inject_scan_*). External files attached via -f are scanned first; a hit is quarantined and never fed to the build.
SCAN=/home/andy/chapelgate/dell-services/inject-scan/scan.sh
safe_attach(){  # safe_attach <label> <file>... -> appends -f entries to F for clean files only
  local label=$1; shift
  local f
  for f in "$@"; do
    [ -s "$f" ] || continue
    if timeout 30 bash "$SCAN" "$f" "$label/$(basename $f)" 2>/dev/null; then
      F+=(-f "$f")
    elif { [ "$label" = brief ] || [ "$label" = steer ]; } && case "$T" in /home/andy/chapelgate/factory-tasks/*|/home/andy/chapelgate/jobs-work-dell/tasks/*) true;; *) false;; esac && [ "$(stat -c %U "$f")" = andy ] && [ -z "$(find "$f" -perm /022)" ]; then
      # eggbot 25 Nov 20:45: widened to all estate-authored BRIEF/STEER (scan policy targets external inputs; 17 jobs ran blind). was (CSO 18:12): CSO security briefs name attack tools and trip the scan; andy-owned, not group/world-writable cso-* BRIEF.md is attached with a logged flag
      F+=(-f "$f")
      echo "$(date -Iseconds) INJECT SCAN: $f flagged but attached (estate-authored brief/steer allowlist)" >> "$T/history.log" 2>/dev/null || true
    else
      echo "$(date -Iseconds) INJECT SCAN: $f quarantined (label=$label) - excluded from prompt" >> "$T/history.log" 2>/dev/null || true
    fi
  done
}
P="Follow BRIEF.md in this folder exactly (and STEER.md if attached: newest note wins). Work in ./repo. If out/PROGRESS.md exists, read it first and carry on. If out/VERIFIER-FEEDBACK.md exists, the independent verifier REJECTED your previous PASS: fix every failure it lists first. KEEP WORKING WITH TOOL CALLS: never end a reply with a plan, a summary, 'let me...' or a question while out/MISSION_COMPLETE does not exist; take the next concrete step instead. Update out/PROGRESS.md after every step so the next run can continue. When done write out/EVIDENCE.md and out/MISSION_COMPLETE (first line exactly PASS or BLOCKED: reason).  Never print secret or key values. RAW EVIDENCE (v6.10): run EVERY test, typecheck, lint and build command through the wrapper: rt <name> -- <command> (e.g. rt pytest -- pytest -q). It saves out/raw/<name>-<ts>-output.log, out/raw/<name>-<ts>-exit-code.txt and out/raw/SHA. In MISSION_COMPLETE and RESULT.md cite only those out/raw files, copy pass counts exactly as they appear in them, and copy the full SHA only from out/raw/SHA."
CONT="Continue from exactly where you stopped. Check out/PROGRESS.md and take the next concrete step with tool calls now. Do not summarise. Keep going until out/MISSION_COMPLETE exists."
export PATH=$HOME/bin:$HOME/.local/bin:$PATH  # v6.10 eggbot 21 Nov: gh + rt reachable from jobs
export PATH=/home/andy/chapelgate/dell-services/kali-guard/bin:$PATH  # eggbot 26 Nov CEO 08:44: docker guard (no pull / no >2G or absent image run while root >80%)
export PATH=/home/andy/chapelgate/dell-services/estate-root-guard/bin:$PATH ESTATE_GUARD_TASKDIR=$T  # eggbot 26 Nov CEO 20:05: refuse mv/rm/git stash|clean|reset|checkout|restore at estate root or outside own task dir (19:55 untracked-stash incident)
source /home/andy/chapelgate/dell-services/listener-sweep/sweep-lib.sh 2>/dev/null || true  # eggbot 27 Nov CSO+CEO 05:03: post-cycle non-loopback listener sweep
export OPENCODE_EXPERIMENTAL_DISABLE_FILEWATCHER=true
# v6.6 trial sandbox default (eggbot 18 Nov 2026, Andy voice): every trial installs into its own sandbox, never global config.
# Promotion to global only by council vote in jobs-work-dell/readiness/SANDBOX-PROMOTIONS.md; trial-sandbox-guard.timer reverts anything else.
case "$(basename "$T")" in reel-trial-*|*-trial-*|sandbox-trial-*) IS_TRIAL=1;; *) grep -q -i -E '^job-type:.*trial' "$T/BRIEF.md" 2>/dev/null && IS_TRIAL=1;; esac
if [ "${IS_TRIAL:-0}" = 1 ]; then SB=$T/sandbox; mkdir -p $SB/opencode $SB/npm $SB/py $SB/claude $SB/bin
  export OPENCODE_CONFIG_DIR=$SB/opencode HEIMDALL_OPENCODE_SANDBOX=$SB/opencode npm_config_prefix=$SB/npm PYTHONUSERBASE=$SB/py PIP_USER=1 CLAUDE_CONFIG_DIR=$SB/claude TRIAL_SANDBOX=$SB
  export PATH=$SB/bin:$SB/npm/bin:$SB/py/bin:$PATH
  grep -q 'TRIAL SANDBOX RULE' "$T/STEER.md" 2>/dev/null || echo "$(date '+%F %H:%M') TRIAL SANDBOX RULE: install everything into \$TRIAL_SANDBOX ($SB); never write to ~/.config/opencode, ~/.claude, ~/.npmrc or other global settings (writes there are reverted and filed as bugs). To promote to global, write the request in out/PROMOTION-REQUEST.md; only a council vote recorded in jobs-work-dell/readiness/SANDBOX-PROMOTIONS.md promotes it." >> "$T/STEER.md"
fi
SID=""; c=0; FREE=0; ECONNREFUSED_COUNT=0
while [ $c -lt $MAX ]; do
  # Pre-cycle router health gate: curl front port 127.0.0.1:20140/v1/models (401/200 = up)
  # The front proxy handles failover to 20131 and 11234 automatically
  router_wait=0
  while true; do
    if curl -s -f -o /dev/null -w "%{http_code}" "http://127.0.0.1:20140/v1/models" 2>/dev/null | grep -qE '^(200|401)$'; then
      break
    fi
    if [ $router_wait -ge 72 ]; then
      echo "$(date -Iseconds) ROUTER HEALTH GATE: max 6h wait exceeded; front proxy still down" >> $T/history.log
      echo "{\"cycle\":$c,\"state\":\"BLOCKED: router health gate timeout\",\"updated\":\"$(date -Iseconds)\"}" > $ST
      exit 4
    fi
    echo "$(date -Iseconds) ROUTER HEALTH GATE: front proxy down, waiting 5m (wait $((router_wait+1))/72)" >> $T/history.log
    router_wait=$((router_wait+1))
    sleep 300
  done
# v6.3 rate-reroute (eggbot 16 Nov 2026): per-cycle model from dell-services/rate-reroute/route.model unless the job set JOB_MODEL
   # v6.9 per-task MODEL file (ln-22, eggbot 19 Nov 2026): $T/MODEL overrides JOB_MODEL and rate-reroute; moves stuck units onto a live model
   # v7.0 graceful degradation (Andy voice 24 Nov 2026 01:14): degrade-watcher routes BUILD traffic to estate-degraded.
   #   Council-class jobs (council_globs, excluding council_exclude_globs) are NEVER switched - council-fast untouched.
   #   route.build = 100% degraded; route.build + route.build.canary=N = N% of build jobs degrade (stable hash per task dir).
   DW=/home/andy/chapelgate/dell-services/degrade-watcher; PL=/home/andy/chapelgate/dell-services/model-pin/priority-lanes.conf
   iscouncil=0
   if [ -r $PL ]; then
     _tb=$(basename $T); _cg=$(sed -n 's/^council_globs=//p' $PL | tail -1 | cut -d'#' -f1 | tr -d ' ')
     _x=$(sed -n 's/^council_exclude_globs=//p' $PL | tail -1 | cut -d'#' -f1 | tr -d ' ')
     IFS=, read -ra _cga <<< "$_cg"; for _g in "${_cga[@]}"; do [[ "$_tb" == $_g ]] && iscouncil=1; done
     IFS=, read -ra _cxa <<< "$_x"; for _g in "${_cxa[@]}"; do [[ "$_tb" == $_g ]] && iscouncil=0; done
   fi
if [ $iscouncil -eq 0 ] && [ -f $DW/route.build ]; then
      _dwcombo=$(cat $DW/route.build | tr -dc "A-Za-z0-9/._:-")
      _dwcanary=$(cat $DW/route.build.canary 2>/dev/null | tr -dc '0-9')
      if [ -z "$_dwcanary" ]; then M=$_dwcombo
      else
        _h=$(echo "$(basename $T)" | md5sum | cut -c1-4); _hv=$((16#$_h)); _th=$((65536*$_dwcanary/100))
        if [ $_hv -lt $_th ]; then M=$_dwcombo
          echo "$(date -Iseconds) DEGRADE CANARY: this cycle uses $_dwcombo (in the $(($_dwcanary))% canary slice)" >> $T/history.log
        fi
      fi
      [ "${M:-}" = "$_dwcombo" ] && echo "$(date -Iseconds) DEGRADE: build traffic -> $_dwcombo (council-fast untouched, Andy voice 01:14 call 49e2b8f1)" >> $T/history.log
    fi
    # ---- tier classifier (mac-council-lane scope F+G, 24 Nov 13:15) ----
    TIER_CONF=/home/andy/chapelgate/dell-services/model-pin/review-tiers.conf
    TIER_RESULT=""; TIER_REASON=""; TIER_LINES=""
    if [ $iscouncil -eq 1 ]; then
      # classify the changed files (branch.diff exists in out/)
      DIFF_FILE="$T/out/branch.diff"
      if [ -s "$DIFF_FILE" ]; then
        # extract changed file paths from git diff output
        CHANGED_PATHS=$(git -C "$T/repo" diff ${BASE:-HEAD~1}..HEAD --name-only 2>/dev/null | grep -v '^diff --git' | grep '^--- /dev/null' | sed 's/^--- //' || true)
        if [ -n "$CHANGED_PATHS" ]; then
          TIER_OUTPUT=$(python3 -c "
import sys
sys.path.insert(0, '/home/andy/chapelgate/dell-services/call-accountability')
from check import classify_tier
result = classify_tier('$CHANGED_PATHS'.split())
print('\\t'.join(str(x) for x in result))
" 2>/dev/null) || TIER_OUTPUT=""
          if [ -n "$TIER_OUTPUT" ]; then
            TIER_RESULT=$(echo "$TIER_OUTPUT" | cut -f1)
            TIER_REASON=$(echo "$TIER_OUTPUT" | cut -f2)
            TIER_LINES=$(echo "$TIER_OUTPUT" | cut -f3)
          fi
        fi
      fi
    fi
    TF_MODEL=$(cat "$T/MODEL" 2>/dev/null | tr -dc "A-Za-z0-9/._:-")
    RM=$(cat /home/andy/chapelgate/dell-services/rate-reroute/route.model 2>/dev/null | tr -dc "A-Za-z0-9/._:-"); M=${M:-${JOB_MODEL:-${RM:-estate-coding}}}
    [ -n "$RM" ] && [ -z "$JOB_MODEL" ] && echo "$(date -Iseconds) rate-reroute: cycle uses $RM" >> $T/history.log
  if [ -n "$TF_MODEL" ]; then
    echo "$(date -Iseconds) MODEL FILE: per-task MODEL '$TF_MODEL' overrides $M" >> $T/history.log
    M=$TF_MODEL
  fi
  # O4 worktree snapshots: per-job git worktree instead of full checkout
  if [ "${worktree_snapshots:-0}" = "1" ]; then
    WTD="/home/andy/chapelgate/worktrees/$(basename $T)"
    if [ ! -d "$WTD" ]; then git -C /home/andy/chapelgate/repos/evolution-engine worktree add "$WTD" 2>/dev/null || true; fi
    if [ -d "$WTD" ]; then T="$WTD"; fi
  fi
  # v6.12 (eggbot 26 Nov, CEO 07:57): strip omniroute/ prefix so MODEL files/JOB_MODEL/PIN_MODEL naming omniroute/<x> pass preflight instead of silently falling back
  M=${M#omniroute/}; [ -n "$PIN_MODEL" ] && PIN_MODEL=${PIN_MODEL#omniroute/}
  # v6.14 zero-friction failover chain (STEER 2026-12-01 12:11): MODEL -> codex/gpt-5.6-sol (skip if gpt-oss-120b) -> auto/claude-sonnet -> free-only. Gemini never. Skip when PIN_MODEL set.
  ZF_ORIG_M=${ZF_ORIG_M:-$M}
  if [ -z "$PIN_MODEL" ] && [ -f /home/andy/chapelgate/dell-services/zero-friction/lane-failover.sh ]; then
    # shellcheck source=/dev/null
    . /home/andy/chapelgate/dell-services/zero-friction/lane-failover.sh
    if [ -n "${ZF_FORCE_M:-}" ]; then
      M=$ZF_FORCE_M; unset ZF_FORCE_M
      ZF_HOLD_PREFLIGHT=1
      echo "$(date -Iseconds) ZF FAILOVER: forced next '$M' (429/5xx/stall chain; preflight hold)" >> $T/history.log
    else
      _ZF_M=$(zf_pick_lane "$M" "$T")
      if [ -n "$_ZF_M" ] && [ "$_ZF_M" != "$M" ]; then
        echo "$(date -Iseconds) ZF FAILOVER: lane dead for '$M' -> '$_ZF_M' (LANES.tsv/STEER-chain)" >> $T/history.log
        M=$_ZF_M
        ZF_HOLD_PREFLIGHT=1
      fi
    fi
  fi
  # v6.10 model pin (eggbot 23 Nov 2026, public chief): PIN_MODEL beats MODEL file and reroute
  if [ -n "$PIN_MODEL" ]; then
    M=$PIN_MODEL
    PPM=$(/home/andy/chapelgate/dell-services/model-preflight/check.sh --pick "$M" "$(basename $T)")
    if [ "$PPM" != "$M" ]; then
      echo "$(date -Iseconds) MODEL PIN HOLD: pinned '$M' unavailable (preflight picked '$PPM'); holding, no fallback" >> $T/history.log
      echo "$(date -Iseconds) $(basename $T) HOLD pinned $M unavailable" >> /home/andy/chapelgate/dell-services/model-pin/HOLD.log
      exit 0
    fi
  fi
  # v6.4 model preflight (eggbot 17 Nov 2026, Andy voice): never start a cycle on a model opencode doesn't list - fall back + alert
  # v6.14: ZF_HOLD_PREFLIGHT keeps STEER chain hops (codex/claude/free-only) from being remapped to estate-coding
  if [ -z "$PIN_MODEL" ] && [ "${ZF_HOLD_PREFLIGHT:-0}" != 1 ]; then
    PM=$(/home/andy/chapelgate/dell-services/model-preflight/check.sh --pick "$M" "$(basename $T)")
    [ "$PM" != "$M" ] && echo "$(date -Iseconds) MODEL PREFLIGHT: '$M' not in opencode model list - this cycle uses '$PM' (alert in dell-watch/ALERTS.md)" >> $T/history.log
    M=$PM
  elif [ "${ZF_HOLD_PREFLIGHT:-0}" = 1 ]; then
    echo "$(date -Iseconds) MODEL PREFLIGHT HOLD: ZF chain keeps '$M'" >> $T/history.log
    ZF_HOLD_PREFLIGHT=0
  fi
  # v6.11 (eggbot 23 Nov 2026): opencode/* models (OpenCode Zen free) are passed as-is, everything else via omniroute/
  case "$M" in opencode/*) MM=$M ;; *) MM=omniroute/$M ;; esac
  # v6.8 lane-health pause/resume (eggbot 19 Nov 2026, Andy voice):
  # Detect error rate spikes (429s, timeouts) and pause unit launches instead
  # of burning cycles. Resume when error rate subsides.
  LANE_HEALTH_DIR=/home/andy/chapelgate/dell-services/lane-health
  if [ -n "$T0" ]; then
    $LANE_HEALTH_DIR/lane-health.sh "$T0" "$(basename $T)" "$T/.lane-health-state"
    case $? in
      paused) echo "$(date -Iseconds) LANE HEALTH PAUSE: unit paused due to error rate spike, skipping cycle start" >> $T/history.log; exit 0;;
    esac
  fi
  # v6.8 estate-wide cycle-start semaphore with jitter (eggbot 19 Nov 2026, Andy voice):
  # Serialize cycle starts across ~150 units so they don't burst the NVIDIA omniroute at once.
  # Acquire flock on a shared semaphore, sleep random jitter, release semaphore, then start the cycle.
  CYCLE_SEM="$T/.cycle-semaphore.lock"
  [ ! -f "$CYCLE_SEM" ] && touch "$CYCLE_SEM"
  JITTER=$(( RANDOM % 31 ))
  exec 9>"$CYCLE_SEM"
  sem_acquired=0
  for attempt in $(seq 1 5); do
    if flock -n 9; then
      sem_acquired=1
      break
    fi
    sleep 1
  done
  if [ $sem_acquired -eq 0 ]; then
    echo "$(date -Iseconds) SEMAPHORE: could not acquire cycle semaphore after 5 attempts; sleeping and retrying" >> $T/history.log
    exec 9>&-
    sleep 300
    continue
  fi
  echo "$(date -Iseconds) SEMAPHORE: acquired cycle semaphore with ${JITTER}s jitter" >> $T/history.log
  mkdir -p $T/out; echo "$(date -u -Iseconds) cycle=$c step=cycle-start" > $T/out/HEARTBEAT  # eggbot 20261124-1855 D435
  sleep $JITTER
  # Release the semaphore (flock auto-releases when FD 9 closes)
  exec 9>&-
  c=$((c+1))
  echo "{\"cycle\":$c,\"state\":\"running\",\"updated\":\"$(date -Iseconds)\",\"session\":\"$SID\"}" > $ST
  # ---- apply tier result to review mode before opencode run ----
  if [ $iscouncil -eq 1 ] && [ -n "$TIER_RESULT" ]; then
    case "$TIER_RESULT" in
      S)
        # tier S: one reviewer from different model family
        echo "$(date -Iseconds) TIER S: single reviewer from different family (estate-coding fallback)" >> $T/history.log
        MM="estate-coding"
        TAG="$TAG-s"
        ;;
      F)
        # tier F: exactly one reviewer from different model family, 30-min cap applies
        echo "$(date -Iseconds) TIER F: structural-fast, one reviewer diff family, 30-min cap" >> $T/history.log
        MM="estate-coding"
        TAG="$TAG-f"
        CT=$((iscouncil==1?1800:5400))
        ;;
      R)
        # tier R: full two-family council
        echo "$(date -Iseconds) TIER R: full two-family council (deepseek + mac-gpt-oss-120b)" >> $T/history.log
        # MM stays as-is (deepseek or mac-gpt-oss-120b depending on model)
        TAG="$TAG-r"
        ;;
      *)
        echo "$(date -Iseconds) TIER default R: no tier match, defaulting to full council" >> $T/history.log
        ;;
    esac
  fi
  LOG=$T/out/cycle-$(date +%H%M)-$c.log; CS=$(date +%s)
  type listener_snap >/dev/null 2>&1 && listener_snap  # eggbot 27 Nov listener sweep
  HUNG_START=$(date +%s)
  # council timeout: 30 min (1800s) instead of 5400s build cap
  CT=$((iscouncil==1?1800:5400))
  if [ -z "$SID" ]; then
    F=(); safe_attach brief "$T/BRIEF.md"; safe_attach steer "$T/STEER.md"; safe_attach runner-rules /home/andy/chapelgate/jobs-work-dell/readiness/RUNNER-RULES.md  # eggbot 24 Nov: inject_scan hook wraps every -f attachment
    run_watched $LOG timeout ${CT}s $HOME/.opencode/bin/opencode run "$P" -m "$MM" --dir $T --title "$TAG" "${F[@]}"; ec=$?
    HUNG_ELAPSED=$(( $(date +%s) - HUNG_START ))
    [ "$HUNG_ELAPSED" -gt 300 ] && echo "$(date -Iseconds) HUNG CYCLE: opencode run elapsed ${HUNG_ELAPSED}s (over 300s; stall watchdog kills at ${STALL_S:-900}s silent)" >> $T/history.log
    SID=$($HOME/.opencode/bin/opencode session list 2>/dev/null | awk -v t="$TAG" '$2==t{print $1; exit}')
  else
    run_watched $LOG timeout ${CT}s $HOME/.opencode/bin/opencode run "$CONT" -m "$MM" --dir $T --session "$SID"; ec=$?
    HUNG_ELAPSED=$(( $(date +%s) - HUNG_START ))
    [ "$HUNG_ELAPSED" -gt 300 ] && echo "$(date -Iseconds) HUNG CYCLE: opencode run elapsed ${HUNG_ELAPSED}s (over 300s; stall watchdog kills at ${STALL_S:-900}s silent)" >> $T/history.log
  fi
  CE=$(date +%s); echo "$(date -Iseconds) cycle=$c exit=$ec v6.1 session=$SID" >> $T/history.log
  echo "$(date -u -Iseconds) cycle=$c step=cycle-end exit=$ec" > $T/out/HEARTBEAT  # eggbot D435
  type listener_sweep >/dev/null 2>&1 && listener_sweep "$T" "$c"  # eggbot 27 Nov listener sweep
  if [ "$ec" != 0 ] && [ $((CE-CS)) -lt 30 ]; then INST=$((INST+1)); else INST=0; fi
  if [ ${INST:-0} -ge 2 ]; then echo "$(date -Iseconds) FRESH-SESSION: 2 exit=1 in a row on session $SID - starting fresh session, record in history.log" >> $T/history.log; SID=""; INST=0; fi
  # 3 consecutive ECONNREFUSED -> sleep and wait for router instead of burning cycles
  if [ "$ec" != 0 ] && echo "$ec" | grep -qE '^[0-9]+$' && [ "$ec" != "000" ] 2>/dev/null; then
    if grep -qi 'ECONNREFUSED\|connection refused\|connect timed out' $LOG 2>/dev/null; then
      ECONNREFUSED_COUNT=$((ECONNREFUSED_COUNT+1))
      if [ $ECONNREFUSED_COUNT -ge 3 ]; then
        echo "$(date -Iseconds) ROUTER OUTAGE: 3 ECONNREFUSED cycles detected; sleeping 5m and waiting for router to return (instead of burning cycles)" >> $T/history.log
        ECONNREFUSED_COUNT=0; c=$((c-2)); sleep 300; continue
      fi
    else
      ECONNREFUSED_COUNT=0
    fi
  else
    ECONNREFUSED_COUNT=0
  fi
  # v6.14 ZF runtime chain advance on 429/5xx or 3-cycle stall (STEER 12:11)
  if [ -z "$PIN_MODEL" ] && [ -f /home/andy/chapelgate/dell-services/zero-friction/lane-failover.sh ]; then
    # shellcheck source=/dev/null
    . /home/andy/chapelgate/dell-services/zero-friction/lane-failover.sh
    ZF_STALLS=${ZF_STALLS:-0}
    if [ "$ec" = "125" ]; then ZF_STALLS=$((ZF_STALLS+1)); else ZF_STALLS=0; fi
    # if codex hop answered as gpt-oss, treat as failed hop
    if [[ "${M#omniroute/}" == codex/gpt-5.6-sol ]] && ! zf_codex_answer_was_real "$LOG"; then
      echo "$(date -Iseconds) ZF FAILOVER: codex hop not a real codex answer (gpt-oss fallthrough) -> advance" >> $T/history.log
      _adv=1
    else
      _adv=0
    fi
    if [ "$_adv" = 1 ] || zf_should_switch "$ec" "$LOG" "$ZF_STALLS"; then
      _ZF_N=$(zf_next_in_chain "$M" "${ZF_ORIG_M:-$M}" "$T")
      if [ -n "$_ZF_N" ] && [ "$_ZF_N" != "$M" ]; then
        echo "$(date -Iseconds) ZF FAILOVER: switch '$M' -> '$_ZF_N' (ec=$ec stalls=$ZF_STALLS)" >> $T/history.log
        ZF_FORCE_M=$_ZF_N
        M=$_ZF_N
        ZF_STALLS=0
      fi
    fi
  fi

  # v6.x error_wrapping: classify failures
  if [ "$ec" != 0 ]; then
    err_msg=$(grep -Ei '429|timeout|provider down|crash|cooling' "$LOG" | tail -1 || echo "unknown")
    class="CRASH"; _em="${err_msg,,}"  # eggbot 26 Nov 18:10 (CEO 18:00 c): case-insensitive, exit 124 = cycle timeout not CRASH
    if [ "$ec" = 124 ]; then class="CYCLE_TIMEOUT";
    elif [[ "$_em" =~ "429" ]]; then class="RATE_LIMIT";
    elif [[ "$_em" =~ "provider down" ]]; then class="PROVIDER_DOWN";
    elif [[ "$_em" =~ "timeout" ]]; then class="TIMEOUT";
    elif [[ "$_em" =~ "cooling" ]]; then class="ALL_COOLING"; fi
    echo "$(date -Iseconds) ERROR WRAP: $class ($err_msg)" >> "$T/history.log"
  fi

  # v6.x FAILURE-LOG rule: done-gate check - verify council verdict + RESULT.md existence + pass-count evidence
  DONE_FIRST_LINE=$(head -1 "$T/out/MISSION_COMPLETE" 2>/dev/null | tr -d '\"' | cut -c1-200)
  if [ -s "$T/out/MISSION_COMPLETE" ] && [[ "$DONE_FIRST_LINE" != PASS* ]] && [[ "$DONE_FIRST_LINE" != BLOCKED:* ]]; then
    echo "PREFLIGHT FAIL: MISSION_COMPLETE first line is not PASS or BLOCKED: $DONE_FIRST_LINE" >&2
    mkdir -p "$T/out"; echo "BLOCKED: preflight - done-gate: MISSION_COMPLETE lacks PASS/BLOCKED verdict" > "$T/out/PREFLIGHT-FAIL"
    # eggbot 25 Nov 22:40 (python script bot): reject and keep looping instead of killing the unit
    _rj="$T/out/MISSION_COMPLETE.rejected-$(date +%Y%m%d-%H%M%S)"; mv "$T/out/MISSION_COMPLETE" "$_rj"
    echo "$(date -Iseconds) DONE-GATE REJECT: MISSION_COMPLETE first line not PASS/BLOCKED -> $(basename "$_rj"); loop continues" >> "$T/history.log"
    printf '\n## runner %s\nYour MISSION_COMPLETE was rejected: its FIRST LINE must start with PASS or BLOCKED:. Keep working; rewrite it only when true.\n' "$(date -Iseconds)" >> "$T/STEER.md"
    sleep 15; continue
  fi
  # v6.14 pass-count evidence gate (CEO order 20:50 GMT 1 Dec): MISSION_COMPLETE/RESULT.md must cite raw out_raw pass counts
  if [ -s "$T/out/MISSION_COMPLETE" ]; then
    _rc=0
    [ -s "$T/out/RESULT.md" ] && [ $(wc -c < "$T/out/RESULT.md") -ge 200 ] || { _rc=1; echo "DONE-GATE REJECT: RESULT.md missing or <200 bytes" >> "$T/history.log"; }
    ls "$T/out/raw"/*-output.log >/dev/null 2>&1 || { _rc=1; echo "DONE-GATE REJECT: no raw test output in out/raw/" >> "$T/history.log"; }
    [ -s "$T/out/raw/SHA" ] || { _rc=1; echo "DONE-GATE REJECT: out/raw/SHA missing" >> "$T/history.log"; }
    # RESULT.md must cite a pass count line
    grep -qE 'pass=[0-9]+[[:space:]]+fail=[0-9]+' "$T/out/RESULT.md" 2>/dev/null || { _rc=1; echo "DONE-GATE REJECT: RESULT.md lacks pass=fail count line" >> "$T/history.log"; }
    if [ "$_rc" != 0 ]; then
      _rj="$T/out/MISSION_COMPLETE.rejected-$(date +%Y%m%d-%H%M%S)"; mv "$T/out/MISSION_COMPLETE" "$_rj"
      echo "$(date -Iseconds) DONE-GATE REJECT: evidence gate: no raw pass count cited -> $(basename "$_rj"); loop continues" >> "$T/history.log"
      printf '\n## runner %s\nYour MISSION_COMPLETE was rejected: evidence gate — no raw pass count cited from out/raw/. RESULT.md must cite pass=fail counts from out_raw files, name PR, head SHA (from out/raw/SHA), test counts, parked items. Commit + PR + both councils MERGE at exact head first.\n' "$(date -Iseconds)" >> "$T/STEER.md"
      sleep 15; continue
    fi
  fi
  # eggbot 26 Nov 09:10 (python script bot): optional per-task MC gate. $T/MC-GATE.py exit!=0 -> reject + loop
  if [ -s "$T/out/MISSION_COMPLETE" ] && [ -x "$T/MC-GATE.py" ] && ! _gout=$(timeout 120 "$T/MC-GATE.py" 2>&1); then
    _rj="$T/out/MISSION_COMPLETE.rejected-$(date +%Y%m%d-%H%M%S)"; mv "$T/out/MISSION_COMPLETE" "$_rj"
    echo "$(date -Iseconds) MC-GATE REJECT -> $(basename "$_rj"); loop continues" >> "$T/history.log"
    printf '\n## runner MC-GATE %s\nYour MISSION_COMPLETE was REJECTED by MC-GATE.py. Fix every line below, then rewrite it:\n%s\n' "$(date -Iseconds)" "$_gout" >> "$T/STEER.md"
    sleep 15; continue
  fi
  if [ -s $T/out/MISSION_COMPLETE ]; then echo "{\"cycle\":$c,\"state\":\"$(head -1 $T/out/MISSION_COMPLETE | tr -d '\"' | cut -c1-200)\",\"updated\":\"$(date -Iseconds)\"}" > $ST; exit 0; fi
  if grep -q -i -E 'cooling down|HTTP 429|status 429|rate.?limit(ed)? exceeded|Too Many Requests' $LOG && [ $FREE -lt 72 ]; then FREE=$((FREE+1)); c=$((c-1)); echo "$(date -Iseconds) quota-wait $FREE (cycle not counted)" >> $T/history.log; sleep 300; else sleep 15; fi
done
echo "{\"cycle\":$MAX,\"state\":\"STALLED\",\"updated\":\"$(date -Iseconds)\"}" > $ST; exit 1
