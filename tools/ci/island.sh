# The Dynamic Island in an iPhone's `simctl io screenshot` photo: one more photo after 3 s (1.5.1 V4''',
# docs/R1_5_1_CONTRACT.md §8.1 and §11, 0k-56; docs/ci/BUILD_YML_NOTES.md N203; docs/R1_5_1.md L65, L66).
#
# SpringBoard draws its island over the app, and a simctl capture leaves it out unless SpringBoard is late at that
# moment; then the photo has a black pill at the top (portrait) or at the side (landscape), 38,540 px on the iPhone 17
# and 28,420 px on the 6.9-inch iPhone (a shorter box; tools/ci/island_check.swift), and it differs strongly from its
# base. Seen on the runner with nothing else changed: 1.5 V3's span-app iphone-landscape-week-boundary (12/5), 1.5.1
# V1's l10n pt-BR iphone-portrait-week (12/10), the palette iphone-landscape-week-hand-left of the trial of 12/11 (L65:
# a stop) and older ones (l10n es, fr and zh-Hans iphone-portrait-week, a J-4 read-only photo, a Duo photo, a span-app
# margin, and on the 6.9-inch iPhone 1.5's span-shots-my iphone69-landscape-month-fit), several at a device's first
# launch in a new language or its first landscape launch, under
# load. Locally (throw-away iPhone 17s on iOS 27.2 24B8117) it came at an app's launch or end and at an appearance
# switch (for less than 1.5 s), whenever SpringBoard was stopped (SIGSTOP; gone 0.3-0.5 s after SIGCONT), and when two
# simctl captures ran at once; never in an XCUIScreen capture. What makes SpringBoard late on the runner is not pinned
# down.
# So each iPhone photo that these steps take with simctl is checked with tools/ci/island_check.swift (built once a job
# into $RUNNER_TEMP), and a photo with the island is taken once more after ISLAND_WAIT (3) s. The one taken again is
# kept, island or not: no comparison changes, and an island that stays fails as before. The first photo is kept as
# <name>.island-first.png in the step's island folder (-2, -3, ... when that name is taken), and each such photo gives
# one line, in the job's log and in <id>.txt of that folder:
#   island: <id> <photo>: first=island retake=<island|clear|failed> after 3 s
# The island folder is uploaded and nothing compares or counts it: island/ in the span steps' and l10n's photo folder
# (their artifacts; their counts read the top folder, l10n's leaves island/ out), and shots-island/ for J-4, outside
# shots/ (J-4's `screenshots` and ja-baseline's photos are compared by tools/l10n/compare_shots.swift, which walks the
# subfolders and fails on a photo on one side only), uploaded as an artifact of its own.
# failed: the second photo could not be taken, or island_check could not read it, or (watch_photos only) too little of
# the 75 s from the request was left to take it; the photo's answer says which (what is kept then is said below). A
# photo island_check cannot read (or of a size it does not know) is taken as before, with the line
#   island: <id> <photo>: not checked (island_check ended with <status>)
# and each checked device ends with "island count: <id> <n>" (n: its first=island lines). iPads are not checked. With
# ISLAND_CHECK empty, or the checker not built, or this file not sourced, every photo is taken exactly as before.
#
# Sourced (`.`) by build.yml's photo steps of span-shots-app and span-shots-my (the turned photos' watcher), J-4's iPhone
# step (build.yml and ja-baseline.yml, the same lines) and l10n-shots' "Shots": it only sets variables and defines
# functions. Bash 3.2, under the steps' bash -e and their `set -uo pipefail` or `set -euo pipefail`: every function
# ends with status 0, and island_check's status is read with `|| ISLAND_RC=$?`, never through a pipe; the steps call
# them with `|| true` all the same.
#
#   island_setup <island folder>     ISLAND_DIR; swiftc of tools/ci/island_check.swift into $RUNNER_TEMP in the background
#                                    (once a job: a checker already there is used)
#   island_device <id>               before a device's first photo: for an iPhone (<id> iphone...) waits for that build
#                                    (at most 300 s), then ISLAND_CHECK and the lines file <island folder>/<id>.txt; for
#                                    any other device ISLAND_CHECK is empty (not checked)
#   island_shot <udid> <file> <name> right after a step's own `xcrun simctl io <udid> screenshot <file>` (J-4's and l10n's
#                                    shoot, tools/shots/ink_retake.sh's takes): with the island in <file>, one more photo
#                                    after ISLAND_WAIT s into a part, moved over <file> (kept even when island_check cannot
#                                    read it: retake=failed); when that photo is not written, <file> stays the first photo
#                                    (those sites have no size or turn of their own at that point), with the sites' own
#                                    warning "screenshot failed (...)"
#   island_count <id>                at the end of a checked device: "island count: <id> <n>"
# tools/ci/span-photos.sh's watch_photos (the turned photos) uses island_read, island_first, island_event and island_note;
# its second photo is taken by its own guarded simctl (span_photo_take), so a photo that does not come, a size that cannot
# be read or a turn that fails is answered "failed" exactly as for its first photo.

