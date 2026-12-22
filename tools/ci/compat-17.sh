#!/bin/bash
# The compat-span-17 fixtures in CI (1.7 D1: docs/R1_7_CONTRACT.md §4.2, §5.1, §6.1 "D1 で足す段", 0q-35, 0q-75;
# docs/ci/BUILD_YML_NOTES.md N242-N246): the 8 pages with 1.7's items (photos, PDFs, text labels) in
# TegakiKit/Tests/Fixtures/compat-span-17 and its MANIFEST, frozen by tools/span/FIXTURES_1_7.sha256 (9 rows). GitHub refuses a
# workflow file over 500 KB and 1.7 keeps build.yml at 340,000 bytes or less (§6.2), so the bash is here and the steps only
# call it, from the checkout's root, with one mode:
#
#   after-kitchecks  build-and-test, "The compat-span-17 fixtures the Kit writes (after a failed KitChecks)" (if: failure(),
#                    continue-on-error): when kitchecks.log has a "FAIL: compat-span-17" line, KitChecks writes the fixtures
#                    as it makes them into shots/fixtures/compat-span-17 (the artifact screenshots), to read the difference;
#                    1.4.3's N22 for compat-span-143.
#   folder           build-and-test, "1.7 fixtures frozen (1.7)", after its shasum -a 256 -c: the folder holds the table's
#                    files and nothing else (git ls-files, as 1.4.3's step for FIXTURES_1_4_3).
#   fixtures         compat-v1-0, before "The checks on the real 1.0 and on the frozen copy": (a) KitChecks writes the
#                    fixtures into $RUNNER_TEMP/compat-span-17-written, and those files and the committed ones are the
#                    table's, file for file (the reads below read the committed folder); (b) the rows of shape monday of
#                    MANIFEST (6) are copied into $RUNNER_TEMP/compat11, as 1.4.3's N81, so the real 1.0
#                    (tools/compat10/run.sh) and Real10LedgerTests read them too; the 2 of shape sunday are not.
#   read             compat-v1-0, after the compat-span-143 reads (N89): the real 1.0 ran at least EXPECTED_MIN + 17 x (the
#                    Monday rows of compat-span-143 and compat-span-17) checks (compat10-run.log of N82: real N +102), and
#                    (c) tools/span-compat/run.sh reads compat-span-17 with v10, v11, v123 and v13 (each version's REAL
#                    TegakiKit, taken out by the job's earlier steps), each Probe's count in the log and the Summary
#                    beside the count role K had on its Mac (v10 140, v11 140, v123 142, v13 158).
#
# The app's ledgers (Real123LedgerTests, Real13LedgerTests) read the folder in their own steps, through
# TEST_RUNNER_TEGAKI_COMPAT_SPAN_17_FIXTURES (N245). Bash 3.2. Exits 1 when a check fails (after-kitchecks: always 0).
set -uo pipefail

FOLDER="TegakiKit/Tests/Fixtures/compat-span-17"
TABLE="tools/span/FIXTURES_1_7.sha256"
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"
MODE="${1:-}"

listed() {  # the table's files of the folder, by name, sorted
  sed -nE 's/^[0-9a-f]{64}  //p' "$TABLE" | grep -E "^$FOLDER/" | sed "s|^$FOLDER/||" | LC_ALL=C sort
}

