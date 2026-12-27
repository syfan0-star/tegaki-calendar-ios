#!/bin/bash
# The relief shots of 1.8 (docs/R1_8_CONTRACT.md §3.14, §6.1 "D1 で足す段", §6.5, 0r-38, 0r-40; docs/ci/BUILD_YML_NOTES.md
# "Relief shots (1.8)"): the 29 new photos of screenshot mode's --screenshot-relief on (Support/ScreenshotRelief.swift: the
# samples are drawn in code, nobody's photo or calendar, no map service asked), on l10n-shots' two devices. GitHub refuses a
# workflow file over 500 KB and 1.8 keeps build.yml at 345,000 bytes or less (§6.2), so this bash is here; build.yml's step
# "Relief shots (1.8)" only calls it.
#
# Run by that step (`bash tools/ci/relief-shots.sh`, from the checkout's root), after "Upload the item shots (1.7)", in the
# form of 1.7's tools/ci/item-shots.sh (N247): each device booted again, quieted (tools/ci/sim-quiet.sh, "sim quiet:
# <id>-relief", N204), light, the 9:41 status bar, the app of build/DerivedData installed again, a 45 s first launch, then one
# launch of 15 s per photo. Three of the iPad's are taken with the simulator's appearance dark (§6.5), as its last ones, then it
# is light again. New against item-shots.sh: each device's turn is guarded (tools/ci/device-guard.sh, N260: FIRST s, then once
# more from a new boot, AGAIN s), and the handwriting is read with ink_retake (a photo with a line in tools/shots/ink_ref.tsv
# whose handwriting is short is taken again, at most twice; without a line, as before the lead's first reading, it is only
# noted). Reads IPAD13_UDID and IPHONE_UDID (the step's env: "Required simulators", the table's iPad Pro 13-inch (M5) and
# iPhone 17), JA_ARGS (the job's env), GITHUB_WORKSPACE, RUNNER_TEMP and GITHUB_STEP_SUMMARY. Bash 3.2. Always exits 0: the
# step is continue-on-error, and a missing photo is a warning and a line of photos.txt, as the item shots.
#
# 29 photos (§6.5), shots/relief/<lang>/<id>-portrait-relief-<place>.png, uploaded by the next step as their own artifact
# relief-screenshots (7 days); no other folder of shots/ is touched. All on October 2026, screenshot mode's day (the 7th):
#   ja x ipad13, iphone x year, month, week, day (1.7's items and the store's ink on the slabs of the last three;
#     the store's ink on the year, with the month's items: some of its days are slabs)                           8
#   ja x ipad13, iphone x card-day (the 7th's card, opened from the month), card-event (the 7th's meeting at 10:00 with the
#     long memo and the sample map, from the week), card-year (the 2nd's card from the year, scrolled to its end: what the
#     month page wrote that day, its photo and the margin)                                                       6
#   ja x ipad13, iphone x band-week (the week's all-day row with its sample ink), band-day (the day without an event)  4
#   ja x ipad13 x dark-month, dark-week (the month and the week in the dark appearance), dark-card-day (the 7th's card in
#     the dark, scrolled to its end: the photo, the PDF, the labels and the margin)                              3
#   en x ipad13, iphone x month, card-event                                                                      4
#   pseudo (-AppleLanguages (en), -NSDoubleLocalizedStrings YES) x ipad13, iphone x card-event                   2
#   ja x iphone x ax5-card-day (Dynamic Type at its largest)                                                     1
#   ja x ipad13 x j4-month (J-4's own month launch with the relief on: the base of the next version's J-4)       1
# ja is the job's JA_ARGS (screenshot mode's Monday); en is its region with its holidays and week start
# (--screenshot-week-start auto), as the item shots launch it. The first reading is the lead's (§6.5's table).
#
# shots/relief/photos.txt has one line per expected photo ("<name> ok" or "<name> missing"), a line "<name> (not expected)"
# per other photo and the count line "relief-shots: <n> of 29 photos"; ink.txt the handwriting's lines, device-guard.txt the
# guard's (only when it cut a turn; the cut turn's photos are device-guard/<id>/**.first-png); the app's crash reports
# written during this step are copied into shots/relief/crash/.
#
# `bash tools/ci/relief-shots.sh --dry-run` prints each photo's name, appearance and launch arguments (the same functions as
# the photos: plan, place_args), then the count, and touches no simulator.
set -uo pipefail

BUNDLE="com.syfan0.tegakicalendar"
OUT="shots/relief"
EXPECTED=29
WAIT=15
MONTH="2026-10"
FIRST=1500    # a device's turn: 9-16 min expected (boot, quiet, 45 s, 13 or 16 photos of about 20 s)
AGAIN=900     # its one retry; one device cut and retried and the other's turn stay under the step's 60 min
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"

