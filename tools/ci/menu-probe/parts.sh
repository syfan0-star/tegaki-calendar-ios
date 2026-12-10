#!/usr/bin/env bash
# r151-alt-menu1 only (never merged; docs/R1_5_1.md L53, the trial r151-alt-menu1's expectations). build.yml's step
# "Menu probe, the parts" runs it in each of the two jobs.
#
#   tools/ci/menu-probe/parts.sh <device id> <udid> <derived data> <out dir>
#
# MENU_PARTS (the job's env) holds the parts, one a line:
#   <part> <the delayed button: open, duplicate, delete or -> <0k-50: on or off> <iterations> <tests: menu, ro, month,
#   comma-separated>
# Each part is its own `xcodebuild test-without-building` of EventDragUITests' named tests with -test-iterations, the
# test runner's MENU_PROBE="<part> <delayed> <fix>" (TEST_RUNNER_MENU_PROBE). A part that fails never stops the next: its
# status is written down and the script goes on. Per part, in <out dir>: menu-<part>.log, .status, -app-output.txt
# (tools/ci/xcresult-app-output.sh) and attachments-<part>/ (the screenshots, "PencilKit's menu before attempt 2" among
# them). The simulator is booted alone first (light, the status bar at 9:41) and waits 120 s (the banner of a fresh boot;
# r151-alt-drag1's wait). Exits 1 only when it does not boot, else 0. "Menu probe, the expectations" reads the files.
set -uo pipefail
DEVICE="${1:?device id}"
UDID="${2:?udid}"
DERIVED="${3:?derived data}"
OUT="${4:?out dir}"
mkdir -p "$OUT"
if [ -z "$UDID" ]; then echo "::error::No $DEVICE from \"Required simulators\" (docs/M7D_CONTRACT.md §3.2)."; exit 1; fi
xcrun simctl shutdown all || true
STARTED="$(date +%s)"
xcrun simctl boot "$UDID" 2>/dev/null || true
if ! xcrun simctl bootstatus "$UDID" -b > /dev/null; then echo "::error::$DEVICE did not boot."; exit 1; fi
xcrun simctl ui "$UDID" appearance light || true
xcrun simctl status_bar "$UDID" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3 || true
sleep 120
echo "$DEVICE: booted, $(( $(date +%s) - STARTED )) s with the wait of 120 s"
xcrun simctl list devices | grep -F "$UDID" || true
CLASS="TegakiCalendarUITests/EventDragUITests"
test_name() {
  case "$1" in
    menu) echo testReleasedInPlaceTheMenuDuplicatesAndDeletes ;;
    ro) echo testReadOnlyMovesNothing ;;
    month) echo testOnTheMonthPageALongPressShowsTheMenuAndMovesNothing ;;
    *) echo "" ;;
  esac
}
LINES=()
while IFS= read -r LINE; do
  if [ -n "$(printf '%s' "$LINE" | tr -d '[:space:]')" ]; then LINES+=("$LINE"); fi
done <<< "${MENU_PARTS:-}"
ORDER=""
for LINE in "${LINES[@]}"; do
  read -r PART DELAYED FIX N TESTS EXTRA <<< "$LINE"
  if [ -z "${TESTS:-}" ] || [ -n "${EXTRA:-}" ]; then
    echo "::error::MENU_PARTS: \"$LINE\" is not \"<part> <open, duplicate, delete or -> <on or off> <iterations> <menu,ro,month>\"; not run."
    continue
  fi
  ONLY=()
  BAD=""
  for T in ${TESTS//,/ }; do
    NAME="$(test_name "$T")"
    if [ -z "$NAME" ]; then BAD="$T"; break; fi
    ONLY+=("-only-testing:$CLASS/$NAME")
  done
  if [ -n "$BAD" ]; then echo "::error::MENU_PARTS: \"$LINE\": no test \"$BAD\" (menu, ro or month); not run."; continue; fi
  LOG="$OUT/menu-$PART.log"
  STATUS=0
  BEGAN="$(date +%s)"
  TEST_RUNNER_MENU_PROBE="$PART $DELAYED $FIX" xcodebuild \
    -project TegakiCalendar.xcodeproj \
    -scheme TegakiCalendar \
    -configuration Debug \
    -destination "platform=iOS Simulator,id=$UDID" \
    -derivedDataPath "$DERIVED" \
    -resultBundlePath "build/menu-$PART.xcresult" \
    "${ONLY[@]}" \
    -test-iterations "$N" \
    test-without-building < /dev/null > "$LOG" 2>&1 || STATUS=$?
  echo "$STATUS" > "$OUT/menu-$PART.status"
  echo "== menu-$PART on $DEVICE (MENU_PROBE \"$PART $DELAYED $FIX\", $N iterations of $TESTS): xcodebuild $STATUS, $(( $(date +%s) - BEGAN )) s"
  grep -a -E '^event-drag UI: |Test Case .*(passed|failed|skipped)|(EventDragUITests\.swift|<unknown>):[0-9]+: error' "$LOG" | cut -c1-400 || true
  bash tools/ci/xcresult-app-output.sh "$OUT/menu-$PART-app-output.txt" "build/menu-$PART.xcresult" < /dev/null || true
  mkdir -p "$OUT/attachments-$PART"
  xcrun xcresulttool export attachments --path "build/menu-$PART.xcresult" --output-path "$OUT/attachments-$PART" < /dev/null > /dev/null 2>&1 \
    || echo "::warning::xcresulttool could not export the attachments of menu-$PART"
  ORDER="$ORDER $PART"
done
echo "parts run on $DEVICE:$ORDER"
exit 0
