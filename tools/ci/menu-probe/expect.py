# r151-alt-menu2 only (never merged; docs/R1_5_1.md L53 and L54, the trial's expectations, round 2). build.yml's step
# "Menu probe, the expectations" runs it in each of the two jobs, after "Menu probe, the parts" (tools/ci/menu-probe/parts.sh).
#
#   python3 -I tools/ci/menu-probe/expect.py <out dir> <device label>
#
# Reads MENU_PARTS (the job's env, the same lines as parts.sh) and, per part, <out dir>/menu-<part>.log and .status. Each
# part's log is cut into its iterations (one "Test Case '-[… <test>]' started" line to its passed, failed or skipped line);
# in each, the error lines ("<file>.swift:<line>: error: -[… <test>] : …"), the test's own lines ("event-drag UI: <name>: …",
# its print, not its NSLog copy) and its RESULT line. Then one PASS or FAIL line for each expectation of the part (the part's
# name picks them: asis, inert, late-fix, late-fix-delete, late-fix-ro, late-fix-month, late-fix-phone), "read" lines
# that are written down and judge nothing, and at the end one line "menu probe PASS <n> of <n>" (or "menu probe FAIL <k> of
# <n>", k passed), the same table in the job's summary. A log that is not there counts 0. Exits 1 when an expectation fails.
# Round 2 (L54): round 1's part with 0k-50 off is gone (its V1 form was seen 2 of 2); the part inert taps 0k-50's place on the
# bar with no menu; the closed lines of late-fix, late-fix-delete and late-fix-ro are expectations and must name the bar; the
# warm-up (parts.sh) is read, not judged. The tables: iPad 54 expectations (asis 8, inert 10, late-fix 9, late-fix-delete 9,
# late-fix-ro 10, late-fix-month 8), iPhone 7 (late-fix-phone).
import os
import re
import sys

try:
    sys.stdout.reconfigure(errors="replace")
except Exception:
    pass

OUT, DEVICE = sys.argv[1], sys.argv[2]
TESTS = {"menu": "testReleasedInPlaceTheMenuDuplicatesAndDeletes", "ro": "testReadOnlyMovesNothing",
         "month": "testOnTheMonthPageALongPressShowsTheMenuAndMovesNothing"}
BUTTONS = {"open": "開く", "duplicate": "複製", "delete": "削除"}
KNOWN = ("asis", "inert", "late-fix", "late-fix-delete", "late-fix-ro", "late-fix-month", "late-fix-phone")

started_re = re.compile(r"^Test Case '-\[\S+ (\S+)\]' started")
result_re = re.compile(r"^Test Case '-\[\S+ (\S+)\]' (passed|failed|skipped) \(([0-9.]+) seconds\)")
error_re = re.compile(r"(\S+\.swift|<unknown>):(\d+): error: -\[\S+ (\S+)\] : (.*)$")
# 0k-50's closing tap in its second form (L54): the closed line names the bar between the switch and 「動かす」.
BAR = "a tap on the bar between 「指でも書く」 and 「toolbar.move」 at ("
STAYED = "PencilKit's own menu stayed over the press point after a late tap; not pressed again"
TEST_OF = {v: k for k, v in TESTS.items()}

rows, reads = [], []


def expect(part, kind, what, ok, value, wanted):
    rows.append((part, kind, what, bool(ok), value, wanted))
    print("%s  %s [%s]: %s = %s (expected %s)" % ("PASS" if ok else "FAIL", part, kind, what, value, wanted))


def read(part, what, value):
    reads.append((part, what, value))
    print("read  %s: %s = %s" % (part, what, value))


