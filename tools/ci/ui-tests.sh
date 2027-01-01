#!/bin/bash
# The UI tests on the iPhone, and one more try for a test that lost its second one (1.9; docs/ci/BUILD_YML_NOTES.md N411).
#
# xcodebuild tries a failed test once more at once (-retry-tests-on-failure -test-iterations 2, N187), but only in the same runner. When a
# test class overrides setUp or tearDown as `async` and its test has continueAfterFailure = false, XCTest cannot stop the test by an
# exception: it ends the runner's process ("Preparing to exit process to interrupt test"), a new runner goes on with the NEXT test, and the
# second try never comes. So it was in 1.9's trial (run 53055442847: EventCalendarUITests, whose tearDown is async). A runner that crashes or
# hangs loses it the same way. This script looks for those tests by name and runs each once more in a run of its own.
#
# Called by build.yml's step "UI tests on an iPhone (the year page's tap, 1.0.1)" from the checkout's root, the iPhone booted:
#   bash tools/ci/ui-tests.sh <udid> <seconds left in the step>
# Green (0): xcodebuild ended with 0, or every test that failed had lost its second try and passed it here.
# Red (xcodebuild's status): a test that failed twice, whoever tried it; a second try that failed, was skipped or has no result; no time left
# for it; and a run that cannot be believed: it did not get to its end, it has no result bundle or no list of its failures, xcodebuild names a
# failure (or one more of the same test) that the log does not show, it says "Testing failed:", or it ended with another status than 65. Then
# nothing is tried again, and a failure is never forgiven for want of a line.
# Every second try is a ::warning:: with its reason, a line of the job's summary, and a test that failed in the log: the log of the one more try goes
# behind the first one in ui-tests.log, so tools/ci/retried-tests.sh (N188) lists the test with its error lines like any other.
#
# Writes shots/ui-tests/: ui-tests.log; and only when there was one more try ui-tests-again.log, attachments-again/ (its photos),
# ui-tests-again-app-output.txt; the crash reports of the app and of the runner, if there are any (each one a ::warning::). Bash 3.2.
set -uo pipefail

UDID="${1:?the udid}"
ROOM="${2:?the seconds left in the step}"
OUT="shots/ui-tests"
LOG="$OUT/ui-tests.log"
AGAIN_LOG="$OUT/ui-tests-again.log"
BUNDLE="build/ui-tests.xcresult"
AGAIN_BUNDLE="build/ui-tests-again.xcresult"
TMP="${RUNNER_TEMP:-build}"
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"
KEEP=300     # left for the photos and the records after the one more try
START=480    # xcodebuild's own start and end around the tests: 88 + 36 s on the slowest machine so far
EACH=300     # one test: 261 s was the longest there
mkdir -p "$OUT" build "$TMP"
MARK="$TMP/ui-tests.start"
touch "$MARK" || true
. tools/ci/device-guard.sh
dg_setup "$OUT"

ui_tests() {  # ui_tests <result bundle> <log> <more arguments of xcodebuild...>: its status is xcodebuild's, or tee's when the log could not be kept
  local RESULT="$1" TO="$2" S
  shift 2
  find "$RESULT" -delete 2> /dev/null || true    # xcodebuild refuses a bundle that is there
  xcodebuild \
    -project TegakiCalendar.xcodeproj \
    -scheme TegakiCalendar \
    -configuration Debug \
    -destination "platform=iOS Simulator,id=$UDID" \
    -derivedDataPath build/UITestData \
    -resultBundlePath "$RESULT" \
    "$@" \
    test-without-building 2>&1 | tee "$TO"
  S=("${PIPESTATUS[@]}")
  if [ "${S[0]}" != 0 ]; then return "${S[0]}"; fi
  return "${S[1]}"
}

say() {  # say <warning|error|notice> <words...>: an annotation and a line of the summary
  local KIND="$1"
  shift
  echo "::$KIND::UI tests (iPhone): $*"
  echo "- $*" >> "$SUMMARY" 2> /dev/null || true
}

crashes() {  # the crash reports written since the start: kept with the log and named, whatever the tests say
  local F
  while IFS= read -r F; do
    cp "$F" "$OUT/" 2> /dev/null || true
    say warning "something crashed while the tests ran: $(basename "$F") (in the artifact ui-tests). Read it, also when its test passed the second time"
  done < <(find "$HOME/Library/Logs/DiagnosticReports" -name 'TegakiCalendar*' -newer "$MARK" 2> /dev/null | sort)
}

end() {  # end <status> <words...>
  local RC="$1"
  shift
  crashes
  echo "UI tests (iPhone), the end: $*"
  exit "$RC"
}

