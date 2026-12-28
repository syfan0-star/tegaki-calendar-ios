# The handwriting of the palette and span-my photos, checked on each device right after its photos and, when exactly
# one photo came out short, that photo taken once more on the same device (1.5.1 V4: docs/R1_5_1_CONTRACT.md 0k-52;
# docs/R1_5_1.md, the V4 declaration; docs/ci/BUILD_YML_NOTES.md N191-N199). In V3 (run 48689199149 attempt 1) the
# palette photo ipad13-portrait-month-top lacked its 3 strokes and the span-my photo ipad13-portrait-month-overview its
# yellow marker beyond one 512 lu PencilKit tile, while the canvas held every stroke (pk and ink of the probe); the same
# code drew both in V1 and V2. XCUITest photos cannot be taken again after their test, so the check runs inside the photo
# steps, before the device is shut down. GitHub refuses a workflow file over 500 KB, so this bash is here, not in build.yml.
#
# Sourced by build.yml's steps (`. tools/ci/ink-photos.sh`, from the checkout's root): it only defines the functions below,
# so sourcing it does nothing. Bash 3.2 (macOS's /bin/bash), under the steps' shell (bash -e) and their `set -uo pipefail`:
# every function ends with status 0, every command that can fail is guarded, and background jobs are waited for. Their own
# variables begin with INKP_ (tools/shots/ink_retake.sh has INK, INK_BUDGET, INK_SPENT); of the step's variables they write
# only FAILED (1 for a failure of the step). They read OUT, ID, UDID, REQUESTS, STATUS and RETAKE_WHY and use the step's
# watchdog and STALL and tools/ci/span-photos.sh's watch_photos (with SIMCTL, PARTS, PHOTO_LIMIT, PHOTO_DEADLINE).
#
#   inkp_setup <palette|my> <the step's limit, minutes>
#       at the step's head: the time it began, the retake budget (600 s for the whole step), and the background builds of
#       tools/shots/ink_check.swift and tools/shots/shift_pair.swift into $RUNNER_TEMP/inkp/bin-<palette|my>/.
#   inkp_palette    in span-shots-app's device loop, after the dark photos: $ID's photos in $OUT/palette (and the late
#                   photos in $OUT/palette/late).
#   inkp_my         in span-shots-my's device loop, after the lines are shown: $ID's photos in $OUT.
#   inkp_app        in span-shots-app's device loop, right before inkp_palette (the same step: inkp_setup palette): $ID's
#                   own span photos in $OUT (1.6.1, after the V stop of run 51001338929: docs/ci/BUILD_YML_NOTES.md N229).
#   inkp_summary <folder> <palette|span-my|span-app>
#       in the jobs' Summary steps (no inkp_setup there): the retakes' lines of <folder>/ink-retake.
#
# Each photo of the device is checked with ink_check against tools/shots/ink_ref_xcui_151.tsv (the key
# palette-shots/<file> or span-shots-my/<file>; exit 0 complete or no line, 1 short, 2 unreadable or another size), one
# line each in <folder>/ink-retake/ink-steps.txt. span-app (inkp_app, N229): tools/shots/ink_ref_xcui.tsv, the key
# span-shots-app/<file>, the folder shots/span-app (its ink-retake/ beside palette/'s own); a turned photo whose line
# says photo=xcui (the test's own unturned stand-in for the job's photo) is not read (one "skip" line); a shift pair's
# photo is never taken again (one taken alone would split its pair); the bands, the week memo and the margins are
# (testBands, testWeekMemo, testOldVersionMargins: the photo's test alone, its other photos checked, not used); its
# lines are the "span-shots UI: <name> " line without ";trace=…" (and the iPhone's "span cap:" lines without
# " waited=…s"), or the margin's "span margin shot:" line as it is; its own count for stop form B and its own 600 s;
# stop form A for ipad11-portrait-week-boundary (the photo that stopped 1.6.1's V); a used complete retake is told as a
# residual case read on take 1 (no "handwriting late": a retake is another launch). One handwriting retake on a device at
# most in that step: inkp_app runs first, and a device whose own photo was taken again has its palette photo not taken
# again (with -again and the margins' re-take: one more xcodebuild on a device at most). A short photo is taken again
# only when it is the device's one short photo; not when two or more are short (stop form C), its first line is missing,
# not once, or says ok=no (span-my: ok=no or same=no), the device already had one more xcodebuild (span-shots-app's
# -again or its margins' re-take; span-shots-my's -again), the device's last xcodebuild did not end with 0 (span-my,
# span-app), it is a photo of span-my's or span-app's shift
# pair, no test is known for it, 3 or more photos of the step were short at take 1 or as a retake photo not used (stop
# form B; this step of this job run alone: the whole run's count is the reader's, from the 3 jobs' Summaries of every
# attempt, N261), the budget or the step's time would be passed (counted from inkp_setup + the retake's hard limit > the
# limit - 10 min), or ink_check could not read it. The retake is one xcodebuild of the photo's launch
# alone (palette: TEGAKI_PALETTE_ONLY, light or dark; span-my: the photo's test alone) into $RUNNER_TEMP/inkp, with the
# photo watcher, the step's watchdog and a hard limit (TERM, KILL 30 s later). Its photo replaces the first take only
# when all hold: xcodebuild ended with 0 and was not stopped; the photo is there with the first take's size (sips); its
# lines are the first take's byte for byte (span-my: " attempt=<n>" and ";trace=" to the line's end left out);
# shift_pair finds no strong pixel outside ink_check's box of the short tiles widened by 48 px (iPads without the rows
# 20-47); and the retake is complete, or short by fewer pixels. The first take is then <folder>/ink-retake/<name>.first-png,
# every retake photo not used <folder>/ink-retake/<id>/<name>.retake-png, the retake's lines
# <folder>/ink-retake/<id>/lines-<id>.txt (palette) or <folder>/ink-retake/<id>/lines/<id>.txt (span-my), its log and the
# app's output beside them: nothing that the steps count (*.png directly in the folder, lines-<id>.txt, lines/<id>.txt,
# <id>-app-output.txt). One line per short photo in <folder>/ink-retake/ink-retakes.txt; a notice when the retake is used
# complete, a warning otherwise; the stop forms A-F of the V4 declaration as warnings. A photo that stays short never
# fails the job (as tools/shots/ink_retake.sh and xcui_ink.py); a named failure of a retake, and a retake that cannot be
# put in place (take 1 put back), do (palette; span-my's step is continue-on-error and says it with FAILED=1). The exit
# statuses of ink_check and shift_pair are read through files, not pipes, so they hold without pipefail too.

inkp_setup() {  # inkp_setup <palette|my> <the step's limit, minutes>
  INKP_KIND=""
  case "${1:-}" in
    palette) INKP_PREFIX="palette-shots/"; INKP_LABEL="palette" ;;
    my) INKP_PREFIX="span-shots-my/"; INKP_LABEL="span-my" ;;
    *) echo "::warning::inkp_setup: \"${1:-}\" is neither palette nor my: no photo's handwriting is checked in this step (tools/ci/ink-photos.sh)."; return 0 ;;
  esac
  case "${2:-}" in
    ''|*[!0-9]*) echo "::warning::inkp_setup: the step's limit \"${2:-}\" is not a number of minutes: no photo's handwriting is checked in this step (tools/ci/ink-photos.sh)."; return 0 ;;
  esac
  INKP_KIND="$1"
  INKP_LIMIT_MIN="$2"
  INKP_STEP_START="$(date +%s)"
  INKP_BUDGET=600
  INKP_SPENT=0
  INKP_SHORTS=0
  INKP_STOP_B=0
  INKP_RETAKE_DEV=""
  INKP_APP_SHORTS=0
  INKP_APP_STOP_B=0
  INKP_APP_SPENT=0
  INKP_XST=0
  INKP_XPID=""
  INKP_LPID=""
  INKP_DPID=""
  INKP_DIR=""
  INKP_REF="tools/shots/ink_ref_xcui_151.tsv"
  INKP_TMP="${RUNNER_TEMP:-${TMPDIR:-/tmp}}/inkp"
  INKP_BIN="$INKP_TMP/bin-$1/ink_check"
  INKP_PAIR="$INKP_TMP/bin-$1/shift_pair"
  INKP_INK_STATE=pending
  INKP_PAIR_STATE=pending
  mkdir -p "$INKP_TMP/bin-$1" || true
  rm -f "$INKP_BIN" "$INKP_BIN.status" "$INKP_PAIR" "$INKP_PAIR.status" || true
  # Their own stdin, stdout and stderr (the step's output is not held); the status file appears only when swiftc has ended.
  nohup /bin/sh -c 'swiftc -O "$1" -o "$2.part" > "$2.log" 2>&1 && mv -f "$2.part" "$2"; echo "$?" > "$2.status.part"; mv -f "$2.status.part" "$2.status"' \
    sh tools/shots/ink_check.swift "$INKP_BIN" < /dev/null > /dev/null 2>&1 &
  INKP_INK_PID=$!
  nohup /bin/sh -c 'swiftc -O "$1" -o "$2.part" > "$2.log" 2>&1 && mv -f "$2.part" "$2"; echo "$?" > "$2.status.part"; mv -f "$2.status.part" "$2.status"' \
    sh tools/shots/shift_pair.swift "$INKP_PAIR" < /dev/null > /dev/null 2>&1 &
  INKP_PAIR_PID=$!
  echo "the $INKP_LABEL photos' handwriting (tools/ci/ink-photos.sh): ink_check and shift_pair building in the background (pids $INKP_INK_PID, $INKP_PAIR_PID); the step's limit $INKP_LIMIT_MIN min, $INKP_BUDGET s for retakes."
}