def parse(path):
    try:
        lines = open(path, encoding="utf-8", errors="replace").read().splitlines()
    except OSError:
        return None
    its, cur = [], None
    for line in lines:
        m = started_re.match(line)
        if m:
            cur = dict(test=m.group(1), result=None, errors=[], text=[])
            its.append(cur)
            continue
        if cur is None:
            continue
        m = result_re.match(line)
        if m and cur["result"] is None:
            cur["result"] = m.group(2)
            continue
        if cur["result"] is not None:
            continue
        m = error_re.search(line)
        if m:
            cur["errors"].append((os.path.basename(m.group(1)), int(m.group(2)), m.group(4)))
            continue
        if line.startswith("event-drag UI: "):
            cur["text"].append(line[len("event-drag UI: "):])
    return its


parts = []
for line in os.environ.get("MENU_PARTS", "").splitlines():
    f = line.split()
    if not f:
        continue
    tests = f[4].split(",") if len(f) == 5 else []
    if (len(f) != 5 or f[1] not in ("-", "open", "duplicate", "delete") or f[2] != "on" or not f[3].isdigit()
            or not tests or any(t not in TESTS for t in tests) or f[0] not in KNOWN):
        print("::error::MENU_PARTS: %r is not \"<part: %s> <open, duplicate, delete or -> <on> <iterations> <menu,ro,month>\""
              % (line, ", ".join(KNOWN)))
        sys.exit(1)
    parts.append(dict(part=f[0], delayed=None if f[1] == "-" else f[1], fix=f[2] == "on", n=int(f[3]), tests=tests))
if not parts:
    print("::error::MENU_PARTS is empty")
    sys.exit(1)
# The parts must be the table's (docs/R1_5_1.md L53, round 2 L54), in any order: a MENU_PARTS edited to fewer or other parts, buttons,
# iterations or tests is not read (exit 1), so a cut table can never go green.
TABLE = {
    "iPad Pro 13-inch (M5)": {("asis", None, True, 1, "menu,ro,month"), ("inert", None, True, 1, "menu,ro,month"),
                              ("late-fix", "duplicate", True, 3, "menu"), ("late-fix-delete", "delete", True, 2, "menu"),
                              ("late-fix-ro", "duplicate", True, 2, "ro"), ("late-fix-month", "open", True, 2, "month")},
    "iPhone 17": {("late-fix-phone", "duplicate", True, 2, "menu")},
}
got_table = [(p["part"], p["delayed"], p["fix"], p["n"], ",".join(p["tests"])) for p in parts]
if DEVICE not in TABLE or sorted(got_table, key=str) != sorted(TABLE[DEVICE], key=str):
    print("::error::MENU_PARTS on %s is not the table's (docs/R1_5_1.md L54): %r" % (DEVICE, got_table))
    sys.exit(1)

# Round 2: the warm-up (parts.sh, not judged): its xcodebuild status, its iterations and their results, its slow lines.
warm = parse(os.path.join(OUT, "menu-warmup.log")) or []
try:
    warm_status = open(os.path.join(OUT, "menu-warmup.status")).read().strip()
except OSError:
    warm_status = "-"
read("warm-up", "xcodebuild status / iterations / results (not judged)",
     "%s / %d / %s" % (warm_status, len(warm), ", ".join(it["result"] or "no result" for it in warm) or "none"))
for it in warm:
    for t in it["text"]:
        if "answered a look" in t or "SLOW" in t or "no menu within 5 s" in t or "PencilKit" in t:
            read("warm-up", "slow or no menu", t[:200])
    for e in it["errors"]:
        read("warm-up", "error", "%s:%d: %s" % (e[0], e[1], e[2][:200]))

