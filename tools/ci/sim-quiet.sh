#!/bin/bash
# 1.5.1 V5 (contract 0k-57; docs/ci/BUILD_YML_NOTES.md N204): quiets a booted simulator's chronod and PosterBoard (why: N201,
# N202). Against V4's version: every limit is read from the clock ($SECONDS), not from a number of sleeps (V4: one call ran
# about 235 s against 60 s); the two services side by side; `bootout` (stops the burst now) before `disable` (holds at the
# next boot); a slow or stopped call no longer cancels the others; no `launchctl print`; the line has each call's seconds.
# Usage: bash tools/ci/sim-quiet.sh <udid> <id> [<total seconds>]. Its own process, always exit 0, one line:
#   sim quiet: <id> chronod=<off|on|?> PosterBoard=<off|on|?> (bootout rc a/b, disable rc c/d, call s e+f/g+h,
#     <settled|not settled> after <n> s: chronod <c> PosterBoard <p> widget <w> poster <x>, samples <s> (no tree <t>))
# a, c, e+f: chronod's; b, d, g+h: PosterBoard's (bootout + disable). rc 124: stopped after LIMIT s or at the total; "-": not
# made. off: the last sample counts 0 and the bootout gave 0 (first boot) or 3 (no such service: the disable held).
# settled: both services' calls ended, and no chronod, PosterBoard or widget extension in the device's process tree. One run
# takes at most about <total> + PSLIMIT s. Between a bootout and its disable neither service comes back (seen for 108 s).
set +e
set -u
UDID="${1:-}"; ID="${2:-device}"; TOTAL="${3:-600}"
LIMIT=300       # one launchctl call
SETTLE=120      # after both services' calls have ended
PSLIMIT=20      # one ps
SECONDS=0
TR="?"; TC="?"; TP="?"; TW="?"; TX="?"

timed() {  # timed <limit s> <out file> <command…>: runs it, its status in RC, 124 when it ran past the limit or TOTAL by the clock
  local LIM="$1" OUTF="$2" P T0=$SECONDS; shift 2
  "$@" > "$OUTF" 2> /dev/null &
  P=$!
  while kill -0 "$P" 2> /dev/null; do
    if [ $((SECONDS - T0)) -ge "$LIM" ] || { [ "$OUTF" = /dev/null ] && [ "$SECONDS" -ge "$TOTAL" ]; }; then   # a ps has its own limit only
      kill -KILL "$P" 2> /dev/null; disown "$P" 2> /dev/null     # no wait: a process stuck in the kernel must not hold us
      RC=124; return 0
    fi
    sleep 0.5
  done
  wait "$P"; RC=$?
}

chain() {  # chain <label>: bootout, then disable; "<bootout rc> <s> <disable rc> <s>" in $DIR/<label>
  local B=- BS=0 D=- DS=0 T
  T=$SECONDS; timed "$LIMIT" /dev/null xcrun simctl spawn "$UDID" launchctl bootout "user/foreground/$1"; B=$RC; BS=$((SECONDS - T))
  if [ "$SECONDS" -lt "$TOTAL" ]; then
    T=$SECONDS; timed "$LIMIT" /dev/null xcrun simctl spawn "$UDID" launchctl disable "user/foreground/$1"; D=$RC; DS=$((SECONDS - T))
  fi
  echo "$B $BS $D $DS" 2> /dev/null > "$DIR/$1.part" && mv -f "$DIR/$1.part" "$DIR/$1" 2> /dev/null
}

