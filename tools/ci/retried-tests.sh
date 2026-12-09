#!/bin/bash
# The tests of an xcodebuild log that ran with -retry-tests-on-failure -test-iterations 2 and failed once, then passed
# on the retry (docs/R1_5_1_CONTRACT.md §8.1; docs/ci/BUILD_YML_NOTES.md N187-N189). With those flags xcodebuild runs a
# failed test once more at once and counts it as passed when the second run passes; the first run's "failed" line and
# its "error:" lines stay in the log. This script names those tests, so a test that needs the retry stays visible: a
# "::warning::" line for each, one line for the job's log and the same list in the step summary. It counts the tests by
# name, as the contract's gates read them (a retried test is one test, though "Executed N tests" counts it twice).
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
python3 -I - "$LOG" "$LABEL" <<'PY' || echo "retried tests ($LABEL): the log could not be read."
import os, re, sys
log, label = sys.argv[1], sys.argv[2]
case = re.compile(r"Test Case '-\[(\S+) (\S+)\]' (passed|failed|skipped) \(")
runs = {}
with open(log, encoding='utf-8', errors='replace') as f:
    for line in f:
        m = case.search(line)
        if m:
            runs.setdefault(m.group(1) + '.' + m.group(2), []).append(m.group(3))
retried = sorted(t for t, r in runs.items() if 'failed' in r and r[-1] == 'passed')
failed = sorted(t for t, r in runs.items() if r[-1] == 'failed')
skipped = sum(1 for r in runs.values() if r[-1] == 'skipped')
head = '%s: %d tests by name, %d skipped, %d passed only on the retry, %d failed' % (
    label, len(runs), skipped, len(retried), len(failed))
print('retried tests: ' + head)
for t in retried:
    print('::warning::%s: %s failed once and passed on the retry (docs/R1_5_1_CONTRACT.md section 8.1).' % (label, t))
summary = os.environ.get('GITHUB_STEP_SUMMARY')
if summary:
    with open(summary, 'a', encoding='utf-8') as out:
        out.write('### Tests that passed only on the retry: %s\n\n' % label)
        out.write('- %s.\n' % head)
        for t in retried:
            out.write('- `%s`\n' % t)
        out.write('\n')
PY
exit 0
