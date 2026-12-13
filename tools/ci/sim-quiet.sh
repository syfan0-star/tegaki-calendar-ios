#!/bin/bash
# 1.5.1 V4'' (docs/R1_5_1_CONTRACT.md §8.1 and §11, 0k-54; docs/ci/BUILD_YML_NOTES.md N201) and V4''' (the settle below:
# 0k-55, N202): quiets a booted simulator's two one-time background bursts. After each boot, iOS 27.2 (24B8117) runs
# PosterBoard's poster extensions and chronod's widget extensions in bursts. On the runner (trial 2, run 48841004900)
# the poster burst came once per boot at a floating time, T0+6.45..17.45 min (up to 11 extensions at once, 3.8 GB), and
# the widget burst at T0+10.9..15.9 min (chronod, WidgetRenderer and 18-25 widget extensions); XCUI's queries stalled as
# they began (the stalls and the bursts' onsets coincide; a stall of the whole VM is one reading of that, not shown).
# This turns both services off inside the simulator, in its user/foreground launchd domain (the one they live in; for
# system/ launchctl only warns): for com.apple.chronod and com.apple.PosterBoard, `launchctl disable` (it stays off when
# the same device boots again) and `launchctl bootout` (it stops now), then `launchctl print` (113: no such service).
# Checked on this runtime with a throw-away iPhone 17 (Stage 0c, 12 min): no chronod, no PosterBoard, no widget
# extension and no new poster extension; the device used 1 % CPU (median); Settings launched twice, `simctl io
# screenshot` worked, the home screen showed its wallpaper and icons (its widgets as empty boxes). Extensions started
# before the bootout can outlive it, and one poster extension also starts without PosterBoard (1 seen locally).
# Then it waits until they are gone (the settle). In trial 3 (run 48899791947) both iPhones' 23 and 26 widget extensions
# were still there 13-54 s after this line (gone by 24-59 s), at 0-2 % CPU: launchd had killed chronod at its SIGTERM
# timeout 9-15 s before the line (the reports' captureTime), but the extensions ended only about when the host wrote
# that crash report (its time stamp 25 and 56 s after the line; locally too, 21 s after the kill); on the iPad, where
# chronod left no report, they ended with chronod. So after the prints, every 2 s, `ps` on the host is read for the
# device's process tree (every descendant of the launchd_sim whose command line holds the udid), and its chronod,
# PosterBoard and widget extensions are counted (the widget family: names with "widget" in any case, and NewsToday*,
# NewsTag and *ControlsExtension, the News widgets and the Control Center controls); poster extensions are counted but
# not waited for. It stops at the first sample with the tree present and chronod, PosterBoard and widget extensions all
# 0, after SETTLE s, or at TOTAL s since the start; each `ps` is stopped after PSLIMIT s (that sample has no counts).
# Nothing is killed from the host: chronod is gone by then, and the extensions end by themselves (a host kill of them
# would be a path not seen on CI). No settle after a stopped call (the simulator is taken as not answering).
#
# Usage: bash tools/ci/sim-quiet.sh <udid> <id>   (<id> names the device in the line, e.g. iphone or iphone-again)
# Run it as its own process (bash, not `.`), so its `set +e` never reaches the step. It always exits 0 and prints one line:
#   sim quiet: <id> chronod=<off|on> PosterBoard=<off|on> (disable rc a/b, bootout rc c/d, print rc e/f, print tries g/h,
#     <settle>)
# a, c, e, g are chronod's and b, d, f, h PosterBoard's. off: the last print's rc is not 0; on: it is 0, or the print was
# stopped or not made. Only 113 means "no such service", and 113 also comes for a label that was never in the domain, so
# "off" is read with the bootout's rc: 0 on a first boot (the service was there and was booted out); non-zero (3 seen
# locally) after a reboot of the same device (the disable held, the service did not start). A print that gives 0 after
# the bootout is made again every 2 s for up to WINDOW s (g, h: the prints made). chronod's print gives 0 until launchd
# kills it at its SIGTERM timeout (locally 13.6-22.3 s after the start; it leaves one chronod-*.ips crash report on the
# host). Each call is stopped after LIMIT s (rc 124); after a stopped call the simulator is taken as not answering, and the
# calls after it are not made (rc "-"); no call is started after BUDGET s in all (rc "-").
# <settle> is one of
#   settled <n> s: chronod <c> PosterBoard <p> widget <w> poster <x>, samples <s> (no tree <t>)
#   not settled after <n> s: chronod <c> PosterBoard <p> widget <w> poster <x>, samples <s> (no tree <t>)
#   settle skipped: <why>
# n: seconds from the end of the prints to the end of the last sample; c, p, w, x: that sample's counts ("?" when `ps`
# was stopped or the tree was not found); s: the samples made; t: those without counts. So one run takes at most about
# TOTAL + 2 + PSLIMIT s (BUDGET + LIMIT s before the settle); locally it took 17-37 s before the settle.
set +e
set -u

