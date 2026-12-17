#!/usr/bin/env python3
"""The colour picker's wait in each run of ColorPanelUITests (1.5.1 V4: docs/R1_5_1_CONTRACT.md 0k-52, C2;
docs/ci/BUILD_YML_NOTES.md N191-N199). Read only, never a gate: it always ends with 0.

    python3 -I tools/ci/picker-wait.py <ui-tests.log> [<label>]

ColorPanelUITests.testThePanelOnTheBottomBar step 4 taps 「その他の色…」 (`toolbar.colorPanel.other`), waits up to 5 s for
the panel to close, then up to 10 s for the system's colour picker (`waitUntil(timeout: 10) { pickerShown() }`, whose
polls are XCUITest's "SegmentedControl" and "Descendants matching type Button" queries), keeps the photo
"4 — the system's colour picker" and logs "color-panel UI: 4: the picker shown | not seen" (:118 asserts it). In V3 (run
48689199149 attempt 1) the picker came after that window. For each run (iteration) of the test in the log this prints,
from XCTest's own "t = N.NNs" times (the log written by `tee` has no clock of its own):

    ColorPanel <test> (iteration i of n, <passed|failed|no end>): tap → window start X s, tap → seen Y s
        | not seen by Y s (the last poll before the photo), margin M s (the window ends at tap + X + 10 s)

The NSLog copies of the test's lines (with "Runner[") are left out. A run without the tap, the window or the photo says
which of them is missing.
"""

import re
import sys

T = re.compile(r"^\s*t =\s*([0-9]+(?:\.[0-9]+)?)s ")
START = re.compile(r"^Test Case '-\[TegakiCalendarUITests\.ColorPanelUITests ([A-Za-z0-9_]+)\]' started(?: \(Iteration ([0-9]+) of ([0-9]+)\))?")
END = re.compile(r"^Test Case '-\[TegakiCalendarUITests\.ColorPanelUITests ([A-Za-z0-9_]+)\]' (passed|failed|skipped)")


def when(line):
    m = T.match(line)
    return float(m.group(1)) if m else None


def runs(lines):
    """[(test, iteration text, end, [lines])]: each started ColorPanelUITests case up to its end (or the next start)."""
    found = []
    current = None
    for line in lines:
        m = START.match(line)
        if m:
            if current:
                found.append(current)
            it = "iteration %s of %s" % (m.group(2), m.group(3)) if m.group(2) else "one run"
            current = [m.group(1), it, "no end", []]
            continue
        if current is None:
            continue
        e = END.match(line)
        if e and e.group(1) == current[0]:
            current[2] = e.group(2)
            found.append(current)
            current = None
            continue
        if "Runner[" not in line:
            current[3].append(line)
    if current:
        found.append(current)
    return found


def wait_line(test, it, end, body):
    head = "ColorPanel %s (%s, %s)" % (test, it, end)
    tap = next((k for k, l in enumerate(body) if 'Tap "toolbar.colorPanel.other" Button' in l and when(l) is not None), None)
    if tap is None:
        return "%s: no tap of 「その他の色…」 in the log" % head
    t_tap = when(body[tap])
    shot = next((k for k in range(tap, len(body)) if "Added attachment named '4" in body[k] and when(body[k]) is not None), None)
    stop = shot if shot is not None else len(body)
    window = next((k for k in range(tap, stop) if "SegmentedControl" in body[k] and when(body[k]) is not None), None)
    if window is None:
        return "%s: tapped at %.2f s, no poll of the picker's window after it%s" % (
            head, t_tap, "" if shot is not None else " (and no photo 4)")
    t_window = when(body[window]) - t_tap
    if shot is None:
        return "%s: tap → window start %.1f s, no photo 4 after it (the run ended in the window)" % (head, t_window)
    polls = [k for k in range(window, shot) if when(body[k]) is not None
             and ("SegmentedControl" in body[k] or "Descendants matching type Button" in body[k])]
    t_seen = when(body[polls[-1]]) - t_tap if polls else t_window
    said = next((body[k] for k in range(shot, len(body)) if "color-panel UI: 4: the picker" in body[k]), "")
    tail = said.split("4: the picker", 1)[1] if said else ""
    if tail.startswith(" shown"):
        seen = "tap → seen %.1f s" % t_seen
    elif tail.startswith(" not seen"):
        seen = "not seen by %.1f s (the last poll before the photo)" % t_seen
    else:
        seen = "the last poll %.1f s (no line \"4: the picker\")" % t_seen
    end_s = t_window + 10
    return "%s: tap → window start %.1f s, %s, margin %+.1f s (the window ends at tap + %.1f s)" % (
        head, t_window, seen, end_s - t_seen, end_s)


def main(argv):
    if len(argv) < 2:
        print("picker-wait.py: usage: picker-wait.py <ui-tests.log> [<label>]")
        return 0
    path = argv[1]
    label = argv[2] if len(argv) > 2 else path
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            lines = f.read().splitlines()
    except OSError as error:
        print("Colour picker waits (%s, not a gate): %s cannot be read (%s)." % (label, path, error.strerror or error))
        return 0
    found = runs(lines)
    if not found:
        print("Colour picker waits (%s, not a gate): no run of ColorPanelUITests in %s." % (label, path))
        return 0
    print("Colour picker waits (%s, not a gate): %d run%s of ColorPanelUITests in %s." % (label, len(found), "" if len(found) == 1 else "s", path))
    for test, it, end, body in found:
        try:
            print(wait_line(test, it, end, body))
        except Exception as error:  # read only: one run it cannot read is a line, never a failure
            print("ColorPanel %s (%s, %s): not read (%s)" % (test, it, end, error))
    return 0


if __name__ == "__main__":
    try:
        main(sys.argv)
    except Exception as error:  # never a gate
        print("picker-wait.py: stopped (%s); not a gate." % error)
    sys.exit(0)
