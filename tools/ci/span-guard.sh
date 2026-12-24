#!/bin/bash
# 1.6.1 D1 (docs/R1_6_1.md L13; docs/ci/BUILD_YML_NOTES.md N228): span-shots-app's guard, so that one simulator that stops
# answering cannot hold the step "Shots on four devices (SpanShotsUITests)" to its 140 min. Why: in D1's run 50630134970
# (attempts 1 and 2; D0's run 50596796261 most likely alike) the iPad mini (A17 Pro) on iOS 27.0 gave
#   sim quiet: ipadmini chronod=? PosterBoard=? (bootout rc 124/124, disable rc 124/124, call s 300+119/300+121, not
#   settled after 436 s: chronod ? PosterBoard ? widget ? poster ?, samples 16 (no tree 10))
# and then nothing until the step's limit: the step's next calls, `xcrun simctl ui … appearance light` and `xcrun simctl
# status_bar … override`, have no limit (attempt 2 left no ipadmini-tests.log, so its xcodebuild never started), and the
# iPad Pro 13-inch and the iPhone 17 were never taken. In 1.6's V this step passed in 58-82 min with the same runner
# image (macos27 20261216.0451.1) and runtimes. The simulator on the hosted runner, not the app.
# That "?" form (no process tree, bootout rc 124) is no sign by itself (the review of 2897143): of its 6 lines in the
# saved logs, 3 came on devices that answered, the next line 107-146 s later with the two calls and the 60 s for the
# banner (1.5.1 V5's blank-paper ipad13; 50425963739's span-shots-my ipadmini; 1.6's V, span-shots-my's ipadmini), 2
# before long silences in those two calls that ended (1,366 s: 1.6 D0, span-shots-my's ipadmini; 3,388 s: 50425963739,
# blank-paper's ipadmini; both with the 60 s; their tests then passed), and 1 before D1's. The two calls' own limits
# tell them apart: together they took at most 86 s on a device that answered, and 1,300 s or more in a silence.
#
# Its own process: bash 3.2, `set -uo pipefail`, never -e; every simctl call is bounded by the clock ($SECONDS: TERM,
# KILL 2 s later, then let go without a wait, as tools/ci/sim-quiet.sh does: a process stuck in the kernel must not hold
# the step). simctl is called by its own path (`xcrun -f simctl`, as tools/ci/span-photos.sh), so the signal reaches it.
#
#   bash tools/ci/span-guard.sh ready <label> <udid> <quiet total s> <result file> <first|again>
#     The step's plain path, each call bounded: ("again": `simctl shutdown` first, 120 s), `simctl boot` and `simctl
#     bootstatus -b` (900 s together on the first boot: a job's first boot took about 490 s in D1; 600 s for any other;
#     in "first" each has SG_BOOT_MORE s more, 0 unless the job sets it, N263),
#     tools/ci/sim-quiet.sh <udid> <label> <quiet total> (its own limits; stopped at total + 120 s), `simctl ui …
#     appearance light` and `simctl status_bar … override --time 9:41 …` (240 s each). The device does not answer when
#     the boot or bootstatus fails or runs past its limit, sim-quiet runs past its limit, or the appearance or status
#     bar call runs past 240 s. sim-quiet's line is printed as before and not read: neither its "?" form (see above)
#     nor "not settled" with bootout rc 124 (the iPad Pro 13-inch's line in green runs: V5, D0 and 1.6's V) is a sign.
#     Then:
#     (1) the reset: `simctl shutdown` (120 s), `simctl erase` (180 s), and the plain path again on the same device with
#         sim-quiet's total 240 and the label <label>-reset (a shutdown that runs past its limit goes on at (2));
#     (2) when the device still does not answer: a fresh device, `simctl create` with the name, device type and runtime
#         of <udid> (read from `simctl list -j devices`, 60 s; the create 120 s), and the plain path on it (total 240,
#         label <label>-fresh).
#     A device given up is shut down in the background, not waited for (`simctl shutdown`, stopped after 120 s), unless
#     a shutdown of it already ran past its limit: <udid> before the fresh device is made, the fresh one when it fails.
#     All of it within a budget from the start (first 2100 s, again 1500 s): a call is given what is left at most.
#     Longer waits (SG_SET, SG_QUIET_MORE above the normal 240 and 120, SG_BOOT_MORE above 0): only in "first", and only
#     as far as SG_RESERVE (900 s) of the budget stays for the reset or the fresh device after them (on the fresh device
#     itself: all that is left, nothing comes after it); never below the normal limits. "again" has the normal limits at
#     most (SG_SET_AGAIN, SG_QUIET_MORE_AGAIN, no SG_BOOT_MORE), or its 1500 s would be gone before a reset.
#     Writes the UDID to use (<udid>, or the fresh one) into <result file> and ends with 0; ends with 1, <result file>
#     empty, when no device answers or the budget is used up (the step then marks the device failed and goes on).
#   bash tools/ci/span-guard.sh run <label> <seconds> <simctl words…>
#     One simctl call bounded at <seconds> (the device lookup's and sim_env's lists, the dark photos' appearance calls,
#     `log show`): its stdout and stderr as its own (stdout first), its status; 124 when it was stopped, with its line
#     on stderr.
#   bash tools/ci/span-guard.sh limit <pid> <seconds> <file> <label>
#     Beside a test run (in the background): when <pid> still runs after <seconds>, writes its line into <file>, TERM,
#     KILL 30 s later. Ends at once when the step stops it (TERM) or when <pid> has ended.
#   bash tools/ci/span-guard.sh off <udid> <label>
#     `simctl shutdown` bounded at 120 s; always 0.
#   bash tools/ci/span-guard.sh summary <lines file>
#     The Summary's lines: the count of "span guard:" lines and the lines.
#
# Every branch away from the plain path prints exactly one line that starts with "span guard: " (and appends it to
# $SPAN_GUARD_LINES when that is set); a device that answers prints none, so a run with no stalled simulator has 0:
#   span guard: <label> reset <udid> (<why>)
#   span guard: <label> ready <udid> after the reset (<n> s)
#   span guard: <label> fresh for <udid> (<why>)
#   span guard: <label> replaced <old udid> with <new udid> (<name> | <device type> | <runtime>; <n> s)
#   span guard: <label> failed (<why>; <n> s)
#   span guard: <label> test limit: xcodebuild stopped after <n> s (limit <s> s)
#   span guard: <label> shutdown did not end in <n> s
#   span guard: <label> simctl <first word> did not end in <n> s
#   span guard: <label> SG_BOOT_MORE "<value>" is no number of seconds: 0 taken
# Every boot that "ready" tries prints its time, in the log alone (no branch, so never in $SPAN_GUARD_LINES; N263):
#   boot: <label> took <n> s (limit <m> s)[, stopped|, bootstatus ended with <status>]
# The limits can be set from the environment for a dry run (SG_SHUT, SG_ERASE, SG_BOOT1, SG_BOOT2, SG_SET, SG_LIST,
# SG_CREATE, SG_QUIET_MORE, SG_BUDGET_FIRST, SG_BUDGET_AGAIN, SG_SET_AGAIN, SG_QUIET_MORE_AGAIN, SG_RESERVE, SG_QUIET:
# another sim-quiet). build.yml sets four, for span-shots-app's photo step alone: SG_SET 3600, SG_QUIET_MORE 1800,
# SG_BUDGET_FIRST 5400 (since 1.7, N261) and SG_BOOT_MORE 900 (N263) in the iPad mini's own job; 240, 120, 2100 and 0 as
# below in the other. Only "ready" reads them.
set -uo pipefail