inkp_ready() {  # inkp_ready: ink_check, waited for at most 300 s once a step (INKP_INK_STATE ready or off)
  local WAITED=0
  [ "${INKP_INK_STATE:-off}" = pending ] || return 0
  while [ ! -f "$INKP_BIN.status" ] && [ "$WAITED" -lt 300 ] && [ -n "$INKP_INK_PID" ] && kill -0 "$INKP_INK_PID" 2>/dev/null; do
    sleep 1
    WAITED=$((WAITED + 1))
  done
  if [ -f "$INKP_BIN.status" ] && [ -n "$INKP_INK_PID" ]; then wait "$INKP_INK_PID" 2>/dev/null || true; INKP_INK_PID=""; fi
  if [ "$(cat "$INKP_BIN.status" 2>/dev/null || true)" = 0 ] && [ -x "$INKP_BIN" ]; then
    INKP_INK_STATE=ready
    echo "tools/shots/ink_check.swift built in the background (waited ${WAITED} s here)."
  else
    INKP_INK_STATE=off
    echo "::warning::tools/shots/ink_check.swift did not build in the background (status \"$(cat "$INKP_BIN.status" 2>/dev/null || echo none)\" after ${WAITED} s): no $INKP_LABEL photo is checked for its handwriting or taken again in this step (the warning-only check after the step builds its own)."
    cat "$INKP_BIN.log" 2>/dev/null || true
  fi
}

inkp_pair_ready() {  # inkp_pair_ready [use]: reaps the build of shift_pair; with "use", waits for it (at most 120 s, once)
  local WAITED=0
  if [ -f "$INKP_PAIR.status" ] && [ -n "${INKP_PAIR_PID:-}" ]; then wait "$INKP_PAIR_PID" 2>/dev/null || true; INKP_PAIR_PID=""; fi
  if [ "${INKP_PAIR_STATE:-off}" != pending ] || [ "${1:-}" != use ]; then return 0; fi
  while [ ! -f "$INKP_PAIR.status" ] && [ "$WAITED" -lt 120 ] && [ -n "$INKP_PAIR_PID" ] && kill -0 "$INKP_PAIR_PID" 2>/dev/null; do
    sleep 1
    WAITED=$((WAITED + 1))
  done
  if [ -f "$INKP_PAIR.status" ] && [ -n "$INKP_PAIR_PID" ]; then wait "$INKP_PAIR_PID" 2>/dev/null || true; INKP_PAIR_PID=""; fi
  if [ "$(cat "$INKP_PAIR.status" 2>/dev/null || true)" = 0 ] && [ -x "$INKP_PAIR" ]; then
    INKP_PAIR_STATE=ready
  else
    INKP_PAIR_STATE=off
    echo "::warning::tools/shots/shift_pair.swift did not build in the background (after ${WAITED} s more): no retake can be used in this step."
    cat "$INKP_PAIR.log" 2>/dev/null || true
  fi
}

inkp_step() {  # inkp_step <words…>: one line in ink-steps.txt
  printf '%s\n' "$*" >> "$INKP_DIR/ink-steps.txt" 2>/dev/null || true
}

inkp_ink() {  # inkp_ink <photo> <key>: INKP_R (complete|short|none|unreadable), INKP_PX, INKP_TILES, INKP_BOX, INKP_LINE, INKP_TEXT
  # ink_check's own exit status, through a file and not a pipe (right without pipefail too); no output file: unreadable.
  local S=0 F="$INKP_TMP/ink-check-out.txt"
  INKP_R=unreadable
  INKP_PX=0
  INKP_TILES=0
  INKP_BOX=""
  rm -f "$F" || true
  "$INKP_BIN" "$1" "$INKP_REF" "$2" > "$F" 2>&1 || S=$?
  if [ ! -f "$F" ]; then S=2; fi
  INKP_LINE="$(tail -n 1 "$F" 2>/dev/null || true)"
  case "$S" in
    0) case "$INKP_LINE" in *"complete ("*) INKP_R=complete ;; *) INKP_R=none ;; esac ;;
    1)
      INKP_R=short
      INKP_PX="$(printf '%s\n' "$INKP_LINE" | sed -nE 's/.*\(([0-9]+) px short in [0-9]+ tiles.*/\1/p')"
      INKP_TILES="$(printf '%s\n' "$INKP_LINE" | sed -nE 's/.* px short in ([0-9]+) tiles.*/\1/p')"
      INKP_BOX="$(printf '%s\n' "$INKP_LINE" | sed -nE 's/.*px box ([0-9]+,[0-9]+-[0-9]+,[0-9]+)\).*/\1/p')"
      case "$INKP_PX" in ''|*[!0-9]*) INKP_PX=0 ;; esac
      case "$INKP_TILES" in ''|*[!0-9]*) INKP_TILES=0 ;; esac
      ;;
  esac
  case "$INKP_R" in
    complete) INKP_TEXT="complete" ;;
    short) INKP_TEXT="short $INKP_PX px in $INKP_TILES tiles, px box ${INKP_BOX:-?}" ;;
    none) INKP_TEXT="no reference" ;;
    *) INKP_TEXT="unreadable ($INKP_LINE)" ;;
  esac
}

inkp_lines() {  # inkp_lines <palette|my|app> <lines file> <id> <name>: the photo's lines (span-my: " attempt=<n>" and ";trace=…" out;
  # span-app: ";trace=…" and the cap's " waited=…s" out)
  if [ "$1" = palette ]; then
    LC_ALL=C awk -v p="palette shot: device=$3 name=$4 " 'index($0, p) == 1' "$2" 2>/dev/null || true
  elif [ "$1" = app ]; then
    LC_ALL=C awk -v a="span-shots UI: $4 " -v b="span cap: device=$3 kind=$4 " -v c="span margin shot: device=$3 " -v d=" file=$4.png " \
      'index($0, a) == 1 || index($0, b) == 1 || (index($0, c) == 1 && index($0, d) > 0)' "$2" 2>/dev/null \
      | LC_ALL=C sed -E 's/;trace=.*$//; s/ waited=[0-9.]+s//' || true
  else
    LC_ALL=C awk -v a="span-my shots: $4 " -v b="span cap: device=$3 kind=$4 " -v c="span-my paper: device=$3 orientation=" -v d=" kind=$4 " \
      'index($0, a) == 1 || index($0, b) == 1 || (index($0, c) == 1 && index($0, d) > 0)' "$2" 2>/dev/null \
      | LC_ALL=C sed -E 's/ attempt=[0-9]+//; s/;trace=.*$//' || true
  fi
}

inkp_launch() {  # inkp_launch <log> <text>: the app's launches in <log> before the first line holding <text>, or "?"
  LC_ALL=C awk -v t="$2" 'index($0, t) > 0 { print n + 0; found = 1; exit } /Launch com\.syfan0\.tegakicalendar$/ { n++ } END { if (!found) print "?" }' "$1" 2>/dev/null || echo "?"
}

inkp_size() {  # inkp_size <png>: "<width>x<height>" (sips), "0x0" when it cannot be read
  sips -g pixelWidth -g pixelHeight "$1" 2>/dev/null | awk '/pixelWidth/ { w = $2 } /pixelHeight/ { h = $2 } END { print w + 0 "x" h + 0 }' || true
}

