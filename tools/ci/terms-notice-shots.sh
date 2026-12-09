#!/bin/bash
# 1.5.1 (docs/R1_5_1_CONTRACT.md §5.5, §5.6, §6.4, 0k-29; C): the 40 photos of the notice of the revised terms, for the
# lead's eyes (the row stays within three lines, the sheet's words and the date on the right of 設定 › 情報's row are not
# cut; de, fr and pt-BR are the widest; the job's pseudo/ is not among them, as 44 would change V's declaration, §5.6):
# l10n-shots' ten languages × 4 —
#
#   <language>/ipad13-portrait-month-notice.png       the 13-inch iPad's month page with the row (simctl, the way the step
#                                                     "Shots (13-inch iPad and iPhone 17)" takes its photos)
#   <language>/iphone-portrait-month-notice.png       the iPhone 17's month page with the row
#   <language>/iphone-portrait-sheet-notice.png       its sheet, opened by the row's 「内容を見る」
#   <language>/iphone-portrait-sheet-info-notice.png  設定 › 情報 with the row 「規約の改定のお知らせ」
#
# The iPhone's three are XCUI's (Tests/TegakiCalendarUITests/TermsNoticeShotsUITests.swift: it taps 「内容を見る」 and finds
# the words in the string catalogue), run as the step "Localized XCUI shots" runs LanguageUITests (the build of
# build/L10nUITestData, a watchdog, once more after a new boot on a simulator's failure). Every launch passes
# --screenshot-mode, --screenshot-notice and -termsNotice20270215Seen NO (that pair first: see the test's note). The photos
# are outside J-4 and outside shots/l10n, whose 80 photos the step "The words the app did not find" counts.
#
# Usage (build.yml's l10n-shots, the step "Terms notice shots (1.5.1)", after "Upload the shots"):
#   tools/ci/terms-notice-shots.sh <out folder>
# with IPAD_UDID and IPHONE_UDID (the step "Required simulators (1.4)"'s ipad13 and iphone), UI_BUILD (the outcome of the
# step "Build the UI tests for the iPhone 17 (1.4.2)") and the app of the step "Build for the iOS Simulator" in
# build/DerivedData. Prints "terms notice shots: <n> photos (40 expected)" and a section of the job's summary; exits 1 when
# n is not 40, else with the XCUI test's status (a check of TermsNoticeShotsUITests failed). The folder also gets the
# XCUI log (xcui-log.txt, and xcui-log-again.txt after a new boot) and the watchdog's line when it stopped a run.
# About 20-25 min (the XCUI test's 20 launches at 34-46 s, the iPad 4-5, the iPhone's boot and xcodebuild's start 2-4);
# the step allows 60 for the one more run after a new boot (docs/ci/BUILD_YML_NOTES.md N185).
set -uo pipefail

mkdir -p "${1:-shots/terms-notice}"
OUT="$(cd "${1:-shots/terms-notice}" && pwd)"
BUNDLE="com.syfan0.tegakicalendar"
EXPECTED=40
# language|region: the step "Shots"' LANGS with ja|ja_JP first (LanguageUITests' shotLanguages); the test gets this list.
LANGS="ja|ja_JP en|en_US zh-Hans|zh_CN zh-Hant|zh_TW ko|ko_KR fr|fr_FR de|de_DE it|it_IT es|es_MX pt-BR|pt_BR"
NAMES="ipad13-portrait-month-notice.png iphone-portrait-month-notice.png iphone-portrait-sheet-notice.png iphone-portrait-sheet-info-notice.png"
NOTICE=(-termsNotice20270215Seen NO --screenshot-mode --screenshot-month 2026-10 --screenshot-notice)
# The simulator's failures of the step "Localized XCUI shots": the test once more after a new boot; any other failure stands.
SIMULATOR='Timed out while acquiring background assertion|Failed to get background assertion|Timed out while launching|Failed to launch app|Lost connection to the test manager|Test runner never began executing|kAXErrorIPC|Failed to get list of active applications|Timed out while evaluating UI query|Failed to terminate'
# xcodebuild is stopped when its log has not grown for STALL s (every launch of the test writes lines within seconds).
STALL=300
STATUS=0

lang_args() {  # the launch arguments of a language (the step "Shots"' lang_args): it, its region, its holidays and week start
  local P
  for P in $LANGS; do
    if [ "${P%%|*}" = "$1" ]; then
      echo "-AppleLanguages ($1) -AppleLocale ${P##*|} --screenshot-holidays auto --screenshot-week-start auto"
    fi
  done
}