SG_SHUT="${SG_SHUT:-120}"
SG_ERASE="${SG_ERASE:-180}"
SG_BOOT1="${SG_BOOT1:-900}"
SG_BOOT2="${SG_BOOT2:-600}"
SG_BOOT_MORE="${SG_BOOT_MORE:-0}"
SG_SET="${SG_SET:-240}"
SG_LIST="${SG_LIST:-60}"
SG_CREATE="${SG_CREATE:-120}"
SG_QUIET_MORE="${SG_QUIET_MORE:-120}"
SG_BUDGET_FIRST="${SG_BUDGET_FIRST:-2100}"
SG_BUDGET_AGAIN="${SG_BUDGET_AGAIN:-1500}"
SG_SET_AGAIN="${SG_SET_AGAIN:-240}"
SG_QUIET_MORE_AGAIN="${SG_QUIET_MORE_AGAIN:-120}"
SG_RESERVE="${SG_RESERVE:-900}"
HERE="$(cd "$(dirname "$0")" && pwd)"
QUIET="${SG_QUIET:-$HERE/sim-quiet.sh}"
RC=0
CAP=0
WAIT=0
LIM=0
G0=0
BUDGET=0
WHY=""
TMPD=""
NEWU=""
INFO=""
HUNG=0

say() {  # say <words…>: one "span guard:" line, in the log and in $SPAN_GUARD_LINES
  echo "span guard: $*"
  if [ -n "${SPAN_GUARD_LINES:-}" ]; then echo "span guard: $*" >> "$SPAN_GUARD_LINES" 2> /dev/null || true; fi
}

