# A time limit per device for the photo steps, with one shutdown, reboot and retry of that device (1.6.1, after V's run
# 51254629905; docs/ci/BUILD_YML_NOTES.md N260). tools/ci/span-guard.sh (N228) guards span-shots-app's boot call by call;
# this file guards a device's whole turn in a step, so any call that does not come back is covered, whichever it is.
#
# Sourced (`.`) by build.yml's "Shots on four devices" (blank-paper), "Screenshots (iPhone, 6.9-inch iPhone, iPad mini,
# 11-inch iPad; ...)" (build-and-test) and "The joined months' photos on four devices" (span-shots-my): it only sets
# variables and defines functions. Bash 3.2, under the steps' bash -e.
#
#   dg_setup <folder> [<photo folder>...]
#       <folder> takes device-guard.txt (written only when the guard does something) and holds the step's env.txt; the
#       photo folders are where a cut turn's files are set aside from.
#   dg_device <id> <limit s> <retry's limit s> <log|-> <command...>
#       One device's turn: the command (a function of the step) runs in a subshell and process group of its own, with the
#       step's output. A turn that ends by itself inside its limits is not touched: its status is returned, and nothing is
#       printed or written (status 93 is the command's "this device is skipped", as `continue` was: 0 here; not a small
#       number, because simctl itself ends with 2, 3, 4, ...).
#       A turn is cut (TERM, KILL DG_TERM s later) when it runs past its limit, or when <log> (the xcodebuild log; "-":
#       none) has not grown for DG_SILENT s. Then:
#         - a failed test or a crash in <log>: the device is given up. A test that failed is never run again by the guard;
#         - else `simctl shutdown` (120 s) and the simulator's state in `simctl list` (60 s): when it is not "Shutdown" the
#           device is given up. The tests' runner lives in the simulator, not in the cut process group: it could go on
#           writing its photos into the folder, among the retry's;
#         - else once: the turn's files into <photo folder>/device-guard/<id>/ (.png as .first-png, so no count or
#           comparison reads them), its lines out of env.txt and ink.txt, and the command again from its start with
#           DG_AGAIN=-again. So every photo of a retried device is the retry's, from a new boot.
#       A retry that is cut too, or that ends with 93, gives the device up: DG_LOST is set, the status is 0 (the step goes
#       on with its next device), and the device's line is taken out of env.txt, so the job's own check "The simulators
#       used are the table's" fails: a device without its photos cannot leave the job green.
#   dg_udid <udid>          called by the command as soon as it knows its simulator: what the guard shuts down
#   dg_run <label> <limit s> <command...>     one command with a limit; its output and status, 124 when it was stopped
#   dg_off <udid> <id>      `simctl shutdown` with span-guard.sh's limit (120 s); always 0
#
# DG_KEEP: names of the step's variables that a turn hands on to the next one (it runs in a subshell).
# The lines, each an annotation in the log and a line of device-guard.txt (a run in which no device is cut has none):
#   device guard: <id> cut: <why>[; tests: <n> started, <m> ended, running <name|none>]; load <load averages>[; the
#     log's last line: ...]
#   device guard: <id> again: shut down[, its files set aside], taken once more from the boot (limit <s> s)
#   device guard: <id> again: ended with <status> after <s> s
#   device guard: <id> given up: <why>
#   device guard: <label> stopped: <why>
# and span-guard.sh's own "span guard: <id> shutdown did not end in 120 s".

DG_HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DG_TMP="${RUNNER_TEMP:-${TMPDIR:-/tmp}}/device-guard"
DG_SILENT="${DG_SILENT:-600}"   # the longest silence of a passing run's log: 186 s in 47 turns (N260)
DG_TERM="${DG_TERM:-30}"
DG_POLL="${DG_POLL:-3}"
# A failed test or a crash in the xcodebuild log; also when it stands before a silence.
DG_FAILED=': error: -\[|^Test Case .* failed \(|^Restarting after unexpected exit|[Uu]nexpected exit|crashed (in|while|with) '
DG_KEEP=""
DG_OUT="."
DG_PHOTOS=""
DG_AGAIN=""
DG_LOST=""
DG_PID=""
DG_RC=0
DG_WHY=""
DG_STATE=""

dg_setup() {
  DG_OUT="$1"
  shift
  DG_PHOTOS="$*"
  mkdir -p "$DG_OUT" "$DG_TMP"
}

dg_say() {  # dg_say <notice|warning|error> <words...>: one line, in the log and in device-guard.txt
  local KIND="$1"
  shift
  echo "::$KIND::device guard: $*"
  { echo "device guard: $*" >> "$DG_OUT/device-guard.txt"; } 2> /dev/null || true
}