ready() {  # ready <id> <udid>: booted, light, 9:41; 1 when it did not boot
  xcrun simctl boot "$2" 2>/dev/null || true
  if ! xcrun simctl bootstatus "$2" -b > /dev/null; then
    echo "::warning::$1 ($2) did not boot: no photo of the notice on it (1.5.1)."
    return 1
  fi
  xcrun simctl ui "$2" appearance light || true
  xcrun simctl status_bar "$2" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3 || true
}

shoot() {  # shoot <udid> <file under $OUT> <launch arguments…>: one photo by simctl; a failure only loses this file
  local UDID="$1" FILE="$2"
  shift 2
  mkdir -p "$(dirname "$OUT/$FILE")"
  xcrun simctl terminate "$UDID" "$BUNDLE" 2>/dev/null || true
  sleep 1
  xcrun simctl launch "$UDID" "$BUNDLE" "${NOTICE[@]}" --screenshot-page month "$@" > /dev/null || { echo "::warning::launch failed ($FILE)"; return 0; }
  sleep 9
  # Without -q (the step "Shots"' note): grep reads the whole list, so simctl never gets SIGPIPE.
  xcrun simctl spawn "$UDID" launchctl list 2>/dev/null | grep tegakicalendar > /dev/null || echo "::warning::The app is not running after 9 s ($FILE)"
  xcrun simctl io "$UDID" screenshot "$OUT/$FILE" > /dev/null 2>&1 || echo "::warning::screenshot failed ($FILE)"
  echo "simctl: $FILE"
}

watchdog() {  # watchdog <pid> <log> <file>: ends <pid> when <log> has not grown for $STALL s, writing <file>
  local SIZE SEEN=-1 QUIET=0
  while kill -0 "$1" 2>/dev/null; do
    sleep 15
    SIZE="$(wc -c < "$2" 2>/dev/null | tr -d ' ' || echo 0)"
    if [ "$SIZE" != "$SEEN" ]; then SEEN="$SIZE"; QUIET=0; continue; fi
    QUIET=$(( QUIET + 15 ))
    if [ "$QUIET" -ge "$STALL" ]; then
      echo "watchdog: no output for $QUIET s after \"$(grep -E '^ +t = ' "$2" | tail -n 1 | sed -E 's/^ +//')\"" > "$3"
      kill -TERM "$1" 2>/dev/null || true
      sleep 60
      kill -KILL "$1" 2>/dev/null || true
      return 0
    fi
  done
}

run_xcui() {  # run_xcui <log> <watchdog file>: TermsNoticeShotsUITests on the iPhone, the watchdog beside it; STATUS
  local TESTS DOG
  STATUS=0
  TEST_RUNNER_TEGAKI_NOTICE_SHOT_OUT="$OUT" \
  TEST_RUNNER_TEGAKI_NOTICE_SHOT_STRINGS="$PWD/Sources/TegakiCalendar/Resources/Localizable.xcstrings" \
  TEST_RUNNER_TEGAKI_NOTICE_SHOT_LANGS="$LANGS" xcodebuild \
    -project TegakiCalendar.xcodeproj \
    -scheme TegakiCalendar \
    -configuration Debug \
    -destination "platform=iOS Simulator,id=$IPHONE_UDID" \
    -derivedDataPath build/L10nUITestData \
    -only-testing:TegakiCalendarUITests/TermsNoticeShotsUITests/testLocalizedShots \
    test-without-building > "$1" 2>&1 &
  TESTS=$!
  watchdog "$TESTS" "$1" "$2" &
  DOG=$!
  wait "$TESTS" || STATUS=$?
  kill "$DOG" 2>/dev/null || true
  wait "$DOG" 2>/dev/null || true
  # A run the watchdog stopped is a failure even if xcodebuild ended with 0 on its TERM.
  if [ -s "$2" ] && [ "$STATUS" = 0 ]; then STATUS=143; fi
}