setup() {  # setup: TMPD (removed at the end) and SIMCTL
  TMPD="$(mktemp -d "${RUNNER_TEMP:-${TMPDIR:-/tmp}}/span-guard.XXXXXX" 2> /dev/null || true)"
  if [ -z "$TMPD" ] || [ ! -d "$TMPD" ]; then say "no temporary folder (mktemp failed)"; return 1; fi
  trap 'rm -f "$TMPD"/out "$TMPD"/out.err "$TMPD"/quiet "$TMPD"/quiet.err "$TMPD"/info "$TMPD"/info.err; rmdir "$TMPD" 2> /dev/null' EXIT
  SIMCTL="$(xcrun -f simctl 2> /dev/null || true)"
  if [ -n "$SIMCTL" ] && [ -x "$SIMCTL" ]; then SIM=("$SIMCTL"); else SIM=(xcrun simctl); fi
  return 0
}

timed() {  # timed <limit s> <out file> <command…>: RC its status, 124 when it ran past <limit> (stdout <out>, stderr <out>.err)
  local L="$1" O="$2" P T0=$SECONDS W=0
  shift 2
  : > "$O"; : > "$O.err"
  if [ "$L" -le 0 ]; then RC=124; return 0; fi
  "$@" > "$O" 2> "$O.err" < /dev/null &
  P=$!
  while kill -0 "$P" 2> /dev/null; do
    if [ $((SECONDS - T0)) -ge "$L" ]; then
      {  # bash's own "Terminated" line for the stopped call goes nowhere; the caller writes the line that counts
        kill -TERM "$P"
        while kill -0 "$P" && [ "$W" -lt 4 ]; do sleep 0.5; W=$((W + 1)); done
        kill -KILL "$P"
        while kill -0 "$P" && [ "$W" -lt 6 ]; do sleep 0.5; W=$((W + 1)); done
        if kill -0 "$P"; then disown "$P"; else wait "$P"; fi    # one stuck in the kernel is let go, not waited for
      } 2> /dev/null
      RC=124
      return 0
    fi
    sleep 0.5
  done
  wait "$P"
  RC=$?
  return 0
}

cap() {  # cap <limit s>: CAP, <limit> or what is left of the budget when that is less
  local LEFT=$((BUDGET - (SECONDS - G0)))
  CAP="$1"
  if [ "$LEFT" -lt "$CAP" ]; then CAP="$LEFT"; fi
  if [ "$CAP" -lt 0 ]; then CAP=0; fi
}

patient() {  # patient <limit s> <normal limit s>: WAIT, <limit> as far as SG_RESERVE s of the budget stay after it; the
  # normal limit (or <limit> when that is less) in any case, as if there were no longer waits
  WAIT=$((BUDGET - (SECONDS - G0) - SG_RESERVE))
  if [ "$WAIT" -lt "$2" ]; then WAIT="$2"; fi
  if [ "$WAIT" -gt "$1" ]; then WAIT="$1"; fi
}

sim() {  # sim <limit s> <simctl words…>: RC (124: stopped), LIM the limit it had; its output in $TMPD/out(.err)
  cap "$1"
  shift
  LIM="$CAP"
  timed "$CAP" "$TMPD/out" "${SIM[@]}" "$@"
}

late() {  # late <what>: WHY for a call that was stopped (or not made: the budget)
  if [ "$LIM" -le 0 ]; then WHY="$1 not made: the budget of $BUDGET s was used up"; else WHY="$1 did not end in $LIM s"; fi
}

shown() {  # shown: the last call's own stderr, in the step's log as before (bootstatus, light, the status bar, shutdown)
  if [ -s "$TMPD/out.err" ]; then cat "$TMPD/out.err"; fi
}