tree() {  # one `ps` of the host: TR the device's launchd_sim roots, and in their trees TC chronod, TP PosterBoard, TW widget
          # extensions (News and Control Center ones too), TX poster extensions (counted, not waited for); "?" without a ps or
          # a root. "launchd" "_sim" is in two parts, so that a process whose command line holds this program is no root.
  local R=""
  TR="?"; TC="?"; TP="?"; TW="?"; TX="?"
  timed "$PSLIMIT" "$DIR/ps" ps -A -o pid=,ppid=,command=
  [ "$RC" = 124 ] && return 0
  R="$(awk -v U="$UDID" '
    { pid = $1; ppid = $2; cmd = $0; sub(/^[ \t]*[0-9]+[ \t]+[0-9]+[ \t]*/, "", cmd)
      n++; P[n] = pid; Q[n] = ppid; C[n] = cmd
      if (index(cmd, "launchd" "_sim") && index(cmd, U)) { IN[pid] = 1; r++ } }
    END {
      if (n == 0) { print "none"; exit }
      if (r == 0) { print 0; exit }
      more = 1
      while (more) { more = 0; for (i = 1; i <= n; i++) if (!(P[i] in IN) && (Q[i] in IN)) { IN[P[i]] = 1; more = 1 } }
      c = 0; b = 0; w = 0; x = 0
      for (i = 1; i <= n; i++) {
        if (!(P[i] in IN)) continue
        cmd = C[i]; lc = tolower(cmd)
        if (cmd ~ /\/chronod([ \t]|$)/) c++
        if (cmd ~ /\/PosterBoard(\.app)?\/PosterBoard|\/PosterBoard([ \t]|$)/) b++
        if (lc ~ /\.appex\/.*widget/ || lc ~ /widget[^\/]*\.appex\// || cmd ~ /\/(NewsToday[^\/]*|NewsTag|[^\/]*ControlsExtension)\.appex\//) w++
        if (lc ~ /poster[^\/]*\.appex\//) x++
      }
      print r, c, b, w, x
    }' "$DIR/ps" 2> /dev/null)"
  case "$R" in
    0) TR=0 ;;
    *[0-9]" "*[0-9]" "*[0-9]" "*[0-9]" "*[0-9]) read TR TC TP TW TX <<< "$R" ;;
  esac
}

if [ -z "$UDID" ]; then echo "sim quiet: $ID chronod=on PosterBoard=on (no udid given, nothing done)"; exit 0; fi
DIR="$(mktemp -d -t sim-quiet 2> /dev/null)"
if [ -z "$DIR" ]; then echo "sim quiet: $ID chronod=? PosterBoard=? (no temporary folder, nothing done)"; exit 0; fi
CH=com.apple.chronod; PB=com.apple.PosterBoard
trap 'rm -f "$DIR/ps" "$DIR/$CH" "$DIR/$CH.part" "$DIR/$PB" "$DIR/$PB.part"; rmdir "$DIR" 2> /dev/null' EXIT
chain "$PB" &
chain "$CH" &
NS=0; NT=0; ENDED=-1; WHAT="not settled"
while :; do
  tree
  NS=$((NS + 1)); [ "$TC" = "?" ] && NT=$((NT + 1))
  if [ -s "$DIR/$CH" ] && [ -s "$DIR/$PB" ]; then
    [ "$ENDED" -ge 0 ] || ENDED=$SECONDS
    if [ "$TC" = 0 ] && [ "$TP" = 0 ] && [ "$TW" = 0 ]; then WHAT="settled"; break; fi
    if [ $((SECONDS - ENDED)) -ge "$SETTLE" ]; then break; fi
  fi
  [ "$SECONDS" -ge "$TOTAL" ] && break
  sleep 2
done
BC=-; DC=-; SC=-; BP=-; DP=-; SP=-
for I in 1 2; do [ -s "$DIR/$CH" ] && [ -s "$DIR/$PB" ] && break; sleep 1; done    # at TOTAL the chains end too
[ -s "$DIR/$CH" ] && { read BC A DC B < "$DIR/$CH"; SC="$A+$B"; }
[ -s "$DIR/$PB" ] && { read BP A DP B < "$DIR/$PB"; SP="$A+$B"; }
state() { if [ "$1" = "?" ]; then echo "?"; elif [ "$1" = 0 ] && { [ "$2" = 0 ] || [ "$2" = 3 ]; }; then echo off; else echo on; fi; }
echo "sim quiet: $ID chronod=$(state "$TC" "$BC") PosterBoard=$(state "$TP" "$BP") (bootout rc $BC/$BP, disable rc $DC/$DP, call s $SC/$SP, $WHAT after $SECONDS s: chronod $TC PosterBoard $TP widget $TW poster $TX, samples $NS (no tree $NT))"
exit 0
