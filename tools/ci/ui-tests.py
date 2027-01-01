#!/usr/bin/env python3
"""Whose second try is missing in the log of the iPhone's UI tests, and how the one more try ended (1.9; docs/ci/BUILD_YML_NOTES.md
N411). Only tools/ci/ui-tests.sh calls it. Reads the files it is given, runs nothing, always exits 0: the lines are the answer.

  ui-tests.py plan <xcodebuild's log> <summary.json>
      again<TAB><Class>/<test><TAB><why>     failed once and was not tried again: one more try is due
      twice<TAB><Class>/<test>               failed both of its tries: red, never a third
      broken<TAB><why>                       the run itself cannot be believed: nothing is tried, nothing is forgiven
  ui-tests.py judge <the second log> <xcodebuild's status there> <Class>/<test>...
      passed<TAB><Class>/<test>              the one more try passed
      red<TAB><why>                          everything else
<summary.json> is `xcresulttool get test-results summary` of the result bundle (no file or no JSON: there is no bundle)."""
import collections, json, re, sys

CASE = re.compile(r"Test Case '-\[\w+\.(\w+) (\w+)\]' (started|passed|failed|skipped)\b")
ERROR = re.compile(r": error: -\[\w+\.(\w+) (\w+)\] : ")
SUITE = re.compile(r"Test Suite '(?:Selected|All) tests' (started|passed|failed)\b")
BAD = ('failed', 'gone')


def read(path):
    """(tries, ended, listed, errors): each test's tries in order (passed, failed, skipped, or gone: it started and the runner went away
    before its result), whether the last runner got to the end of the whole suite, xcodebuild's own list "Failing tests:" (None: no list)
    and how many error lines each test has. The list names a test once for each error line, not for each failed try, and also when its
    second try passed."""
    tries, running, ended, listed, names, errors = {}, None, False, None, False, collections.Counter()
    try:
        lines = open(path, encoding='utf-8', errors='replace').read().split('\n')
    except OSError:
        lines = []
    for line in lines:
        case, suite, error = CASE.search(line), SUITE.search(line), ERROR.search(line)
        if error:
            errors[error[1] + '/' + error[2]] += 1
        if names and line.startswith('\t'):
            listed.append(line.strip().replace('()', '').replace('.', '/'))
            continue
        names = names and not line.startswith('**') and bool(line.strip() or not listed)
        if line.startswith('Failing tests:'):
            listed, names = listed or [], True
        elif case:
            test = case[1] + '/' + case[2]
            if case[3] != 'started':
                tries.setdefault(test, []).append(case[3])
                running = None if running == test else running
                continue
            if running:
                tries.setdefault(running, []).append('gone')
            running = test
        elif suite or 'Restarting after unexpected exit' in line:
            ended = bool(suite) and suite[1] != 'started'
            if running:
                tries.setdefault(running, []).append('gone')
                running = None
    if running:
        tries.setdefault(running, []).append('gone')
    return tries, ended, listed, errors


def bundle(path):
    """The names of the failed tests in the result bundle; None when there is no bundle that can be read."""
    try:
        summary = json.load(open(path, encoding='utf-8'))
        return {(f.get('testIdentifierString') or f['testName']).replace('()', '') for f in summary['testFailures']}
    except (OSError, ValueError, KeyError, TypeError, AttributeError):
        return None


def run_error(log):
    """What xcodebuild says under "Testing failed:": an error of the run itself (a runner that did not start), no test's ('': nothing)."""
    try:
        after = open(log, encoding='utf-8', errors='replace').read().split('\nTesting failed:\n')[1:]
    except OSError:
        after = []
    return after[-1].split('\n')[0].strip()[:200] or '?' if after else ''


def plan(log, summary):
    tries, ended, listed, errors = read(log)
    failures, run = bundle(summary), run_error(log)
    broken = []
    if not tries:
        broken.append('no test started')
    elif not ended:
        broken.append('the tests did not get to their end (%d of them have a line)' % len(tries))
    if listed is None:
        broken.append('xcodebuild left no list of the tests that failed')
    if failures is None:
        broken.append('there is no result bundle that can be read')
    bad = {t for t, r in tries.items() if any(x in BAD for x in r)}
    for name in sorted((set(listed or ()) | (failures or set())) - bad):
        if not any(t.endswith('/' + name) for t in bad):     # the bundle may say the test's name alone
            broken.append('xcodebuild names a failure that the log does not show: %s' % name)
    for t in sorted(bad):
        named, shown = (listed or []).count(t), max(errors[t], tries[t].count('failed')) + tries[t].count('gone')     # gone: maybe no error line
        if named > shown:
            broken.append('xcodebuild names %d failures of %s, the log shows %d' % (named, t, shown))
    if run:
        broken.append('xcodebuild says "Testing failed:" besides its list: %s' % run)
    if not bad and not broken:
        broken.append('xcodebuild ended red and no test says why')
    for t in sorted(t for t in bad if tries[t][-1] in BAD):
        if sum(x in BAD for x in tries[t]) > 1:
            print('twice\t%s' % t)
        elif tries[t][-1] == 'gone':
            print('again\t%s\tthe runner went away while it ran' % t)
        else:
            print('again\t%s\tit failed, and the runner went away before its second try' % t)
    for why in broken:
        print('broken\t%s' % why)


def judge(log, status, names):
    tries = read(log)[0]
    red = False
    for t in names:
        last = tries.get(t, ['nothing'])[-1]
        if last == 'passed' and not any(x in BAD for x in tries[t]):
            print('passed\t%s' % t)
            continue
        red = True
        print('red\t%s %s' % (t, {'failed': 'failed again', 'skipped': 'was skipped in its second try: that is no pass',
                                   'gone': 'started a second time and has no result', 'nothing': 'did not start a second time'}.get(last, 'failed again')))
    if status != '0' and not red:
        print('red\tthe second try ended with %s though its tests passed' % status)


if sys.argv[1] == 'plan':
    plan(*sys.argv[2:4])
else:
    judge(sys.argv[2], sys.argv[3], sys.argv[4:])