took() {  # took <label> <start> <limit s> [<how it failed>]: the boot's line (N263); none for a boot that was not made
  if [ "$3" -gt 0 ]; then echo "boot: $1 took $((SECONDS - $2)) s (limit $3 s)${4:-}"; fi
}

plain() {  # plain <label> <udid> <quiet total> <boot limit>: the plain path, bounded. 0: the device answers; 1: WHY
  local LABEL="$1" U="$2" Q="$3" BL="$4" T=$SECONDS MORE=0 BM=0
  patient $((BL + SG_BOOT_MORE)) "$BL"
  BL="$WAIT"
  cap "$BL"                                             # its line says the limit it really has: less near the budget's end
  BM="$CAP"
  sim "$BL" boot "$U"                                   # its status is not read, as before ("Unable to boot … Booted")
  if [ "$RC" = 124 ]; then late "simctl boot"; took "$LABEL" "$T" "$BM" ", stopped"; return 1; fi
  sim $((BL - (SECONDS - T))) bootstatus "$U" -b
  shown
  case "$RC" in
    0) took "$LABEL" "$T" "$BM" ;;
    124) took "$LABEL" "$T" "$BM" ", stopped" ;;
    *) took "$LABEL" "$T" "$BM" ", bootstatus ended with $RC" ;;
  esac
  if [ "$RC" = 124 ] && [ "$LIM" -le 0 ]; then late "simctl bootstatus"; return 1; fi
  if [ "$RC" = 124 ]; then WHY="simctl boot and bootstatus did not end in $((SECONDS - T)) s (limit $BL s)"; return 1; fi
  if [ "$RC" != 0 ]; then WHY="simctl bootstatus ended with $RC"; return 1; fi
  patient $((Q + SG_QUIET_MORE)) $((Q + SG_QUIET_MORE_AGAIN))
  MORE=$((WAIT - Q))
  cap "$WAIT"
  if [ $((CAP - MORE)) -lt "$Q" ]; then                 # less of the budget is left: a shorter total
    Q=$((CAP - MORE))
    if [ "$Q" -lt 30 ]; then LIM=0; late "sim-quiet"; return 1; fi
  fi
  LIM="$CAP"
  timed "$CAP" "$TMPD/quiet" bash "$QUIET" "$U" "$LABEL" "$Q"
  cat "$TMPD/quiet" 2> /dev/null                         # its "sim quiet:" line in the step's log, as before (not read)
  if [ "$RC" = 124 ]; then late "sim-quiet"; return 1; fi
  patient "$SG_SET" "$SG_SET_AGAIN"
  sim "$WAIT" ui "$U" appearance light                    # the call that held D1's step (no limit before)
  shown
  if [ "$RC" = 124 ]; then late "simctl ui appearance light"; return 1; fi
  patient "$SG_SET" "$SG_SET_AGAIN"
  sim "$WAIT" status_bar "$U" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3
  shown
  if [ "$RC" = 124 ]; then late "simctl status_bar override"; return 1; fi
  return 0
}

reset() {  # reset <label> <udid>: shutdown, erase, the plain path again. 0: it answers; 1: WHY
  local E=0
  sim "$SG_SHUT" shutdown "$2"
  shown
  if [ "$RC" = 124 ]; then late "the reset's simctl shutdown"; HUNG=1; return 1; fi
  sim "$SG_ERASE" erase "$2"
  E="$RC"
  shown
  if [ "$RC" = 124 ]; then late "the reset's simctl erase"; return 1; fi
  if plain "$1-reset" "$2" 240 "$SG_BOOT2"; then return 0; fi
  WHY="after the reset (erase rc $E): $WHY"
  return 1
}

