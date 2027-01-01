#!/bin/bash
# The relief's UI tests on the 13-inch iPad (1.8: docs/R1_8_CONTRACT.md §5.5, §5.6, §6.1 "D1 で足す段"; docs/ci/
# BUILD_YML_NOTES.md "Relief UI on an iPad (1.8)"). ReliefCardUITests and BandInkUITests run on the iPhone in the job ui-tests
# with every UI test class (its one retry, -retry-tests-on-failure); on the iPad only this step runs ReliefCardUITests, in the
# form of 1.7's tools/ci/items-ipad.sh (N248): the iPad alone (simctl shutdown all), a new boot, tools/ci/sim-quiet.sh ("sim
# quiet: ipad13-relief-ui", N204), light, the 9:41 status bar, the banner's 60 s, then xcodebuild test-without-building of the
# job's build/FixedRowsData with -only-testing:TegakiCalendarUITests/ReliefCardUITests, no retry of a test (a failure is
# answered in the test or the code, V does not loosen it). Its test of finger writing skips itself on an iPad, so 5 pass
# (§5.6), and BandInkUITests is the iPhone's form (§5.5). GitHub refuses a workflow file over 500 KB and 1.8 keeps build.yml at
# 345,000 bytes or less (§6.2), so this bash is here; build.yml's step "Relief UI on an iPad (1.8)" only calls it.
#
# New against items-ipad.sh: the turn is guarded (tools/ci/device-guard.sh, N260). A turn that runs past FIRST s, or whose
# xcodebuild log does not grow for DG_SILENT s, is cut and, when no test had failed or crashed, taken once more from a new boot
# (AGAIN s; the cut turn's files go to device-guard/ipad13/). A device given up fails this step.
#
# Run by that step (`bash tools/ci/relief-ui-ipad.sh`, from the checkout's root) after "Upload the items UI tests' log on the
# iPad (1.7)". Reads UDID (the step's env: "Required simulators"' ipad13, the table's iPad Pro 13-inch (M5)), RUNNER_TEMP and
# GITHUB_STEP_SUMMARY. Bash 3.2. Writes shots/relief-ipad/ (the next step uploads it as the artifact relief-ipad, 7 days):
# ipad13-log.txt (xcodebuild's), ipad13-app-output.txt (the app's stdout and stderr from the result bundle,
# tools/ci/xcresult-app-output.sh), attachments-ipad13/ (the tests' screenshots), the app's crash reports of this step,
# device-guard.txt (only when the guard cut the turn) and result.txt, one line:
#   relief UI (13-inch iPad): <p> passed, <s> skipped, <f> failed (xcodebuild <status>), <n> s with the boot
# Exits 1, and so turns the job red, when a test failed, xcodebuild did not end with 0, the guard gave the iPad up or no test
# passed (the class not there, or every case skipped); else 0. Another number than 5 passed is a warning.
set -uo pipefail

CLASS="ReliefCardUITests"
WANT=5
ID="ipad13"
OUT="shots/relief-ipad"
LOG="$OUT/$ID-log.txt"
FIRST=900
AGAIN=840    # the same tests from a new boot; with FIRST under the step's 40 min
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"
mkdir -p "$OUT"
UDID="${UDID:-}"
if [ -z "$UDID" ]; then
  echo "::error::No 13-inch iPad from \"Required simulators\" (docs/M7D_CONTRACT.md §3.2)."
  echo "relief UI (13-inch iPad): not run (no 13-inch iPad)" > "$OUT/result.txt"
  exit 1
fi
echo "$ID: $UDID"
STARTED="$(date +%s)"
START_MARK="${RUNNER_TEMP:-$OUT}/relief-ipad.start"
touch "$START_MARK" || true    # the crash reports of this step only (find -newer below)
BUNDLE_NAME=""

relief_ipad() {  # the iPad's turn, under dg_device: its status is xcodebuild's; 93: the iPad did not boot
  local STATUS=0 T0
  T0="$(date +%s)"
  dg_udid "$UDID"
  xcrun simctl boot "$UDID" 2>/dev/null || true
  if ! xcrun simctl bootstatus "$UDID" -b > /dev/null; then echo "::warning::The 13-inch iPad did not boot."; return 93; fi
  bash tools/ci/sim-quiet.sh "$UDID" "$ID-relief-ui" "$([ -z "$DG_AGAIN" ] && echo 240 || echo 120)" || true    # N204
  xcrun simctl ui "$UDID" appearance light || true
  xcrun simctl status_bar "$UDID" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3 || true
  sleep 60    # the banner of a freshly booted simulator, docs/M6.md §5.1
  echo "$ID: booted, $(( $(date +%s) - T0 )) s with the banner's 60"
  BUNDLE_NAME="build/relief-ipad$DG_AGAIN.xcresult"
  xcodebuild \
    -project TegakiCalendar.xcodeproj \
    -scheme TegakiCalendar \
    -configuration Debug \
    -destination "platform=iOS Simulator,id=$UDID" \
    -derivedDataPath build/FixedRowsData \
    -resultBundlePath "$BUNDLE_NAME" \
    -only-testing:"TegakiCalendarUITests/$CLASS" \
    test-without-building > "$LOG" 2>&1 || STATUS=$?
  return "$STATUS"
}