inkp_count() {  # inkp_count <file> <text>: the lines of <file> holding <text> (0 without the file)
  local N=""
  N="$({ LC_ALL=C grep -cF -- "$2" "$1" 2>/dev/null || true; } | head -n 1)"
  echo "${N:-0}"
}

inkp_nlines() {  # inkp_nlines <file>: its lines (0 without it)
  if [ -f "$1" ]; then wc -l < "$1" | tr -d ' ' || echo 0; else echo 0; fi
}

inkp_light() {  # inkp_light <udid>: the simulator light again (the dark retake's trap and its end)
  xcrun simctl ui "$1" appearance light > /dev/null 2>&1 || true
}

inkp_limit() {  # inkp_limit <pid> <seconds> <file>, in the background: TERM <pid> after <seconds> (KILL 30 s later), writing <file>
  local S=""
  trap 'if [ -n "$S" ]; then kill "$S" 2>/dev/null || true; fi; exit 0' TERM
  sleep "$2" &
  S=$!
  wait "$S" 2>/dev/null || true
  S=""
  if kill -0 "$1" 2>/dev/null; then
    echo "the retake's hard limit: stopped after $2 s" > "$3"
    kill -TERM "$1" 2>/dev/null || true
    sleep 30 &
    S=$!
    wait "$S" 2>/dev/null || true
    S=""
    kill -KILL "$1" 2>/dev/null || true
  fi
  exit 0
}

inkp_wait() {  # inkp_wait <pid> <log> <watchdog file> <limit file> <hard s> [<watcher pid>]: waits for the retake; INKP_XST
  local DOGP="" LIMP="" ST=0
  INKP_XPID="$1"
  if declare -F watchdog > /dev/null 2>&1; then
    watchdog "$1" "$2" "$3" &
    DOGP=$!
    INKP_DPID="$DOGP"
  fi
  inkp_limit "$1" "$5" "$4" &
  LIMP=$!
  INKP_LPID="$LIMP"
  wait "$1" || ST=$?
  kill "$LIMP" 2>/dev/null || true
  wait "$LIMP" 2>/dev/null || true
  if [ -n "$DOGP" ]; then kill "$DOGP" 2>/dev/null || true; wait "$DOGP" 2>/dev/null || true; fi
  if [ -n "${6:-}" ]; then kill "$6" 2>/dev/null || true; wait "$6" 2>/dev/null || true; fi
  INKP_XPID=""
  INKP_LPID=""
  INKP_DPID=""
  if { [ -s "$3" ] || [ -s "$4" ]; } && [ "$ST" = 0 ]; then ST=143; fi
  INKP_XST="$ST"
}

inkp_stop_retake() {  # the dark retake's INT/TERM trap: its xcodebuild, hard limit and watchdog TERM (xcodebuild KILL 2 s later)
  local P=""
  for P in "${INKP_XPID:-}" "${INKP_LPID:-}" "${INKP_DPID:-}"; do
    if [ -n "$P" ]; then kill -TERM "$P" 2>/dev/null || true; fi
  done
  if [ -n "${INKP_XPID:-}" ] && kill -0 "$INKP_XPID" 2>/dev/null; then
    sleep 2
    kill -KILL "$INKP_XPID" 2>/dev/null || true
  fi
}

