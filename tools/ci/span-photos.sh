# The turned photos' watcher and the old versions' margins taken once more, for the two span jobs of
# .github/workflows/build.yml: span-shots-app ("Shots on four devices (SpanShotsUITests)" and its Summary) and
# span-shots-my ("The joined months' photos on four devices (SpanMonthYearShotsUITests)"). 1.5 (docs/R1_5.md; contract
# §8.1; the lead's decisions L11–L16 and L19–L20 of 12/5): GitHub refuses a workflow file over 500 KB (run 47426069558
# never started, its build.yml 512,013 bytes), so this bash is here, not in the steps' run blocks, the same lines as
# r15-w-span 208779e had there (one watcher for both jobs, as their two copies were the same).
#
# Sourced by those steps (`. tools/ci/span-photos.sh`, from the checkout's root): it only defines MARGIN_INFRA and the
# functions below, so running it does nothing, and its mode does not matter. Bash 3.2 (macOS's /bin/bash), under the
# steps' shell (bash -e) and their `set -uo pipefail`: each function ends with status 0 unless it says otherwise. The
# functions read the step's variables (OUT, REQUESTS, ID, UDID, STATUS, SIMULATOR, the step's own watchdog) and set
# FAILED=1 for a failure of the step, as the lines did in the step.
#
# span-shots-app's own comment, as it stood above the job in build.yml until 1.5 (moved here unchanged by L20): its
# steps and limits are the job's in build.yml, and "the step's comment" on the re-take is span_margins_shape's below.
# Since 1.7 (N261) the job runs as two, and the iPad mini's photos are in span-shots-app-mini and palette-shots-mini.
#
# 1.3 (docs/M7C_CONTRACT.md §10.5 (2); the wave C plan §3.3, §7.6 with DECISIONS C3-m1, C3-m3, C3-m4 and C3-M4; docs/M7C.md,
# wave C1's lead decisions and the plan of wave C2): the joined pages photographed from the NORMAL app (the prototype's job,
# span-shots (1.3 prototype), went with S6; tag r13-proto-1). The Debug app and its two test bundles are built for testing once
# (build/SpanAppData); then, one device at a time (the owner's iPad Air 11-inch, the iPad mini, the iPad Pro 13-inch and the
# iPhone 17, which stays booted for the steps after it), SpanShotsUITests (Tests/TegakiCalendarUITests/SpanShotsUITests.swift)
# takes:
#   - the bands: week and day, the focus page's left boundary in the middle (`--screenshot-offset-x -0.5`, the crossing demo
#     there) and the overview, portrait on every device and landscape on the iPhone (C3-m1: no iPad landscape band), and
#     the week starting on Sunday on the iPad Air 11-inch (<device>-<orientation>-<week|day>-<boundary|overview>.png);
#   - the pairs before and after a shift (C3-M4; the iPad Air 11-inch and the iPhone, week and day, one launch each:
#     `--screenshot-span-shift`, "before" while span.state says hold=on and reads the same twice, `span.release` tapped,
#     "after" once shifts=1 has settled; <device>-portrait-shift-<kind>-before|after.png);
#   - the old versions' margins (C3-m4; wave D's text decision 11): `--screenshot-single-page` (one page holding the halves
#     of the strokes drawn across its left boundary, as 1.2.3 shows it) and its control (the same without it, 1.2.3's
#     demo), week and day, portrait and landscape on the three iPads, the iPhone's portrait day and landscape week and day
#     (<device>-<orientation>-margin-<kind>-single|control.png);
#   - the week memo below 24:00 (§5.2, §11.2; the week memo plan PLAN_W §7.3, outside J-4; the iPad Air 11-inch and the
#     iPhone, portrait, `--screenshot-week-memo --screenshot-offset 0,1500`): one page (the setting off) and the band with
#     the focus page's left boundary in the middle (<device>-portrait-week-memo-single|band.png). Each photo's paper must
#     be 7,920 lu tall (the probe's `ph`: the 24 hours and the memo's 6,000), and the gates step fails unless there are 4.
# XCUIScreenshot cuts a screen turned with XCUIDevice (blank-paper's landscape photos of run 43584152837: a third of the
# screen, sideways), so the test asks this job for those photos: it writes a request into $RUNNER_TEMP, and `watch_photos`
# answers with `simctl io screenshot`, stood up with `sips -r 270` as the first job's iPhone landscape photos are (1.4
# D0b: as there, only a PNG taller than wide; the iOS 27.2 simulator writes it in landscape already).
# The test's lines for the job are in shots/span-app/lines/<device>.txt (not read from xcodebuild's output, where an app's
# log line can cut one, as in the prototype's span-shots job, removed in S6). Then the neighbour ink's PDF (ScreenPathsSpanTests'
# testPDFDrawsNeighborInkWithoutPrefixedNamesInThePage writes it with TEST_RUNNER_TEGAKI_SPAN_SHOT_OUT; `sips` makes a
# PNG of it), and the gates: tools/shots/shift_pair.swift on each pair with the rows above the canvas left out (the status
# bar, the heading, the sticky heading and the all-day band, C3-m3 (b)), no pixel differing strongly, or else
# tools/shots/shift_subpixel.swift finds the strong pixels explained by a re-drawing less than a pixel away (a shift places
# the band again by a page width that is rarely a whole number of pixels; run 43596500507), at most 100 left, with a
# warning, or the job fails; and once more with only the status bar left out (a warning only: a version-paired viewport
# that slips is testViewportIsPairedWithTheWindowVersion's to find); tools/shots/span_margin.swift counts the pixels of the desk beside
# the page that are not the desk's colour (#ecebe6 ± 8; the canvas's rows, the bottom toolbar outside them), every control
# must count 0 or the job fails, and each single photo gives a line
# `span margin: <device> <kind> <orientation> left=<n> right=<n> cols=… frame=… side=left control=<l>,<r> photo=…` (the
# crossing demo overflows on the left only, ScreenshotModeSpanTests). Artifact "span-shots-app" (kept 7 days).
# On r13 and the integration branches r13-s5c* only (C3-m1): testLanguages on the iPhone 17, 10 languages × 6 photos
# (設定 › ページ, the guide's cards of the week and the day for one and two fingers, and N-8, whose 20 s toast the test
# waits for by its text in the string catalogue), with the app's `l10n: missing` keys; artifact
# "span-shots-app-languages" (kept 7 days, uploaded separately so a slow run that reaches the limit there keeps the
# first one). The job's summary has the margins, the pairs, the photos per language and the missing keys.
# Not on r13-quick and r13-q-* (§10.6); it runs on r13-w-*, r13-s5c*, r13 and everywhere else. No `needs`. The limits
# (estimates until the first runs measure them): XcodeGen and the build about 8 min, a device about 6–8 (its boot 1–3,
# the 60 s for the system banner, 13–16 launches of about 10 s), the PDF 2, the gates 3 (two swiftc), the languages about
# 12 (60 launches): about 50 of the 75 on r13, 38 elsewhere. Each step has its own limit. Measured (docs/M7C.md): the
# four devices took 30–42 min on r13-w-* but 48 and 51 min in runs with every job (r13 43655539165, r13-s5c3
# 43689057415, whose first attempt hit the old 50), so that step has 65 and the job 90. The week memo adds 2 launches
# on each of 2 devices (each waits at most 45 s for its path; SpanShotsUITests.weekMemo), about 2–4 min; the four
# devices took 44.8 min in r13-w-s5w-screen 44260458163 just before it. Its first runs are measured in docs/M7C.md; past
# 60 min the limit is looked at again.
# 1.4 D0b (docs/M7D_CONTRACT.md §3.3 9, §3.8; docs/M7D.md, D0b): the four devices' step 65 → 80 and the job 90 → 110.
# 1.3's step took 45.8 min (run 44474759145). In D0 (run 44632524223) the iPad Air 11-inch kept 1.3's pace (9:47 from
# choosing it to "Running tests", 9:21 in 1.3) until XCUITest's "Setting device orientation to Portrait" hung; the
# other jobs on xcode-27 took 1.11–1.19 times 1.3's (l10n-shots, ui-tests) and blank-paper about 1.5. At 1.2 the step
# is 55 min, and one watchdog stop with its one more run (the step below) adds about 25: 10 of silence, 1 to end
# xcodebuild, 5 to boot the device again, 1 for the banner, 8 for the four tests, so 80. The job: 80 + 1.3's other
# steps (20.1 min, the languages 15.5 of it) × 1.2 ≈ 104, so 110.
# 1.4.1 (docs/R1_4_1_CONTRACT.md §6.6, §7.4, §9.1 D1b, 0e-23, 0e-24): the same xcodebuild also runs PaletteShotsUITests on
# each device (it skips itself on the iPad Air 11-inch): 1.4.1's new photos outside J-4 — the 13-inch iPad's month and week
# with the open toolbar on the top, the left and the right, its month with the left hand and with a drag's look, its
# landscape month with the bar on the left; the iPad mini's portrait month on the left and its landscape week on the right
# (and scrolled); the iPhone 17's week with the left hand in portrait and landscape. The landscape ones through
# `watch_photos` (XCUIDevice's turn, `simctl io screenshot`; iPadOS ignores --screenshot-landscape). 14 launches of about
# 12 s, 3–4 min in all: the four devices' step 80 → 85 and the job 110 → 115. The photos go to shots/span-app/palette, the
# artifact palette-shots (left out of span-shots-app's, whose 64 photos do not change), and their `palette shot:` lines to
# shots/span-app/palette/lines-<id>.txt (not to lines/, which the gates read).
# 1.4.2 D1b (docs/R1_4_2_CONTRACT.md §3.9, §7.3, 0f-30): PaletteShotsUITests adds the pen colour panel's photos (9 launches) and,
# last on the 13-inch iPad and the iPhone 17, a second xcodebuild with the simulator in dark mode for the 2 dark photos (about
# 1.5 min each with its build of the runner): the four devices' step 85 → 90 and the job 115 → 120. Their lines go to the same
# lines-<id>.txt; the dark run's app output to <id>-dark-app-output.txt (not the gates' <id>-app-output.txt).
# 1.4.3 D1b (docs/R1_4_3.md, the second full run 46129477127; contract §12.1): the same code's photo step took 60.3 min
# (46119423355) and 82.6 (46129477127 attempt 2), and V's attempt 1 (45721608435) hit the 90-minute limit 30 s after the
# four devices' tests had passed (docs/R1_4_2.md:1083; about 92 needed). This job has no continue-on-error, so a cut fails
# the run: the four devices' step 90 → 100 and the job 120 → 135 (the rest of the job 19.2–24.8 min, so ≥ 10 under it).
# 1.5 (docs/R1_5.md, the full run 47354360173; contract §8.1, R1_5.md:1197; the lead's rule (c), "under 10 min left"):
# a device's margins are taken once more when a turned one fell back to XCUIScreenshot (the step's comment). In the 21
# finished attempts read (46192807241–47354360173) the step took 47.3–90.9 min (47023397157: 90.9) and the rest of the job
# up to 31.4 (47354360173, the language photos 24.2 of it). A re-take adds about 4 (xcodebuild's start and
# testOldVersionMargins, 127–183 s), 13–14 when its watchdog stops it: the step 100 → 110 (≥ 14 over 90.9 + 4, ≥ 6 with a
# stopped re-take) and the job 135 → 155 (≥ 10 after a step stopped at 110). A device's one more run (-again, 25–36 more)
# was not within 100 and is not within 110 either. 1.5 (the lead's decisions L11–L12 of 12/5, run 47354360173 attempt 2):
# the re-take also follows XCTest's query time-out in testOldVersionMargins (that attempt's step took 87.3 min; a re-take
# adds about 4–6), never after a device's one more run (one more xcodebuild on a device at most), so the limits stay.

