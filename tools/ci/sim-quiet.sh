#!/bin/bash
# 1.5.1 V4'' (docs/R1_5_1_CONTRACT.md §8.1 and §11, 0k-54; docs/ci/BUILD_YML_NOTES.md N201): quiets a booted simulator's
# two one-time background bursts. After each boot, iOS 27.2 (24B8117) runs PosterBoard's poster extensions and chronod's
# widget extensions in bursts. On the runner (trial 2, run 48841004900) the poster burst came once per boot at a floating
# time, T0+6.45..17.45 min (up to 11 extensions at once, 3.8 GB), and the widget burst at T0+10.9..15.9 min (chronod,
# WidgetRenderer and 18-25 widget extensions); XCUI's queries stalled as they began (the stalls and the bursts' onsets
# coincide; a stall of the whole VM is one reading of that, not shown).
# This turns both services off inside the simulator, in its user/foreground launchd domain (the one they live in; for
# system/ launchctl only warns): for com.apple.chronod and com.apple.PosterBoard, `launchctl disable` (it stays off when
# the same device boots again) and `launchctl bootout` (it stops now), then `launchctl print` (113: no such service).
# Checked on this runtime with a throw-away iPhone 17 (Stage 0c, 12 min): no chronod, no PosterBoard, no widget
# extension and no new poster extension; the device used 1 % CPU (median); Settings launched twice, `simctl io
# screenshot` worked, the home screen showed its wallpaper and icons (its widgets as empty boxes). Extensions started
# before the bootout can outlive it, and one poster extension also starts without PosterBoard (1 seen locally).
#
# Usage: bash tools/ci/sim-quiet.sh <udid> <id>   (<id> names the device in the line, e.g. iphone or iphone-again)
# Run it as its own process (bash, not `.`), so its `set +e` never reaches the step. It always exits 0 and prints one line:
#   sim quiet: <id> chronod=<off|on> PosterBoard=<off|on> (disable rc a/b, bootout rc c/d, print rc e/f, print tries g/h)
# a, c, e, g are chronod's and b, d, f, h PosterBoard's. off: the last print's rc is not 0; on: it is 0, or the print was
# stopped or not made. Only 113 means "no such service", and 113 also comes for a label that was never in the domain, so
# "off" is read with the bootout's rc: 0 on a first boot (the service was there and was booted out); non-zero (3 seen
# locally) after a reboot of the same device (the disable held, the service did not start). A print that gives 0 after
# the bootout is made again every 2 s for up to WINDOW s (g, h: the prints made). chronod's print gives 0 until launchd
# kills it at its SIGTERM timeout (locally 13.6-22.3 s after the start; it leaves one chronod-*.ips crash report on the
# host). Each call is stopped after LIMIT s (rc 124); after a stopped call the simulator is taken as not answering, and the
# calls after it are not made (rc "-"); no call is started after BUDGET s in all (rc "-"). So one run takes at most about
# BUDGET + LIMIT s; locally it took 17-31 s.
set +e
set -u

UDID="${1:-}"
ID="${2:-device}"
LIMIT=60
WINDOW=40
BUDGET=150
SERVICES="com.apple.chronod com.apple.PosterBoard"
STOPPED=0
RC=""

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
echo "sim quiet: $ID$STATE (disable rc ${DISABLE#/}, bootout rc ${BOOTOUT#/}, print rc ${PRINT#/}, print tries ${TRIES#/})"
exit 0
