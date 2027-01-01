#!/bin/bash
# The tests of an xcodebuild log that ran with -retry-tests-on-failure -test-iterations 2 and needed the retry
# (docs/R1_5_1_CONTRACT.md §8.1, 0k-41; docs/ci/BUILD_YML_NOTES.md N187-N189). With those flags xcodebuild runs a failed
# test once more at once and ends with success when the second run passes, or skips (checked on Xcode 27.2, 27B52, 1.5.1
# D1 fix: a test that failed and then threw XCTSkip left "** TEST EXECUTE SUCCEEDED **" and status 0). The first run's
# "failed" line and its "error:" lines stay in the log; "Test Case '-[...]' started (Iteration n of 2)." opens each run.
# This script names every test that needed the retry, with the "error:" lines of its failed run (file and line, or
# `<unknown>:0` for a crash, and text, which section 8.1 compares across runs; 0k-42), so such a test stays visible: a
# "::warning::" line each, lines for the job's log and the same in the step summary. It counts the tests by name, as the
# contract's gates read them (a retried test is one test, though "Executed N tests" counts it twice), and warns when a
# test's "started" and result lines do not pair up. 1.9 (N411): a test that started and left no result (its runner went away) is
# a failed run like the others, so when tools/ci/ui-tests.sh tried it once more and it passed, it is named as passed only on the
# retry; that script puts the log of its one more try behind the first one. A crash ("... crashed") is told by itself, also
# when the test passed the second time.
#
# Usage: tools/ci/retried-tests.sh <xcodebuild log> <label>   (the tee'd xcodebuild log, not a job's log: a job's log
# repeats the result lines through the step's own grep, so every test would look unpaired)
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
try:
    sys.stdout.reconfigure(errors='replace')
except Exception:
    pass
log, label = sys.argv[1], sys.argv[2]
# 1.5's five runner strings (docs/R1_5_CONTRACT.md section 8.1) and the classes of 0i-27 (section 8.1 of 1.5.1, exception 1)
RUNNER = ('Failed to terminate', 'Timed out while evaluating UI query', 'background assertion', 'Timed out while launching',
          'the canvas never settled')
STRICT = ('.EventDragUITests', '.EventShotsUITests')
result = re.compile(r"Test Case '-\[(\S+) (\S+)\]' (passed|failed|skipped) \(")
started = re.compile(r"Test Case '-\[(\S+) (\S+)\]' started")
error = re.compile(r"(\S+\.swift:\d+|<unknown>:\d+): error: -\[(\S+) (\S+)\] : (.*)$")
runs, starts, errors, crashed = {}, {}, {}, {}
running = None                                                  # the test that has started and has no result yet
try:
    with open(log, encoding='utf-8', errors='replace') as f:
        for line in f:
            line = line.rstrip('\n')
            m = result.search(line)
            if m:
                key = m.group(1) + '.' + m.group(2)
                runs.setdefault(key, []).append(m.group(3))
                running = None if running == key else running
                continue
            m = started.search(line)
            if m:
                key = m.group(1) + '.' + m.group(2)
                starts[key] = starts.get(key, 0) + 1
                if running:
                    runs.setdefault(running, []).append('gone')   # the next test starts: its runner went away
                running = key
                continue
            m = error.search(line)
            if m:
                key = m.group(2) + '.' + m.group(3)
                errors.setdefault(key, []).append('%s: %s' % (os.path.basename(m.group(1)), m.group(4)[:300]))
                if re.search(r'\bcrashed\b', m.group(4)):
                    crashed.setdefault(key, m.group(4)[:200])
except OSError as e:
    print('retried tests (%s): the log could not be read (%s).' % (label, e))
    sys.exit(0)
if running:
    runs.setdefault(running, []).append('gone')
lost = lambda r: 'failed' in r or 'gone' in r
retried = sorted(t for t, r in runs.items() if lost(r) and r[-1] == 'passed')
# 0i-27: a retried test of those classes whose failed run is not one of the five strings is not a pass
strict = [t for t in retried if t.rsplit('.', 1)[0].endswith(STRICT)
          and not all(any(x in e for x in RUNNER) for e in errors.get(t, ['?']))]
skipped_after = sorted(t for t, r in runs.items() if lost(r) and r[-1] == 'skipped')
# a test whose last run has a "started" line and no result (a crash restarts the runner) counts as failed
unfinished = sorted(t for t, r in runs.items() if r[-1] == 'gone')
failed = sorted(set(t for t, r in runs.items() if r[-1] == 'failed') | set(unfinished))
skipped = sum(1 for r in runs.values() if r[-1] == 'skipped')
# A log cut to its result lines (no "started" line at all) cannot be paired: no warning then.
ended = {t: len([x for x in r if x != 'gone']) for t, r in runs.items()}
unpaired = sorted(t for t in runs if starts.get(t, 0) != ended[t]) if starts else []
head = '%s: %d tests by name, %d skipped, %d passed only on the retry (%d of them not a pass by 0i-27), %d skipped on the retry after a failure, %d failed' % (
    label, len(runs), skipped, len(retried), len(strict), len(skipped_after), len(failed))
lines = ['retried tests: ' + head]
warn = []
for t in retried:
    if t in strict:
        warn.append('%s: %s failed once on a value and passed on the retry: not a pass until its cause is recorded (0i-27; docs/R1_5_1_CONTRACT.md section 8.1, exception 1)' % (label, t))
    elif 'failed' not in runs[t]:
        warn.append('%s: %s lost its runner once and passed on the retry (docs/ci/BUILD_YML_NOTES.md N411)' % (label, t))
    else:
        warn.append('%s: %s failed once and passed on the retry (docs/R1_5_1_CONTRACT.md section 8.1)' % (label, t))
for t in unfinished:
    warn.append('%s: %s started but left no result line (a crash or a timeout of the runner): counted as failed' % (label, t))
if not runs and not starts:
    warn.append('%s: no "Test Case" line in the log (the tests did not run)' % label)
for t in skipped_after:
    warn.append('%s: %s failed once and was skipped on the retry: not a pass (docs/R1_5_1_CONTRACT.md section 8.1)' % (label, t))
for t in sorted(crashed):
    warn.append('%s: a crash in %s, whatever its second run says: read it (%s)' % (label, t, crashed[t]))
for t in unpaired:
    warn.append('%s: %s has %d "started" lines and %d result lines in the log: read the log there' % (
        label, t, starts.get(t, 0), ended[t]))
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
                    out.write('  - `%s` `%s`\n' % (t, e.replace('`', "'")))
            out.write('\n')
    except OSError as e:
        print('retried tests (%s): the step summary could not be written (%s).' % (label, e))
PY
exit 0