dg_udid() { echo "$1" > "$DG_TMP/udid" || true; }

dg_state() {  # dg_state <udid> <id>: the simulator's state in `simctl list` (60 s at most); "?" when the list does not tell
  local S
  S="$(bash "$DG_HERE/span-guard.sh" run "$2" 60 list -j devices 2> /dev/null | DG_U="$1" python3 -I -c '
import json, os, sys
for items in json.load(sys.stdin).get("devices", {}).values():
    for d in items:
        if d.get("udid") == os.environ["DG_U"]:
            print(d.get("state", "?"))
            raise SystemExit
' 2> /dev/null || true)"
  echo "${S:-?}"
}

dg_down() {  # dg_down <udid> <id>: `simctl shutdown`, then 0 only when the list says "Shutdown"; DG_STATE what it says
  dg_off "$1" "$2"
  DG_STATE="$(dg_state "$1" "$2")"
  case "$DG_STATE" in Shutdown | "?") ;; *) sleep 10; DG_STATE="$(dg_state "$1" "$2")" ;; esac
  [ "$DG_STATE" = Shutdown ]
}

dg_tests() {  # dg_tests <log>: "<n> started, <m> ended, running <name|none>" of the tests its lines name
  awk -F"'" '/^Test Case .* started\./ { n++; r = $2 }
    /^Test Case .* (passed|failed|skipped) \(/ { m++; if ($2 == r) r = "" }
    END { printf "%d started, %d ended, running %s\n", n, m, (r == "" ? "none" : r) }' "$1" 2> /dev/null || echo "?"
}

dg_off() { SPAN_GUARD_LINES="$DG_OUT/device-guard.txt" bash "$DG_HERE/span-guard.sh" off "$1" "$2" || true; }

dg_end() {  # dg_end <process group> <s>: TERM, KILL <s> later; one stuck in the kernel is let go after 10 s more
  local W=0 G="-$1"
  {
    kill -0 -- "$G" || G="$1"             # without a group of its own (never seen in 4,000 starts): at least the shell itself
    kill -TERM -- "$G" || true
    while kill -0 -- "$G" && [ "$W" -lt "$2" ]; do sleep 1; W=$((W + 1)); done
    kill -KILL -- "$G" || true
    W=0
    while kill -0 "$1" && [ "$W" -lt 10 ]; do sleep 1; W=$((W + 1)); done
    if kill -0 "$1"; then disown "$1" || true; else wait "$1" || true; fi
  } 2> /dev/null
  return 0
}

dg_go() {  # dg_go <limit s> <log|-> <command...>: DG_RC its status; DG_WHY why it was cut (empty: it ended by itself)
  local L="$1" LOG="$2" T0=$SECONDS GREW=$SECONDS SIZE="" SEEN=""
  shift 2
  DG_RC=0
  DG_WHY=""
  set -m                                  # a process group of its own; job control is off again inside and after
  ( set +m; "$@" ) &
  DG_PID=$!
  set +m
  # A cancelled or timed-out step must not leave the turn running beside the next step.
  trap 'dg_end "$DG_PID" 2; exit 143' TERM
  trap 'dg_end "$DG_PID" 2; exit 130' INT
  while kill -0 "$DG_PID" 2> /dev/null; do
    if [ "$LOG" != - ] && [ -f "$LOG" ]; then
      SIZE="$(wc -c < "$LOG" 2> /dev/null || true)"
      if [ "$SIZE" != "$SEEN" ]; then SEEN="$SIZE"; GREW=$SECONDS; fi
      if [ $((SECONDS - GREW)) -ge "$DG_SILENT" ]; then DG_WHY="no output for $((SECONDS - GREW)) s, $((SECONDS - T0)) s after its start"; fi
    fi
    if [ $((SECONDS - T0)) -ge "$L" ]; then DG_WHY="not ended after $((SECONDS - T0)) s (limit $L s)"; fi
    if [ -n "$DG_WHY" ]; then
      dg_end "$DG_PID" "$DG_TERM"
      DG_RC=124
      break
    fi
    sleep "$DG_POLL"
  done
  trap - TERM INT
  if [ -z "$DG_WHY" ]; then wait "$DG_PID" || DG_RC=$?; fi
  return 0
}

dg_run() {
  local LABEL="$1" L="$2"
  shift 2
  dg_go "$L" - "$@"
  if [ -n "$DG_WHY" ]; then dg_say warning "$LABEL stopped: $DG_WHY"; fi
  return "$DG_RC"
}

dg_turn() {  # dg_turn <command...>: the command, then the variables of DG_KEEP written down
  local V RC=0
  "$@"
  RC=$?
  for V in $DG_KEEP; do printf '%s=%q\n' "$V" "${!V:-}"; done > "$DG_TMP/keep"
  return "$RC"
}

dg_kept() { if [ -f "$DG_TMP/keep" ]; then . "$DG_TMP/keep"; fi; }

dg_lines() {  # dg_lines <id> <file> <where to>: <id>'s lines out of <file>
  if [ ! -f "$2" ]; then return 0; fi
  { grep -E "^$1[-: ]" "$2" || true; } >> "$3"
  { grep -vE "^$1[-: ]" "$2" || true; } > "$DG_TMP/lines"
  cat "$DG_TMP/lines" > "$2"
}

dg_aside() {  # dg_aside <id>: the cut turn's files and lines, before the retry
  local ID="$1" D F TO
  for D in $DG_PHOTOS; do
    if [ ! -d "$D" ]; then continue; fi
    mkdir -p "$D/device-guard/$ID"
    find "$D" -name device-guard -prune -o \( -name "$ID-*" -o -name "$ID.txt" -o -name "*-$ID" \) -prune -print > "$DG_TMP/aside" || true
    while IFS= read -r F; do
      TO="$D/device-guard/$ID/${F#"$D"/}"
      case "$TO" in *.png) TO="${TO%.png}.first-png" ;; esac
      if ! { mkdir -p "$(dirname "$TO")" && mv -f "$F" "$TO"; }; then
        echo "::warning::$F could not be set aside; it is removed, so that no file of the cut turn stays among the retry's."
        rm -rf "$F" || true
      fi
    done < "$DG_TMP/aside"
  done
  if [ -n "$DG_PHOTOS" ]; then
    dg_lines "$ID" "$DG_OUT/env.txt" "$DG_OUT/device-guard/$ID/env.txt"
    dg_lines "$ID" "$DG_OUT/ink.txt" "$DG_OUT/device-guard/$ID/ink.txt"
  fi
}