ISLAND_WAIT="${ISLAND_WAIT:-3}"
ISLAND_TOOL="${RUNNER_TEMP:-/tmp}/island_check"
ISLAND_CHECK=""
ISLAND_BUILD=""
ISLAND_DIR=""
ISLAND_DEV=""
ISLAND_LINES=""
ISLAND_WARNED=0
ISLAND_RC=0

island_setup() {  # island_setup <island folder>: ISLAND_DIR, and the checker's build in the background
  ISLAND_DIR="${1:-island}"
  if [ -x "$ISLAND_TOOL" ] || [ -n "$ISLAND_BUILD" ]; then return 0; fi
  # Its own stdin, stdout and stderr, so it holds none of the step's.
  ( swiftc -O "${GITHUB_WORKSPACE:-.}/tools/ci/island_check.swift" -o "$ISLAND_TOOL.part" > "$ISLAND_TOOL.log" 2>&1 \
      && mv -f "$ISLAND_TOOL.part" "$ISLAND_TOOL" ) < /dev/null > /dev/null 2>&1 &
  ISLAND_BUILD=$!
  echo "swiftc of tools/ci/island_check.swift started in the background (pid $ISLAND_BUILD)"
  return 0
}

island_device() {  # island_device <id>: ISLAND_CHECK and ISLAND_LINES for an iPhone, empty for any other device
  local WAITED=0
  ISLAND_CHECK=""
  ISLAND_DEV="${1:-}"
  ISLAND_LINES=""
  case "$ISLAND_DEV" in
    iphone*) ;;
    *) return 0 ;;
  esac
  if [ -z "$ISLAND_DIR" ]; then return 0; fi
  while [ ! -x "$ISLAND_TOOL" ] && [ -n "$ISLAND_BUILD" ] && kill -0 "$ISLAND_BUILD" 2> /dev/null && [ "$WAITED" -lt 300 ]; do
    sleep 1
    WAITED=$((WAITED + 1))
  done
  if [ ! -x "$ISLAND_TOOL" ]; then
    if [ "$ISLAND_WARNED" = 0 ]; then
      ISLAND_WARNED=1
      echo "::warning::tools/ci/island_check.swift was not built (waited ${WAITED} s): the iPhone photos are taken as before, without the island check (N203)."
      cat "$ISLAND_TOOL.log" 2> /dev/null || true
    fi
    return 0
  fi
  if ! mkdir -p "$ISLAND_DIR" 2> /dev/null || ! touch "$ISLAND_DIR/$ISLAND_DEV.txt" 2> /dev/null; then
    echo "::warning::$ISLAND_DIR/$ISLAND_DEV.txt cannot be written: the photos of $ISLAND_DEV are taken as before, without the island check (N203)."
    return 0
  fi
  ISLAND_LINES="$ISLAND_DIR/$ISLAND_DEV.txt"
  ISLAND_CHECK="$ISLAND_TOOL"
  echo "island check: $ISLAND_DEV (tools/ci/island_check.swift, waited ${WAITED} s; one more photo after $ISLAND_WAIT s when the island is in one)"
  return 0
}

