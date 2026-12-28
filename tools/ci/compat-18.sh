#!/bin/bash
# The compat-relief fixtures in CI (1.8 D1: docs/R1_8_CONTRACT.md §4 K-7, §5.1, §5.4 "互換", §6.1 "D1 で足す段";
# docs/ci/BUILD_YML_NOTES.md, the notes of 1.8 D1): the 4 pages of the ids 1.8 adds (wa-, da-, dc-, ec-) in
# TegakiKit/Tests/Fixtures/compat-relief and its MANIFEST, frozen by tools/span/FIXTURES_1_8.sha256 (5 rows). GitHub refuses a
# workflow file over 500 KB and 1.8 keeps build.yml at 345,000 bytes or less (§6.2), so the bash is here and the steps only
# call it, from the checkout's root, with one mode; the form of 1.7's tools/ci/compat-17.sh (N242-N246):
#
#   after-kitchecks  build-and-test, "The compat-relief fixtures the Kit writes (after a failed KitChecks)" (if: failure(),
#                    continue-on-error): when kitchecks.log has a "FAIL: compat-relief" line, KitChecks writes the fixtures as
#                    it makes them into shots/fixtures/compat-relief (the artifact screenshots), to read the difference.
#   folder           build-and-test, "1.8 fixtures frozen (1.8)", after its shasum -a 256 -c: the folder holds the table's
#                    files and nothing else (git ls-files).
#   fixtures         compat-v1-0, before "The checks on the real 1.0 and on the frozen copy": (a) KitChecks writes the
#                    fixtures into $RUNNER_TEMP/compat-relief-written, and those files and the committed ones are the
#                    table's, file for file (the reads below read the committed folder); (b) the rows of shape monday of
#                    MANIFEST (all 4) are copied into $RUNNER_TEMP/compat11, so the real 1.0 (tools/compat10/run.sh) and
#                    Real10LedgerTests carry them too: 1.0 opens none of them and must lose none.
#   read             compat-v1-0, after compat-17.sh read (N246): the real 1.0 ran at least EXPECTED_MIN + 17 x (the Monday
#                    rows of compat-span-143, compat-span-17 and compat-relief) checks (compat10-run.log of N82: real N +68),
#                    and tools/span-compat/run.sh reads compat-relief with v10, v11, v123 and v13 (each version's REAL
#                    TegakiKit, taken out by the job's earlier steps), each Probe's count in the log and the Summary beside
#                    the count of tools/span-compat/README.md (v10 66, v11 70, v123 70, v13 78).
#
# The app's ledgers (Real123LedgerTests, Real13LedgerTests) read the folder in their own steps, through
# TEST_RUNNER_TEGAKI_COMPAT_RELIEF_FIXTURES. Bash 3.2. Exits 1 when a check fails (after-kitchecks: always 0).
set -uo pipefail

FOLDER="TegakiKit/Tests/Fixtures/compat-relief"
TABLE="tools/span/FIXTURES_1_8.sha256"
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"
MODE="${1:-}"

listed() {  # the table's files of the folder, by name, sorted
  sed -nE 's/^[0-9a-f]{64}  //p' "$TABLE" | grep -E "^$FOLDER/" | sed "s|^$FOLDER/||" | LC_ALL=C sort
}

mondays() { grep -Ec '^[^#[:space:]]+ [0-9]+ monday$' "TegakiKit/Tests/Fixtures/$1/MANIFEST" || true; }    # mondays <folder>