fresh() {  # fresh <label> <udid>: a new device of <udid>'s name, type and runtime, the plain path on it. NEWU, INFO; 1: WHY
  local NAME="" TYPE="" RT="" U=""
  NEWU=""
  INFO=""
  sim "$SG_LIST" list -j devices
  if [ "$RC" = 124 ]; then late "simctl list"; return 1; fi
  if [ "$RC" != 0 ]; then WHY="simctl list ended with $RC"; return 1; fi
  python3 -I -c '
import json, sys
try:
    data = json.load(open(sys.argv[1], encoding="utf-8"))
except Exception:
    raise SystemExit(1)
for runtime, items in data.get("devices", {}).items():
    for d in items:
        if d.get("udid") == sys.argv[2] and d.get("name") and d.get("deviceTypeIdentifier"):
            print("%s\t%s\t%s" % (d["name"], d["deviceTypeIdentifier"], runtime))
            raise SystemExit(0)
raise SystemExit(1)
' "$TMPD/out" "$2" > "$TMPD/info" 2> "$TMPD/info.err" || true
  IFS=$'\t' read -r NAME TYPE RT < "$TMPD/info" || true
  if [ -z "$NAME" ] || [ -z "$TYPE" ] || [ -z "$RT" ]; then WHY="$2 is not in simctl list"; return 1; fi
  INFO="$NAME | $TYPE | $RT"
  sim "$SG_CREATE" create "$NAME" "$TYPE" "$RT"
  shown
  if [ "$RC" = 124 ]; then late "simctl create"; return 1; fi
  U="$(tr -d ' \r\n' < "$TMPD/out" 2> /dev/null || true)"
  if [ "$RC" != 0 ] || ! grep -qE '^[0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12}$' <<< "$U"; then
    WHY="simctl create ended with $RC (\"$U\")"
    return 1
  fi
  NEWU="$U"
  SG_RESERVE=0                                           # the last device: nothing comes after it to keep the reserve for
  if plain "$1-fresh" "$U" 240 "$SG_BOOT2"; then return 0; fi
  WHY="the fresh device $U: $WHY"
  return 1
}

