#!/bin/bash
# The date rows shots of 1.6.1 (docs/R1_6_1_CONTRACT.md §6.1, §6.5, 0n-15, 0n-17, 0n-28; docs/ci/BUILD_YML_NOTES.md N226):
# the create sheet's rows 「開始」「終了」「終日」 and the repeat's end date, opened by the screenshot argument --screenshot-date
# (ScreenshotMode.DateShot), on l10n-shots' two devices. GitHub refuses a workflow file over 500 KB and 1.6.1 keeps build.yml
# at 330,000 bytes or less (§6.2), so this bash is here; build.yml's step "Date rows shots (1.6.1)" only calls it.
#
# Run by that step (`bash tools/ci/date-shots.sh`, from the checkout's root), after "Upload the repeat sheet shots (1.6)",
# in the form of 1.6's step "Repeat sheet shots (1.6)" (N215): each device booted again, quieted (tools/ci/sim-quiet.sh,
# one more "sim quiet: <id>-date" line per device, N204), light, the 9:41 status bar, the app of build/DerivedData
# installed again, a 45 s first launch, then one launch of 12 s per photo. Light only (0n-28). Reads IPAD13_UDID and
# IPHONE_UDID (the step's env: "Required simulators", the table's iPad Pro 13-inch (M5) and iPhone 17), JA_ARGS (the
# job's env), GITHUB_WORKSPACE, RUNNER_TEMP and GITHUB_STEP_SUMMARY. Bash 3.2. Always exits 0: the step is
# continue-on-error, and a missing photo is a warning and a line of photos.txt, as 1.6's repeat shots.
#
# 28 photos (§6.5, 0n-17), shots/date/<lang>/<id>-portrait-sheet-date-<state>.png, uploaded by the next step as their own
# artifact date-rows-screenshots (7 days): shots/l10n (l10n 80), shots/repeat (repeat 12) and build-and-test's J-4
# photos (77) are not touched.
#   ja, en, de x ipad13, iphone x timed, start-day, start-time, end-before   24
#   ja x ipad13, iphone x repeat-end                                          2
#   pseudo (-AppleLanguages (en), -NSDoubleLocalizedStrings YES) x ipad13, iphone x timed   2
# ja is the job's JA_ARGS (no --screenshot-week-start: screenshot mode's Monday); en and de are their region with its
# holidays and week start (--screenshot-week-start auto: en_US Sunday, de_DE Monday), as l10n's "Shots" and 1.6's repeat
# shots launch them; pseudo is l10n's pseudo launch. The first reading is the lead's (§6.5): en's calendar begins on
# Sunday, ja's and de's on Monday, start-day shows the calendar and the row 「終了」 below it.
#
# The handwriting of each photo is checked with tools/shots/ink_retake.sh's ink_read into shots/date/ink.txt and never
# taken again, as 1.6's repeat shots (tools/shots/ink_ref.tsv has no line for these names, so each line says so).
# shots/date/photos.txt has one line per expected photo ("<name> ok" or "<name> missing"), a line "<name> (not
# expected)" per other photo and the count line "date-rows-shots: <n> of 28 photos". The app's crash reports written
# during this step are copied into shots/date/crash/.
set -uo pipefail

BUNDLE="com.syfan0.tegakicalendar"
OUT="shots/date"
EXPECTED=28
WAIT=12
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"
STATES="timed start-day start-time end-before"
mkdir -p "$OUT"
START_MARK="${RUNNER_TEMP:-$OUT}/date-shots.start"
touch "$START_MARK" 2>/dev/null || true

expected_names() {  # the 28 photos' names, one a line
  local ID L S
  for ID in ipad13 iphone; do
    for L in ja en de; do
      for S in $STATES; do echo "$L/$ID-portrait-sheet-date-$S.png"; done
    done
    echo "ja/$ID-portrait-sheet-date-repeat-end.png"
    echo "pseudo/$ID-portrait-sheet-date-timed.png"
  done
}