# The photos of a turned screen (SpanShotsUITests.simulatorPhoto, SpanMonthYearShotsUITests.simulatorPhoto): a request
# <name>.request holds the file (under $OUT) and the turn; the answer <name>.request.done ("ok" or "failed") is written
# whole, then renamed.
# 1.5 (docs/R1_5.md, the full run 47354360173 attempt 1 and D1'' 47005343720; contract §8.1): `simctl io screenshot`
# twice did not return for 150–163 s; the frozen test stops waiting at 90 s (SpanShotsUITests.swift:430) and writes
# its own XCUIScreenshot, and the late simctl then wrote the next launch's white window over it (C3-m4, control
# 860264,860264). So simctl is called by its own path (`xcrun -f`: no xcrun between, a signal reaches simctl), into a
# part file outside $OUT with a name of its own ($RUNNER_TEMP/span-photo-parts/<tag>-<n>-<file>); after PHOTO_LIMIT s
# it is stopped (TERM, KILL 2 s later) and the answer is "failed"; the part is moved over $OUT/<file> only when it
# came, was stood up and is still within PHOTO_DEADLINE s of the request (the test waits 90). The watcher's TERM
# (run_shots' kill) stops a simctl in flight and removes its part. The answer's line gives the seconds.
# span-shots-my has the same guard (span-shots-app's C3-m4 of 47354360173; $RUNNER_TEMP/span-my-photo-parts; its test
# waits 90 too, SpanMonthYearShotsUITests.swift:516): a late simctl can no longer write over the test's own photo.
span_photo_setup() {  # span_photo_setup <parts folder>: SIMCTL, PARTS, PHOTO_LIMIT and PHOTO_DEADLINE for watch_photos
  SIMCTL="$(xcrun -f simctl 2>/dev/null || true)"
  if [ ! -x "$SIMCTL" ]; then echo "::error::xcrun -f simctl gave no simctl (\"$SIMCTL\"): no turned photos."; exit 1; fi
  PARTS="$1"
  mkdir -p "$PARTS"
  PHOTO_LIMIT=75
  PHOTO_DEADLINE=80
}
# One photo of watch_photos (its first, and the one after the island, N203): simctl into $PHOTO_PART (PHOTO_PID its
# process), stopped PHOTO_LIMIT s after the request (BEGAN), then stood up by <turn>. ANSWER ok, or failed with WHY.
span_photo_take() {  # span_photo_take <udid> <turn>
  ANSWER=failed
  WHY=""
  rm -f "$PHOTO_PART"
  "$SIMCTL" io "$1" screenshot "$PHOTO_PART" > /dev/null 2>&1 &
  PHOTO_PID=$!
  while kill -0 "$PHOTO_PID" 2>/dev/null && [ $(( $(date +%s) - BEGAN )) -lt "$PHOTO_LIMIT" ]; do sleep 0.2; done
  if kill -0 "$PHOTO_PID" 2>/dev/null; then
    kill -TERM "$PHOTO_PID" 2>/dev/null || true
    sleep 2
    kill -KILL "$PHOTO_PID" 2>/dev/null || true
    wait "$PHOTO_PID" 2>/dev/null || true
    WHY=" (simctl gave no photo in $PHOTO_LIMIT s: stopped)"
  elif wait "$PHOTO_PID" && [ -s "$PHOTO_PART" ]; then
    ANSWER=ok
    # 1.4 D0b (docs/M7D.md, D0b; the rule of docs/M7D_CONTRACT.md §3.5 (g)): the iOS 27.2 simulator writes a
    # turned screen's photo in landscape already (D0, run 44632524223: turned by the test's 270° the iPad Air
    # 11-inch's landscape margin photos came out 1640x2360, and span_margin cannot count them), so the photo
    # is turned only when the PNG is taller than wide (until iOS 26 it always was); a PNG whose size cannot be
    # read is a failed photo, as a failed turn was. The test's request (SpanShotsUITests.swift, frozen in
    # TESTS_1_3) still says 270.
    if [ -n "$2" ]; then
      TURN_SIZE="$(sips -g pixelWidth -g pixelHeight "$PHOTO_PART" 2>/dev/null | awk '/pixelWidth/ { w = $2 } /pixelHeight/ { h = $2 } END { print w + 0, h + 0 }' || true)"
      case "$TURN_SIZE" in
        ''|"0 "*|*" 0") ANSWER=failed; WHY=" (its size could not be read)" ;;
        *) if [ "${TURN_SIZE#* }" -gt "${TURN_SIZE% *}" ] && ! sips -r "$2" "$PHOTO_PART" > /dev/null 2>&1; then ANSWER=failed; WHY=" (not turned)"; fi ;;
      esac
    fi
  else
    WHY=" (simctl failed or wrote nothing)"
  fi
  return 0
}
# 1.5.1 V4''' (N203; tools/ci/island.sh says why and what): an iPhone's photo with SpringBoard's Dynamic Island in it is
# taken once more after ISLAND_WAIT s, by span_photo_take again, under the same PHOTO_LIMIT from the request: its
# failure (no photo, a size that cannot be read, a turn that fails) is answered "failed" as the first photo's would be;
# a photo that came is kept, island or not, and the gates read it as before. The first photo is kept as
# island/<file>.island-first.png; the line "island: <id> <file>: first=island retake=<island|clear|failed> after 3 s".
# When ISLAND_WAIT + 10 s or less of PHOTO_LIMIT are left, no photo is taken again and the first one stays
# (retake=failed). Only when ISLAND_CHECK is set (island_device, for an iPhone) and tools/ci/island.sh was sourced.
span_photo_island() {  # span_photo_island <udid> <turn>: after a first photo answered ok
  local RETAKE=failed W
  island_read "$PHOTO_PART"
  case "$ISLAND_RC" in
    0) return 0 ;;
    3) ;;
    *) island_note "$FILE" "not checked (island_check ended with $ISLAND_RC)"; return 0 ;;
  esac
  island_first "$PHOTO_PART" "$FILE"
  if [ $(( $(date +%s) - BEGAN + ISLAND_WAIT + 10 )) -ge "$PHOTO_LIMIT" ]; then
    WHY=" (island in the first photo; no time left to take it again: the first is kept)"
  else
    sleep "$ISLAND_WAIT"
    span_photo_take "$1" "$2"
    if [ "$ANSWER" = ok ]; then
      island_read "$PHOTO_PART"
      case "$ISLAND_RC" in
        0) RETAKE=clear ;;
        3) RETAKE=island ;;
      esac
      WHY=" (island in the first photo; taken again after $ISLAND_WAIT s: retake=$RETAKE)"
    else
      W="${WHY# (}"
      WHY=" (island in the first photo; taken again after $ISLAND_WAIT s: ${W%)})"
    fi
  fi
  island_event "$FILE" "$RETAKE"
  return 0
}
watch_photos() {  # watch_photos <udid> <tag>: answers the requests until it is stopped
  local REQ FILE TURN ANSWER WHY BEGAN TURN_SIZE N=0
  PHOTO_PID=""
  PHOTO_PART=""
  trap 'if [ -n "$PHOTO_PID" ]; then kill -TERM "$PHOTO_PID" 2>/dev/null || true; sleep 2; kill -KILL "$PHOTO_PID" 2>/dev/null || true; wait "$PHOTO_PID" 2>/dev/null || true; fi; if [ -n "$PHOTO_PART" ]; then rm -f "$PHOTO_PART"; fi; exit 0' TERM
  while :; do
    for REQ in "$REQUESTS"/*.request; do
      [ -f "$REQ" ] || continue
      BEGAN="$(date +%s)"
      FILE="$(sed -n 1p "$REQ" 2>/dev/null || true)"
      TURN="$(sed -n 2p "$REQ" 2>/dev/null || true)"
      rm -f "$REQ"
      ANSWER=failed
      WHY=""
      N=$((N + 1))
      if [ -n "$FILE" ] && mkdir -p "$(dirname "$OUT/$FILE")"; then
        PHOTO_PART="$PARTS/${2:-run}-$N-${FILE##*/}"
        span_photo_take "$1" "$TURN"
        # N203
        if [ "$ANSWER" = ok ] && [ -n "${ISLAND_CHECK:-}" ] && [ -x "$ISLAND_CHECK" ] && declare -F island_event > /dev/null 2>&1; then
          span_photo_island "$1" "$TURN" || true
        fi
        if [ "$ANSWER" = ok ] && [ $(( $(date +%s) - BEGAN )) -gt "$PHOTO_DEADLINE" ]; then ANSWER=failed; WHY=" (ready after $PHOTO_DEADLINE s: left out)"; fi
        if [ "$ANSWER" = ok ] && ! mv -f "$PHOTO_PART" "$OUT/$FILE"; then ANSWER=failed; WHY=" (not moved into place)"; fi
        PHOTO_PID=""
        rm -f "$PHOTO_PART"
        PHOTO_PART=""
      fi
      echo "the photo $FILE for the test: $ANSWER$WHY, $(( $(date +%s) - BEGAN )) s"
      echo "$ANSWER" > "$REQ.done.part"
      mv "$REQ.done.part" "$REQ.done"
    done
    sleep 0.3
  done
}
# 1.5: a part left in $PARTS is a simctl photo that came after the watcher had let it go (stopped at PHOTO_LIMIT, or by
# the watcher's TERM): it never reached $OUT. Listed with a warning at the end of the step (the re-take's reason, or a
# simctl that escaped its stop).
span_late_parts() {  # span_late_parts <the job's photo folder, e.g. shots/span-app>
  LATE_PARTS="$({ find "$PARTS" -type f 2>/dev/null || true; } | wc -l | tr -d ' ')"
  if [ "$LATE_PARTS" != 0 ]; then echo "::warning::$LATE_PARTS simctl photos came after their watcher let them go (in \$RUNNER_TEMP/${PARTS##*/}, never in $1):"; ls -la "$PARTS" || true; fi
}