case "$MODE" in
  after-kitchecks)
    if grep -q 'FAIL: compat-span-17' kitchecks.log 2>/dev/null; then
      mkdir -p shots/fixtures/compat-span-17
      swift run --package-path TegakiKit KitChecks --write-compat-span-17 shots/fixtures/compat-span-17 || true
    else
      echo "No compat-span-17 check failed."
    fi
    exit 0
    ;;

  folder)
    LISTED="$(listed)"
    PRESENT="$(git ls-files --cached --others --exclude-standard -- "$FOLDER" | sed "s|^$FOLDER/||" | LC_ALL=C sort)"
    echo "FIXTURES_1_7: $(printf '%s\n' "$LISTED" | grep -c .) files of the folder in the table, $(printf '%s\n' "$PRESENT" | grep -c .) in the folder"
    if [ -z "$LISTED" ] || [ "$LISTED" != "$PRESENT" ]; then
      diff <(printf '%s\n' "$LISTED") <(printf '%s\n' "$PRESENT") || true
      echo "::error::The folder $FOLDER does not hold the files of $TABLE (<: only in the table, >: only in the folder; docs/R1_7_CONTRACT.md §4.2, §5.1)."
      exit 1
    fi
    exit 0
    ;;

  fixtures)
    set -e
    : "${RUNNER_TEMP:?RUNNER_TEMP}"
    # (a) What KitChecks writes, and what is committed, are the table's bytes.
    shasum -a 256 -c "$TABLE"
    W="$RUNNER_TEMP/compat-span-17-written"
    rm -rf "$W"
    mkdir -p "$W"
    swift run --package-path TegakiKit KitChecks --write-compat-span-17 "$W"
    sed -E "s|^([0-9a-f]{64})  $FOLDER/|\1  $W/|" "$TABLE" | grep -F "  $W/" | shasum -a 256 -c -
    WRITTEN="$(cd "$W" && ls -A | LC_ALL=C sort)"
    if [ "$WRITTEN" != "$(listed)" ]; then
      diff <(listed) <(printf '%s\n' "$WRITTEN") || true
      echo "::error::KitChecks --write-compat-span-17 did not write the table's files, and only them (<: only in the table, >: only written)."
      exit 1
    fi
    echo "compat-span-17: KitChecks wrote $(printf '%s\n' "$WRITTEN" | grep -c .) files, each the bytes of $TABLE and of the committed folder"
    # (b) The Monday rows into the compat11 folder (1.4.3's N81 for compat-span-143).
    DEST="$RUNNER_TEMP/compat11"
    MONDAY=0
    SUNDAY=0
    while read -r FILE FIXTURE SHAPE REST; do
      case "$FILE" in ''|'#'*) continue ;; esac
      if [ -n "${REST:-}" ] || [ -z "${FIXTURE:-}" ]; then echo "::error::compat-span-17/MANIFEST: \"$FILE $FIXTURE $SHAPE $REST\" is not <file> <fixture> <shape>"; exit 1; fi
      case "$SHAPE" in
        monday)
          if [ -e "$DEST/$FILE" ]; then echo "::error::compat-span-17: $FILE is already in the compat11 folder (a name of compat11, compat-span or compat-span-143)"; exit 1; fi
          cp "$FOLDER/$FILE" "$DEST/$FILE"; MONDAY=$((MONDAY + 1)) ;;
        sunday) SUNDAY=$((SUNDAY + 1)) ;;
        *) echo "::error::compat-span-17/MANIFEST: $FILE has the shape \"$SHAPE\" (monday or sunday)"; exit 1 ;;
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
    if [ "$MONDAY" -eq 0 ]; then echo "::error::compat-span-17: no file of shape monday"; FAILED=1; fi
    echo "compat-span-17: $MONDAY files of shape monday copied into the compat11 folder ($SUNDAY of shape sunday left out)"
    ls -la "$DEST"
    exit "$FAILED"
    ;;

  read)
    : "${RUNNER_TEMP:?RUNNER_TEMP}"
    FAILED=0
    MIN="$(tr -d '[:space:]' < tools/compat-span/EXPECTED_MIN)"
    M143="$(grep -Ec '^[^#[:space:]]+ [0-9]+ monday$' TegakiKit/Tests/Fixtures/compat-span-143/MANIFEST || true)"
    M17="$(grep -Ec '^[^#[:space:]]+ [0-9]+ monday$' "$FOLDER/MANIFEST" || true)"
    REAL_N="$(sed -nE 's/^compat-v1\.0: real N=([0-9]+) .*/\1/p' "$RUNNER_TEMP/compat10-run.log" 2>/dev/null | tail -1)"
    if ! printf '%s' "$MIN" | grep -Eq '^[0-9]+$' || [ "${M17:-0}" -lt 1 ]; then
      echo "::error::tools/compat-span/EXPECTED_MIN must hold one number and compat-span-17/MANIFEST a row of shape monday (EXPECTED_MIN '$MIN', $M17 Monday rows)."
      exit 1
    fi
    NEED=$((MIN + 17 * (M143 + M17)))
    echo "compat-span-17: real N=${REAL_N:-?}, needed $NEED (EXPECTED_MIN $MIN + 17 x ($M143 Monday files of compat-span-143 + $M17 of compat-span-17))"
    if [ -z "$REAL_N" ] || [ "$REAL_N" -lt "$NEED" ]; then
      echo "::error::the real 1.0 ran ${REAL_N:-no} checks, fewer than $NEED: a compat-span-17 file of the Monday shape did not reach it (docs/R1_7_CONTRACT.md §4.2, 0q-75)."
      FAILED=1
    fi
    LINES=""
    for SPEC in v10:140 v11:140 v123:142 v13:158; do
      V="${SPEC%%:*}"; LOCAL="${SPEC#*:}"
      LOG="$RUNNER_TEMP/span-compat-17-$V.log"
      STATUS=0
      tools/span-compat/run.sh "$V" "$V/TegakiKit" "$RUNNER_TEMP/span-compat" compat-span-17 > "$LOG" 2>&1 || STATUS=$?
      grep -E '^(FAIL|span-compat )' "$LOG" | tail -n 40 || true
      # The Probe's last line names the version as released, e.g. "span-compat 1.2.3 (43fe366): 142 checks, 0 failed".
      LAST="$(grep -E '^span-compat .+: [0-9]+ checks, [0-9]+ failed$' "$LOG" | tail -1)"
      N="$(printf '%s' "$LAST" | sed -nE 's/^span-compat .+: ([0-9]+) checks, [0-9]+ failed$/\1/p')"
      echo "compat-span-17 $V: ${LAST:-no count line} (exit $STATUS; role K's local count $LOCAL)"
      if [ "$STATUS" != 0 ] || [ -z "$LAST" ]; then
        tail -n 30 "$LOG" || true
        echo "::error::span-compat $V on compat-span-17 ended with $STATUS (${LAST:-no count line}; docs/R1_7_CONTRACT.md §4.2)."
        FAILED=1
      elif [ "${N:-}" != "$LOCAL" ]; then
        echo "::warning::span-compat $V on compat-span-17: $N checks, not role K's local $LOCAL (0 failed; to read in D1's run, §6.1 (c))."
      fi
      LINES="$LINES
  - $V: ${LAST:-no count line} (exit $STATUS; role K's local count $LOCAL)"
    done
    {
      echo "### compat-span-17 (1.7)"
      echo ""
      echo "- the real 1.0: real N=${REAL_N:-?}, needed $NEED (EXPECTED_MIN $MIN + 17 x ($M143 + $M17) Monday files)"
      echo "- span-compat on compat-span-17 (each version's real TegakiKit):$LINES"
    } >> "$SUMMARY" 2>/dev/null || true
    exit "$FAILED"
    ;;

  *)
    echo "usage: bash tools/ci/compat-17.sh after-kitchecks|folder|fixtures|read"
    exit 2
    ;;
esac