ready() {  # ready <label> <udid> <quiet total s> <result file> <first|again>
  local LABEL="$1" OLD="$2" Q="$3" RES="$4" MODE="$5" BL="$SG_BOOT1" GO=1
  if ! : > "$RES"; then say "$LABEL failed ($RES cannot be written)"; return 1; fi
  G0=$SECONDS
  BUDGET="$SG_BUDGET_FIRST"
  if [ "$MODE" = again ]; then
    BUDGET="$SG_BUDGET_AGAIN"
    BL="$SG_BOOT2"
    SG_BOOT_MORE=0
    if [ "$SG_SET" -gt "$SG_SET_AGAIN" ]; then SG_SET="$SG_SET_AGAIN"; fi
    if [ "$SG_QUIET_MORE" -gt "$SG_QUIET_MORE_AGAIN" ]; then SG_QUIET_MORE="$SG_QUIET_MORE_AGAIN"; fi
    sim "$SG_SHUT" shutdown "$OLD"
    shown
    if [ "$RC" = 124 ]; then late "simctl shutdown"; GO=0; HUNG=1; fi
  fi
  case "$SG_BOOT_MORE" in                                # a word would end the script in its sums (set -u)
    *[!0-9]* | ??????*) say "$LABEL SG_BOOT_MORE \"$SG_BOOT_MORE\" is no number of seconds: 0 taken"; SG_BOOT_MORE=0 ;;
    *) SG_BOOT_MORE=$((10#$SG_BOOT_MORE)) ;;             # "0900" is 900, not a number in base 8
  esac
  if [ "$GO" = 1 ]; then
    if plain "$LABEL" "$OLD" "$Q" "$BL"; then echo "$OLD" > "$RES"; return 0; fi
    say "$LABEL reset $OLD ($WHY)"
    if reset "$LABEL" "$OLD"; then
      say "$LABEL ready $OLD after the reset ($((SECONDS - G0)) s)"
      echo "$OLD" > "$RES"
      return 0
    fi
  fi
  say "$LABEL fresh for $OLD ($WHY)"
  if [ "$HUNG" = 0 ]; then let_go "$OLD"; fi             # the old device does not stay booted beside the next ones
  if fresh "$LABEL" "$OLD"; then
    say "$LABEL replaced $OLD with $NEWU ($INFO; $((SECONDS - G0)) s)"
    echo "$NEWU" > "$RES"
    return 0
  fi
  if [ -n "$NEWU" ]; then let_go "$NEWU"; fi
  say "$LABEL failed ($WHY; $((SECONDS - G0)) s)"
  return 1
}

let_go() {  # let_go <udid>: `simctl shutdown` in the background, not waited for (it uses none of the budget), stopped
  # after SG_SHUT s (TERM, KILL 2 s later); its output goes nowhere, so it cannot hold the step's log
  (
    "${SIM[@]}" shutdown "$1" > /dev/null 2>&1 < /dev/null &
    P=$!
    W=0
    while kill -0 "$P" 2> /dev/null && [ "$W" -lt "$SG_SHUT" ]; do sleep 1; W=$((W + 1)); done
    if kill -0 "$P" 2> /dev/null; then
      kill -TERM "$P" 2> /dev/null
      sleep 2
      kill -KILL "$P" 2> /dev/null
    fi
  ) > /dev/null 2>&1 < /dev/null &
}

run_bounded() {  # run_bounded <label> <limit s> <simctl words…>: one simctl call; its output as its own, its status
  local LABEL="$1"
  shift
  G0=$SECONDS
  BUDGET="$1"
  sim "$@"
  cat "$TMPD/out" 2> /dev/null
  if [ -s "$TMPD/out.err" ]; then cat "$TMPD/out.err" >&2; fi
  if [ "$RC" = 124 ]; then say "$LABEL simctl $2 did not end in $LIM s" >&2; fi
  return "$RC"
}

limit() {  # limit <pid> <seconds> <file> <label>, in the background beside a test run
  local P="$1" L="$2" F="$3" LABEL="$4" S="" W=0
  trap 'if [ -n "$S" ]; then kill "$S" 2> /dev/null; fi; exit 0' TERM
  while kill -0 "$P" 2> /dev/null; do
    if [ "$SECONDS" -ge "$L" ]; then
      echo "span guard: $LABEL test limit: xcodebuild stopped after $SECONDS s (limit $L s)" > "$F" 2> /dev/null || true
      say "$LABEL test limit: xcodebuild stopped after $SECONDS s (limit $L s)"
      kill -TERM "$P" 2> /dev/null
      while kill -0 "$P" 2> /dev/null && [ "$W" -lt 30 ]; do
        sleep 1 &
        S=$!
        wait "$S" 2> /dev/null
        S=""
        W=$((W + 1))
      done
      kill -KILL "$P" 2> /dev/null
      exit 0
    fi
    sleep 5 &
    S=$!
    wait "$S" 2> /dev/null
    S=""
  done
  exit 0
}

off() {  # off <udid> <label>: a shutdown bounded at SG_SHUT s
  G0=$SECONDS
  BUDGET="$SG_SHUT"
  sim "$SG_SHUT" shutdown "$1"
  shown
  if [ "$RC" = 124 ]; then say "$2 shutdown did not end in $LIM s"; fi
  return 0
}

summary() {  # summary <lines file>
  local N=0
  if [ -s "$1" ]; then N="$(grep -c '^span guard: ' "$1" 2> /dev/null || true)"; fi
  echo "- span guard (N228): ${N:-0} lines (0 when every simulator answered; tools/ci/span-guard.sh)"
  if [ -s "$1" ]; then sed 's/^/  - /' "$1"; fi
  return 0
}

CMD="${1:-}"
if [ "$#" -gt 0 ]; then shift; fi
case "$CMD" in
  ready)
    if [ "$#" -ne 5 ] || { [ "$5" != first ] && [ "$5" != again ]; }; then say "usage: ready <label> <udid> <quiet total> <result file> <first|again>"; exit 1; fi
    setup || exit 1
    ready "$@"
    exit $? ;;
  run)
    if [ "$#" -lt 3 ] || ! [ "$2" -gt 0 ] 2> /dev/null; then say "usage: run <label> <seconds> <simctl words…>" >&2; exit 2; fi
    if ! setup >&2; then shift 2; exec xcrun simctl "$@"; fi    # no temporary folder: the call as before, unbounded
    run_bounded "$@"
    exit $? ;;
  limit)
    if [ "$#" -ne 4 ]; then say "usage: limit <pid> <seconds> <file> <label>"; exit 0; fi
    limit "$@" ;;
  off)
    if [ "$#" -ne 2 ]; then say "usage: off <udid> <label>"; exit 0; fi
    setup || exit 0
    off "$@"
    exit 0 ;;
  summary)
    summary "${1:-}"
    exit 0 ;;
  *)
    say "usage: ready | run | limit | off | summary (tools/ci/span-guard.sh)"
    exit 1 ;;
esac