STATUS=0
ui_tests "$BUNDLE" "$LOG" -only-testing:TegakiCalendarUITests -retry-tests-on-failure -test-iterations 2 || STATUS=$?
if [ "$STATUS" = 0 ]; then end 0 "green by xcodebuild (a second try it made itself is listed in the next step)"; fi

echo "### UI tests on the iPhone: xcodebuild ended with $STATUS" >> "$SUMMARY" 2> /dev/null || true
if [ "$STATUS" != 65 ]; then    # 65: tests failed, and nothing else went wrong
  say error "xcodebuild ended with $STATUS, not with the 65 of failed tests: nothing is tried again"
  end "$STATUS" "red: the run cannot be believed, nothing is tried again"
fi
dg_run "the result bundle's summary" 300 xcrun xcresulttool get test-results summary --path "$BUNDLE" > "$TMP/ui-tests-summary.json" 2> /dev/null || true
python3 -I tools/ci/ui-tests.py plan "$LOG" "$TMP/ui-tests-summary.json" > "$TMP/ui-tests-plan.tsv"
PLAN=$?
cat "$TMP/ui-tests-plan.tsv"
if [ "$PLAN" != 0 ] || [ ! -s "$TMP/ui-tests-plan.tsv" ]; then
  say error "tools/ci/ui-tests.py could not read the log: red by xcodebuild's own status $STATUS"
  end "$STATUS" "red"
fi
TAB="$(printf '\t')"
RED=0
NAMES=()
ONLY=()
while IFS="$TAB" read -r WHAT NAME WHY; do
  case "$WHAT" in
    twice) say error "$NAME failed twice: a real failure until it is read"; RED=1 ;;
    broken) say error "$NAME"; RED=2 ;;
    again)
      say warning "$NAME lost its second try: $WHY"
      NAMES+=("$NAME")
      ONLY+=("-only-testing:TegakiCalendarUITests/$NAME") ;;
  esac
done < "$TMP/ui-tests-plan.tsv"
if [ "$RED" = 2 ]; then end "$STATUS" "red: the run cannot be believed, nothing is tried again"; fi
if [ "${#NAMES[@]}" = 0 ]; then end "$STATUS" "red: no test lost its second try"; fi

LEFT=$((ROOM - SECONDS - KEEP))
LIMIT=$((START + EACH * ${#NAMES[@]}))
if [ "$LIMIT" -gt "$LEFT" ]; then LIMIT="$LEFT"; fi
if [ "$LIMIT" -lt $((START / 2 + EACH)) ]; then
  say error "no time for one more try ($LEFT s left, ${#NAMES[@]} to try): what failed once stays red"
  end "$STATUS" "red: no time for the second try"
fi
echo "One more try for ${#NAMES[@]} test(s), $LIMIT s at most: ${NAMES[*]}"
AGAIN=0
dg_run "the one more try" "$LIMIT" ui_tests "$AGAIN_BUNDLE" "$AGAIN_LOG" "${ONLY[@]}" || AGAIN=$?
{
  echo ""
  echo "== one more try by tools/ci/ui-tests.sh, xcodebuild ended with $AGAIN (N411): ${NAMES[*]}"
  cat "$AGAIN_LOG" 2> /dev/null
} >> "$LOG"
if [ -e "$AGAIN_BUNDLE" ]; then
  dg_run "the one more try's photos" 120 xcrun xcresulttool export attachments --path "$AGAIN_BUNDLE" --output-path "$OUT/attachments-again" > /dev/null 2>&1 \
    || echo "::warning::xcresulttool could not export the one more try's attachments"
  dg_run "the one more try's app output" 60 bash tools/ci/xcresult-app-output.sh "$PWD/$OUT/ui-tests-again-app-output.txt" "$AGAIN_BUNDLE" || true
fi
python3 -I tools/ci/ui-tests.py judge "$AGAIN_LOG" "$AGAIN" "${NAMES[@]}" > "$TMP/ui-tests-judge.tsv"
JUDGE=$?
PASSED=0
while IFS="$TAB" read -r WHAT NAME; do
  case "$WHAT" in
    passed) say warning "$NAME failed once and passed its one more try: counted as passed only on the retry"; PASSED=$((PASSED + 1)) ;;
    *) say error "$NAME"; RED=1 ;;
  esac
done < "$TMP/ui-tests-judge.tsv"
if [ "$JUDGE" != 0 ]; then say error "tools/ci/ui-tests.py could not judge the second try"; RED=1; fi
if [ "$RED" = 0 ] && [ "$PASSED" = "${#NAMES[@]}" ]; then end 0 "green: $PASSED test(s) passed only on the one more try"; fi
end "$STATUS" "red: $PASSED of ${#NAMES[@]} passed the one more try, and what stays red is told above"
