#!/bin/bash
# The tests of an xcodebuild log that ran with -retry-tests-on-failure -test-iterations 2 and needed the retry
# (docs/R1_5_1_CONTRACT.md §8.1, 0k-41; docs/ci/BUILD_YML_NOTES.md N187-N189). With those flags xcodebuild runs a failed
# test once more at once and ends with success when the second run passes, or skips (checked on Xcode 27.2, 27B52, 1.5.1
# D1 fix: a test that failed and then threw XCTSkip left "** TEST EXECUTE SUCCEEDED **" and status 0). The first run's
# "failed" line and its "error:" lines stay in the log; "Test Case '-[...]' started (Iteration n of 2)." opens each run.
# This script names every test that needed the retry, with the "error:" lines of its failed run (file, line and text,
# which section 8.1 compares across runs), so such a test stays visible: a "::warning::" line each, lines for the job's
# log and the same in the step summary. It counts the tests by name, as the contract's gates read them (a retried test is
# one test, though "Executed N tests" counts it twice), and warns when a test's "started" and result lines do not pair up.
#
# Usage: tools/ci/retried-tests.sh <xcodebuild log> <label>
# Always exits 0: it only reports. xcodebuild's own status still decides the step.
set -uo pipefail
LOG="${1:-}"
LABEL="${2:-tests}"
if [ -z "$LOG" ] || [ ! -f "$LOG" ]; then
  echo "retried tests ($LABEL): no log at \"$LOG\"."
  exit 0
fi
python3 -I - "$LOG" "$LABEL" <<'PY' || echo "retried tests ($LABEL): the script stopped (see above)."
import os, re, sys
log, label = sys.argv[1], sys.argv[2]
result = re.compile(r"Test Case '-\[(\S+) (\S+)\]' (passed|failed|skipped) \(")
started = re.compile(r"Test Case '-\[(\S+) (\S+)\]' started")
error = re.compile(r"(\S+\.swift:\d+): error: -\[(\S+) (\S+)\] : (.*)$")
runs, starts, errors = {}, {}, {}
try:
    with open(log, encoding='utf-8', errors='replace') as f:
        for line in f:
            line = line.rstrip('\n')
            m = result.search(line)
            if m:
                runs.setdefault(m.group(1) + '.' + m.group(2), []).append(m.group(3))
                continue
            m = started.search(line)
            if m:
                key = m.group(1) + '.' + m.group(2)
                starts[key] = starts.get(key, 0) + 1
                continue
            m = error.search(line)
            if m:
                key = m.group(2) + '.' + m.group(3)
                errors.setdefault(key, []).append('%s: %s' % (os.path.basename(m.group(1)), m.group(4)[:300]))
except OSError as e:
    print('retried tests (%s): the log could not be read (%s).' % (label, e))
    sys.exit(0)
retried = sorted(t for t, r in runs.items() if 'failed' in r and r[-1] == 'passed')
skipped_after = sorted(t for t, r in runs.items() if 'failed' in r and r[-1] == 'skipped')
failed = sorted(t for t, r in runs.items() if r[-1] == 'failed')
skipped = sum(1 for r in runs.values() if r[-1] == 'skipped')
# A log cut to its result lines (no "started" line at all) cannot be paired: no warning then.
unpaired = sorted(t for t in set(runs) | set(starts) if starts.get(t, 0) != len(runs.get(t, []))) if starts else []
head = '%s: %d tests by name, %d skipped, %d passed only on the retry, %d skipped on the retry after a failure, %d failed' % (
    label, len(runs), skipped, len(retried), len(skipped_after), len(failed))
lines = ['retried tests: ' + head]
warn = []
for t in retried:
    warn.append('%s: %s failed once and passed on the retry (docs/R1_5_1_CONTRACT.md section 8.1)' % (label, t))
for t in skipped_after:
    warn.append('%s: %s failed once and was skipped on the retry: not a pass (docs/R1_5_1_CONTRACT.md section 8.1)' % (label, t))
for t in unpaired:
    warn.append('%s: %s has %d "started" lines and %d result lines in the log: read the log there' % (
        label, t, starts.get(t, 0), len(runs.get(t, []))))
for t in retried + skipped_after + failed:
    for e in errors.get(t, [])[:6]:
        lines.append('  %s  %s' % (t, e))
print('\n'.join(lines))
for w in warn:
    print('::warning::' + w + '.')
summary = os.environ.get('GITHUB_STEP_SUMMARY')
if summary:
    try:
        with open(summary, 'a', encoding='utf-8') as out:
            out.write('### Tests that needed the retry: %s\n\n' % label)
            out.write('- %s.\n' % head)
            for w in warn:
                out.write('- %s.\n' % w)
            for t in retried + skipped_after + failed:
                for e in errors.get(t, [])[:6]:
                    out.write('  - `%s` %s\n' % (t, e.replace('`', "'")))
            out.write('\n')
    except OSError as e:
        print('retried tests (%s): the step summary could not be written (%s).' % (label, e))
PY
exit 0