plan() {  # plan <id>: the photos of one device, one "<lang> <place>" a line, in the order they are taken (dark last)
  local P
  for P in year month week day card-day card-event card-year band-week band-day; do echo "ja $P"; done
  echo "en month"
  echo "en card-event"
  echo "pseudo card-event"
  if [ "$1" = iphone ]; then echo "ja ax5-card-day"; fi
  if [ "$1" = ipad13 ]; then
    echo "ja j4-month"
    echo "ja dark-month"
    echo "ja dark-week"
    echo "ja dark-card-day"
  fi
}

name() { echo "$2/$1-portrait-relief-$3.png"; }    # name <id> <lang> <place>

expected_names() {  # the 29 photos' names, one a line
  local ID L P
  for ID in ipad13 iphone; do
    plan "$ID" | while read -r L P; do name "$ID" "$L" "$P"; done
  done
}

lang_args() {  # ja as JA_ARGS; en as "Shots" launches it; pseudo as its pseudo photos
  case "$1" in
    ja) echo "${JA_ARGS:--AppleLanguages (ja) -AppleLocale ja_JP}" ;;
    en) echo "-AppleLanguages (en) -AppleLocale en_US --screenshot-holidays auto --screenshot-week-start auto" ;;
    pseudo) echo "-AppleLanguages (en) -NSDoubleLocalizedStrings YES" ;;
  esac
}

place_args() {  # place_args <lang> <place>: the launch's arguments after the bundle id (no spaces inside a value)
  local L="$1" P="${2#dark-}" A=""
  case "$P" in
    year) A="--screenshot-page year --screenshot-items month --screenshot-store-ink" ;;
    month | week | day) A="--screenshot-page $P --screenshot-items $P --screenshot-store-ink" ;;
    card-day | ax5-card-day) A="--screenshot-page month --screenshot-items day --screenshot-band-ink --screenshot-card day:$MONTH-07" ;;
    card-event) A="--screenshot-page week --screenshot-card event:demo-24" ;;
    card-year) A="--screenshot-page year --screenshot-items month --screenshot-store-ink --screenshot-card day:$MONTH-02:scroll" ;;
    band-week) A="--screenshot-page week --screenshot-band-ink" ;;
    band-day) A="--screenshot-page day --screenshot-empty" ;;
    j4-month) A="--screenshot-page month" ;;
  esac
  case "$2" in dark-card-day) A="$A:scroll" ;; esac
  case "$P" in ax5-*) A="$A -UIPreferredContentSizeCategoryName UICTContentSizeCategoryAccessibilityXXXL" ;; esac
  echo "--screenshot-mode --screenshot-month $MONTH $A --screenshot-relief on $(lang_args "$L")"
}

look() { case "$1" in dark-*) echo dark ;; *) echo light ;; esac; }    # look <place>: the simulator's appearance

if [ "${1:-}" = "--dry-run" ]; then
  N=0
  for ID in ipad13 iphone; do
    while read -r L P; do
      N=$((N + 1))
      printf '%2d  %-48s %-5s %s\n' "$N" "$(name "$ID" "$L" "$P")" "$(look "$P")" "$(place_args "$L" "$P")"
    done < <(plan "$ID")
  done
  echo "relief shots (dry run): $N photos, $(expected_names | sort -u | wc -l | tr -d ' ') names, $EXPECTED expected"
  exit 0
fi

mkdir -p "$OUT"
START_MARK="${RUNNER_TEMP:-$OUT}/relief-shots.start"
touch "$START_MARK" 2>/dev/null || true

shoot() {  # shoot <lang> <place>: one photo; a failure only loses this one file
  local L="$1" P="$2" FILE ARGS
  FILE="$(name "$ID" "$L" "$P")"
  ARGS="$(place_args "$L" "$P")"
  mkdir -p "$OUT/$L"
  if [ "$(look "$P")" != "$LOOK" ]; then
    LOOK="$(look "$P")"
    xcrun simctl ui "$UDID" appearance "$LOOK" || echo "::warning::$ID: the appearance was not set to $LOOK ($FILE)"
    sleep 5
  fi
  xcrun simctl terminate "$UDID" "$BUNDLE" 2>/dev/null || true
  sleep 1
  # $ARGS is split on purpose (no spaces in its values).
  if ! xcrun simctl launch "$UDID" "$BUNDLE" $ARGS; then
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
  [ ! -f "$OUT/$FILE" ] || ink_retake "$OUT/$FILE" "$FILE" "$WAIT" $ARGS
}