island_read() {  # island_read <png>: ISLAND_RC, island_check's status (0 no island, 3 the island, any other: not read)
  ISLAND_RC=0
  "$ISLAND_CHECK" "$1" > /dev/null 2>&1 || ISLAND_RC=$?
  return 0
}

island_first() {  # island_first <png> <name>: a copy of the first photo, <island folder>/<name less .png>.island-first.png
  local BASE DEST N=1
  BASE="$ISLAND_DIR/${2%.png}"
  DEST="$BASE.island-first.png"
  while [ -e "$DEST" ]; do
    N=$((N + 1))
    DEST="$BASE.island-first-$N.png"
  done
  if ! { mkdir -p "$(dirname "$DEST")" && cp -f "$1" "$DEST"; } 2> /dev/null; then
    echo "::warning::the first photo of $2 (with the island) could not be kept as $DEST (N203)."
  fi
  return 0
}

island_event() {  # island_event <name> <island|clear|failed>: the line, in the log and in <island folder>/<id>.txt
  local LINE="island: ${ISLAND_DEV:-?} $1: first=island retake=$2 after $ISLAND_WAIT s"
  echo "$LINE"
  if [ -n "$ISLAND_LINES" ]; then { echo "$LINE" >> "$ISLAND_LINES"; } 2> /dev/null || true; fi
  return 0
}

island_note() {  # island_note <name> <text>: a line that is not an island (not counted)
  local LINE="island: ${ISLAND_DEV:-?} $1: $2"
  echo "$LINE"
  if [ -n "$ISLAND_LINES" ]; then { echo "$LINE" >> "$ISLAND_LINES"; } 2> /dev/null || true; fi
  return 0
}

island_shot() {  # island_shot <udid> <file> <name>: after the site's own simctl photo of <file>
  local PART AGAIN=failed
  if [ -z "$ISLAND_CHECK" ] || [ ! -x "$ISLAND_CHECK" ] || [ ! -s "${2:-}" ]; then return 0; fi
  island_read "$2"
  case "$ISLAND_RC" in
    0) return 0 ;;
    3) ;;
    *) island_note "$3" "not checked (island_check ended with $ISLAND_RC)"; return 0 ;;
  esac
  island_first "$2" "$3"
  sleep "$ISLAND_WAIT"
  PART="${RUNNER_TEMP:-/tmp}/island-part.png"
  rm -f "$PART" 2> /dev/null || true
  if xcrun simctl io "$1" screenshot "$PART" > /dev/null 2>&1 && [ -s "$PART" ] && mv -f "$PART" "$2" 2> /dev/null; then
    island_read "$2"
    case "$ISLAND_RC" in
      0) AGAIN=clear ;;
      3) AGAIN=island ;;
      *) AGAIN=failed ;;
    esac
  else
    rm -f "$PART" 2> /dev/null || true
    echo "::warning::screenshot failed ($3, the photo after the island; the first photo is kept)"
  fi
  island_event "$3" "$AGAIN"
  return 0
}

island_count() {  # island_count <id>: "island count: <id> <n>" for a checked device; then nothing is checked until island_device
  local N
  if [ -z "$ISLAND_CHECK" ] || [ "${1:-}" != "$ISLAND_DEV" ]; then return 0; fi
  N="$(grep -c ' first=island ' "$ISLAND_LINES" 2> /dev/null || true)"
  case "$N" in
    '' | *[!0-9]*) N=0 ;;
  esac
  echo "island count: $ISLAND_DEV $N"
  ISLAND_CHECK=""
  return 0
}