# The 13-inch iPad's rows (simctl).
APP="$(find build/DerivedData -name "TegakiCalendar.app" -path "*iphonesimulator*" -not -path "*/Index.noindex/*" 2>/dev/null | head -1)"
if [ -z "$APP" ]; then
  echo "::warning::TegakiCalendar.app not found under build/DerivedData: no photo of the 13-inch iPad's row (1.5.1)."
elif [ -z "${IPAD_UDID:-}" ]; then
  echo "::warning::No 13-inch iPad (IPAD_UDID is empty): no photo of its row (1.5.1)."
elif ready ipad13 "$IPAD_UDID"; then
  if xcrun simctl install "$IPAD_UDID" "$APP"; then
    # $(lang_args …) is split on purpose (the values have no spaces), as in the step "Shots".
    xcrun simctl launch "$IPAD_UDID" "$BUNDLE" "${NOTICE[@]}" --screenshot-page month $(lang_args ja) > /dev/null || true
    sleep 60
    for P in $LANGS; do
      shoot "$IPAD_UDID" "${P%%|*}/ipad13-portrait-month-notice.png" $(lang_args "${P%%|*}")
    done
    xcrun simctl terminate "$IPAD_UDID" "$BUNDLE" 2>/dev/null || true
  else
    echo "::warning::install failed on the 13-inch iPad: no photo of its row (1.5.1)."
  fi
  xcrun simctl shutdown "$IPAD_UDID" || true
fi

# The iPhone's rows, sheets and 設定 › 情報 (XCUI).
if [ "${UI_BUILD:-}" != "success" ]; then
  echo "::warning::The UI tests for the iPhone 17 were not built (${UI_BUILD:-no outcome}): no XCUI photo of the notice (1.5.1)."
elif [ -z "${IPHONE_UDID:-}" ]; then
  echo "::warning::No iPhone 17 (IPHONE_UDID is empty): no XCUI photo of the notice (1.5.1)."
elif ready iphone "$IPHONE_UDID"; then
  sleep 30
  XLOG="$OUT/xcui-log.txt"
  rm -f "$OUT/xcui-watchdog.txt" "$OUT/xcui-watchdog-again.txt" "$OUT/xcui-log-again.txt"
  run_xcui "$XLOG" "$OUT/xcui-watchdog.txt"
  grep -E 'notice shots UI:|Test Case .*(passed|failed|skipped)' "$XLOG" || true
  if [ "$STATUS" != 0 ] && { [ -s "$OUT/xcui-watchdog.txt" ] || grep -qE "$SIMULATOR" "$XLOG"; }; then
    WHY="$(cat "$OUT/xcui-watchdog.txt" 2>/dev/null || grep -oE "$SIMULATOR" "$XLOG" | head -n 1)"
    tail -n 60 "$XLOG" || true
    echo "::warning::TermsNoticeShotsUITests: $WHY (status $STATUS); the iPhone's photos are taken once more after a new boot (1.5.1; the first run's log is xcui-log.txt)."
    xcrun simctl shutdown "$IPHONE_UDID" || true
    if ready iphone "$IPHONE_UDID"; then
      sleep 30
      XLOG="$OUT/xcui-log-again.txt"
      run_xcui "$XLOG" "$OUT/xcui-watchdog-again.txt"
      grep -E 'notice shots UI:|Test Case .*(passed|failed|skipped)' "$XLOG" || true
      if [ -s "$OUT/xcui-watchdog-again.txt" ]; then echo "::warning::$(cat "$OUT/xcui-watchdog-again.txt") (the one more run)."; fi
    fi
  fi
  if [ "$STATUS" != 0 ]; then
    tail -n 60 "$XLOG" || true
    echo "::warning::TermsNoticeShotsUITests ended with xcodebuild's status $STATUS: see ${XLOG##*/} in the artifact terms-notice-shots."
  fi
  xcrun simctl shutdown "$IPHONE_UDID" || true
fi

# The count: each of the 40 files there and not empty.
FOUND=0
MISSING=""
for P in $LANGS; do
  for N in $NAMES; do
    if [ -s "$OUT/${P%%|*}/$N" ]; then FOUND=$(( FOUND + 1 )); else MISSING="$MISSING ${P%%|*}/$N"; fi
  done
done
echo "terms notice shots: $FOUND photos ($EXPECTED expected)"
{
  echo "### Terms notice shots (1.5.1)"
  echo ""
  echo "- photos: $FOUND ($EXPECTED expected: 10 languages × the 13-inch iPad's row, the iPhone's row, its sheet and 設定 › 情報's row)"
  if [ -n "$MISSING" ]; then echo "- missing:$MISSING"; fi
  echo "- TermsNoticeShotsUITests (the iPhone's 30): xcodebuild's status $STATUS (0 expected)"
} >> "${GITHUB_STEP_SUMMARY:-/dev/null}"
if [ "$FOUND" != "$EXPECTED" ]; then
  echo "::warning::$FOUND photos of the notice of the revised terms, $EXPECTED expected (1.5.1, 0k-29); missing:$MISSING"
  exit 1
fi
exit "$STATUS"