lang_args() {  # ja as JA_ARGS; en and de as "Shots" launches them; pseudo as its pseudo photos
  case "$1" in
    ja) echo "${JA_ARGS:--AppleLanguages (ja) -AppleLocale ja_JP}" ;;
    en) echo "-AppleLanguages (en) -AppleLocale en_US --screenshot-holidays auto --screenshot-week-start auto" ;;
    de) echo "-AppleLanguages (de) -AppleLocale de_DE --screenshot-holidays auto --screenshot-week-start auto" ;;
    pseudo) echo "-AppleLanguages (en) -NSDoubleLocalizedStrings YES" ;;
  esac
}

shoot() {  # shoot <lang> <state>: one photo of the create sheet; a failure only loses this one file
  local L="$1" S="$2" FILE
  FILE="$L/$ID-portrait-sheet-date-$S.png"
  mkdir -p "$OUT/$L"
  xcrun simctl terminate "$UDID" "$BUNDLE" 2>/dev/null || true
  sleep 1
  # $(lang_args …) is split on purpose (no spaces in its values).
  if ! xcrun simctl launch "$UDID" "$BUNDLE" --screenshot-mode --screenshot-month 2026-10 --screenshot-page month \
      --screenshot-sheet create --screenshot-date "$S" $(lang_args "$L"); then
    echo "::warning::launch failed ($FILE)"
    return 0
  fi
  sleep "$WAIT"
  # The whole list is read (no grep -q: see "Shots (13-inch iPad and iPhone 17)").
  xcrun simctl spawn "$UDID" launchctl list 2>/dev/null | grep tegakicalendar > /dev/null \
    || echo "::warning::The app is not running after $WAIT s ($FILE)"
  if ! xcrun simctl io "$UDID" screenshot "$OUT/$FILE" > /dev/null 2>&1; then
    echo "::warning::screenshot failed ($FILE)"
    return 0
  fi
  [ ! -f "$OUT/$FILE" ] || ink_read "$OUT/$FILE" "$FILE" 1
}

