#!/usr/bin/env python3
"""Compares what the mutations did with tools/mutations/expected.tsv: python3 -I tools/mutations/read.py build/mutants [<expected.tsv>]

One line for each line of the table and its verdict; ends with 1 unless every one is "as written". Also written to <folder>/result.tsv and, on
GitHub, to the job's summary. The verdicts:
  as written        the test failed (the photo is short) with the words of the table and no others; the control passed
  more than written the words are there, and others the table does not name: read the log before the mutation counts as seen
  other words       the test failed, but not for the reason written down
  NOT SEEN          the app reached the mutation's place and the test passed: the test does not guard it
  not reached       the test passed and the app never came to the place: the mutation says nothing of the test
  not run           no result: the device, the build or the guard (its log says which)
"""
import os
import re
import sys

FOLDER = sys.argv[1]
TABLE = sys.argv[2] if len(sys.argv) > 2 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "expected.tsv")
SOURCES = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "Sources", "TegakiCalendar")


def text(*path):
    try:
        with open(os.path.join(FOLDER, *path), encoding="utf-8", errors="replace") as f:
            return f.read()
    except OSError:
        return ""


def left_out(ident):
    for folder, _, files in os.walk(SOURCES):
        for name in files:
            if name.endswith(".swift"):
                with open(os.path.join(folder, name), encoding="utf-8") as f:
                    if 'MUT("%s")' % ident in f.read():
                        return False
    return True


def outcome(log, what):
    """passed, failed, skipped or "" (it never ended), and what the failures said."""
    cls, test = what.split("/")
    name = r"-\[(?:\w+\.)?%s %s\]" % (cls, test)
    ends = re.findall(r"Test Case '%s' (passed|failed|skipped)" % name, log)
    said = []
    for line in re.findall(r"error: %s : (.*)" % name, log):
        if line not in said:
            said.append(line)
    return ("failed" if "failed" in ends else ends[-1] if ends else ""), said


def read_ui(fields):
    ident, device, _, what, _, _, must, may, _ = fields
    log = text(device, ident + ".log")
    end, said = outcome(log, what)
    if not end:
        return "not run", "no end of the test in %s/%s.log" % (device, ident)
    if ident == "none":
        return ("as written", "passed") if end == "passed" else ("other words", "%s: %s" % (end, " | ".join(said)[:300]))
    if end != "failed":
        place = "reached " + ident in text(device, ident + ".seen").split("\n")
        return ("not run", "the test skipped itself") if end == "skipped" else ("NOT SEEN" if place else "not reached", "the test passed")
    musts = must.split(" && ")
    lacking = [m for m in musts if not any(re.search(m, s) for s in said)]
    known = musts + ([] if may == "-" else [may])
    others = [s for s in said if not any(re.search(k, s) for k in known)]
    if lacking:
        return "other words", "not said: %s; said: %s" % (" ; ".join(lacking), " | ".join(said)[:300] or "nothing (read the log)")
    if others:
        return "more than written", " | ".join(others)[:300]
    return "as written", " | ".join(said)[:200]


def read_photo(fields):
    ident, device, _, name = fields[:4]
    def last(which):
        lines = [l for l in text(device, "ink-%s.txt" % which).split("\n") if l.startswith(name + "\ttake 1\t")]
        return lines[-1].split("\t")[2] if lines else ""
    sound, mutated = last("none"), last(ident)
    if not sound or not mutated:
        return "not run", "no line of the handwriting check"
    if "complete" not in sound:
        return "not run", "short without the mutation too: %s" % sound
    if "handwriting missing" in mutated:
        return "as written", mutated
    if "complete" not in mutated:
        return "not run", "the photo says nothing: %s" % mutated    # not read, or of another size
    place = "reached " + ident in text(device, "photo-%s.seen" % ident).split("\n")
    return ("NOT SEEN" if place else "not reached"), mutated


def main():
    rows = [l.split("\t") for l in open(TABLE, encoding="utf-8").read().split("\n") if l and not l.startswith("#")]
    out, bad = [], 0
    for fields in rows:
        if fields[0] != "none" and left_out(fields[0]):
            out.append([fields[0], fields[1], fields[3], "left out", "renew.sh --without"])
            continue
        verdict, why = read_photo(fields) if fields[2] == "photo" else read_ui(fields)
        bad += verdict != "as written"
        out.append([fields[0], fields[1], fields[3], verdict, why])
    for row in out:
        print("%-5s %-7s %-17s %s: %s" % (row[0], row[1], row[3], row[2], row[4]))
        if row[3] not in ("as written", "left out"):
            print("::error::%s on %s: %s (%s)" % (row[0], row[1], row[3], row[2]))
    head = "%d of %d as written before the run" % (sum(r[3] == "as written" for r in out), sum(r[3] != "left out" for r in out))
    print(head)
    os.makedirs(FOLDER, exist_ok=True)
    with open(os.path.join(FOLDER, "result.tsv"), "w", encoding="utf-8") as f:
        f.write("".join("\t".join(r) + "\n" for r in out))
    if os.environ.get("GITHUB_STEP_SUMMARY"):
        with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as f:
            f.write("### Mutants of 1.9: %s\n\n| mutation | device | test or photo | verdict | what it said |\n|---|---|---|---|---|\n" % head)
            f.write("".join("| %s |\n" % " | ".join(c.replace("|", "/") for c in r) for r in out))
    sys.exit(1 if bad else 0)


main()
