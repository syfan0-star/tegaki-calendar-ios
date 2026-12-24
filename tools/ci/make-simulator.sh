#!/bin/bash
# Makes the one simulator of a job's table that the runner image has no ready-made one of (docs/ci/BUILD_YML_NOTES.md N262;
# docs/M7D_CONTRACT.md §3.2, 2026-12-24): the iPad mini (A17 Pro) on iOS 27.2. On the image xcode-27 that model stands
# ready on iOS 27.0 only, and on image 20261216.0451 the simulators of that runtime hang.
# Usage: bash tools/ci/make-simulator.sh <table> <id>
#   <table>  what "Required simulators (1.4)" wrote: one line a device, <id>|<exact name>|<runtime version>
#   <id>     the line to look at; a table without it: nothing to do, no line (span-shots-app's other job)
# Called in that step before it reads `simctl list`, so everything after it finds the device as it finds the image's own.
# It only adds; which device a job takes, that step alone decides, as before.
#   - An available simulator of that exact name on a runtime of that version ("27.2" or "27.2.x", the step's own rule) is
#     there: nothing is made.
#   - Else `simctl create <name> <type> <runtime>`: the device type of exactly that name, and the runtime of that version
#     that lists the type among its own (iOS 27.2 has two: the iPhone Duo's lists the Duo only); of several the first by
#     its identifier, as the step takes the other devices, so that all of a job are on one system.
#   - Made is what the list shows afterwards, not what the create said: a create that was stopped may have made it all the
#     same, so the list is read again before the one retry. The device was never booted, like the image's own (their first
#     boots wait on "Data Migration" too), so the first boots' limits hold (span-guard.sh SG_BOOT1 900 s;
#     in the mini's own job, where it is the runner's first boot, SG_BOOT_MORE s more, N263).
# Every simctl call has a limit (list and create 120 s each; the list takes 1-5 s there), so at most about 13 min.
# One line at the end, status 0 or 1 (the step stops at 1: a photo on another device is worth nothing):
#   make simulator: <id> "<name>" on <runtime> (<build>) is there already: <udid>
#   make simulator: <id> "<name>" on <runtime> (<build>) made: <udid> (<type>; try <n>, <s> s)
#   ::error::make simulator: <id> "<name>" on iOS <version> could not be made: <why> (<s> s; docs/M7D_CONTRACT.md §3.2)
set -uo pipefail
TABLE="${1:-}"; ID="${2:-}"
LIST="${MS_LIST:-120}"        # seconds, for a dry run too
CREATE="${MS_CREATE:-120}"
PAUSE="${MS_PAUSE:-10}"
SECONDS=0
RC=0; WHY=""; NAME=""; WANT=""

fail() {
  echo "::error::make simulator: $ID \"$NAME\" on iOS $WANT could not be made: $1 ($SECONDS s; docs/M7D_CONTRACT.md §3.2)"
  exit 1
}

if [ -z "$ID" ] || [ ! -r "$TABLE" ]; then
  echo "::error::make simulator: usage: make-simulator.sh <table> <id> (table \"$TABLE\", id \"$ID\")"
  exit 1
fi
ROW="$(awk -F'|' -v id="$ID" '{ for (i = 1; i <= NF; i++) gsub(/^[ \t]+|[ \t\r]+$/, "", $i) } $1 == id { print $2 "|" $3; exit }' "$TABLE")"
[ -n "$ROW" ] || exit 0
NAME="${ROW%%|*}"; WANT="${ROW#*|}"
DIR="$(mktemp -d "${RUNNER_TEMP:-${TMPDIR:-/tmp}}/make-simulator.XXXXXX" 2> /dev/null)"
[ -n "$DIR" ] || fail "no temporary folder"
trap 'rm -f "$DIR/out" "$DIR/err" "$DIR/look"; rmdir "$DIR" 2> /dev/null' EXIT

timed() {  # timed <limit s> <command...>: RC its status, its output in $DIR/out and err; 124: stopped (KILL, not waited for)
  local LIM="$1" P T0=$SECONDS
  shift
  "$@" > "$DIR/out" 2> "$DIR/err" < /dev/null &
  P=$!
  while kill -0 "$P" 2> /dev/null; do
    if [ $((SECONDS - T0)) -ge "$LIM" ]; then
      kill -KILL "$P" 2> /dev/null; disown "$P" 2> /dev/null     # a process stuck in the kernel must not hold the step
      RC=124
      return 0
    fi
    sleep 0.2
  done
  wait "$P" 2> /dev/null
  RC=$?
}

