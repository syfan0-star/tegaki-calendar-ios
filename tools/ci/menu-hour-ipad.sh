#!/bin/bash
# 1.9's new UI tests on the 13-inch iPad (docs/R1_9_CONTRACT.md §5.3; docs/ci/BUILD_YML_NOTES.md "Paper menu and start hour UI
# on an iPad (1.9)"). PaperMenuUITests (PencilKit's own menu and the paper) is an iPad's alone: the job ui-tests runs every UI
# test class on the iPhone, where it skips itself. StartHourUITests (「表示開始時刻」) passes there and is an iPad's too. In the
# form of 1.8's tools/ci/relief-ui-ipad.sh (N322): the iPad alone (simctl shutdown all), a new boot, tools/ci/sim-quiet.sh ("sim
# quiet: ipad13-menu-hour", N204), light, the 9:41 status bar, the banner's 60 s, then xcodebuild test-without-building of the
# job's build/BlankData with these two classes only, no retry of a test (a failure is answered in the test or the code), and the
# guard of tools/ci/device-guard.sh (N260): a turn that runs past FIRST s, or whose xcodebuild log does not grow for DG_SILENT s, is
# cut and, when no test had failed or crashed, taken once more from a new boot (AGAIN s). A device given up fails this step.
#
# In the job blank-paper, because it is the iPad job with the most time to spare (1.8's V, run 52838074527: 76 of 240 min; the
# longest of 1.8's full runs 90). That job has continue-on-error, so a red step turns the job red but not the run: whoever
# reads a run reads this job's own result, as for the palette UI tests (N116). build.yml's step only calls this script (§6.2 of
# docs/R1_8_CONTRACT.md: the workflow's size).
#
# Run by that step (`bash tools/ci/menu-hour-ipad.sh`, from the checkout's root). Reads UDID (the step's env: "Required
# simulators"' ipad13, the table's iPad Pro 13-inch (M5)), RUNNER_TEMP and GITHUB_STEP_SUMMARY. Bash 3.2. Writes
# shots/menu-hour-ipad/ (the next step uploads it as the artifact menu-hour-ipad, 7 days): ipad13-log.txt (xcodebuild's),
# ipad13-app-output.txt (the app's stdout and stderr from the result bundle, tools/ci/xcresult-app-output.sh),
# attachments-ipad13/ (the tests' screenshots), the app's crash reports of this step, device-guard.txt (only when the guard cut the
# turn) and result.txt, one line:
#   menu and hour UI (13-inch iPad): <p> passed, <s> skipped, <f> failed (xcodebuild <status>), <n> s with the boot
# Exits 1, and so turns the job red, when a test failed, xcodebuild did not end with 0, the guard gave the iPad up, or a class has
# no test that passed (not there, or every case skipped: this is the only place where PaperMenuUITests runs); else 0. Another
# number than 10 passed is a warning.
set -uo pipefail

CLASSES="PaperMenuUITests StartHourUITests"
WANT=10    # 5 and 5
ID="ipad13"
OUT="shots/menu-hour-ipad"
LOG="$OUT/$ID-log.txt"
FIRST=2400    # the tests take 18 to 20 min here (506 s on a Mac), the boot, the quieting and the banner 3 to 9
AGAIN=2100    # the same tests from a new boot; with FIRST under the step's 80 min
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"
mkdir -p "$OUT"
UDID="${UDID:-}"
if [ -z "$UDID" ]; then
  echo "::error::No 13-inch iPad from \"Required simulators\" (docs/M7D_CONTRACT.md §3.2)."
  echo "menu and hour UI (13-inch iPad): not run (no 13-inch iPad)" > "$OUT/result.txt"
  exit 1
fi
echo "$ID: $UDID"
STARTED="$(date +%s)"
START_MARK="${RUNNER_TEMP:-$OUT}/menu-hour-ipad.start"
touch "$START_MARK" || true    # the crash reports of this step only (find -newer below)
BUNDLE_NAME=""
ONLY=""
for CLASS in $CLASSES; do ONLY="$ONLY -only-testing:TegakiCalendarUITests/$CLASS"; done

