#!/bin/bash
# One device's turn on the mutation branch of 1.9: bash tools/mutations/run.sh <ipad13|iphone|duo> <udid>, from the checkout's root, after
# mutants.yml's build. Each line of tools/mutations/expected.tsv for this device: the mutation's name into build/mutants/on.txt (ZZMut.swift reads it
# once a launch), then its one test, or its one photo and the handwriting check of the photo steps (tools/shots/ink_retake.sh); "none" last, in one
# go. Writes build/mutants/<device>/: <id>.log (xcodebuild's), <id>.seen (what the app said of the switch), <id>.xcresult, photos and ink-<id>.txt.
# Decides nothing: read.py compares with the table. A mutation whose switch is not in the sources (renew.sh --without) is not asked for.
set -uo pipefail
DEV="$1"
UDID="$2"
TABLE=tools/mutations/expected.tsv
MUT="$PWD/build/mutants"
OUT="$MUT/$DEV"
BUNDLE=com.syfan0.tegakicalendar
ONE=600       # a test alone takes 20 to 200 s here, xcodebuild's start 15 to 30
CONTROL=900
mkdir -p "$OUT/photos"
if [ -z "$UDID" ]; then echo "::error::no simulator for $DEV"; exit 1; fi
. tools/ci/device-guard.sh
dg_setup "$OUT"
dg_udid "$UDID"

boot() {
  xcrun simctl boot "$UDID" 2> /dev/null || true
  xcrun simctl bootstatus "$UDID" -b > /dev/null || return 1
  bash tools/ci/sim-quiet.sh "$UDID" "$DEV-mutants" 240 || true
  xcrun simctl ui "$UDID" appearance light || true
  xcrun simctl status_bar "$UDID" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3 || true
  sleep 60    # the banner of a freshly booted simulator, docs/M6.md §5.1
}

switch_on() {  # switch_on <id>
  if [ "$1" = none ]; then : > "$MUT/on.txt"; else echo "$1" > "$MUT/on.txt"; fi
  : > "$MUT/seen.txt"
}

tests() {  # tests <id> <-only-testing:...>...
  local ID="$1"
  shift
  # The Duo's tests skip themselves without the first word (duo.yml). No diagnostics: every test here is to fail, and after a failed test
  # xcodebuild collects a sysdiagnose for up to 600 s (docs/ci/BUILD_YML_NOTES.md N260): a dozen of them do not fit into the step.
  env ${DUO_WORD:-MUTANTS=1} xcodebuild -project TegakiCalendar.xcodeproj -scheme TegakiCalendar -configuration Debug \
    -destination "platform=iOS Simulator,id=$UDID" -derivedDataPath build/MutData -resultBundlePath "$OUT/$ID.xcresult" "$@" \
    -collect-test-diagnostics never test-without-building > "$OUT/$ID.log" 2>&1
}

photo() {  # photo <id> <name of the line>: this photo as build.yml's photo step takes it, checked by the same script
  local FILE="$OUT/photos/$1-$2" PAGE="${2##*-}"
  PAGE="${PAGE%.png}"
  xcrun simctl terminate "$UDID" "$BUNDLE" 2> /dev/null || true
  sleep 1
  # $JA_ARGS unquoted on purpose: one word per argument.
  xcrun simctl launch "$UDID" "$BUNDLE" --screenshot-mode --screenshot-month 2026-10 --screenshot-page "$PAGE" $JA_ARGS || return 1
  sleep 9
  xcrun simctl io "$UDID" screenshot "$FILE" > /dev/null 2>&1 || return 1
  INK_LOG="$OUT/ink-$1.txt"
  ink_retake "$FILE" "$2" 9 --screenshot-mode --screenshot-month 2026-10 --screenshot-page "$PAGE" $JA_ARGS
}

DUO_WORD=""
[ "$DEV" != duo ] || DUO_WORD="TEST_RUNNER_TEGAKI_DEVICE=duo"
xcrun simctl shutdown all || true
if ! dg_run "$DEV boot" 1500 boot; then echo "::error::$DEV did not boot: nothing was run on it."; exit 1; fi
T0=$SECONDS
NONE=""
PHOTOS=""
while IFS="$(printf '\t')" read -r ID ON KIND WHAT CHANGE _; do
  case "$ID" in ''|'#'*) continue ;; esac
  [ "$ON" = "$DEV" ] || continue
  if [ "$ID" = none ]; then NONE="$NONE -only-testing:TegakiCalendarUITests/$WHAT"; continue; fi
  if ! grep -rqF "MUT(\"$ID\")" Sources/TegakiCalendar; then echo "$ID: left out of this branch"; continue; fi
  if [ "$KIND" = photo ]; then PHOTOS="$PHOTOS $ID|$WHAT"; continue; fi
  echo "$DEV $ID ($CHANGE): $WHAT"
  switch_on "$ID"
  T1=$SECONDS
  dg_run "$DEV $ID" "$ONE" tests "$ID" "-only-testing:TegakiCalendarUITests/$WHAT" < /dev/null
  echo "  xcodebuild $?, $((SECONDS - T1)) s"
  cp "$MUT/seen.txt" "$OUT/$ID.seen"
done < "$TABLE"
if [ -n "$PHOTOS" ]; then
  APP="$(find build/MutData/Build/Products -maxdepth 2 -name TegakiCalendar.app -path '*iphonesimulator*' | head -1)"
  xcrun simctl install "$UDID" "$APP" || echo "::error::$DEV: the app could not be installed for the photos."
  . tools/shots/ink_retake.sh
  ink_build       # in the background; the first check waits for it
  INK_BUDGET=0    # a short photo is what is asked for: it is not taken again
  for P in $PHOTOS; do    # each twice: as it is, then with the mutation
    for ID in none "${P%%|*}"; do
      switch_on "$ID"
      photo "$ID" "${P##*|}" < /dev/null || echo "::warning::$DEV $ID: no photo of ${P##*|}"
      cat "$MUT/seen.txt" >> "$OUT/photo-$ID.seen"
    done
  done
fi
switch_on none
if [ -n "$NONE" ]; then
  # $NONE unquoted on purpose: one word per test.
  dg_run "$DEV control" "$CONTROL" tests none $NONE < /dev/null
  echo "$DEV control: xcodebuild $?"
  cp "$MUT/seen.txt" "$OUT/none.seen"
fi
dg_off "$UDID" "$DEV"
echo "$DEV: $((SECONDS - T0)) s after the boot"
exit 0