dg_give_up() {  # dg_give_up <id> <why>
  local U
  DG_LOST=yes
  dg_say error "$1 given up: $2"
  U="$(cat "$DG_TMP/udid" 2> /dev/null || true)"
  if [ -n "$U" ]; then dg_off "$U" "$1"; fi
  dg_lines "$1" "$DG_OUT/env.txt" /dev/null
}

dg_device() {
  local ID="$1" L1="$2" L2="$3" LOG="$4" U="" LAST="" TESTS="" OFF="no simulator known yet" T0=0
  shift 4
  DG_AGAIN=""
  DG_LOST=""
  rm -f "$DG_TMP/udid" "$DG_TMP/keep"
  dg_go "$L1" "$LOG" dg_turn "$@"
  if [ -z "$DG_WHY" ]; then
    dg_kept
    if [ "$DG_RC" = 93 ]; then return 0; fi
    return "$DG_RC"
  fi
  if [ -f "$LOG" ]; then LAST="; the log's last line: $(tail -n 1 "$LOG" | cut -c1-200 || true)"; fi
  if [ -f "$LOG" ]; then TESTS="; tests: $(dg_tests "$LOG")"; elif [ "$LOG" != - ]; then TESTS="; tests: none started (no log yet)"; fi
  dg_say warning "$ID cut: $DG_WHY$TESTS; load $(sysctl -n vm.loadavg 2> /dev/null || echo '?')$LAST"
  if [ -f "$LOG" ] && grep -qE "$DG_FAILED" "$LOG"; then
    dg_give_up "$ID" "a test had failed or crashed before the cut, so it is not taken again"
    return 0
  fi
  U="$(cat "$DG_TMP/udid" 2> /dev/null || true)"
  if [ -n "$U" ]; then
    if ! dg_down "$U" "$ID"; then
      dg_give_up "$ID" "its simulator is not down after the shutdown (state: $DG_STATE), so a retry would not start from a new boot"
      return 0
    fi
    OFF="shut down"
  fi
  dg_aside "$ID"
  dg_say warning "$ID again: $OFF${DG_PHOTOS:+, its files set aside}, taken once more from the boot (limit $L2 s)"
  DG_AGAIN="-again"
  rm -f "$DG_TMP/keep"
  T0=$SECONDS
  dg_go "$L2" "$LOG" dg_turn "$@"
  if [ -n "$DG_WHY" ]; then dg_give_up "$ID" "the retry was cut too: $DG_WHY"; return 0; fi
  dg_kept
  if [ "$DG_RC" = 93 ]; then dg_give_up "$ID" "the retry did not start (its warning is above)"; return 0; fi
  dg_say notice "$ID again: ended with $DG_RC after $((SECONDS - T0)) s"
  return "$DG_RC"
}