for p in parts:
    part, n, tests = p["part"], p["n"], p["tests"]
    its = parse(os.path.join(OUT, "menu-%s.log" % part)) or []
    try:
        status = open(os.path.join(OUT, "menu-%s.status" % part)).read().strip()
    except OSError:
        status = "-"
    passed = sum(1 for it in its if it["result"] == "passed")
    failed = sum(1 for it in its if it["result"] == "failed")
    errors = [e for it in its for e in it["errors"]]
    lines = [t for it in its for t in it["text"]]
    results = [t for t in lines if t.startswith("RESULT ")]
    button = BUTTONS.get(p["delayed"] or "", "")

    def count(sub, where=None):
        return sum(1 for t in (lines if where is None else where) if sub in t)

    print("")
    print("== %s on %s (MENU_PROBE \"%s %s %s\", %d iterations of %s): xcodebuild %s, %d started, %d passed, %d failed, %d error lines"
          % (part, DEVICE, part, p["delayed"] or "-", "on" if p["fix"] else "off", n, ",".join(tests), status, len(its), passed, failed,
             len(errors)))
    for i, it in enumerate(its, 1):
        print("  %d: %s %s" % (i, it["test"], it["result"] or "no result"))
        for t in it["text"]:
            if t.startswith("RESULT ") or "PencilKit" in t or "event menu probe" in t or "attempt 2" in t or "went before the tap" in t:
                print("     %s" % t[:300])
        for e in it["errors"]:
            print("     %s:%d: %s" % (e[0], e[1], e[2][:300]))

    want_its = n * len(tests)
    started_ok = len(its) == want_its and sorted(it["test"] for it in its) == sorted(TESTS[t] for t in tests for _ in range(n))
    expect(part, "guard", "iterations started (%s)" % ",".join(tests), started_ok, len(its), "%d" % want_its)
    announce = count("event menu probe (r151-alt-menu2): part %s, MENU_PROBE" % part)
    expect(part, "guard", "the probe's line of the part, one a test", started_ok and announce == want_its, announce, "%d" % want_its)
    held = count("event menu probe (r151-alt-menu2): part %s: 「event.menu.%s」 found at" % (part, p["delayed"] or "-"))
    if p["delayed"]:
        held_ok = count("waiting 11.00 s before its tap", [t for t in lines if "event menu probe" in t]) == held
        expect(part, "guard", "「%s」 held back 11.00 s after its look, once a test" % button, started_ok and held == want_its and held_ok,
               held, "%d" % want_its)
    else:
        held_any = count("before its tap", [t for t in lines if "event menu probe" in t])
        expect(part, "guard", "no button held back", held_any == 0, held_any, "0")

    closed = count("closed PencilKit's own menu before attempt 2")
    nomenu = count(": no PencilKit menu after ")
    stayed = sum(1 for e in errors if STAYED in e[2])

    if part in ("asis", "inert"):
        expect(part, "record", "passed / failed", passed == want_its and failed == 0, "%d / %d" % (passed, failed), "%d / 0" % want_its)
        expect(part, "record", "xcodebuild status", status == "0", status, "0")
        expect(part, "record", "error lines", len(errors) == 0, len(errors), "0")
        first = sum(1 for t in results if "(attempt 2)" not in t)
        expect(part, "record", "RESULT lines with no (attempt 2)", len(results) == want_its and first == want_its, "%d of %d" % (first, len(results)),
               "%d of %d" % (want_its, want_its))
        expect(part, "record", "PencilKit lines (closed, none seen, stayed)", closed + nomenu + stayed == 0,
               "%d, %d, %d" % (closed, nomenu, stayed), "0, 0, 0")
        if part == "inert":
            head = "event menu probe (r151-alt-menu2): part inert: a tap on the bar at "
            same = count(head)
            same_ok = sum(1 for t in lines if head in t and "with no menu: the same (screen the same; " in t)
            expect(part, "record", "a tap at 0k-50's place on the bar with no menu left the screen (isAlike), 「指でも書く」's value, the "
                   "frames of 「指でも書く」 and 「toolbar.move」 the same and no choice of edges up, once a test", same == want_its
                   and same_ok == want_its, "%d of %d" % (same_ok, same), "%d of %d" % (want_its, want_its))
            # The tap is a check of the scroll to the top only where the paper was not at its top (oy > 0): the menu and
            # read-only tests; the month's paper starts at oy 0 (round 1), so its oy is read only.
            oys, guarded = [], [it for it in its if TEST_OF.get(it["test"]) in ("menu", "ro")]
            for it in its:
                for t in it["text"]:
                    if head in t:
                        m = re.search(r"; before: canvas .*? oy (-?[0-9.]+) ", t)
                        oy = float(m.group(1)) if m else None
                        oys.append((TEST_OF.get(it["test"], it["test"]), oy))
                        read(part, "the inert tap (%s)" % TEST_OF.get(it["test"], it["test"]), t.split("part inert: ", 1)[-1][:400])
            above = sum(1 for name, oy in oys if name in ("menu", "ro") and oy is not None and oy > 0)
            want_above = n * sum(1 for t in tests if t in ("menu", "ro"))
            expect(part, "guard", "the paper's oy before the inert tap > 0 on the menu and read-only tests (the month read only)",
                   len(guarded) == want_above and above == want_above, "%d of %d" % (above, len(guarded)), "%d of %d" % (want_above, want_above))
            read(part, "the month's oy before the inert tap (not judged)", ", ".join("%s" % oy for name, oy in oys if name == "month") or "none")
            titles = [t for t in lines if "part inert: the page title tapped at " in t]
            read(part, "the page title tapped at the joined week test's end (not judged; round 1's scroll to the top)",
                 "; ".join(t.split("with no menu at the test's end (read only): ", 1)[-1] for t in titles) or "none")
    elif part in ("late-fix", "late-fix-delete", "late-fix-ro"):
        expect(part, "record", "passed / failed", passed == want_its and failed == 0, "%d / %d" % (passed, failed), "%d / 0" % want_its)
        expect(part, "record", "xcodebuild status", status == "0", status, "0")
        expect(part, "record", "error lines", len(errors) == 0, len(errors), "0")
        if part == "late-fix":
            want = "copy ○ (attempt 2)"
        elif part == "late-fix-delete":
            want = "copy ○ (attempt 1), the copy's 削除 through its confirmation ○ (attempt 2)"
        else:
            want = "複製 stopped ○ (attempt 2)"
        got = count(want, results)
        expect(part, "record", "RESULT lines with \"%s\"" % want, got == want_its and len(results) == want_its, got, "%d" % want_its)
        # Round 2 (L54): an expectation in all three parts (late-fix-delete: 「削除」's place; late-fix-ro: 「複製」's), and every
        # closed line must name the bar (BAR): one that does not is a FAIL (an old binary or other words).
        closed_lines = [t for t in lines if "closed PencilKit's own menu before attempt 2 (" in t]
        on_bar = [t for t in closed_lines if BAR in t]
        here_button = sum(1 for t in on_bar if "after the tap at 「%s」's place" % button in t)
        expect(part, "record", "closed PencilKit's own menu before attempt 2, after the tap at 「%s」's place, with a tap on the bar "
               "(closed lines not on the bar: 0)" % button, here_button == want_its and len(on_bar) == len(closed_lines),
               "%d (closed lines %d, not on the bar %d)" % (here_button, len(closed_lines), len(closed_lines) - len(on_bar)),
               "%d (closed lines %d, not on the bar 0)" % (want_its, want_its))
        read(part, "no PencilKit menu after the late tap", "%d of %d" % (nomenu, want_its))
        expect(part, "record", "\"PencilKit's own menu stayed\" failures", stayed == 0, stayed, "0")
        for t in lines:
            if "closed PencilKit's own menu before attempt 2" in t:
                m = re.search(r"a tap on the bar between .* at (\([^)]*\)); gone ([0-9.]+ s)", t)
                read(part, "the closing tap and the menu gone after", "%s, %s" % (m.group(1), m.group(2)) if m else t[-160:])
        if part == "late-fix-ro":
            gone = count("event menu probe (r151-alt-menu2): part late-fix-ro: the drag's read-only toast gone after")
            expect(part, "guard", "the drag's read-only toast gone before the press in place", gone == want_its, gone, "%d" % want_its)
    elif part == "late-fix-month":
        expect(part, "record", "passed / failed", passed == 0 and failed == want_its, "%d / %d" % (passed, failed), "0 / %d" % want_its)
        expect(part, "record", "xcodebuild status", status not in ("0", "-"), status, "not 0")
        left = sum(1 for e in errors if "the tap at 「開く」's place left the month page" in e[2] and "not pressed again" in e[2])
        sheet = sum(1 for e in errors if "fell on the paper (another event's sheet: no 10:30)" in e[2])
        one = sum(1 for it in its if len(it["errors"]) == 1)
        expect(part, "record", "error lines: the late tap's own forms (left the month page / another event's sheet) / others, one a test",
               left + sheet == want_its and len(errors) == want_its and one == want_its,
               "%d / %d / %d" % (left, sheet, len(errors) - left - sheet), "%d in all / 0" % want_its)
        expect(part, "record", "\"PencilKit's own menu stayed\" failures", stayed == 0, stayed, "0")
        expect(part, "record", "RESULT lines", len(results) == 0, len(results), "0")
        read(part, "closed / no PencilKit menu / the screen checked before pressing again", "%d / %d / %d"
             % (closed, nomenu, count("the screen is checked before pressing again")))
    elif part == "late-fix-phone":
        got = count("copy ○ (attempt 2)", results)
        expect(part, "record", "RESULT lines with \"copy ○ (attempt 2)\"", got == want_its and len(results) == want_its, got, "%d" % want_its)
        ink = sum(1 for e in errors if "no stroke of the press stays" in e[2])
        expect(part, "record", "error lines: checkInkStays' (a late tap's dot) / others", len(errors) == ink, "%d / %d" % (ink, len(errors) - ink),
               "any / 0")
        expect(part, "record", "PencilKit lines (closed, stayed; the iPhone never taps)", closed + stayed == 0, "%d, %d" % (closed, stayed),
               "0, 0")
        none_here = count("no PencilKit menu after the tap at 「複製」's place")
        expect(part, "guard", "the look made: no PencilKit menu after the tap at 「複製」's place", none_here == want_its, none_here, "%d" % want_its)
        read(part, "passed / failed (failed only by checkInkStays when the late tap's dot stays)", "%d / %d" % (passed, failed))
        for t in lines:
            if "let go in place; a late tap at a menu button's place may have fallen on the paper: Uf" in t:
                read(part, "pk and ink", t.split(": Uf", 1)[-1][:200])

bad = [r for r in rows if not r[3]]
print("")
print("== menu probe (r151-alt-menu2) on %s: %d expectations, %d failed" % (DEVICE, len(rows), len(bad)))
verdict = "menu probe PASS %d of %d" % (len(rows), len(rows)) if not bad else "menu probe FAIL %d of %d" % (len(rows) - len(bad), len(rows))
print(verdict)
summary = os.environ.get("GITHUB_STEP_SUMMARY")
if summary:
    with open(summary, "a", encoding="utf-8") as out:
        out.write("### Menu probe (r151-alt-menu2) on %s: %s\n\n| part | kind | what | value | expected | |\n| --- | --- | --- | --- | --- | --- |\n"
                  % (DEVICE, verdict))
        for part, kind, what, ok, value, wanted in rows:
            out.write("| %s | %s | %s | %s | %s | %s |\n" % (part, kind, what.replace("|", "/"), str(value).replace("|", "/"), wanted,
                                                           "PASS" if ok else "FAIL"))
        for part, what, value in reads:
            out.write("| %s | read | %s | %s | | |\n" % (part, what.replace("|", "/"), str(value).replace("|", "/")))
        out.write("\n")
sys.exit(1 if bad else 0)