inkp_quiet() {  # inkp_quiet <retake requests folder>: stops $UDID's simctl screenshots still running, empties the requests
  local LEFT=""
  LEFT="$({ pgrep -f "simctl io $UDID screenshot" || true; } | wc -l | tr -d ' ')"
  if [ "${LEFT:-0}" != 0 ]; then
    echo "::warning::$ID: $LEFT simctl screenshots still running on $ID before the handwriting retake; stopped."
    pkill -TERM -f "simctl io $UDID screenshot" || true
    sleep 2
    pkill -KILL -f "simctl io $UDID screenshot" || true
  fi
  rm -f "${REQUESTS:-/nonexistent}"/*.request "${REQUESTS:-/nonexistent}"/*.request.done "${REQUESTS:-/nonexistent}"/*.request.done.part || true
  rm -f "$1"/*.request "$1"/*.request.done "$1"/*.request.done.part || true
}

inkp_palette() {  # inkp_palette: $ID's palette photos, after its dark photos (span-shots-app)
  inkp_device palette
}

inkp_my() {  # inkp_my: $ID's photos of the joined months (span-shots-my)
  inkp_device my
}

inkp_app() {  # inkp_app: $ID's own span photos, before its palette photos (span-shots-app; N229)
  # span-app keeps its own count of short photos (stop form B) and its own 600 s for retakes, so that the palette's
  # stops and budget stay what they were; the step's limit and the one handwriting retake on a device are shared.
  local SV_S="${INKP_SHORTS:-0}" SV_B="${INKP_STOP_B:-0}" SV_P="${INKP_SPENT:-0}"
  INKP_SHORTS="${INKP_APP_SHORTS:-0}"
  INKP_STOP_B="${INKP_APP_STOP_B:-0}"
  INKP_SPENT="${INKP_APP_SPENT:-0}"
  inkp_device app
  INKP_APP_SHORTS="$INKP_SHORTS"
  INKP_APP_STOP_B="$INKP_STOP_B"
  INKP_APP_SPENT="$INKP_SPENT"
  INKP_SHORTS="$SV_S"
  INKP_STOP_B="$SV_B"
  INKP_SPENT="$SV_P"
  return 0
}

inkp_device() {  # inkp_device <palette|my|app>: the check, and the retake of a device's one short photo
  local K="$1" DIR="" LINES="" P="" B="" N=0 SN=0 NONE=0 UNREAD=0 SHORT="" NAMES="" LATE="" LATEN=0 LATES=0 PH0=0 LN0=0
  local SB="" SPX=0 STILES=0 SBOX="" WHY="" LINE1="" LAUNCH="?" LATEP="none" EST=150 HARD=300 TEST="" D="" DARK=no ONLY=""
  local RT="" REQ="" PHOTOS="" RLINES="" LOG="" W="" T0=0 ST=0 TESTS=0 FAILS="" USE=no RESULT="" KEPT=1 RPX=0 A="" C=""
  local SIZE1="" SIZE2="" PAIRLINE="" PS=0 X0=0 Y0=0 X1=0 Y1=0 BX="" BX0=0 BY0=0 BX1=0 BY1=0 FORM_D="" XSHORT=0 TRAPS="" SEV=""
  local NOW=0 R="" LOK="" POK="" STEM="" TAKEN="" NOTT="" LATE0=0 LATEOLD=0 M=0 LATETXT=""
  if [ "$K" = app ] && [ "${INKP_KIND:-}" = palette ]; then
    :  # span-app's photos are checked in the palette's step (span-shots-app), with its setup
  elif [ "${INKP_KIND:-}" != "$K" ] || [ -z "${OUT:-}" ] || [ -z "${ID:-}" ] || [ -z "${UDID:-}" ]; then
    echo "::warning::inkp_$K: no inkp_setup $K in this step, or no OUT, ID or UDID: the photos' handwriting is not checked here (tools/ci/ink-photos.sh)."
    return 0
  fi
  if [ -z "${OUT:-}" ] || [ -z "${ID:-}" ] || [ -z "${UDID:-}" ]; then
    echo "::warning::inkp_$K: no OUT, ID or UDID: the photos' handwriting is not checked here (tools/ci/ink-photos.sh)."
    return 0
  fi
  # The reference, the key's prefix and the label of this call (palette and span-app share one step and its setup).
  case "$K" in
    palette) INKP_PREFIX="palette-shots/"; INKP_LABEL="palette"; INKP_REF="tools/shots/ink_ref_xcui_151.tsv" ;;
    app) INKP_PREFIX="span-shots-app/"; INKP_LABEL="span-app"; INKP_REF="tools/shots/ink_ref_xcui.tsv" ;;
  esac
  if [ "$K" = palette ]; then
    DIR="$OUT/palette"
    LINES="$DIR/lines-$ID.txt"
    for P in "$LINES" "$OUT/lines-first/palette-$ID.txt"; do
      if [ "$(inkp_count "$P" "palette only:")" != 0 ]; then
        echo "::error::$ID: ${P#"$OUT"/} has a \"palette only:\" line: TEGAKI_PALETTE_ONLY reached the photos' own run (shots/span-app/${P#"$OUT"/})."
        FAILED=1
      fi
    done
  else
    DIR="$OUT"
    LINES="$OUT/lines/$ID.txt"
  fi
  INKP_DIR="$DIR/ink-retake"
  for P in "$DIR/$ID"-*.png; do
    if [ -f "$P" ]; then N=$((N + 1)); fi
  done
  [ "$N" != 0 ] || return 0
  inkp_ready
  if [ "$INKP_INK_STATE" != ready ]; then
    mkdir -p "$INKP_DIR" || true
    if [ "$(inkp_count "$INKP_DIR/ink-steps.txt" "off ")" = 0 ]; then inkp_step "off ink_check did not build: no photo checked or taken again in this step"; fi
    return 0
  fi
  mkdir -p "$INKP_DIR" || true
  inkp_pair_ready
  PH0="$N"
  LN0="$(inkp_nlines "$LINES")"
  N=0
  for P in "$DIR/$ID"-*.png; do
    [ -f "$P" ] || continue
    B="$(basename "$P" .png)"
    if [ "$K" = app ]; then
      case "$B" in
        *-landscape-*)
          if [ "$(inkp_lines app "$LINES" "$ID" "$B" | LC_ALL=C grep -cE ' photo=xcui( |$)' || true)" != 0 ]; then
            inkp_step "skip $ID $B.png a turned photo the test took itself (photo=xcui): not read"
            continue
          fi
          ;;
      esac
    fi
    N=$((N + 1))
    inkp_ink "$P" "$INKP_PREFIX$B.png"
    inkp_step "take 1 $ID $B.png $INKP_TEXT"
    case "$INKP_R" in
      short)
        SN=$((SN + 1))
        NAMES="$NAMES $B"
        SHORT="$SHORT$B|$INKP_PX|$INKP_TILES|$INKP_BOX
"
        ;;
      none) NONE=$((NONE + 1)) ;;
      unreadable)
        UNREAD=$((UNREAD + 1))
        echo "::warning::$ID: $B: not comparable ($INKP_LINE), not taken again (ink_check could not read it, or it has another size)."
        ;;
    esac
  done
  if [ "$K" = palette ]; then
    # After -again, palette/late/ still holds the first run's late photos where the run once more did not take its own
    # (span_again_set_aside does not move late/): a late photo older than the creation of the run once more's log
    # (<id>-tests.log, made new when it began) is the first run's, not read (one line in ink-steps.txt each).
    if [ -e "$OUT/$ID-tests-first.log" ]; then
      LATE0="$(/usr/bin/stat -f %B "$OUT/$ID-tests.log" 2>/dev/null || true)"
      case "$LATE0" in ''|*[!0-9]*) LATE0=0 ;; esac
      if [ "$LATE0" = 0 ]; then echo "$ID: the device ran -again and the start of its run once more cannot be read: its late photos are read as they are (some may be the first run's)."; fi
    fi
    for P in "$DIR/late/$ID"-*.late-png; do
      [ -f "$P" ] || continue
      B="$(basename "$P" .late-png)"
      if [ "$LATE0" != 0 ]; then
        M="$(/usr/bin/stat -f %m "$P" 2>/dev/null || true)"
        case "$M" in ''|*[!0-9]*) M=0 ;; esac
        if [ "$M" != 0 ] && [ "$M" -lt "$LATE0" ]; then
          LATEOLD=$((LATEOLD + 1))
          inkp_step "late-first $ID $B.png (older than the device's run once more: the first run's, not read)"
          continue
        fi
      fi
      LATEN=$((LATEN + 1))
      inkp_ink "$P" "$INKP_PREFIX$B.png"
      inkp_step "late $ID $B.png $INKP_TEXT"
      LATE="$LATE;$B=$INKP_R"
      if [ "$INKP_R" = short ]; then LATES=$((LATES + 1)); fi
      case " $NAMES " in
        *" $B "*) ;;
        *) if [ "$INKP_R" = short ]; then echo "$ID: $B: complete at take 1, but its late photo (the same launch, later) is short ($INKP_PX px): recorded only (a watch)."; fi ;;
      esac
    done
    if [ "$LATEOLD" != 0 ]; then LATETXT=" ($LATEOLD more of the first run before -again, not read)"; fi
  fi
  if [ "$NONE" = "$N" ]; then
    echo "::warning::$ID: none of its $N $INKP_LABEL photos has a line in $INKP_REF: the handwriting check may be blind (names changed, or another reference)."
  fi
  INKP_SHORTS=$((INKP_SHORTS + SN))
  for B in $NAMES; do
    case "$K:$B" in
      palette:ipad13-portrait-month-top|my:ipad13-portrait-month-overview)
        echo "::warning::$ID: $B: stop-and-read form A of the V4 declaration (the photo V3 found short is short again at take 1; read even if its retake is complete)."
        inkp_step "stop A $ID $B (short again at take 1)"
        ;;
      app:ipad11-portrait-week-boundary)
        # N229: the photo that stopped 1.6.1's V (run 51001338929, R-1) is a stop-A photo as 0k-52 made V3's: on the
        # iPad Air 11-inch it is the first app launch since the boot, and its retake runs later in the device's life, so
        # a complete retake says nothing of that first launch.
        echo "::warning::$ID: $B: stop-and-read form A (N229: the photo that stopped 1.6.1's V is short again at take 1; read even if its retake is complete)."
        inkp_step "stop A $ID $B (short again at take 1)"
        ;;
    esac
  done
  if [ "$INKP_SHORTS" -ge 3 ] && [ "$INKP_STOP_B" = 0 ]; then
    INKP_STOP_B=1
    echo "::warning::$ID:$NAMES: stop-and-read form B of the V4 declaration ($INKP_SHORTS photos short in this step, at take 1 or as retake photos not used; no more retakes in it; this step alone: the whole run's count is the reader's)."
    inkp_step "stop B $ID$NAMES ($INKP_SHORTS short in this step, at take 1 or as retake photos not used)"
  fi
  if [ "$SN" -ge 2 ]; then
    echo "::warning::$ID:$NAMES: stop-and-read form C of the V4 declaration ($SN photos of this device short at take 1; none is taken again)."
    inkp_step "stop C $ID$NAMES ($SN short at take 1 on this device)"
  fi
  NOW="$(date +%s)"
  if [ "$SN" = 0 ]; then
    LINE1="$ID: $INKP_LABEL handwriting: $N photos, all complete"
    if [ "$NONE" != 0 ] || [ "$UNREAD" != 0 ]; then LINE1="$LINE1 ($NONE with no reference line, $UNREAD not comparable)"; fi
    if [ "$K" = palette ]; then LINE1="$LINE1; late photos $LATEN, $LATES short$LATETXT"; fi
    LINE1="$LINE1; budget left $((INKP_BUDGET - INKP_SPENT)) s; step left $(( (INKP_LIMIT_MIN * 60 - NOW + INKP_STEP_START) / 60 )) min"
    echo "$LINE1"
    inkp_step "device $LINE1"
    return 0
  fi
  while IFS='|' read -r SB SPX STILES SBOX <&3; do
    [ -n "$SB" ] || continue
    WHY=""
    RESULT="not taken"
    KEPT=1
    ST="-"
    R=""
    RPX=0
    LATEP="none"
    case "$LATE;" in
      *";$SB=complete;"*) LATEP="complete (the same launch, later: handwriting late, not missing)" ;;
      *";$SB=short;"*) LATEP="short too" ;;
      *";$SB=none;"*) LATEP="no reference line" ;;
      *";$SB=unreadable;"*) LATEP="unreadable" ;;
    esac
    if [ "$K" = palette ]; then
      D="$(inkp_lines palette "$LINES" "$ID" "$SB" | LC_ALL=C grep -c '^palette shot: ' || true)"
      A="palette shot: device=$ID name=$SB "
      case "$SB" in
        *-dark-*)
          LAUNCH="$(inkp_launch "$OUT/$ID-dark-tests.log" "$A")"
          C="$(inkp_count "$OUT/$ID-tests.log" "Launch com.syfan0.tegakicalendar")"
          case "$LAUNCH" in *[!0-9]*|'') LAUNCH="?" ;; *) LAUNCH=$((LAUNCH + C)) ;; esac
          ;;
        *) LAUNCH="$(inkp_launch "$OUT/$ID-tests.log" "$A")" ;;
      esac
    elif [ "$K" = app ]; then
      D="$(inkp_lines app "$LINES" "$ID" "$SB" | LC_ALL=C grep -cE '^(span-shots UI|span margin shot): ' || true)"
      case "$SB" in
        *-margin-*) LAUNCH="$(inkp_launch "$OUT/$ID-tests.log" " file=$SB.png ")" ;;
        *) LAUNCH="$(inkp_launch "$OUT/$ID-tests.log" "span-shots UI: $SB photo=")" ;;
      esac
    else
      D="$(inkp_lines my "$LINES" "$ID" "$SB" | LC_ALL=C grep -c '^span-my shots: ' || true)"
      LAUNCH="$(inkp_launch "$OUT/$ID-tests.log" "span-my shots: $SB photo=")"
    fi
    case "$LAUNCH" in ''|*[!0-9?]*) LAUNCH="?" ;; esac
    if [ "$K" = palette ]; then
      case "$LATEP" in
        complete*) echo "$ID: $SB: short at take 1, its late photo (the same launch, later) complete: handwriting late, not missing (recorded)." ;;
        "short too")
          echo "::warning::$ID: $SB: stop-and-read form E of the V4 declaration (its late photo, the same launch later, is short too; read by eye whether its strokes are there)."
          inkp_step "stop E $ID $SB (the late photo short too)"
          ;;
      esac
    fi
    if [ "$SN" -ge 2 ]; then
      WHY="$SN photos of this device short at take 1: stop form C"
    elif [ "$INKP_STOP_B" = 1 ]; then
      WHY="$INKP_SHORTS photos short in this step, at take 1 or as retake photos not used: stop form B"
    elif [ "$K" = palette ] && [ "$D" != 1 ]; then
      WHY="its line is in palette/lines-$ID.txt $D times, not once"
    elif [ "$K" = palette ] && [ "$(inkp_lines palette "$LINES" "$ID" "$SB" | LC_ALL=C grep -cE ' ok=no( |$)' || true)" != 0 ]; then
      WHY="its line says ok=no"
    elif [ "$K" = app ] && [ "${SB#*-shift-}" != "$SB" ]; then
      WHY="a photo of a shift pair (one taken again alone would split the pair across two takes)"
    elif [ "$K" = app ] && [ "$D" != 1 ]; then
      WHY="its line (\"span-shots UI: $SB\" or the margin's \"file=$SB.png\") is in lines/$ID.txt $D times, not once"
    elif [ "$K" = my ] && [ "$D" != 1 ]; then
      WHY="its line \"span-my shots: $SB\" is in lines/$ID.txt $D times, not once"
    elif [ "$K" = my ] && [ "$(inkp_lines my "$LINES" "$ID" "$SB" | LC_ALL=C grep -cE ' (ok|same)=no( |$)' || true)" != 0 ]; then
      WHY="its lines say ok=no or same=no"
    elif [ -e "$OUT/$ID-tests-first.log" ] || [ -e "$OUT/$ID-tests-again.log" ]; then
      WHY="the device's tests already ran once more (-again): one more xcodebuild on a device at most"
    elif [ "$K" != my ] && [ -n "${RETAKE_WHY:-}" ]; then
      WHY="the device's margins were already taken again: one more xcodebuild on a device at most"
    elif [ "$K" != palette ] && [ "${STATUS:-0}" != 0 ]; then
      WHY="the device's xcodebuild ended with ${STATUS:-?}"
    elif [ "$K" != my ] && [ -n "${INKP_RETAKE_DEV:-}" ] && [ "$INKP_RETAKE_DEV" = "$ID" ]; then
      WHY="the device already had a handwriting retake in this step: one more xcodebuild on a device at most"
    fi
    if [ -z "$WHY" ] && [ "$K" = app ]; then
      case "$SB" in
        *-margin-*) TEST=testOldVersionMargins ;;
        *-portrait-week-memo-*) TEST=testWeekMemo ;;
        *-boundary|*-overview|*-week-sunday) TEST=testBands ;;
        *) TEST=""; WHY="no test of SpanShotsUITests is known for this name" ;;
      esac
      if [ -n "$TEST" ]; then
        A="$(LC_ALL=C sed -nE "s/^Test Case '-\[TegakiCalendarUITests\.SpanShotsUITests $TEST\]' passed \(([0-9]+)(\.[0-9]+)? seconds\)\.$/\1/p" "$OUT/$ID-tests.log" 2>/dev/null | head -n 1 || true)"
        case "$A" in ''|*[!0-9]*) A=240 ;; esac
        EST=$((60 + A + 1))
        HARD=$((2 * EST))
      fi
    fi
    if [ -z "$WHY" ] && [ "$K" = my ]; then
      case "$SB" in
        *-shift-before|*-shift-after) TEST="" ; WHY="a photo of the shift pair (one taken again alone would split the pair across two takes)" ;;
        iphone69-portrait-month-guide-*) TEST=testMonthGuides ;;
        iphone69-portrait-year-guide-*) TEST=testYearGuides ;;
        ipad13-portrait-month-dots) TEST=testMonthDots ;;
        *-month-overview|*-month-boundary) TEST=testMonthBands ;;
        *-landscape-month-fit) TEST=testMonthFit ;;
        *-portrait-month-single) TEST=testMonthOldVersion ;;
        *-year-overview|*-year-boundary) TEST=testYearBands ;;
        *-year-fit) TEST=testYearFit ;;
        *-portrait-year-single) TEST=testYearOldVersion ;;
        *) TEST=""; WHY="no test of SpanMonthYearShotsUITests is known for this name" ;;
      esac
      if [ -n "$TEST" ]; then
        A="$(LC_ALL=C sed -nE "s/^Test Case '-\[TegakiCalendarUITests\.SpanMonthYearShotsUITests $TEST\]' passed \(([0-9]+)(\.[0-9]+)? seconds\)\.$/\1/p" "$OUT/$ID-tests.log" 2>/dev/null | head -n 1 || true)"
        case "$A" in ''|*[!0-9]*) A=240 ;; esac
        EST=$((60 + A + 1))
        HARD=$((2 * EST))
      fi
    fi
    NOW="$(date +%s)"
    if [ -z "$WHY" ] && [ $((INKP_SPENT + EST)) -gt "$INKP_BUDGET" ]; then
      WHY="the step's $INKP_BUDGET s for retakes would be passed ($INKP_SPENT s spent, about $EST s needed)"
    fi
    if [ -z "$WHY" ] && [ $((NOW - INKP_STEP_START + HARD)) -gt $(( (INKP_LIMIT_MIN - 10) * 60 )) ]; then
      WHY="the step's limit is near ($((NOW - INKP_STEP_START)) s since its start + the retake's hard limit $HARD s > $((INKP_LIMIT_MIN - 10)) min)"
    fi
    if [ -n "$WHY" ]; then
      echo "::warning::$ID: $SB: short ($SPX px), not taken again ($WHY)."
      printf '%s\n' "$ID $SB | take 1: $SPX px in $STILES tiles, box ${SBOX:-?} | launch $LAUNCH since the boot | late photo: $LATEP | result: not taken | kept: take 1 | why: $WHY | xcodebuild: -" >> "$INKP_DIR/ink-retakes.txt" 2>/dev/null || true
      NOTT="${NOTT:+$NOTT, }$SB"
      continue
    fi
    # The retake: one xcodebuild of the photo's launch alone, into its own folder.
    if [ "$K" = palette ]; then
      RT="$INKP_TMP/span-app/$ID"
      REQ="$INKP_TMP/span-app/$ID-requests"
      rm -rf "${INKP_TMP:?}/span-app/${ID:?}" "${INKP_TMP:?}/span-app/${ID:?}-requests" || true
      PHOTOS="$RT/palette"
      RLINES="$RT/palette/lines-$ID.txt"
      ONLY="${SB%-scrolled}"
      DARK=no
      case "$SB" in *-dark-*) DARK=yes ;; esac
    elif [ "$K" = app ]; then
      RT="$INKP_TMP/span-app-own/$ID"
      REQ="$INKP_TMP/span-app-own/$ID-requests"
      rm -rf "${INKP_TMP:?}/span-app-own/${ID:?}" "${INKP_TMP:?}/span-app-own/${ID:?}-requests" || true
      PHOTOS="$RT"
      RLINES="$RT/lines/$ID.txt"
    else
      RT="$INKP_TMP/span-my/$ID"
      REQ="$INKP_TMP/span-my/$ID-requests"
      rm -rf "${INKP_TMP:?}/span-my/${ID:?}" "${INKP_TMP:?}/span-my/${ID:?}-requests" || true
      PHOTOS="$RT"
      RLINES="$RT/lines/$ID.txt"
    fi
    INKP_RETAKE_DEV="$ID"
    mkdir -p "$PHOTOS" "$REQ" "$INKP_DIR/$ID" || true
    inkp_quiet "$REQ"
    echo "$ID: $SB: short at take 1 ($SPX px in $STILES tiles, box ${SBOX:-?}); taken again (hard limit $HARD s)."
    T0="$(date +%s)"
    W=""
    if [ "$K" = palette ] && [ "$DARK" = yes ]; then
      LOG="$INKP_DIR/$ID-dark-tests.log"
      rm -f "$INKP_DIR/$ID-dark-watchdog.txt" "$INKP_DIR/$ID-dark-limit.txt" || true
      rm -rf "build/span-app-${ID:?}-ink-dark.xcresult" || true
      TRAPS="$(trap -p EXIT INT TERM || true)"
      trap 'inkp_light "$UDID"' EXIT
      trap 'inkp_stop_retake; inkp_light "$UDID"; exit 143' INT TERM
      xcrun simctl ui "$UDID" appearance dark || true
      sleep 5
      TEST_RUNNER_TEGAKI_SPAN_SHOT_OUT="$RT" TEST_RUNNER_TEGAKI_SPAN_SHOT_DEVICE="$ID" TEST_RUNNER_TEGAKI_PALETTE_DARK=1 \
      TEST_RUNNER_TEGAKI_PALETTE_ONLY="$ONLY" xcodebuild \
        -project TegakiCalendar.xcodeproj \
        -scheme TegakiCalendar \
        -configuration Debug \
        -destination "platform=iOS Simulator,id=$UDID" \
        -derivedDataPath build/SpanAppData \
        -resultBundlePath "build/span-app-$ID-ink-dark.xcresult" \
        -only-testing:TegakiCalendarUITests/PaletteShotsUITests/testDarkPalettePhotos \
        test-without-building > "$LOG" 2>&1 &
      INKP_XPID=$!
      inkp_wait "$INKP_XPID" "$LOG" "$INKP_DIR/$ID-dark-watchdog.txt" "$INKP_DIR/$ID-dark-limit.txt" "$HARD"
      inkp_light "$UDID"
      trap - EXIT INT TERM
      if [ -n "$TRAPS" ]; then eval "$TRAPS" || true; fi
      A="$(xcrun simctl ui "$UDID" appearance 2>/dev/null | tail -n 1 || true)"
      echo "$ID: the simulator's appearance after the dark retake: ${A:-?}"
      if [ "$A" != light ]; then echo "::warning::$ID: the simulator reads \"${A:-?}\" after the dark retake, not light: its later photos are to be read again."; fi
      STEM="$INKP_DIR/$ID-dark"
    elif [ "$K" = palette ]; then
      LOG="$INKP_DIR/$ID-light-tests.log"
      rm -f "$INKP_DIR/$ID-light-watchdog.txt" "$INKP_DIR/$ID-light-limit.txt" || true
      rm -rf "build/span-app-${ID:?}-ink-light.xcresult" || true
      if declare -F watch_photos > /dev/null 2>&1; then
        ( OUT="$RT"; REQUESTS="$REQ"; watch_photos "$UDID" "$ID-ink" ) &
        W=$!
      fi
      TEST_RUNNER_TEGAKI_SPAN_SHOT_OUT="$RT" TEST_RUNNER_TEGAKI_SPAN_SHOT_DEVICE="$ID" \
      TEST_RUNNER_TEGAKI_SPAN_SHOT_REQUESTS="$REQ" TEST_RUNNER_TEGAKI_PALETTE_ONLY="$ONLY" xcodebuild \
        -project TegakiCalendar.xcodeproj \
        -scheme TegakiCalendar \
        -configuration Debug \
        -destination "platform=iOS Simulator,id=$UDID" \
        -derivedDataPath build/SpanAppData \
        -resultBundlePath "build/span-app-$ID-ink-light.xcresult" \
        -only-testing:TegakiCalendarUITests/PaletteShotsUITests/testPalettePhotos \
        test-without-building > "$LOG" 2>&1 &
      inkp_wait $! "$LOG" "$INKP_DIR/$ID-light-watchdog.txt" "$INKP_DIR/$ID-light-limit.txt" "$HARD" "$W"
      STEM="$INKP_DIR/$ID-light"
    elif [ "$K" = app ]; then
      LOG="$INKP_DIR/$ID-tests.log"
      rm -f "$INKP_DIR/$ID-watchdog.txt" "$INKP_DIR/$ID-limit.txt" || true
      rm -rf "build/span-app-${ID:?}-ink-app.xcresult" || true
      if declare -F watch_photos > /dev/null 2>&1; then
        ( OUT="$RT"; REQUESTS="$REQ"; watch_photos "$UDID" "$ID-ink" ) &
        W=$!
      fi
      TEST_RUNNER_TEGAKI_SPAN_SHOT_OUT="$RT" TEST_RUNNER_TEGAKI_SPAN_SHOT_DEVICE="$ID" \
      TEST_RUNNER_TEGAKI_SPAN_SHOT_REQUESTS="$REQ" xcodebuild \
        -project TegakiCalendar.xcodeproj \
        -scheme TegakiCalendar \
        -configuration Debug \
        -destination "platform=iOS Simulator,id=$UDID" \
        -derivedDataPath build/SpanAppData \
        -resultBundlePath "build/span-app-$ID-ink-app.xcresult" \
        -only-testing:"TegakiCalendarUITests/SpanShotsUITests/$TEST" \
        test-without-building > "$LOG" 2>&1 &
      inkp_wait $! "$LOG" "$INKP_DIR/$ID-watchdog.txt" "$INKP_DIR/$ID-limit.txt" "$HARD" "$W"
      STEM="$INKP_DIR/$ID"
    else
      LOG="$INKP_DIR/$ID-tests.log"
      rm -f "$INKP_DIR/$ID-watchdog.txt" "$INKP_DIR/$ID-limit.txt" || true
      rm -rf "build/span-my-${ID:?}-ink.xcresult" || true
      if declare -F watch_photos > /dev/null 2>&1; then
        ( OUT="$RT"; REQUESTS="$REQ"; watch_photos "$UDID" "$ID-ink" ) &
        W=$!
      fi
      TEST_RUNNER_TEGAKI_SPAN_MY_SHOT_OUT="$RT" TEST_RUNNER_TEGAKI_SPAN_MY_SHOT_DEVICE="$ID" \
      TEST_RUNNER_TEGAKI_SPAN_MY_SHOT_REQUESTS="$REQ" xcodebuild \
        -project TegakiCalendar.xcodeproj \
        -scheme TegakiCalendar \
        -configuration Debug \
        -destination "platform=iOS Simulator,id=$UDID" \
        -derivedDataPath build/SpanMyData \
        -resultBundlePath "build/span-my-$ID-ink.xcresult" \
        -only-testing:"TegakiCalendarUITests/SpanMonthYearShotsUITests/$TEST" \
        test-without-building > "$LOG" 2>&1 &
      inkp_wait $! "$LOG" "$INKP_DIR/$ID-watchdog.txt" "$INKP_DIR/$ID-limit.txt" "$HARD" "$W"
      STEM="$INKP_DIR/$ID"
    fi
    ST="$INKP_XST"
    INKP_SPENT=$((INKP_SPENT + $(date +%s) - T0))
    { LC_ALL=C grep -E "Test Case .*(passed|failed|skipped)|error:|Executed " "$LOG" 2>/dev/null || true; } | tail -n 5
    TESTS="$({ LC_ALL=C grep -cE "^Test Case '-\[[^]]+\]' (passed|failed|skipped)" "$LOG" 2>/dev/null || true; } | head -n 1)"
    TESTS="${TESTS:-0}"
    FAILS="$({ LC_ALL=C grep -E "^Test Case '-\[[^]]+\]' failed|\.swift:[0-9]+: error:" "$LOG" 2>/dev/null || true; } | head -n 3 | cut -c1-300)"
    inkp_step "xcodebuild $ID ${STEM##*/} status $ST, $TESTS test lines (${LOG#"$OUT"/})"
    if [ -s "$STEM-watchdog.txt" ]; then echo "::warning::$ID: $(cat "$STEM-watchdog.txt") (the handwriting retake)."; inkp_step "xcodebuild $ID $(cat "$STEM-watchdog.txt")"; fi
    if [ -s "$STEM-limit.txt" ]; then echo "::warning::$ID: $(cat "$STEM-limit.txt") (the handwriting retake)."; inkp_step "xcodebuild $ID $(cat "$STEM-limit.txt")"; fi
    if [ -n "$FAILS" ]; then
      SEV="::error::"
      if [ "$K" = my ]; then SEV="::warning::"; fi
      echo "$SEV$ID: the handwriting retake of $SB ended with $ST and a named failure: $(printf '%s' "$FAILS" | head -n 1) (${LOG#"$PWD"/})."
      FAILED=1
      printf '%s\n' "$FAILS" | while IFS= read -r A; do inkp_step "failure $ID $A"; done
    elif [ "$TESTS" = 0 ]; then
      echo "::warning::$ID: the handwriting retake of $SB wrote no test result (status $ST, ${LOG#"$PWD"/}); take 1 kept."
    fi
    if [ "$K" = palette ]; then
      bash tools/ci/xcresult-app-output.sh "$INKP_DIR/$ID-app-output.txt" "build/span-app-$ID-ink-light.xcresult" "build/span-app-$ID-ink-dark.xcresult" || true
    elif [ "$K" = app ]; then
      bash tools/ci/xcresult-app-output.sh "$INKP_DIR/$ID-app-output.txt" "build/span-app-$ID-ink-app.xcresult" || true
    else
      bash tools/ci/xcresult-app-output.sh "$INKP_DIR/$ID-app-output.txt" "build/span-my-$ID-ink.xcresult" || true
    fi
    if [ -f "$RLINES" ]; then
      if [ "$K" = palette ]; then
        cp -f "$RLINES" "$INKP_DIR/$ID/lines-$ID.txt" || true
      else
        mkdir -p "$INKP_DIR/$ID/lines" || true
        cp -f "$RLINES" "$INKP_DIR/$ID/lines/$ID.txt" || true
      fi
    fi
    for P in "$PHOTOS"/*.png; do
      [ -f "$P" ] || continue
      B="$(basename "$P" .png)"
      inkp_ink "$P" "$INKP_PREFIX$B.png"
      inkp_step "take 2 $ID $B.png $INKP_TEXT"
      if [ "$B" = "$SB" ]; then
        R="$INKP_R"
        RPX="$INKP_PX"
      elif [ "$INKP_R" = short ]; then
        XSHORT=$((XSHORT + 1))
        echo "$ID: $B: short in the retake of $SB ($INKP_PX px; the retake photo is not used, and it counts for stop form B)."
        inkp_step "retake-short $ID $B.png $INKP_PX px, a retake photo not used (stop form B counts it)"
      fi
    done
    # The conditions of use (all must hold; closed: not there is not the same). Condition 3 (the lines) is read whenever
    # the retake left anything (status 0, a test line, a lines file or the photo) and condition 4 (the strong pixels)
    # whenever both photos are there with one size, each even when an earlier condition fails: either failing gives stop
    # form D too (the V4 design: "when 3 or 4 fails, the line of stop D too"; a landscape retake that fell back to XCUI
    # has another size and its line says photo=xcui). A retake that left nothing at all is the stop with no test line
    # (its warning above, take 1 kept). WHY names the first condition that fails (and the lines when they differ too).
    USE=no
    FORM_D=""
    LOK=""
    POK=""
    PAIRLINE=""
    SIZE1="$(inkp_size "$DIR/$SB.png")"
    SIZE2="0x0"
    if [ -f "$PHOTOS/$SB.png" ]; then SIZE2="$(inkp_size "$PHOTOS/$SB.png")"; fi
    if [ "$ST" = 0 ] || [ "$TESTS" != 0 ] || [ -f "$RLINES" ] || [ -f "$PHOTOS/$SB.png" ]; then
      A="$(inkp_lines "$K" "$LINES" "$ID" "$SB")"
      C="$(inkp_lines "$K" "$RLINES" "$ID" "$SB")"
      if [ -n "$C" ] && [ "$A" = "$C" ]; then
        LOK=yes
      else
        LOK=no
        FORM_D="its lines differ from take 1's"
        if [ -z "$C" ]; then FORM_D="the retake has no line for it (xcodebuild status $ST: a retake stopped before the photo's line gives this too; its status, hard limit and watchdog lines tell)"; fi
      fi
    fi
    if [ -f "$PHOTOS/$SB.png" ] && [ "$SIZE1" != 0x0 ] && [ "$SIZE1" = "$SIZE2" ]; then
      inkp_pair_ready use
      if [ "$INKP_PAIR_STATE" != ready ]; then
        POK=off
      else
        # shift_pair's own exit status, through a file and not a pipe (right without pipefail too); no output file: err.
        PS=0
        rm -f "$INKP_TMP/shift-pair-out.txt" || true
        case "$ID" in
          ipad*) "$INKP_PAIR" "$DIR/$SB.png" "$PHOTOS/$SB.png" --exclude-rows 20-47 --max-strong 0 > "$INKP_TMP/shift-pair-out.txt" 2>&1 || PS=$? ;;
          *) "$INKP_PAIR" "$DIR/$SB.png" "$PHOTOS/$SB.png" --max-strong 0 > "$INKP_TMP/shift-pair-out.txt" 2>&1 || PS=$? ;;
        esac
        if [ ! -f "$INKP_TMP/shift-pair-out.txt" ]; then PS=2; fi
        PAIRLINE="$(tail -n 1 "$INKP_TMP/shift-pair-out.txt" 2>/dev/null || true)"
        inkp_step "pair $ID $SB.png take 1 / take 2: $PAIRLINE"
        if [ "$PS" = 0 ]; then
          POK=yes
        elif [ "$PS" = 1 ]; then
          BX="$(printf '%s\n' "$PAIRLINE" | sed -nE 's/.*; within y ([0-9]+)-([0-9]+) x ([0-9]+)-([0-9]+)$/\1,\2,\3,\4/p')"
          X0="${SBOX%%,*}"; A="${SBOX#*,}"; Y0="${A%%-*}"; A="${A#*-}"; X1="${A%%,*}"; Y1="${A#*,}"
          case "$X0,$Y0,$X1,$Y1" in *[!0-9,]*|*,,*|,*) BX="" ;; esac
          BY0="${BX%%,*}"; A="${BX#*,}"; BY1="${A%%,*}"; A="${A#*,}"; BX0="${A%%,*}"; BX1="${A#*,}"
          case "$BX" in *[0-9],*[0-9],*[0-9],*[0-9]) ;; *) BX="" ;; esac
          if [ -n "$BX" ] && [ "$BY0" -ge $((Y0 - 48)) ] && [ "$BY1" -le $((Y1 + 48)) ] && [ "$BX0" -ge $((X0 - 48)) ] && [ "$BX1" -le $((X1 + 48)) ]; then
            POK=yes
          else
            POK=no
            FORM_D="${FORM_D:+$FORM_D; }strong pixels outside the box: $PAIRLINE"
          fi
        else
          POK=err
        fi
      fi
    fi
    if [ "$ST" != 0 ]; then
      WHY="the retake's xcodebuild ended with $ST"
    elif [ ! -f "$PHOTOS/$SB.png" ]; then
      WHY="the retake wrote no $SB.png"
    elif [ "$SIZE1" = 0x0 ] || [ "$SIZE1" != "$SIZE2" ]; then
      WHY="the retake is $SIZE2, take 1 $SIZE1"
    elif [ "$LOK" != yes ]; then
      WHY="the retake's lines are not take 1's"
    elif [ "$POK" = off ] || [ -z "$POK" ]; then
      WHY="no shift_pair"
    elif [ "$POK" = err ]; then
      WHY="shift_pair could not compare them ($PAIRLINE)"
    elif [ "$POK" = no ]; then
      WHY="strong pixels between take 1 and the retake outside the short tiles' box widened by 48 px ($PAIRLINE)"
    else
      case "$R" in
        complete) USE=yes; RESULT="complete"; KEPT=2 ;;
        short)
          RESULT="stayed short"
          if [ "${RPX:-0}" -lt "$SPX" ]; then USE=yes; KEPT=2; else KEPT=1; fi
          ;;
        *) WHY="ink_check could not read the retake ($R)" ;;
      esac
    fi
    if [ "$LOK" = no ]; then
      case "$WHY" in "the retake's lines are not take 1's") ;; *) WHY="$WHY; its lines are not take 1's either" ;; esac
    fi
    if [ -n "$FORM_D" ]; then
      echo "::warning::$ID: $SB: stop-and-read form D of the V4 declaration ($FORM_D)."
      inkp_step "stop D $ID $SB ($FORM_D)"
    fi
    if [ "$USE" = yes ]; then
      if ! mv -f "$DIR/$SB.png" "$INKP_DIR/$SB.first-png"; then
        echo "::error::$ID: $SB: take 1 could not be set aside as ink-retake/$SB.first-png; the retake not used."
        FAILED=1
        USE=no
        RESULT="not used"
        KEPT=1
        WHY="take 1 could not be set aside"
      elif ! mv -f "$PHOTOS/$SB.png" "$DIR/$SB.png"; then
        if mv -f "$INKP_DIR/$SB.first-png" "$DIR/$SB.png"; then
          echo "::error::$ID: $SB: the retake could not be put in place; take 1 put back."
        else
          echo "::error::$ID: $SB: the retake could not be put in place, and take 1 could not be put back either (it is ink-retake/$SB.first-png)."
        fi
        FAILED=1
        USE=no
        RESULT="not used"
        KEPT=1
        WHY="the retake could not be put in place"
      fi
    elif [ "$RESULT" != "stayed short" ]; then
      RESULT="not used"
      KEPT=1
    fi
    # The retake photo of $SB itself, short and not used (kept take 1, or not used at all), counts for stop form B too
    # (the V4 design: a short retake photo not used is counted; the other photos of the retake are counted above).
    if [ "$R" = short ] && [ "$USE" != yes ]; then
      XSHORT=$((XSHORT + 1))
      echo "$ID: $SB: its retake photo is short too ($RPX px) and not used: it counts for stop form B."
      inkp_step "retake-short $ID $SB.png $RPX px, a retake photo not used (stop form B counts it)"
    fi
    for P in "$PHOTOS"/*.png; do
      [ -f "$P" ] || continue
      mv -f "$P" "$INKP_DIR/$ID/$(basename "$P" .png).retake-png" || true
    done
    case "$RESULT" in
      complete)
        if [ "$K" = app ]; then
          # N229: a retake is a new launch, so it does not show the handwriting late in the same launch; the reader
          # counts take 1 (the photo the step's check N193 no longer sees once the retake is in place).
          echo "::notice::$ID: $SB: its handwriting was short ($SPX px in $STILES tiles, box ${SBOX:-?}); taken again, complete; lines the same; strong pixels inside the box (a residual case of unknown kind, read on take 1: ink-retake/$SB.first-png; the photo in place is the retake)."
        else
          echo "::notice::$ID: $SB: its handwriting was short ($SPX px in $STILES tiles, box ${SBOX:-?}); taken again, complete; lines the same; strong pixels inside the box (one occurrence of \"handwriting late\"; the first take is ink-retake/$SB.first-png)."
        fi
        WHY="-"
        ;;
      "stayed short")
        echo "::warning::$ID: $SB: its handwriting stayed short after the retake ($SPX → $RPX px); take $KEPT kept."
        WHY="the retake short too"
        ;;
      *) echo "::warning::$ID: $SB: short ($SPX px), the retake not used ($WHY)." ;;
    esac
    printf '%s\n' "$ID $SB | take 1: $SPX px in $STILES tiles, box ${SBOX:-?} | launch $LAUNCH since the boot | late photo: $LATEP | result: $RESULT | kept: take $KEPT | why: $WHY | xcodebuild: $ST" >> "$INKP_DIR/ink-retakes.txt" 2>/dev/null || true
    TAKEN="${TAKEN:+$TAKEN, }$SB ($RESULT, take $KEPT kept)"
  done 3<<INKP_SHORT_LIST
$SHORT
INKP_SHORT_LIST
  if [ "$XSHORT" != 0 ]; then
    INKP_SHORTS=$((INKP_SHORTS + XSHORT))
    if [ "$INKP_SHORTS" -ge 3 ] && [ "$INKP_STOP_B" = 0 ]; then
      INKP_STOP_B=1
      echo "::warning::$ID: the retake photos not used: stop-and-read form B of the V4 declaration ($INKP_SHORTS photos short in this step, $XSHORT of them retake photos not used; no more retakes in it)."
      inkp_step "stop B $ID ($INKP_SHORTS short in this step, $XSHORT of them retake photos not used)"
    fi
  fi
  N=0
  for P in "$DIR/$ID"-*.png; do
    if [ -f "$P" ]; then N=$((N + 1)); fi
  done
  A="$(inkp_nlines "$LINES")"
  if [ "$N" != "$PH0" ] || [ "$A" != "$LN0" ]; then
    echo "::warning::$ID:$NAMES: stop-and-read form F of the V4 declaration (after the retake tool, photos $PH0 → $N, lines $LN0 → $A in ${LINES#"$OUT"/})."
    inkp_step "stop F $ID (photos $PH0 -> $N, lines $LN0 -> $A)"
  fi
  NOW="$(date +%s)"
  LINE1="$ID: $INKP_LABEL handwriting: $PH0 photos checked, $SN short (${NAMES# }); taken again: ${TAKEN:-none}${NOTT:+ (not taken again: $NOTT)}"
  if [ "$NONE" != 0 ] || [ "$UNREAD" != 0 ]; then LINE1="$LINE1, $NONE with no reference line, $UNREAD not comparable"; fi
  if [ "$K" = palette ]; then LINE1="$LINE1; late photos $LATEN, $LATES short$LATETXT"; fi
  LINE1="$LINE1; budget left $((INKP_BUDGET - INKP_SPENT)) s; step left $(( (INKP_LIMIT_MIN * 60 - NOW + INKP_STEP_START) / 60 )) min"
  echo "$LINE1"
  inkp_step "device $LINE1"
  return 0
}

inkp_summary() {  # inkp_summary <folder> <palette|span-my|span-app>: the Summary's lines of <folder>/ink-retake (no inkp_setup needed)
  local DIR="${1:-.}/ink-retake" KIND="${2:-?}" N=0 STOPS="" CHECKED=0 SHORT1=0 OFF="" XS=0
  if [ ! -f "$DIR/ink-steps.txt" ]; then
    echo "Handwriting retakes ($KIND): 0; no photo was checked in the photo step (no ${1:-.}/ink-retake/ink-steps.txt: no photo, or the step did not reach its check)."
    return 0
  fi
  N="$(inkp_nlines "$DIR/ink-retakes.txt")"
  CHECKED="$({ LC_ALL=C grep -c '^take 1 ' "$DIR/ink-steps.txt" 2>/dev/null || true; } | head -n 1)"
  SHORT1="$({ LC_ALL=C grep -cE '^take 1 [^ ]+ [^ ]+ short ' "$DIR/ink-steps.txt" 2>/dev/null || true; } | head -n 1)"
  XS="$({ LC_ALL=C grep -c '^retake-short ' "$DIR/ink-steps.txt" 2>/dev/null || true; } | head -n 1)"
  STOPS="$({ LC_ALL=C grep -E '^stop [A-F] ' "$DIR/ink-steps.txt" 2>/dev/null || true; } | awk '{ print $2 }' | sort | uniq -c | awk '{ printf "%s%s %d", (NR > 1 ? ", " : ""), $2, $1 }' || true)"
  OFF="$({ LC_ALL=C grep -E '^off ' "$DIR/ink-steps.txt" 2>/dev/null || true; } | head -n 1 | sed 's/^off //' || true)"
  echo "Handwriting retakes ($KIND): $N (complete $(inkp_count "$DIR/ink-retakes.txt" "| result: complete |"), stayed short $(inkp_count "$DIR/ink-retakes.txt" "| result: stayed short |"), not taken $(inkp_count "$DIR/ink-retakes.txt" "| result: not taken |"), not used $(inkp_count "$DIR/ink-retakes.txt" "| result: not used |")); stop forms: ${STOPS:-none}; photos checked at take 1: ${CHECKED:-0}, short ${SHORT1:-0}; retake photos short and not used: ${XS:-0}${OFF:+; $OFF} (${1:-.}/ink-retake/ink-steps.txt)."
  echo "Stop form B (3 or more short over the whole run): this job run's step has ${SHORT1:-0} short at take 1 and ${XS:-0} short retake photos not used; the step's own stop-B line counts that step alone, so the reader adds the Summaries of span-shots-app's two jobs (N261) and of span-shots-my, of every attempt."
  if [ -s "$DIR/ink-retakes.txt" ]; then sed 's/^/- /' "$DIR/ink-retakes.txt" || true; fi
  { LC_ALL=C grep -E '^(stop [A-F]|xcodebuild|failure|retake-short|late-first|late [^ ]+ [^ ]+ (short|unreadable)) ' "$DIR/ink-steps.txt" 2>/dev/null || true; } | sed 's/^/- /' || true
}
