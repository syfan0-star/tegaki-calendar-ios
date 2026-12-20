#!/bin/bash
# The date rows' UI tests on the 13-inch iPad (1.6.1: docs/R1_6_1_CONTRACT.md §5.5, §6.1, 0n-16, 0n-18;
# docs/ci/BUILD_YML_NOTES.md N227). DateRowsUITests run on the iPhone in the job ui-tests with every UI test class (its one
# retry, -retry-tests-on-failure); on the iPad only this step runs them, in the form of the step "Event drag UI on an iPad
# (1.5)" (N170): the iPad alone (simctl shutdown all), a new boot, tools/ci/sim-quiet.sh ("sim quiet: ipad13-date", N204),
# light, the 9:41 status bar, the banner's 60 s, then xcodebuild test-without-building of the job's build/FixedRowsData
# with -only-testing:TegakiCalendarUITests/DateRowsUITests, no retry. GitHub refuses a workflow file over 500 KB and 1.6.1
# keeps build.yml at 330,000 bytes or less (§6.2), so this bash is here; build.yml's step "Date rows UI on an iPad (1.6.1)"
# only calls it.
#
# Run by that step (`bash tools/ci/date-rows-ipad.sh`, from the checkout's root) after "Summary of the event steps (1.5)",
# so 1.5's steps of the job run as before. Reads UDID (the step's env: "Required simulators"' ipad13, the table's iPad Pro
# 13-inch (M5)), RUNNER_TEMP and GITHUB_STEP_SUMMARY. Bash 3.2. Writes shots/date-rows-ipad/ (the next step uploads it as
# the artifact date-rows-ipad, 7 days): date-rows-ipad-log.txt (xcodebuild's), date-rows-ipad-app-output.txt (the app's
# stdout and stderr from the result bundle, tools/ci/xcresult-app-output.sh), attachments/ (the tests' screenshots), the
# app's crash reports of this step, and result.txt, one line:
#   date-rows UI (13-inch iPad): <p> passed, <s> skipped, <f> failed (xcodebuild <status>), <n> s with the boot
# Exits 1, and so turns the job red, when a test failed, xcodebuild did not end with 0 or no test passed (the class not
# there, or every case skipped); else 0. The tests only press the date buttons, read labels, values, frames and
# isHittable, and press 「保存」「キャンセル」 (0n-16); this step adds no touch of its own.
set -uo pipefail

CLASS="DateRowsUITests"
OUT="$PWD/shots/date-rows-ipad"
LOG="$OUT/date-rows-ipad-log.txt"
RESULT_BUNDLE="build/date-rows-ipad.xcresult"
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"
mkdir -p "$OUT/attachments"
UDID="${UDID:-}"
if [ -z "$UDID" ]; then
  echo "::error::No 13-inch iPad from \"Required simulators\" (docs/M7D_CONTRACT.md §3.2)."
  echo "date-rows UI (13-inch iPad): not run (no 13-inch iPad)" > "$OUT/result.txt"
  exit 1
fi
echo "ipad13: $UDID"
xcrun simctl shutdown all || true    # the iPad alone (a step before may have left a device booted)
STARTED="$(date +%s)"
START_MARK="${RUNNER_TEMP:-$OUT}/date-rows-ipad.start"
touch "$START_MARK" || true    # the crash reports of this step only (find -newer below)
xcrun simctl boot "$UDID" 2>/dev/null || true
if ! xcrun simctl bootstatus "$UDID" -b > /dev/null; then
  echo "::error::The 13-inch iPad did not boot."
  echo "date-rows UI (13-inch iPad): not run (the iPad did not boot)" > "$OUT/result.txt"
  exit 1
fi
bash tools/ci/sim-quiet.sh "$UDID" ipad13-date 240 || true    # N204
xcrun simctl ui "$UDID" appearance light || true
xcrun simctl status_bar "$UDID" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3 || true
sleep 60    # the banner of a freshly booted simulator, docs/M6.md §5.1
echo "ipad13: booted, $(( $(date +%s) - STARTED )) s with the banner's 60"
STATUS=0
xcodebuild \
  -project TegakiCalendar.xcodeproj \
  -scheme TegakiCalendar \
  -configuration Debug \
  -destination "platform=iOS Simulator,id=$UDID" \
  -derivedDataPath build/FixedRowsData \
  -resultBundlePath "$RESULT_BUNDLE" \
  -only-testing:"TegakiCalendarUITests/$CLASS" \
  test-without-building > "$LOG" 2>&1 || STATUS=$?
# The tests' own lines (if they write "date-rows UI: …" lines), each once, then xcodebuild's test case lines.
grep -a 'date-rows UI:' "$LOG" | awk '{ i = index($0, "date-rows UI:"); if (i > 1) $0 = substr($0, i); if (!seen[$0]++) print }' || true
grep -a -E 'Test Case .*(passed|failed|skipped)|error:|Executed ' "$LOG" | tail -n 40 || true
bash tools/ci/xcresult-app-output.sh "$OUT/date-rows-ipad-app-output.txt" "$RESULT_BUNDLE" || true
xcrun xcresulttool export attachments --path "$RESULT_BUNDLE" --output-path "$OUT/attachments" > /dev/null 2>&1 \
  || echo "::warning::xcresulttool could not export the date rows UI tests' screenshots"
find "$HOME/Library/Logs/DiagnosticReports" -name 'TegakiCalendar*' -newer "$START_MARK" -exec cp {} "$OUT/" \; 2>/dev/null || true
xcrun simctl shutdown "$UDID" || true
count() {  # count <passed|skipped|failed>: the class's test cases that ended so, each name once
  { grep -a -oE "$CLASS[ .][A-Za-z0-9_]+(\(\))?\]?' $1" "$LOG" || true; } \
    | sed -E "s/^$CLASS[ .]([A-Za-z0-9_]+).*\$/\1/" | sort -u | wc -l | tr -d ' '
}
PASSED="$(count passed)"; SKIPPED="$(count skipped)"; FAILURES="$(count failed)"
echo "date-rows UI (13-inch iPad): $PASSED passed, $SKIPPED skipped, $FAILURES failed (xcodebuild $STATUS), $(( $(date +%s) - STARTED )) s with the boot" | tee "$OUT/result.txt"
{
  echo "### Date rows UI on an iPad (1.6.1)"
  echo ""
  echo "- $(cat "$OUT/result.txt")"
  echo "- $CLASS on the iPhone: in the job UI tests (iPhone), with every UI test class."
} >> "$SUMMARY" 2>/dev/null || true
if [ "$FAILURES" != 0 ] || [ "$STATUS" != 0 ]; then
  echo "::error::$CLASS ended with $STATUS on the 13-inch iPad, $FAILURES failed (shots/date-rows-ipad/date-rows-ipad-log.txt in the artifact date-rows-ipad)."
  exit 1
fi
if [ "$PASSED" = 0 ]; then
  echo "::error::No test of $CLASS passed on the 13-inch iPad ($SKIPPED skipped): the class was not there or every case skipped (shots/date-rows-ipad/date-rows-ipad-log.txt)."
  exit 1
fi
echo "$CLASS: $PASSED passed on the 13-inch iPad ($SKIPPED skipped)."
exit 0