relief_device() {  # one device's turn (ID and UDID are the caller's), under dg_device; 93: this device is skipped
  local PLAN L P
  LOOK=light
  INK_STALE=0
  dg_udid "$UDID"
  xcrun simctl boot "$UDID" 2>/dev/null || true
  if ! xcrun simctl bootstatus "$UDID" -b > /dev/null; then echo "::warning::$ID did not boot: its relief shots are not taken."; return 93; fi
  bash tools/ci/sim-quiet.sh "$UDID" "$ID-relief" 120 || true    # N204
  xcrun simctl ui "$UDID" appearance light || true
  xcrun simctl status_bar "$UDID" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3 || true
  if ! xcrun simctl install "$UDID" "$APP"; then
    echo "::warning::install failed on $ID: its relief shots are not taken."
    dg_off "$UDID" "$ID"
    return 93
  fi
  xcrun simctl launch "$UDID" "$BUNDLE" --screenshot-mode --screenshot-month "$MONTH" --screenshot-page month --screenshot-relief on || true
  sleep 45
  # The plan is read into a list first: shoot runs simctl, which must not read the loop's input.
  PLAN="$(plan "$ID")"
  while read -r L P; do shoot "$L" "$P" < /dev/null; done <<EOF
$PLAN
EOF
  xcrun simctl terminate "$UDID" "$BUNDLE" 2>/dev/null || true
  xcrun simctl ui "$UDID" appearance light || true
  dg_off "$UDID" "$ID"
  return 0
}

APP="$(find build/DerivedData -name "TegakiCalendar.app" -path "*iphonesimulator*" -not -path "*/Index.noindex/*" 2>/dev/null | head -1)"
if [ -z "$APP" ]; then
  echo "::warning::TegakiCalendar.app not found under build/DerivedData; no relief shots (1.8)."
else
  INK_LOG="$OUT/ink.txt"
  . "${GITHUB_WORKSPACE:-.}/tools/shots/ink_retake.sh"
  ink_build
  [ -z "$INK_BUILD" ] || wait "$INK_BUILD" || true    # before the turns: a turn is a subshell and cannot wait for it (N260)
  . tools/ci/device-guard.sh
  dg_setup "$OUT" "$OUT"
  DG_KEEP="INK_SPENT"
  for SPEC in "ipad13|${IPAD13_UDID:-}" "iphone|${IPHONE_UDID:-}"; do
    ID="${SPEC%%|*}"; UDID="${SPEC#*|}"
    if [ -z "$UDID" ]; then echo "::warning::no $ID simulator: its relief shots are not taken."; continue; fi
    dg_device "$ID" "$FIRST" "$AGAIN" - relief_device || true
  done
fi

if [ -d "$HOME/Library/Logs/DiagnosticReports" ]; then
  mkdir -p "$OUT/crash"
  find "$HOME/Library/Logs/DiagnosticReports" -name 'TegakiCalendar*' -newer "$START_MARK" -exec cp {} "$OUT/crash/" \; 2>/dev/null || true
  rmdir "$OUT/crash" 2>/dev/null || true
fi
CRASHES="$( { find "$OUT/crash" -type f 2>/dev/null || true; } | wc -l | tr -d ' ')"
[ "${CRASHES:-0}" = 0 ] || echo "::warning::$CRASHES crash reports of the app during the relief shots (shots/relief/crash in the artifact relief-screenshots)."

LINES="$(
  expected_names | while IFS= read -r NAME; do
    if [ -s "$OUT/$NAME" ]; then echo "$NAME ok"; else echo "$NAME missing"; fi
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
  echo "relief-shots: ${PHOTOS:-0} of $EXPECTED photos"
} > "$OUT/photos.txt" || echo "::warning::shots/relief/photos.txt could not be written"
find "$OUT" -name '*.png' | sort
echo "relief shots: ${PHOTOS:-0} of $EXPECTED, missing ${MISSING:-0}, not expected ${OTHER:-0}"
[ "${PHOTOS:-0}" = "$EXPECTED" ] && [ "${OTHER:-0}" = 0 ] \
  || echo "::warning::${PHOTOS:-0} of $EXPECTED relief shots, ${MISSING:-0} missing, ${OTHER:-0} not expected (docs/R1_8_CONTRACT.md §6.5; shots/relief/photos.txt)."
INK_LINES="$( { cat "$OUT/ink.txt" 2>/dev/null || true; } | wc -l | tr -d ' ')"
{
  echo "### Relief shots (1.8)"
  echo ""
  echo "- photos: ${PHOTOS:-0} of $EXPECTED (ja x ipad13 and iphone x year, month, week, day, three cards and two all-day rows; ja x ipad13 x dark month, dark week, dark card and J-4's month; en x 2 x month and event card; pseudo x 2 x event card; ja x iphone x AX5 card); missing ${MISSING:-0}, not expected ${OTHER:-0}"
  echo "- handwriting: ${INK_LINES:-0} lines in shots/relief/ink.txt; devices cut by the guard: $( { grep -c ' cut: ' "$OUT/device-guard.txt" 2>/dev/null || true; } | tr -d ' ' | sed 's/^$/0/')"
  echo "- crash reports of the app: ${CRASHES:-0}"
  echo "- **To look at by eye** (§6.5's table, each photo good or not good): the slabs' edges and shadows inside their cells; the ink on its slab; the events' text against their faces, past ones sunk; the now line above the slabs; Sunday, holiday and Saturday colours; no card cut, no words cut or overlapping (en, pseudo, AX5); in the dark the paper and the card stay light; empty days flat; photos, PDFs and labels as in 1.7 (artifact relief-screenshots)."
} >> "$SUMMARY" 2>/dev/null || true
exit 0