menu_hour_ipad() {  # the iPad's turn, under dg_device: its status is xcodebuild's; 93: the iPad did not boot
  local STATUS=0 T0
  T0="$(date +%s)"
  dg_udid "$UDID"
  xcrun simctl boot "$UDID" 2>/dev/null || true
  if ! xcrun simctl bootstatus "$UDID" -b > /dev/null; then echo "::warning::The 13-inch iPad did not boot."; return 93; fi
  bash tools/ci/sim-quiet.sh "$UDID" "$ID-menu-hour" "$([ -z "$DG_AGAIN" ] && echo 240 || echo 120)" || true    # N204
  xcrun simctl ui "$UDID" appearance light || true
  xcrun simctl status_bar "$UDID" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3 || true
  sleep 60    # the banner of a freshly booted simulator, docs/M6.md §5.1
  echo "$ID: booted, $(( $(date +%s) - T0 )) s with the banner's 60"
  BUNDLE_NAME="build/menu-hour-ipad$DG_AGAIN.xcresult"
  # $ONLY unquoted on purpose: one word per class.
  xcodebuild \
    -project TegakiCalendar.xcodeproj \
    -scheme TegakiCalendar \
    -configuration Debug \
    -destination "platform=iOS Simulator,id=$UDID" \
    -derivedDataPath build/BlankData \
    -resultBundlePath "$BUNDLE_NAME" \
    $ONLY \
    test-without-building > "$LOG" 2>&1 || STATUS=$?
  return "$STATUS"
}

. tools/ci/device-guard.sh
dg_setup "$OUT" "$OUT"
DG_KEEP="BUNDLE_NAME"
xcrun simctl shutdown all || true    # the iPad alone (a step before may have left a device booted)
STATUS=0
dg_device "$ID" "$FIRST" "$AGAIN" "$LOG" menu_hour_ipad || STATUS=$?
# StartHourUITests' own lines ("relief UI: ..."), each once, then xcodebuild's test case lines.
grep -a 'relief UI:' "$LOG" 2>/dev/null | awk '{ i = index($0, "relief UI:"); if (i > 1) $0 = substr($0, i); if (!seen[$0]++) print }' || true
grep -a -E 'Test Case .*(passed|failed|skipped)|error:|Executed ' "$LOG" 2>/dev/null | tail -n 40 || true
if [ -n "$BUNDLE_NAME" ] && [ -e "$BUNDLE_NAME" ]; then
  dg_run "$ID app output" 120 bash tools/ci/xcresult-app-output.sh "$OUT/$ID-app-output.txt" "$BUNDLE_NAME" || true
  mkdir -p "$OUT/attachments-$ID"
  dg_run "$ID attachments" 300 xcrun xcresulttool export attachments --path "$BUNDLE_NAME" --output-path "$OUT/attachments-$ID" > /dev/null 2>&1 \
    || echo "::warning::xcresulttool could not export the screenshots of $CLASSES"
fi
find "$HOME/Library/Logs/DiagnosticReports" -name 'TegakiCalendar*' -newer "$START_MARK" -exec cp {} "$OUT/" \; 2>/dev/null || true
dg_off "$UDID" "$ID"
count() {  # count <class|class|...> <passed|skipped|failed>: the test cases that ended so, each name once
  { grep -a -oE "($1)[ .][A-Za-z0-9_]+(\(\))?\]?' $2" "$LOG" 2>/dev/null || true; } \
    | sed -E "s/^($1)[ .]([A-Za-z0-9_]+).*\$/\1 \2/" | sort -u | wc -l | tr -d ' '
}
ALL="$(echo "$CLASSES" | tr ' ' '|')"
PASSED="$(count "$ALL" passed)"; SKIPPED="$(count "$ALL" skipped)"; FAILURES="$(count "$ALL" failed)"
echo "menu and hour UI (13-inch iPad): $PASSED passed, $SKIPPED skipped, $FAILURES failed (xcodebuild $STATUS), $(( $(date +%s) - STARTED )) s with the boot${DG_AGAIN:+, taken again after a cut}${DG_LOST:+, given up by the guard}" | tee "$OUT/result.txt"
{
  echo "### Paper menu and start hour UI on an iPad (1.9)"
  echo ""
  echo "- $(cat "$OUT/result.txt")"
  echo "- $WANT expected. PaperMenuUITests runs nowhere else; StartHourUITests on the iPhone too: in the job UI tests (iPhone)."
  if [ -s "$OUT/device-guard.txt" ]; then sed 's/^/- /' "$OUT/device-guard.txt"; fi
} >> "$SUMMARY" 2>/dev/null || true
if [ "$FAILURES" != 0 ] || [ "$STATUS" != 0 ] || [ -n "$DG_LOST" ]; then
  echo "::error::$CLASSES ended with $STATUS on the 13-inch iPad, $FAILURES failed${DG_LOST:+, the iPad given up by the guard} ($LOG in the artifact menu-hour-ipad)."
  exit 1
fi
for CLASS in $CLASSES; do
  if [ "$(count "$CLASS" passed)" = 0 ]; then
    echo "::error::No test of $CLASS passed on the 13-inch iPad: the iPad did not boot, the class was not there or every case skipped ($LOG)."
    exit 1
  fi
done
[ "$PASSED" = "$WANT" ] || echo "::warning::$PASSED tests of $CLASSES passed on the 13-inch iPad, $WANT expected (docs/R1_9_CONTRACT.md §5.3)."
echo "$CLASSES: $PASSED passed on the 13-inch iPad ($SKIPPED skipped)."
exit 0
