#!/bin/bash
# The app's writes of repeating events against the calendar store of an iOS below 27 (docs/ci/BUILD_YML_NOTES.md N269;
# docs/R1_7_CONTRACT.md §12.1 52). The unit tests run on iOS 27.2 alone and with a fake store; what the app reads before it
# commits (EventDayTurn, EventCalendarMove) was measured on iOS 27.2 and 27.3 only, and the app runs from iOS 17 on.
# Builds a small app with swiftc and the job's Xcode: tools/ci/old-ios-events/main.swift, the files of the app named in FILES
# (this checkout's bytes) and the Kit's DayKit, Holidays, Layout. The whole app is not built: it needs the SDK of iOS 27
# (UIHingeInteraction, photosPickerMetadataOptions). Runs it with calendar access in three time zones.
# Usage: bash tools/ci/old-ios-events.sh [<udid>]   (default: the newest iPad Pro 13-inch (M5) on an iOS from 17 to 26)
# Compared with tools/ci/old-ios-events/ios27.txt, the same list from iOS 27.2 and 27.3: 0 the same, 1 another or not run.
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1
OUT="${RUNNER_TEMP:-${TMPDIR:-/tmp}}/old-ios-events"; APP="$OUT/OldEvents.app"; BID="ci.old-ios-events"; HERE="tools/ci/old-ios-events"
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"
FILES="Calendar/EventKitService Calendar/EventDayTurn Calendar/EventCalendarMove Calendar/EventDraft Calendar/EventRepeat Calendar/EventRepeatLog Calendar/EventMoveRules Calendar/EventCardFacts Calendar/EventCardKeys Views/EventEditorForm Support/L10n"
mkdir -p "$APP"
fail() { echo "::warning::Repeating events on an older iOS: $1 (docs/ci/BUILD_YML_NOTES.md N269)"; echo "- Repeating events on an older iOS: $1" >> "$SUMMARY"; exit 1; }
within() { perl -e 'alarm shift; exec @ARGV' "$@"; }  # within <seconds> <command...>

SDK="$(xcrun --sdk iphonesimulator --show-sdk-path)" || fail "no simulator SDK"
swift_() { xcrun swiftc -sdk "$SDK" -target arm64-apple-ios17.0-simulator -swift-version 5 -Onone -I "$OUT" -L "$OUT" "$@"; }
for M in DayKit Holidays Layout; do
  swift_ -wmo -emit-library -static -parse-as-library -module-name "$M" -emit-module -emit-module-path "$OUT/$M.swiftmodule" \
    -o "$OUT/lib$M.a" $(find "TegakiKit/Sources/$M" -name '*.swift') > "$OUT/build.log" 2>&1 || { grep error: "$OUT/build.log" | head; fail "TegakiKit's $M did not build"; }
done
# What those files need of the rest of the app: one struct as it stands, three names of the log (off here), and (1.8) the toast's
# times and the stop of a card's reading.
part() { awk -v start="$1" 'index($0, start) == 1 { p = 1 } p { print } p && /^}/ { exit }' "Sources/TegakiCalendar/$2.swift"; }  # part <first words> <file>
{ echo "import Foundation"; part "struct EventDetail" Calendar/EventStoreModel; part "final class CardReadStop" Views/Card/CardOtherPages
  echo "enum EventWrites { enum Sheet: Equatable { case create, edit, delete } }"
  echo "enum EventFetchPacer { static let isLive = false }"
  echo "enum SyncTimeLog { static let isEnabled = false; static func noteEvent(_ line: String) {} }"
  echo "enum ToastView { static let duration: Double = 3; static let errorDuration: Double = 6 }"; } > "$OUT/Rest.swift"
SOURCES=(); for F in $FILES; do SOURCES+=("Sources/TegakiCalendar/$F.swift"); done
swift_ -D DEBUG -module-name OldEvents -lLayout -lHolidays -lDayKit -o "$APP/OldEvents" "$HERE/main.swift" "$OUT/Rest.swift" "${SOURCES[@]}" > "$OUT/build.log" 2>&1 \
  || { grep error: "$OUT/build.log" | head; fail "the app of the scenes did not build (a new file for FILES?)"; }
cat > "$APP/Info.plist" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>$BID</string><key>CFBundleExecutable</key><string>OldEvents</string>
<key>CFBundleName</key><string>OldEvents</string><key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>1</string><key>CFBundleShortVersionString</key><string>1.0</string>
<key>MinimumOSVersion</key><string>17.0</string><key>UIDeviceFamily</key><array><integer>1</integer><integer>2</integer></array>
<key>UILaunchScreen</key><dict/>
<key>UIApplicationSceneManifest</key><dict><key>UIApplicationSupportsMultipleScenes</key><false/></dict>
<key>NSCalendarsFullAccessUsageDescription</key><string>Test calendars only</string>
</dict></plist>
PL
codesign -s - --force "$APP" > /dev/null 2>&1 || fail "codesign"
echo "built in $SECONDS s ($(xcodebuild -version | tr '\n' ' '))"
[ "${1:-}" = build ] && exit 0

read -r DEV SYSTEM <<< "$(xcrun simctl list -j devices available | python3 -I -c '
import json, re, sys
want, found = sys.argv[1], []
for runtime, items in json.load(sys.stdin)["devices"].items():
    v = re.search(r"iOS-([0-9]+)-([0-9]+)", runtime)
    for d in items if v else []:
        major, minor = int(v[1]), int(v[2])
        if d["udid"] == want or (not want and 17 <= major < 27 and d["name"] == "iPad Pro 13-inch (M5)"):
            found.append((major, minor, d["udid"]))
print("%s iOS_%d.%d" % (max(found)[2], *max(found)[:2]) if found else "")' "${1:-}")"
[ -n "${DEV:-}" ] || fail "no such simulator"
within 420 xcrun simctl bootstatus "$DEV" -b > "$OUT/boot.log" 2>&1 || fail "the simulator did not start"
within 90 xcrun simctl install "$DEV" "$APP" || fail "simctl install"
within 60 xcrun simctl privacy "$DEV" grant calendar "$BID" || fail "simctl privacy"
: > "$OUT/list.txt"
for ZONE in Asia/Tokyo America/New_York Europe/London; do
  SIMCTL_CHILD_TZ="$ZONE" within 200 xcrun simctl launch --console-pty --terminate-running-process "$DEV" "$BID" > "$OUT/run.log" 2>&1 < /dev/null
  tr -d '\r' < "$OUT/run.log" | grep -E '^(EV|SUM|NO[A-Z]+)' | tee -a "$OUT/list.txt"
done
within 60 xcrun simctl uninstall "$DEV" "$BID" || true
echo "$SYSTEM: $(grep -c '^EV' "$OUT/list.txt") lines in $SECONDS s"
[ "$(grep -c '^SUM' "$OUT/list.txt")" = 3 ] || fail "$SYSTEM: not all three time zones ended"
[ -f "$HERE/ios27.txt" ] || fail "$SYSTEM: no list of iOS 27 to compare with ($HERE/ios27.txt)"
DIFF="$(diff <(grep '^EV' "$HERE/ios27.txt") <(grep '^EV' "$OUT/list.txt"))" && { echo "$SYSTEM: every line as on iOS 27" | tee -a "$SUMMARY"; exit 0; }
{ echo "### Repeating events: $SYSTEM (>) is not as iOS 27 (<)"; echo '```'; printf '%s\n' "$DIFF"; echo '```'; } | tee -a "$SUMMARY"
fail "$SYSTEM: $(printf '%s\n' "$DIFF" | grep -c '^>') lines are not as on iOS 27"
