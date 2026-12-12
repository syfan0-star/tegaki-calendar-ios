#!/bin/bash
# Trial only (r151-alt-ink1, trial 4 of 1.5.1; this branch is never merged): it stands in for tools/ci/island_check
# (ISLAND_CHECK of tools/ci/island.sh) on one device of the step, so that the retake path of N203 runs once on the runner.
# The step sets it after island_device, with
#   TRIAL_ISLAND_FORCE  the photo: its path ends in /<it> (l10n's shoot) or -<it> (watch_photos' part file)
#   TRIAL_ISLAND_REAL   the real checker ($RUNNER_TEMP/island_check, built by island_setup)
#   TRIAL_ISLAND_MARK   a folder made at the forced answer, so that it is given once in the job
#   TRIAL_ISLAND_LOG    a file for the line of the forced answer (the step prints it after island_count)
# The first call for that photo answers "island" (exit 3, the checker's own status for it) without reading it; every
# other call, the photo taken again after 3 s included, is the real checker's. So the photo that is kept is read for
# real, and the step's lines (first=island retake=<island|clear|failed>, island count) come from tools/ci/island.sh as
# in V4'''. With no real checker it answers 1 (not read), as island_check does for a photo it cannot read.
P="${1:-}"
F="${TRIAL_ISLAND_FORCE:-}"
if [ -n "$F" ] && [ -n "${TRIAL_ISLAND_MARK:-}" ]; then
  case "$P" in
    */"$F" | *-"$F")
      if mkdir "$TRIAL_ISLAND_MARK" 2> /dev/null; then
        { echo "trial (r151-alt-ink1): forced island: $P at $(date +%s) ($(date -u +%H:%M:%SZ)); the photo taken again is read by island_check" >> "${TRIAL_ISLAND_LOG:-/dev/null}"; } 2> /dev/null || true
        echo "island: $P yes place=forced black=0 ring=0%"
        exit 3
      fi
      ;;
  esac
fi
if [ -z "${TRIAL_ISLAND_REAL:-}" ] || [ ! -x "$TRIAL_ISLAND_REAL" ]; then
  echo "island: $P error place=- black=0 ring=0% (trial-island-force.sh: no real checker)"
  exit 1
fi
exec "$TRIAL_ISLAND_REAL" "$@"