case "$MODE" in
  after-kitchecks)
    if grep -q 'FAIL: compat-relief' kitchecks.log 2>/dev/null; then
      mkdir -p shots/fixtures/compat-relief
      swift run --package-path TegakiKit KitChecks --write-compat-relief shots/fixtures/compat-relief || true
    else
      echo "No compat-relief check failed."
    fi
    exit 0
    ;;

  folder)
    LISTED="$(listed)"
    PRESENT="$(git ls-files --cached --others --exclude-standard -- "$FOLDER" | sed "s|^$FOLDER/||" | LC_ALL=C sort)"
    echo "FIXTURES_1_8: $(printf '%s\n' "$LISTED" | grep -c .) files of the folder in the table, $(printf '%s\n' "$PRESENT" | grep -c .) in the folder"
    if [ -z "$LISTED" ] || [ "$LISTED" != "$PRESENT" ]; then
      diff <(printf '%s\n' "$LISTED") <(printf '%s\n' "$PRESENT") || true
      echo "::error::The folder $FOLDER does not hold the files of $TABLE (<: only in the table, >: only in the folder; docs/R1_8_CONTRACT.md §5.1, §5.4)."
      exit 1
    fi
    exit 0
    ;;

  fixtures)
    set -e
    : "${RUNNER_TEMP:?RUNNER_TEMP}"
    # (a) What KitChecks writes, and what is committed, are the table's bytes.
    shasum -a 256 -c "$TABLE"
    W="$RUNNER_TEMP/compat-relief-written"
    rm -rf "$W"
    mkdir -p "$W"
    swift run --package-path TegakiKit KitChecks --write-compat-relief "$W"
    sed -E "s|^([0-9a-f]{64})  $FOLDER/|\1  $W/|" "$TABLE" | grep -F "  $W/" | shasum -a 256 -c -
    WRITTEN="$(cd "$W" && ls -A | LC_ALL=C sort)"
    if [ "$WRITTEN" != "$(listed)" ]; then
      diff <(listed) <(printf '%s\n' "$WRITTEN") || true
      echo "::error::KitChecks --write-compat-relief did not write the table's files, and only them (<: only in the table, >: only written)."
      exit 1
    fi
    echo "compat-relief: KitChecks wrote $(printf '%s\n' "$WRITTEN" | grep -c .) files, each the bytes of $TABLE and of the committed folder"
    # (b) The Monday rows into the compat11 folder.
    DEST="$RUNNER_TEMP/compat11"
    MONDAY=0
    SUNDAY=0
    while read -r FILE FIXTURE SHAPE REST; do
      case "$FILE" in ''|'#'*) continue ;; esac
      if [ -n "${REST:-}" ] || [ -z "${FIXTURE:-}" ]; then echo "::error::compat-relief/MANIFEST: \"$FILE $FIXTURE $SHAPE $REST\" is not <file> <fixture> <shape>"; exit 1; fi
      case "$SHAPE" in
        monday)
          if [ -e "$DEST/$FILE" ]; then echo "::error::compat-relief: $FILE is already in the compat11 folder (a name of compat11, compat-span, compat-span-143 or compat-span-17)"; exit 1; fi
          cp "$FOLDER/$FILE" "$DEST/$FILE"; MONDAY=$((MONDAY + 1)) ;;
        sunday) SUNDAY=$((SUNDAY + 1)) ;;
        *) echo "::error::compat-relief/MANIFEST: $FILE has the shape \"$SHAPE\" (monday or sunday)"; exit 1 ;;
      esac
    done < "$FOLDER/MANIFEST"
    FAILED=0
    while read -r FILE FIXTURE SHAPE REST; do
      case "$FILE" in ''|'#'*) continue ;; esac
      if [ "$SHAPE" = monday ]; then
        cmp "$FOLDER/$FILE" "$DEST/$FILE" || { echo "::error::$FILE (fixture $FIXTURE, monday) is not in the compat11 folder"; FAILED=1; }
      elif [ -e "$DEST/$FILE" ]; then
        echo "::error::$FILE (fixture $FIXTURE, sunday) must not be in the compat11 folder"; FAILED=1
      fi
    done < "$FOLDER/MANIFEST"
    if [ "$MONDAY" -eq 0 ]; then echo "::error::compat-relief: no file of shape monday"; FAILED=1; fi
    echo "compat-relief: $MONDAY files of shape monday copied into the compat11 folder ($SUNDAY of shape sunday left out)"
    ls -la "$DEST"
    exit "$FAILED"
    ;;

  read)
    : "${RUNNER_TEMP:?RUNNER_TEMP}"
    FAILED=0
    MIN="$(tr -d '[:space:]' < tools/compat-span/EXPECTED_MIN)"
    M143="$(mondays compat-span-143)"
    M17="$(mondays compat-span-17)"
    M18="$(mondays compat-relief)"
    REAL_N="$(sed -nE 's/^compat-v1\.0: real N=([0-9]+) .*/\1/p' "$RUNNER_TEMP/compat10-run.log" 2>/dev/null | tail -1)"
    if ! printf '%s' "$MIN" | grep -Eq '^[0-9]+$' || [ "${M18:-0}" -lt 1 ]; then
      echo "::error::tools/compat-span/EXPECTED_MIN must hold one number and compat-relief/MANIFEST a row of shape monday (EXPECTED_MIN '$MIN', $M18 Monday rows)."
      exit 1
    fi
    NEED=$((MIN + 17 * (M143 + M17 + M18)))
    echo "compat-relief: real N=${REAL_N:-?}, needed $NEED (EXPECTED_MIN $MIN + 17 x ($M143 Monday files of compat-span-143 + $M17 of compat-span-17 + $M18 of compat-relief))"
    if [ -z "$REAL_N" ] || [ "$REAL_N" -lt "$NEED" ]; then
      echo "::error::the real 1.0 ran ${REAL_N:-no} checks, fewer than $NEED: a compat-relief file did not reach it (docs/R1_8_CONTRACT.md §5.4)."
      FAILED=1
    fi
    LINES=""
    for SPEC in v10:66 v11:70 v123:70 v13:78; do
      V="${SPEC%%:*}"; LOCAL="${SPEC#*:}"
      LOG="$RUNNER_TEMP/span-compat-relief-$V.log"
      STATUS=0
      tools/span-compat/run.sh "$V" "$V/TegakiKit" "$RUNNER_TEMP/span-compat" compat-relief > "$LOG" 2>&1 || STATUS=$?
      grep -E '^(FAIL|span-compat )' "$LOG" | tail -n 40 || true
      # The Probe's last line names the version as released, e.g. "span-compat 1.2.3 (43fe366): 70 checks, 0 failed".
      LAST="$(grep -E '^span-compat .+: [0-9]+ checks, [0-9]+ failed$' "$LOG" | tail -1)"
      N="$(printf '%s' "$LAST" | sed -nE 's/^span-compat .+: ([0-9]+) checks, [0-9]+ failed$/\1/p')"
      echo "compat-relief $V: ${LAST:-no count line} (exit $STATUS; the README's count $LOCAL)"
      if [ "$STATUS" != 0 ] || [ -z "$LAST" ]; then
        tail -n 30 "$LOG" || true
        echo "::error::span-compat $V on compat-relief ended with $STATUS (${LAST:-no count line}; docs/R1_8_CONTRACT.md §5.4)."
        FAILED=1
      elif [ "${N:-0}" -lt "$LOCAL" ]; then
        echo "::error::span-compat $V on compat-relief: ${N:-0} checks, fewer than the README's $LOCAL: a file did not reach it (docs/R1_8_CONTRACT.md §5.4)."
        FAILED=1
      elif [ "${N:-}" != "$LOCAL" ]; then
        echo "::warning::span-compat $V on compat-relief: $N checks, not the README's $LOCAL (0 failed; to read in D1's run)."
      fi
      LINES="$LINES
  - $V: ${LAST:-no count line} (exit $STATUS; the README's count $LOCAL)"
    done
    {
      echo "### compat-relief (1.8)"
      echo ""
      echo "- the real 1.0: real N=${REAL_N:-?}, needed $NEED (EXPECTED_MIN $MIN + 17 x ($M143 + $M17 + $M18) Monday files)"
      echo "- span-compat on compat-relief (each version's real TegakiKit):$LINES"
    } >> "$SUMMARY" 2>/dev/null || true
    exit "$FAILED"
    ;;

  *)
    echo "usage: bash tools/ci/compat-18.sh after-kitchecks|folder|fixtures|read"
    exit 2
    ;;
esac
