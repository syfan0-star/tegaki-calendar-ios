#!/bin/bash
# The item shots of 1.7 (docs/R1_7_CONTRACT.md §3.15, §6.1 "D1 で足す段", §6.5, 0q-31, 0q-42; docs/ci/BUILD_YML_NOTES.md
# N247): the photos, the PDF and the text labels of screenshot mode's --screenshot-items <set> (ScreenshotMode.ItemShot,
# Support/ScreenshotItems.swift: the pictures and the PDF are drawn in code at launch, nobody's photo, nothing from a file or
# the network), on l10n-shots' two devices. GitHub refuses a workflow file over 500 KB and 1.7 keeps build.yml at 340,000
# bytes or less (§6.2), so this bash is here; build.yml's step "Item shots (1.7)" only calls it.
#
# Run by that step (`bash tools/ci/item-shots.sh`, from the checkout's root), after "Upload the date rows shots (1.6.1)", in
# the form of 1.6.1's tools/ci/date-shots.sh (N226): each device booted again, quieted (tools/ci/sim-quiet.sh, one more "sim
# quiet: <id>-items" line per device, N204), light, the 9:41 status bar, the app of build/DerivedData installed again, a 45 s
# first launch, then one launch of 15 s per photo. Light only (§6.5: the paper is the frozen .light). Reads IPAD13_UDID and
# IPHONE_UDID (the step's env: "Required simulators", the table's iPad Pro 13-inch (M5) and iPhone 17), JA_ARGS (the job's
# env), GITHUB_WORKSPACE, RUNNER_TEMP and GITHUB_STEP_SUMMARY. Bash 3.2. Always exits 0: the step is continue-on-error, and
# a missing photo is a warning and a line of photos.txt, as the date rows shots.
#
# 42 photos (§6.5), shots/items/<lang>/<id>-portrait-items-<set>.png, uploaded by the next step as their own artifact
# item-screenshots (7 days): shots/l10n, shots/repeat, shots/date and build-and-test's J-4 photos are not touched.
#   ja, en, de x ipad13, iphone x month, week, day, selected, label-sheet, pdf-pages                     36
#   ja x ipad13, iphone x missing, settings (settings with --screenshot-sheet sync, so that 「写真と PDF」
#     under 「同期」 is in view; contract edition 5, §3.15, unconfirmed until these photos)                4
#   pseudo (-AppleLanguages (en), -NSDoubleLocalizedStrings YES) x ipad13, iphone x label-sheet           2
# Every set is drawn on February 2028 (--screenshot-month 2028-02): the month's sets on its month page, week on the week page
# and day on the day page of screenshot mode's day (the 7th). ja is the job's JA_ARGS (screenshot mode's Monday); en and de
# are their region with its holidays and week start (--screenshot-week-start auto: en_US Sunday, de_DE Monday), as l10n's
# "Shots" and the date rows shots launch them; pseudo is l10n's pseudo launch. The first reading is the lead's (§6.5).
#
# The handwriting of each photo is checked with tools/shots/ink_retake.sh's ink_read into shots/items/ink.txt and never
# taken again, as the date rows shots (tools/shots/ink_ref.tsv has no line for these names, so each line says so).
# shots/items/photos.txt has one line per expected photo ("<name> ok" or "<name> missing"), a line "<name> (not expected)"
# per other photo and the count line "item-shots: <n> of 42 photos". The app's crash reports written during this step are
# copied into shots/items/crash/.
#
# `bash tools/ci/item-shots.sh --dry-run` prints each photo's name and its launch's arguments (the same functions as the
# photos: plan, item_args), then the count, and touches no simulator.
set -uo pipefail

BUNDLE="com.syfan0.tegakicalendar"
OUT="shots/items"
EXPECTED=42
WAIT=15
MONTH="2028-02"
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"
SETS="month week day selected label-sheet pdf-pages"

plan() {  # the photos of one device, one "<lang> <set>" a line, in the order they are taken
  local L S
  for L in ja en de; do
    for S in $SETS; do echo "$L $S"; done
  done
  echo "ja missing"
  echo "ja settings"
  echo "pseudo label-sheet"
}

expected_names() {  # the 42 photos' names, one a line
  local ID L S
  for ID in ipad13 iphone; do
    plan | while read -r L S; do echo "$L/$ID-portrait-items-$S.png"; done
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

item_args() {  # item_args <lang> <set>: the launch's arguments after the bundle id (no spaces inside a value)
  local L="$1" S="$2" PAGE=month SHEET=""
  case "$S" in
    week) PAGE=week ;;
    day) PAGE=day ;;
    settings) SHEET="--screenshot-sheet sync" ;;
  esac
  echo "--screenshot-mode --screenshot-month $MONTH --screenshot-page $PAGE --screenshot-items $S${SHEET:+ $SHEET} $(lang_args "$L")"
}