UDID="${1:-}"
ID="${2:-device}"
LIMIT=60
WINDOW=40
BUDGET=150
SETTLE=90
TOTAL=240
PSLIMIT=20
SERVICES="com.apple.chronod com.apple.PosterBoard"
STOPPED=0
RC=""
PSF=""
TR="?"
TC="?"
TP="?"
TW="?"
TX="?"

call() {  # call <launchctl args…>: `xcrun simctl spawn $UDID launchctl …`, output dropped; sets RC to its status, to 124
          # when it ran longer than LIMIT s (it is then killed), or to "-" when an earlier call was stopped or BUDGET s
          # have passed since the start
  local P N=0
  if [ "$STOPPED" = 1 ] || [ "$SECONDS" -ge "$BUDGET" ]; then RC="-"; return 0; fi
  xcrun simctl spawn "$UDID" launchctl "$@" > /dev/null 2>&1 &
  P=$!
  while kill -0 "$P" 2> /dev/null; do
    if [ "$N" -ge $((LIMIT * 5)) ]; then
      kill -KILL "$P" 2> /dev/null
      wait "$P" 2> /dev/null
      STOPPED=1
      RC=124
      return 0
    fi
    sleep 0.2
    N=$((N + 1))
  done
  wait "$P"
  RC=$?
  return 0
}

tree() {  # tree: one sample of the device's process tree from the host's `ps`; sets TR (the launchd_sim roots found),
          # TC (chronod), TP (PosterBoard), TW (widget extensions) and TX (poster extensions); all "?" when `ps` ran
          # longer than PSLIMIT s (it is then killed) or gave nothing, and TC..TX "?" when no root was found. The awk
          # program spells "launchd" "_sim" in two parts, so that a process whose command line holds this program text
          # is never taken for a root.
  local P N=0 R=""
  TR="?"; TC="?"; TP="?"; TW="?"; TX="?"
  : > "$PSF"
  ps -A -o pid=,ppid=,command= > "$PSF" 2> /dev/null &
  P=$!
  while kill -0 "$P" 2> /dev/null; do
    if [ "$N" -ge $((PSLIMIT * 5)) ]; then
      kill -KILL "$P" 2> /dev/null
      wait "$P" 2> /dev/null
      return 0
    fi
    sleep 0.2
    N=$((N + 1))
  done
  wait "$P" 2> /dev/null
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
    }' "$PSF" 2> /dev/null)"
  case "$R" in
    0) TR=0 ;;
    *[0-9]" "*[0-9]" "*[0-9]" "*[0-9]" "*[0-9]) read TR TC TP TW TX <<< "$R" ;;
  esac
  return 0
}

if [ -z "$UDID" ]; then
  echo "sim quiet: $ID chronod=on PosterBoard=on (no udid given, nothing done)"
  exit 0
fi

DISABLE=""
BOOTOUT=""
for L in $SERVICES; do
  call disable "user/foreground/$L"
  DISABLE="$DISABLE/$RC"
  call bootout "user/foreground/$L"
  BOOTOUT="$BOOTOUT/$RC"
done
PRINT=""
TRIES=""
STATE=""
for L in $SERVICES; do
  TRY=0
  S0=$SECONDS
  while :; do
    call print "user/foreground/$L"
    [ "$RC" = - ] || TRY=$((TRY + 1))
    if [ "$RC" != 0 ] || [ $((SECONDS - S0)) -ge "$WINDOW" ]; then break; fi
    sleep 2
  done
  case "$RC" in
    0 | 124 | -) S=on ;;
    *) S=off ;;
  esac
  PRINT="$PRINT/$RC"
  TRIES="$TRIES/$TRY"
  STATE="$STATE ${L##*.}=$S"
done

if [ "$STOPPED" = 1 ]; then
  SETTLED="settle skipped: a call was stopped"
elif ! PSF="$(mktemp -t sim-quiet 2> /dev/null)" || [ -z "$PSF" ]; then
  PSF=""
  SETTLED="settle skipped: no temporary file"
else
  trap 'rm -f "$PSF"' EXIT
  S1=$SECONDS
  NS=0
  NT=0
  WHAT="not settled after"
  while :; do
    tree
    NS=$((NS + 1))
    [ "$TC" = "?" ] && NT=$((NT + 1))
    if [ "$TC" = 0 ] && [ "$TP" = 0 ] && [ "$TW" = 0 ]; then WHAT="settled"; break; fi
    if [ $((SECONDS - S1)) -ge "$SETTLE" ] || [ "$SECONDS" -ge "$TOTAL" ]; then break; fi
    sleep 2
  done
  SETTLED="$WHAT $((SECONDS - S1)) s: chronod $TC PosterBoard $TP widget $TW poster $TX, samples $NS (no tree $NT)"
fi
echo "sim quiet: $ID$STATE (disable rc ${DISABLE#/}, bootout rc ${BOOTOUT#/}, print rc ${PRINT#/}, print tries ${TRIES#/}, $SETTLED)"
exit 0