# 1.5 (docs/R1_5.md, run 47354360173 attempt 2, job 145213818347; 1.4.4 V 46435922519 attempts 1 and 2; contract
# §8.1; the lead's decision L11 of 12/5): testOldVersionMargins on the iPad Air 11-inch failed with XCTest's own
# "Failed to get matching snapshot: Timed out while evaluating UI query." (SpanShotsUITests.swift:495; :494
# "snapshots" in 1.4.4), not on a value the test compared. The runner's side was slow: the Terminate before it took
# 15.5 s and the next launch's automation session 15 s (about 1 and 0.5 otherwise; ipad11-tests.log:294-301), and in
# attempt 1 and D1'' the same launch's simctl photo did not return for 150–163 s; the app's main thread answered at
# once all 223 times. margins_infra_only <tests log> prints "SpanShotsUITests.swift:<n>[,<n>]" only when that
# time-out is the run's one failure: every " error: " line is it in testOldVersionMargins (at any line of
# SpanShotsUITests.swift; an XCTFail "failed - …" such as "the canvas never settled", an XCTAssert… "… failed",
# "Failed to terminate", "No matches found", "Lost connection", "not running" or a thrown error is not), the one
# "Test Case … failed" line and xcodebuild's "Failing tests:" list name testOldVersionMargins alone, the last count's
# failures are those lines and no count has an unexpected failure, and no simulator text (SIMULATOR: the device's
# run once more is theirs), runner restart or crash is in the log. Else nothing. Bash 3.2, safe under -e, -u and
# pipefail (no grep -q at the end of a pipe).
MARGIN_INFRA='Failed to get matching snapshots?: Timed out while evaluating UI query\.'
margins_infra_only() {
  local LOG="$1" ISSUES ALL OK CASES FAILING SUMMARY K U
  [ -s "$LOG" ] || return 0
  ISSUES="$({ grep -E ' error: ' "$LOG" || true; } | sed -E 's/[[:space:]]+$//')"
  [ -n "$ISSUES" ] || return 0
  ALL="$(printf '%s\n' "$ISSUES" | grep -c . || true)"
  OK="$(printf '%s\n' "$ISSUES" | { grep -cE "^/[^ ]+/Tests/TegakiCalendarUITests/SpanShotsUITests\.swift:[0-9]+: error: -\[TegakiCalendarUITests\.SpanShotsUITests testOldVersionMargins\] : ${MARGIN_INFRA}\$" || true; })"
  [ "$OK" = "$ALL" ] || return 0
  CASES="$({ grep -E "^Test Case '-\[[^]]+\]' failed \(" "$LOG" || true; } | sed -E "s/^Test Case '-\[([^]]+)\]'.*/\1/" | sort -u)"
  [ "$CASES" = "TegakiCalendarUITests.SpanShotsUITests testOldVersionMargins" ] || return 0
  FAILING="$(awk '/^Failing tests:/ { on = 1; next } on && /^[[:space:]]+[^[:space:]]/ { sub(/^[[:space:]]+/, ""); print; next } on { exit }' "$LOG")"
  [ "$FAILING" = "SpanShotsUITests.testOldVersionMargins()" ] || return 0
  SUMMARY="$({ grep -E '^[[:space:]]+Executed [0-9]+ tests?, with .*\([0-9]+ unexpected\)' "$LOG" || true; } | tail -n 1)"
  K="$(printf '%s' "$SUMMARY" | sed -nE 's/.* ([0-9]+) failures? \(([0-9]+) unexpected\).*/\1/p')"
  U="$(printf '%s' "$SUMMARY" | sed -nE 's/.* ([0-9]+) failures? \(([0-9]+) unexpected\).*/\2/p')"
  [ "$K" = "$OK" ] && [ "$U" = 0 ] || return 0
  [ -z "$({ grep -E '^[[:space:]]+Executed [0-9]+ tests?, with ' "$LOG" || true; } | { grep -vE '\(0 unexpected\)' || true; })" ] || return 0
  if grep -qE "${SIMULATOR:-kAXErrorIPC}|Restarting after unexpected exit|crashed|Test crashed with signal|Early unexpected exit" "$LOG"; then return 0; fi
  printf '%s\n' "$ISSUES" | sed -E 's/^.*\/(SpanShotsUITests\.swift:[0-9]+): .*/\1/' | sort -u | paste -sd , -
}

# 1.5 (the lead's decision L14 of 12/5): span-shots-app's run_shots takes every test of the device again (the same
# -only-testing list) and the tests append their lines, so before the device's run once more the first run's lines
# (lines/<id>.txt, palette/lines-<id>.txt) are set aside in lines-first/ (span-shots-my's way) and its photos
# (<id>-*.png, palette/<id>-*.png) in first/ as .first-png (no count reads them). The gates count the one more run alone
# (a first run cut by kAXErrorIPC in attempt 2's place would leave 5 margin lines, and 8 more make 35, not 30); one that
# stops early leaves them short.
span_again_set_aside() {  # span_again_set_aside: $ID's first run's lines and photos, before its run once more
  mkdir -p "$OUT/lines-first" "$OUT/first"
  if [ -f "$OUT/lines/$ID.txt" ] && ! mv -f "$OUT/lines/$ID.txt" "$OUT/lines-first/$ID.txt"; then echo "::error::$ID: lines/$ID.txt could not be set aside before the one more run."; FAILED=1; fi
  if [ -f "$OUT/palette/lines-$ID.txt" ]; then mv -f "$OUT/palette/lines-$ID.txt" "$OUT/lines-first/palette-$ID.txt" || true; fi
  for P in "$OUT/$ID"-*.png "$OUT/palette/$ID"-*.png; do
    [ -f "$P" ] || continue
    Q="$(basename "${P%.png}")"
    case "$P" in "$OUT/palette/"*) Q="palette-$Q" ;; esac
    mv -f "$P" "$OUT/first/$Q.first-png" || true
  done
}