said() { tr '\r\n' '  ' < "$DIR/err" 2> /dev/null | cut -c1-300; }

look() {  # look: KIND there (A udid, B runtime), make (A type, B its runtime's identifier, C runtime), no (WHY) or again (WHY)
  KIND=again; A=""; B=""; C=""
  timed "$LIST" xcrun simctl list -j
  if [ "$RC" = 124 ]; then WHY="simctl list did not end in $LIST s"; return 0; fi
  if [ "$RC" != 0 ]; then WHY="simctl list ended with $RC: $(said)"; return 0; fi
  python3 -I -c '
import json, re, sys
try:
    data = json.load(open(sys.argv[1], encoding="utf-8"))
except ValueError as error:
    print("again\tsimctl list wrote no JSON (%s)" % error)
    raise SystemExit
name, want = sys.argv[2:4]
runtimes = {r.get("identifier"): r for r in data.get("runtimes", [])}
def version(runtime):
    v = runtimes.get(runtime, {}).get("version")
    m = re.search(r"iOS-([0-9]+)-([0-9]+)", runtime or "")
    return v or ("%s.%s" % m.groups() if m else "?")
def wanted(runtime):
    return "iOS" in (runtime or "") and (version(runtime) == want or version(runtime).startswith(want + "."))
def said(runtime):
    r = runtimes.get(runtime, {})
    return "%s (%s)" % (r.get("name", runtime), r.get("buildversion", "?"))
there = sorted((runtime, d["udid"]) for runtime, items in data.get("devices", {}).items() if wanted(runtime)
               for d in items if d.get("isAvailable") and d.get("name") == name and d.get("udid"))
if there:
    print("there\t%s\t%s" % (there[0][1], said(there[0][0])))
    raise SystemExit
types = [t["identifier"] for t in data.get("devicetypes", []) if t.get("name") == name and t.get("identifier")]
if not types:
    print("no\tthis Xcode has no device type of that name")
    raise SystemExit
fit = sorted((i, t) for i, r in runtimes.items() if wanted(i) and r.get("isAvailable")
             for t in types if t in [s.get("identifier") for s in r.get("supportedDeviceTypes", [])])
if not fit:
    print("no\tno available runtime of iOS %s takes that device type (runtimes of iOS %s: %s)"
          % (want, want, ", ".join("%s%s" % (i, "" if runtimes[i].get("isAvailable") else ", not available") for i in sorted(filter(wanted, runtimes))) or "none"))
    raise SystemExit
runtime, kind = fit[0]
print("make\t%s\t%s\t%s" % (kind, runtime, said(runtime)))
' "$DIR/out" "$NAME" "$WANT" > "$DIR/look" 2> "$DIR/err"
  IFS=$'\t' read -r KIND A B C < "$DIR/look" || true
  case "$KIND" in
    there | make) ;;
    no | again) WHY="$A" ;;
    *) KIND=again; WHY="the list could not be read: $(said)" ;;
  esac
}

TRY=0; BAD=0; TYPE=""
while :; do
  look
  case "$KIND" in
    there)
      if [ "$TRY" = 0 ]; then echo "make simulator: $ID \"$NAME\" on $B is there already: $A"
      else echo "make simulator: $ID \"$NAME\" on $B made: $A ($TYPE; try $TRY, $SECONDS s)"; fi
      exit 0 ;;
    no) fail "$WHY" ;;
    again)
      BAD=$((BAD + 1))
      [ "$BAD" -lt 2 ] || fail "$WHY" ;;
    make)
      [ "$TRY" -lt 2 ] || fail "$WHY (tried twice)"
      [ "$TRY" = 0 ] || echo "make simulator: $ID once more: $WHY"
      TRY=$((TRY + 1)); TYPE="$A"
      timed "$CREATE" xcrun simctl create "$NAME" "$A" "$B"
      case "$RC" in
        0) WHY="simctl create ended with 0 (\"$(tr -d '\r\n' < "$DIR/out" | cut -c1-80)\"), but the list does not show the device" ;;
        124) WHY="simctl create did not end in $CREATE s" ;;
        *) WHY="simctl create ended with $RC: $(said)" ;;
      esac
      [ "$RC" != 0 ] || continue ;;
  esac
  sleep "$PAUSE"
done