APP="$(find build/DerivedData -name "TegakiCalendar.app" -path "*iphonesimulator*" -not -path "*/Index.noindex/*" 2>/dev/null | head -1)"
if [ -z "$APP" ]; then
  echo "::warning::TegakiCalendar.app not found under build/DerivedData; no date rows shots (1.6.1)."
else
  INK_LOG="$OUT/ink.txt"
  . "${GITHUB_WORKSPACE:-.}/tools/shots/ink_retake.sh"
  ink_build
  for SPEC in "ipad13|${IPAD13_UDID:-}" "iphone|${IPHONE_UDID:-}"; do
    ID="${SPEC%%|*}"; UDID="${SPEC#*|}"
    if [ -z "$UDID" ]; then echo "::warning::no $ID simulator: its date rows shots are not taken."; continue; fi
    xcrun simctl boot "$UDID" 2>/dev/null || true
    if ! xcrun simctl bootstatus "$UDID" -b > /dev/null; then echo "::warning::$ID did not boot: its date rows shots are not taken."; continue; fi
    bash tools/ci/sim-quiet.sh "$UDID" "$ID-date" 120 || true    # N204
    xcrun simctl ui "$UDID" appearance light || true
    xcrun simctl status_bar "$UDID" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3 || true
    if ! xcrun simctl install "$UDID" "$APP"; then
      echo "::warning::install failed on $ID: its date rows shots are not taken."
      xcrun simctl shutdown "$UDID" || true
      continue
    fi
    xcrun simctl launch "$UDID" "$BUNDLE" --screenshot-mode --screenshot-month 2026-10 --screenshot-page month || true
    sleep 45
    for L in ja en de; do
      for S in $STATES; do shoot "$L" "$S"; done
    done
    shoot ja repeat-end
    shoot pseudo timed
    xcrun simctl terminate "$UDID" "$BUNDLE" 2>/dev/null || true
    xcrun simctl shutdown "$UDID" || true
  done
fi

if [ -d "$HOME/Library/Logs/DiagnosticReports" ]; then
  mkdir -p "$OUT/crash"
  find "$HOME/Library/Logs/DiagnosticReports" -name 'TegakiCalendar*' -newer "$START_MARK" -exec cp {} "$OUT/crash/" \; 2>/dev/null || true
  rmdir "$OUT/crash" 2>/dev/null || true
fi
CRASHES="$( { find "$OUT/crash" -type f 2>/dev/null || true; } | wc -l | tr -d ' ')"
[ "${CRASHES:-0}" = 0 ] || echo "::warning::$CRASHES crash reports of the app during the date rows shots (shots/date/crash in the artifact date-rows-screenshots)."

LINES="$(
  expected_names | while IFS= read -r NAME; do
    if [ -f "$OUT/$NAME" ]; then echo "$NAME ok"; else echo "$NAME missing"; fi
  done
  { find "$OUT" -name '*.png' 2>/dev/null || true; } | sed "s|^$OUT/||" | sort | while IFS= read -r NAME; do
    # grep without -q reads the whole list (with -q and pipefail an early exit could fail the pipeline, see above).
    expected_names | grep -xF "$NAME" > /dev/null || echo "$NAME (not expected)"
  done
)"
PHOTOS="$(printf '%s\n' "$LINES" | grep -c ' ok$' || true)"
MISSING="$(printf '%s\n' "$LINES" | grep -c ' missing$' || true)"
OTHER="$(printf '%s\n' "$LINES" | grep -c ' (not expected)$' || true)"
{
  printf '%s\n' "$LINES"
  echo "date-rows-shots: ${PHOTOS:-0} of $EXPECTED photos"
} > "$OUT/photos.txt" || echo "::warning::shots/date/photos.txt could not be written"
find "$OUT" -name '*.png' | sort
echo "date rows shots: ${PHOTOS:-0} of $EXPECTED, missing ${MISSING:-0}, not expected ${OTHER:-0}"
[ "${PHOTOS:-0}" = "$EXPECTED" ] && [ "${OTHER:-0}" = 0 ] \
  || echo "::warning::${PHOTOS:-0} of $EXPECTED date rows shots, ${MISSING:-0} missing, ${OTHER:-0} not expected (docs/R1_6_1_CONTRACT.md §6.5; shots/date/photos.txt)."
INK_LINES="$( { cat "$OUT/ink.txt" 2>/dev/null || true; } | wc -l | tr -d ' ')"
{
  echo "### Date rows shots (1.6.1)"
  echo ""
  echo "- photos: ${PHOTOS:-0} of $EXPECTED (ja, en and de x ipad13 and iphone x timed, start-day, start-time and end-before; ja x 2 x repeat-end; pseudo x 2 x timed); missing ${MISSING:-0}, not expected ${OTHER:-0}"
  echo "- handwriting (checked, never taken again): ${INK_LINES:-0} lines in shots/date/ink.txt"
  echo "- crash reports of the app: ${CRASHES:-0}"
  echo "- **To look at by eye** (§6.5): en's calendar begins on Sunday, ja's and de's on Monday; start-day shows the calendar and the row 「終了」; start-time the wheel (minutes one by one); end-before the end's two buttons struck through with its wheel open; repeat-end the end date's calendar; pseudo's two rows in one form, no button cut (artifact date-rows-screenshots)."
  echo "- **Declared areas** (§6.3-§6.5; their y is measured from the full run's photos and written in V's declaration): J-4's ipad13-portrait-sheet-create.png and -edit.png from the top of the date section down and -info.png's version text (artifact screenshots); the 12 repeat sheet photos' date card (repeat-sheet-screenshots); the two B3 \"after 予定にする\" photos (ui-tests); in duo.yml's run, outer-portrait-month-sheet-create.png from the top of the date section down."
} >> "$SUMMARY"
exit 0