if [ "${1:-}" = "--dry-run" ]; then
  N=0
  for ID in ipad13 iphone; do
    while read -r L S; do
      N=$((N + 1))
      printf '%2d  %-40s %s\n' "$N" "$L/$ID-portrait-items-$S.png" "$(item_args "$L" "$S")"
    done < <(plan)
  done
  echo "item shots (dry run): $N photos, $(expected_names | sort -u | wc -l | tr -d ' ') names, $EXPECTED expected"
  exit 0
fi

mkdir -p "$OUT"
START_MARK="${RUNNER_TEMP:-$OUT}/item-shots.start"
touch "$START_MARK" 2>/dev/null || true

shoot() {  # shoot <lang> <set>: one photo; a failure only loses this one file
  local L="$1" S="$2" FILE
  FILE="$L/$ID-portrait-items-$S.png"
  mkdir -p "$OUT/$L"
  xcrun simctl terminate "$UDID" "$BUNDLE" 2>/dev/null || true
  sleep 1
  # $(item_args …) is split on purpose (no spaces in its values).
  if ! xcrun simctl launch "$UDID" "$BUNDLE" $(item_args "$L" "$S"); then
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
  echo "::warning::TegakiCalendar.app not found under build/DerivedData; no item shots (1.7)."
else
  INK_LOG="$OUT/ink.txt"
  . "${GITHUB_WORKSPACE:-.}/tools/shots/ink_retake.sh"
  ink_build
  for SPEC in "ipad13|${IPAD13_UDID:-}" "iphone|${IPHONE_UDID:-}"; do
    ID="${SPEC%%|*}"; UDID="${SPEC#*|}"
    if [ -z "$UDID" ]; then echo "::warning::no $ID simulator: its item shots are not taken."; continue; fi
    xcrun simctl boot "$UDID" 2>/dev/null || true
    if ! xcrun simctl bootstatus "$UDID" -b > /dev/null; then echo "::warning::$ID did not boot: its item shots are not taken."; continue; fi
    bash tools/ci/sim-quiet.sh "$UDID" "$ID-items" 120 || true    # N204
    xcrun simctl ui "$UDID" appearance light || true
    xcrun simctl status_bar "$UDID" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3 || true
    if ! xcrun simctl install "$UDID" "$APP"; then
      echo "::warning::install failed on $ID: its item shots are not taken."
      xcrun simctl shutdown "$UDID" || true
      continue
    fi
    xcrun simctl launch "$UDID" "$BUNDLE" --screenshot-mode --screenshot-month "$MONTH" --screenshot-page month || true
    sleep 45
    # The plan is read into a list first: shoot runs simctl, which must not read the loop's input.
    PLAN="$(plan)"
    while read -r L S; do shoot "$L" "$S" < /dev/null; done <<EOF
$PLAN
EOF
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
[ "${CRASHES:-0}" = 0 ] || echo "::warning::$CRASHES crash reports of the app during the item shots (shots/items/crash in the artifact item-screenshots)."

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
  echo "item-shots: ${PHOTOS:-0} of $EXPECTED photos"
} > "$OUT/photos.txt" || echo "::warning::shots/items/photos.txt could not be written"
find "$OUT" -name '*.png' | sort
echo "item shots: ${PHOTOS:-0} of $EXPECTED, missing ${MISSING:-0}, not expected ${OTHER:-0}"
[ "${PHOTOS:-0}" = "$EXPECTED" ] && [ "${OTHER:-0}" = 0 ] \
  || echo "::warning::${PHOTOS:-0} of $EXPECTED item shots, ${MISSING:-0} missing, ${OTHER:-0} not expected (docs/R1_7_CONTRACT.md §6.5; shots/items/photos.txt)."
INK_LINES="$( { cat "$OUT/ink.txt" 2>/dev/null || true; } | wc -l | tr -d ' ')"
{
  echo "### Item shots (1.7)"
  echo ""
  echo "- photos: ${PHOTOS:-0} of $EXPECTED (ja, en and de x ipad13 and iphone x month, week, day, selected, label-sheet and pdf-pages; ja x 2 x missing and settings; pseudo x 2 x label-sheet); missing ${MISSING:-0}, not expected ${OTHER:-0}"
  echo "- handwriting (checked, never taken again): ${INK_LINES:-0} lines in shots/items/ink.txt"
  echo "- crash reports of the app: ${CRASHES:-0}"
  echo "- **To look at by eye** (§6.5, the lead's first reading): the items drawn under the events and under the handwriting; the cells without items as before; no label's words cut; de's PDF badge and the settings section's words not cut; settings shows 「写真と PDF」 under 「同期」 (with --screenshot-sheet sync; unconfirmed before this run); missing shows the frames of what has not arrived; pseudo's label sheet with no button cut (artifact item-screenshots)."
} >> "$SUMMARY"
exit 0