# 1.5 (docs/R1_5.md, the full run 47354360173 attempts 1 and 2 and D1'' 47005343720; contract §8.1, R1_5.md:1197;
# the lead's decisions L11–L16 of 12/5): span-shots-app takes the device's margins once more (testOldVersionMargins
# alone, and the device is judged on that run) in two shapes. B: a run that passed with a turned margin photo the test
# took itself (photo=xcui: the job's simctl photo did not come in time; the portrait frame buffer cut sideways, never a
# count, SpanShotsUITests' class comment), which failed C3-m4 twice (D1'', attempt 1). C: xcodebuild's 65 whose one
# failure is XCTest's query time-out in testOldVersionMargins (margins_infra_only above; attempt 2). Both only when the
# device's run once more (SIMULATOR, watchdog) did not run, one more xcodebuild on a device at most (L12; a photo=xcui
# after the run once more fails the step), and with no new boot (L15). span_margins_shape, after the device's run (and
# its run once more), prints the run's failure or the shape's warning and leaves the shape in RETAKE_WHY ("" for none);
# span_margins_retake then takes the margins again. Before it every margin photo of the device goes to $OUT/retake/ as
# .first-png (no count reads them), and its "span margin shot:" lines and the test's own "span-shots UI:
# <id>-<orientation>-margin-…" lines out of lines/<id>.txt into retake/<id>-lines-first.txt (L13): after it only the
# re-take's photos and lines are there, and one that stops early leaves the count short. Any simctl screenshot still
# running on this device is stopped (KILL 2 s after TERM) and the requests are emptied; the photo watcher and the
# watchdog stand beside it (<id>-tests-retake.log, span-app-<id>-retake.xcresult, <id>-watchdog-retake.txt). The
# re-take's failure of any kind (its own time-out again too: no third run), its watchdog's stop or photo=xcui again
# fails the step.
# §8.1 (L16): each re-take is one occurrence of its shape (B the turned photo's stall, C3-m4; C the time-out at its
# SpanShotsUITests.swift line), with a warning and a line in retakes.txt (the summary counts both shapes,
# span_retakes_summary); the same C file:line or another B in a later r15 or main run is a real failure to look into,
# not taken in silently. This leaves contract §8.1's "a job with a photo missing: gh run rerun --job; .github is not
# changed" (R1_5_CONTRACT.md:1110) by the lead's decision: the same stall in ipad11's testOldVersionMargins three runs in
# a row in 1.5 (D1'', attempts 1 and 2) and twice in 1.4.4's V (46435922519), and the frozen test (TESTS_1_3) cannot
# change.
span_margins_shape() {  # span_margins_shape: after $ID's run (STATUS): its failure, or the re-take's shape in RETAKE_WHY
  QUERY_LINES=""
  if [ "$STATUS" = 65 ] && [ ! -s "$OUT/$ID-watchdog.txt" ] && [ ! -e "$OUT/$ID-tests-first.log" ]; then
    QUERY_LINES="$(margins_infra_only "$OUT/$ID-tests.log")"
  fi
  if [ "$STATUS" != 0 ] && [ -z "$QUERY_LINES" ]; then echo "::error::SpanShotsUITests on $ID ended with $STATUS (shots/span-app/$ID-tests.log)."; FAILED=1; fi
  RETAKE_FILES="$({ grep -E "^span margin shot: device=$ID .*orientation=landscape .* photo=xcui( |$)" "$OUT/lines/$ID.txt" 2>/dev/null || true; } | sed -E 's/.* file=([^ ]+).*/\1/' | tr '\n' ' ')"
  RETAKE_WHY=""
  if [ -n "$QUERY_LINES" ]; then
    RETAKE_WHY="shape C ($QUERY_LINES): testOldVersionMargins failed only with XCTest's own \"Timed out while evaluating UI query\" (xcodebuild $STATUS, no other test failed)"
    echo "::warning::SpanShotsUITests on $ID ended with $STATUS (shots/span-app/$ID-tests.log): $RETAKE_WHY; testOldVersionMargins runs once more on $ID, and the device is judged on it (§8.1: one occurrence of shape C at $QUERY_LINES; the same again in a later r15 or main run is a real failure)."
  elif [ "$STATUS" = 0 ] && [ -n "$RETAKE_FILES" ] && [ -e "$OUT/$ID-tests-first.log" ]; then
    echo "::error::$ID: turned margin photos the test took itself in the device's run once more (photo=xcui: ${RETAKE_FILES% }); not taken again (one more xcodebuild on a device at most)."; FAILED=1
  elif [ "$STATUS" = 0 ] && [ -n "$RETAKE_FILES" ]; then
    RETAKE_WHY="shape B (C3-m4, the turned photo's stall): turned margin photos the test took itself (photo=xcui: ${RETAKE_FILES% })"
    echo "::warning::$ID: $RETAKE_WHY; testOldVersionMargins runs once more on $ID (§8.1: one occurrence of shape B; another in a later r15 or main run is a real failure)."
  fi
}
span_margins_retake() {  # span_margins_retake: testOldVersionMargins once more on $ID when RETAKE_WHY has a shape
  if [ -n "$RETAKE_WHY" ]; then
    mkdir -p "$OUT/retake"
    grep -E "^span margin shot: device=$ID |^span-shots UI: $ID-[a-z]+-margin-" "$OUT/lines/$ID.txt" > "$OUT/retake/$ID-lines-first.txt" || true
    for P in "$OUT/$ID"-*-margin-*.png; do
      [ -f "$P" ] || continue
      mv -f "$P" "$OUT/retake/$(basename "${P%.png}").first-png" || true
    done
    if ! sed -i '' -E "/^span margin shot: device=$ID |^span-shots UI: $ID-[a-z]+-margin-/d" "$OUT/lines/$ID.txt"; then echo "::error::$ID: the margin lines could not be taken out of lines/$ID.txt before the re-take."; FAILED=1; fi
    LEFT="$({ pgrep -f "simctl io $UDID screenshot" || true; } | wc -l | tr -d ' ')"
    if [ "$LEFT" != 0 ]; then
      echo "::warning::$ID: $LEFT simctl screenshots still running on $ID before the re-take; stopped."
      pkill -TERM -f "simctl io $UDID screenshot" || true
      sleep 2
      pkill -KILL -f "simctl io $UDID screenshot" || true
    fi
    rm -f "$REQUESTS"/*.request "$REQUESTS"/*.request.done "$REQUESTS"/*.request.done.part
    watch_photos "$UDID" "$ID-retake" &
    RETAKE_WATCHER=$!
    RETAKE_STATUS=0
    TEST_RUNNER_TEGAKI_SPAN_SHOT_OUT="$OUT" TEST_RUNNER_TEGAKI_SPAN_SHOT_DEVICE="$ID" \
    TEST_RUNNER_TEGAKI_SPAN_SHOT_REQUESTS="$REQUESTS" xcodebuild \
      -project TegakiCalendar.xcodeproj \
      -scheme TegakiCalendar \
      -configuration Debug \
      -destination "platform=iOS Simulator,id=$UDID" \
      -derivedDataPath build/SpanAppData \
      -resultBundlePath "build/span-app-$ID-retake.xcresult" \
      -only-testing:TegakiCalendarUITests/SpanShotsUITests/testOldVersionMargins \
      test-without-building > "$OUT/$ID-tests-retake.log" 2>&1 &
    RETAKE_PID=$!
    watchdog "$RETAKE_PID" "$OUT/$ID-tests-retake.log" "$OUT/$ID-watchdog-retake.txt" &
    RETAKE_DOG=$!
    wait "$RETAKE_PID" || RETAKE_STATUS=$?
    kill "$RETAKE_DOG" "$RETAKE_WATCHER" 2>/dev/null || true
    wait "$RETAKE_DOG" 2>/dev/null || true
    wait "$RETAKE_WATCHER" 2>/dev/null || true
    if [ -s "$OUT/$ID-watchdog-retake.txt" ] && [ "$RETAKE_STATUS" = 0 ]; then RETAKE_STATUS=143; fi
    grep -E "Test Case .*(passed|failed|skipped)|error:|Executed " "$OUT/$ID-tests-retake.log" | tail -n 5 || true
    XCUI_AGAIN="$({ grep -E "^span margin shot: device=$ID .*orientation=landscape .* photo=xcui( |$)" "$OUT/lines/$ID.txt" 2>/dev/null || true; } | wc -l | tr -d ' ')"
    echo "$ID: $RETAKE_WHY: taken again, status $RETAKE_STATUS, photo=xcui again $XCUI_AGAIN" | tee -a "$OUT/retakes.txt"
    if [ -s "$OUT/$ID-watchdog-retake.txt" ]; then echo "::error::$ID: $(cat "$OUT/$ID-watchdog-retake.txt") (the margins' re-take)."; fi
    if [ "$RETAKE_STATUS" != 0 ]; then echo "::error::testOldVersionMargins taken again on $ID ended with $RETAKE_STATUS (shots/span-app/$ID-tests-retake.log)."; FAILED=1; fi
    if [ "$XCUI_AGAIN" != 0 ]; then echo "::error::$ID: $XCUI_AGAIN turned margin photos with photo=xcui in the re-take too (shots/span-app/lines/$ID.txt): the job's simctl photo did not come twice."; FAILED=1; fi
  fi
}
span_retakes_summary() {  # span_retakes_summary <the job's photo folder>: the Summary's lines of retakes.txt
  echo "Margins taken again (0 expected; §8.1: each is one occurrence of its shape, and the same shape again in a later r15 or main run is a real failure): $({ cat "$1/retakes.txt" 2>/dev/null || true; } | grep -c . || true) (shape B, a turned margin photo the test took itself, photo=xcui: $({ cat "$1/retakes.txt" 2>/dev/null || true; } | grep -c ': shape B ' || true); shape C, testOldVersionMargins' one failure XCTest's query time-out: $({ cat "$1/retakes.txt" 2>/dev/null || true; } | grep -c ': shape C ' || true))"
  if [ -s "$1/retakes.txt" ]; then sed 's/^/- /' "$1/retakes.txt"; fi
}