. tools/ci/device-guard.sh
dg_setup "$OUT" "$OUT"
DG_KEEP="BUNDLE_NAME"
xcrun simctl shutdown all || true    # the iPad alone (a step before may have left a device booted)
STATUS=0
dg_device "$ID" "$FIRST" "$AGAIN" "$LOG" relief_ipad || STATUS=$?
# The tests' own lines, each once, then xcodebuild's test case lines.
grep -a 'relief UI:' "$LOG" 2>/dev/null | awk '{ i = index($0, "relief UI:"); if (i > 1) $0 = substr($0, i); if (!seen[$0]++) print }' || true
grep -a -E 'Test Case .*(passed|failed|skipped)|error:|Executed ' "$LOG" 2>/dev/null | tail -n 40 || true
if [ -n "$BUNDLE_NAME" ] && [ -e "$BUNDLE_NAME" ]; then
  dg_run "$ID app output" 120 bash tools/ci/xcresult-app-output.sh "$OUT/$ID-app-output.txt" "$BUNDLE_NAME" || true
  mkdir -p "$OUT/attachments-$ID"
  dg_run "$ID attachments" 300 xcrun xcresulttool export attachments --path "$BUNDLE_NAME" --output-path "$OUT/attachments-$ID" > /dev/null 2>&1 \
    || echo "::warning::xcresulttool could not export the relief UI tests' screenshots"
fi
find "$HOME/Library/Logs/DiagnosticReports" -name 'TegakiCalendar*' -newer "$START_MARK" -exec cp {} "$OUT/" \; 2>/dev/null || true
dg_off "$UDID" "$ID"
count() {  # count <passed|skipped|failed>: the class's test cases that ended so, each name once
  { grep -a -oE "$CLASS[ .][A-Za-z0-9_]+(\(\))?\]?' $1" "$LOG" 2>/dev/null || true; } \
    | sed -E "s/^$CLASS[ .]([A-Za-z0-9_]+).*\$/\1/" | sort -u | wc -l | tr -d ' '
}
PASSED="$(count passed)"; SKIPPED="$(count skipped)"; FAILURES="$(count failed)"
echo "relief UI (13-inch iPad): $PASSED passed, $SKIPPED skipped, $FAILURES failed (xcodebuild $STATUS), $(( $(date +%s) - STARTED )) s with the boot${DG_AGAIN:+, taken again after a cut}${DG_LOST:+, given up by the guard}" | tee "$OUT/result.txt"
{
  echo "### Relief UI on an iPad (1.8)"
  echo ""
  echo "- $(cat "$OUT/result.txt")"
  echo "- $CLASS and BandInkUITests on the iPhone: in the job UI tests (iPhone), with every UI test class. §5.6's number for the iPad: $WANT (V declares it)."
  if [ -s "$OUT/device-guard.txt" ]; then sed 's/^/- /' "$OUT/device-guard.txt"; fi
} >> "$SUMMARY" 2>/dev/null || true
if [ "$FAILURES" != 0 ] || [ "$STATUS" != 0 ] || [ -n "$DG_LOST" ]; then
  echo "::error::$CLASS ended with $STATUS on the 13-inch iPad, $FAILURES failed${DG_LOST:+, the iPad given up by the guard} ($LOG in the artifact relief-ipad)."
  exit 1
fi
if [ "$PASSED" = 0 ]; then
  echo "::error::No test of $CLASS passed on the 13-inch iPad ($SKIPPED skipped): the iPad did not boot, the class was not there or every case skipped ($LOG)."
  exit 1
fi
[ "$PASSED" = "$WANT" ] || echo "::warning::$PASSED tests of $CLASS passed on the 13-inch iPad, $WANT expected (docs/R1_8_CONTRACT.md §5.6)."
echo "$CLASS: $PASSED passed on the 13-inch iPad ($SKIPPED skipped)."
exit 0
