#!/usr/bin/env python3
"""The mutation branch of 1.9 (r19-q-m1*): puts every mutation into the tree of the commit it stands on. Never merged.

  python3 -I -B tools/mutations/apply.py            on a clean tree: writes Support/ZZMut.swift, the switches, mutants.yml, build.yml's one line
  python3 -I -B tools/mutations/apply.py --check    writes nothing: says of each mutation whether its place is still there exactly once
  ... --without P3,F2                               leaves these out (a place that has gone; the run then does not ask for them)

Nobody runs this by hand to renew the branch: tools/mutations/renew.sh does it on a new base. Nothing here holds a line number, a sum or a count of
the base: a mutation is an exact text and what stands in its place, and the workflow's steps are taken from the base's own build.yml and duo.yml.
What each one must turn red is in tools/mutations/expected.tsv, written before the run.
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
APP = "Sources/TegakiCalendar/"
SCREEN = APP + "Views/CalendarRootScreen.swift"

ONE_PAGE = ".openingAt(startHourOpening(layout, focusPageId: pageId, zoom: estimatedZoom(viewportWidth: viewportWidth), width: viewportWidth))"
JOINED = ".openingAt(startHourOpening(span.layout, focusPageId: span.focusPageId, zoom: zoom, width: viewportWidth))"
ARROW = "        show(kind: kind, focus: PageNavigation.move(kind, focus: focus, by: delta))\n"

# id(s) -> file, the text that stands there exactly once, what stands there on this branch
PLACES = [
    (("S1", "S3"), SCREEN, ONE_PAGE, ".openingAt(MUT(\"S1\") || (mutMoved && MUT(\"S3\")) ? nil : " + ONE_PAGE[len(".openingAt("):]),
    (("S3",), SCREEN, ARROW, "        mutMoved = true\n" + ARROW),
    (("S2",), SCREEN, JOINED, ".openingAt(MUT(\"S2\") ? nil : " + JOINED[len(".openingAt("):]),
    (("S4",), SCREEN, "publisher(for: StartHourChoice.didChange)) { _ in startHourChanged() }",
     "publisher(for: StartHourChoice.didChange)) { _ in if !MUT(\"S4\") { startHourChanged() } }"),
    (("S5",), SCREEN, "?? (opened ? nil : startHourTodayRect())", "?? (opened || MUT(\"S5\") ? nil : startHourTodayRect())"),
    (("S6",), SCREEN, "        startHourShowTop() // 1.9", "        if !MUT(\"S6\") { startHourShowTop() } // 1.9"),
    (("S7",), APP + "Views/StartHourOpening.swift", "guard let start, revealRect == nil else { return self }",
     "guard let start, revealRect == nil || MUT(\"S7\") else { return self }"),
    (("M1", "M2"), APP + "Ink/EventPress.swift", "            guard there else { return true }\n",
     "            guard (there && !MUT(\"M2\")) || MUT(\"M1\") else { return true }\n"),
    (("M3",), APP + "Ink/InkCanvasView.swift", "(canvas as? PaperCanvasView)?.readOnly = parent.readOnly //",
     "(canvas as? PaperCanvasView)?.readOnly = parent.readOnly && !MUT(\"M3\") //"),
    (("M4",), APP + "Ink/PaperCanvasView.swift", "closedAt.map { uptime() - $0 > InkStays.flight } ?? false }",
     "closedAt.map { uptime() - $0 > InkStays.flight } ?? MUT(\"M4\") }"),
    (("M5",), APP + "Ink/InkCanvasView.swift", "        guard bounds.size != laid else { return }\n", "        guard bounds.size != laid, !MUT(\"M5\") else { return }\n"),
    (("F1",), APP + "Views/PaperItemDragController.swift",
     "since: seconds, marks: marks) else { return }\n", "since: seconds, marks: marks), !MUT(\"F1\") else { return }\n"),
    (("F2",), APP + "Views/PencilRecency.swift", "            if !self.pencil().down { waiting.open() }\n",
     "            if !self.pencil().down, !MUT(\"F2\") { waiting.open() }\n"),
    (("W1",), APP + "Views/PaywallSheet.swift", "            ScrollView {\n                page\n            }\n",
     "            ScrollView {\n                page\n            }\n            .scrollDisabled(MUT(\"W1\"))\n"),
    (("P1",), APP + "Persistence/StartHourChoice.swift", "if let shot { return shot.startHour }",
     "if let shot { return shot.startHour ?? (MUT(\"P1\") ? 6 : nil) }"),
    (("P3",), APP + "Ink/InkLedger.swift", "        return PKDrawing(strokes: strokes)\n",
     "        return PKDrawing(strokes: MUT(\"P3\") ? Array(strokes.prefix(strokes.count * 2 / 3)) : strokes)\n"),
]

SWITCH = '''import Foundation

// The mutation branch of 1.9 (tools/mutations/apply.py wrote this file): it is never merged and never shipped. Whoever builds this tree without
// .github/workflows/mutants.yml's flag gets no app: build.yml of any branch it was merged into, TestFlight's archive, Xcode on a Mac.
#if !TEGAKI_MUTANTS
#error("the mutation branch of 1.9: never merged, never shipped (tools/mutations/renew.sh)")
#endif

/// Is the mutation `id` on in this launch? One at a time at most: its name stands in build/mutants/on.txt of the checkout, read once a launch (an app
/// on a simulator reads the Mac's files, as the unit tests do). seen.txt gets a line when the launch read it and one when the place was reached,
/// so a test that stays green tells a mutation nobody saw from one that never ran.
func MUT(_ id: String) -> Bool {
    guard mutOn == id else { return false }
    _ = mutReached
    return true
}

/// S3: an arrow has opened a page since the launch.
var mutMoved = false

private let mutFolder = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    .deletingLastPathComponent().appendingPathComponent("build/mutants")

private let mutOn: String = {
    let id = ((try? String(contentsOf: mutFolder.appendingPathComponent("on.txt"), encoding: .utf8)) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    mutNote("read \\(id.isEmpty ? "-" : id)")
    return id
}()

private let mutReached: Void = mutNote("reached \\(mutOn)")

private func mutNote(_ line: String) {
    guard let file = FileHandle(forWritingAtPath: mutFolder.appendingPathComponent("seen.txt").path) else { return }
    file.seekToEndOfFile()
    file.write(Data((line + "\\n").utf8))
    file.closeFile()
}
'''

# mutants.yml: one job on one machine. {select}, {required}, {xcodegen} and {generate} are steps of the base's own workflows; {table} its devices.
WORKFLOW = '''# Written by tools/mutations/apply.py (the mutation branch of 1.9, never merged). Do not edit: change apply.py and renew the branch.
# One machine: one build with every mutation behind a switch, then each mutation alone against the one test or photo check that must see it, and the
# result compared with tools/mutations/expected.tsv, which was written before the run. build.yml does not start on this branch.
name: mutants

on:
  push:
    branches:
      - '{branches}'

concurrency:
  group: mutants-${{{{ github.ref }}}}
  cancel-in-progress: false

permissions:
  contents: read

jobs:
  mutants:
    name: Mutants of 1.9
    runs-on: {runs_on}
    timeout-minutes: 170
    env:
      HOMEBREW_NO_AUTO_UPDATE: "1"
      HOMEBREW_NO_INSTALL_CLEANUP: "1"
      JA_ARGS: "-AppleLanguages (ja) -AppleLocale ja_JP"
    steps:
      - name: Only the mutation branch
        run: |
          case "$GITHUB_REF" in
            refs/heads/{prefix}*) ;;
            *) echo "::error::$GITHUB_REF is no mutation branch: tools/mutations must never be merged."; exit 1 ;;
          esac

{checkout}
{select}
{required}
{xcodegen}
{generate}
      - name: Build the app and its UI tests with the switches
        id: build
        timeout-minutes: 45
        run: |
          set -euo pipefail
          mkdir -p build/mutants
          xcodebuild \\
            -project TegakiCalendar.xcodeproj \\
            -scheme TegakiCalendar \\
            -configuration Debug \\
            -destination "platform=iOS Simulator,id=${{{{ steps.required.outputs.ipad13 }}}}" \\
            -derivedDataPath build/MutData \\
            'SWIFT_ACTIVE_COMPILATION_CONDITIONS=$(inherited) TEGAKI_MUTANTS' \\
            CODE_SIGNING_ALLOWED=NO \\
            CODE_SIGNING_REQUIRED=NO \\
            build-for-testing > build/mutants/build.log 2>&1 || {{ grep -E "error:|\\*\\* " build/mutants/build.log | sort -u | head -40; exit 1; }}
          tail -n 3 build/mutants/build.log

      - name: The 13-inch iPad's
        if: ${{{{ !cancelled() && steps.build.outcome == 'success' }}}}
        timeout-minutes: 80
        run: bash tools/mutations/run.sh ipad13 "${{{{ steps.required.outputs.ipad13 }}}}"

      - name: The iPhone's
        if: ${{{{ !cancelled() && steps.build.outcome == 'success' }}}}
        timeout-minutes: 40
        run: bash tools/mutations/run.sh iphone "${{{{ steps.required.outputs.iphone }}}}"

      - name: The iPhone Duo's
        if: ${{{{ !cancelled() && steps.build.outcome == 'success' }}}}
        timeout-minutes: 40
        run: bash tools/mutations/run.sh duo "${{{{ steps.required.outputs.duo }}}}"

      - name: Compared with the list written before
        if: ${{{{ !cancelled() }}}}
        run: python3 -I tools/mutations/read.py build/mutants

      - name: Upload what was read
        if: ${{{{ !cancelled() }}}}
        uses: actions/upload-artifact@v4
        with:
          name: mutants
          path: |
            build/mutants
            !build/mutants/**/*.xcresult
            !build/mutants/**/*.xcresult/**
          retention-days: 7
          if-no-files-found: warn
'''


def text(path):
    with open(os.path.join(ROOT, path), encoding="utf-8") as f:
        return f.read()


def write(path, body):
    with open(os.path.join(ROOT, path), "w", encoding="utf-8") as f:
        f.write(body)


def step(workflow, job, start):
    """The step of `job` whose first line is `- name: <start>...` (or `- uses`), its notes left out."""
    lines = text(".github/workflows/" + workflow).split("\n")
    try:
        at = lines.index("  %s:" % job)
    except ValueError:
        sys.exit("apply.py: %s has no job %s any more" % (workflow, job))
    end = next((i for i in range(at + 1, len(lines)) if re.match(r"  [A-Za-z]", lines[i])), len(lines))
    first = next((i for i in range(at, end) if lines[i].startswith("      - name: " + start)), None)
    if first is None:
        sys.exit("apply.py: %s, job %s has no step \"%s\" any more" % (workflow, job, start))
    out = [lines[first]]
    for line in lines[first + 1:end]:
        if line.strip() and not line.startswith("        "):
            break
        out.append(line)
    while not out[-1].strip():
        out.pop()
    return "\n".join(out) + "\n"


def rows(workflow, want):
    """The device rows `<id>|<name>|<runtime>` of a workflow's own table."""
    found = re.search(r"^ +(%s\|[^|\n]+\|[0-9.]+)$" % want, text(".github/workflows/" + workflow), re.M)
    if not found:
        sys.exit("apply.py: %s has no device row %s any more" % (workflow, want))
    return found.group(1)


def job_of(workflow, start):
    """The first job of a workflow with a step that starts so."""
    job = None
    for line in text(".github/workflows/" + workflow).split("\n"):
        m = re.match(r"  ([A-Za-z0-9_-]+):\s*$", line)
        job = m.group(1) if m else job
        if line.startswith("      - name: " + start):
            return job
    sys.exit("apply.py: %s has no step \"%s\" any more" % (workflow, start))


def workflow():
    job = job_of("duo.yml", "DuoLayoutUITests on the iPhone Duo")
    required = step("duo.yml", job, "Required simulators")
    table = [rows("build.yml", "ipad13"), rows("build.yml", "iphone"), rows("duo.yml", "duo")]
    head, rest = required.split("          REQUIRED: |\n")
    rest = re.sub(r"\A(?:            \S.*\n)+", "".join("            %s\n" % r for r in table), rest)
    runs_on = re.search(r"^    runs-on: (\S+)$", text(".github/workflows/duo.yml")[text(".github/workflows/duo.yml").index("\n  %s:\n" % job):], re.M)
    return WORKFLOW.format(branches="r19-q-m1*", prefix="r19-q-m1", runs_on=runs_on.group(1), checkout=step("duo.yml", job, "Checkout"),
                           select=step("duo.yml", job, "Select Xcode"), required=head + "          REQUIRED: |\n" + rest,
                           xcodegen=step("duo.yml", job, "Install XcodeGen"), generate=step("duo.yml", job, "Generate the Xcode project"))


def quiet_build(body):
    """build.yml's own list of branches it does not start on gets this one."""
    m = re.search(r"^    branches-ignore:\n(?:      .*\n)+", body, re.M)
    if not m:
        sys.exit("apply.py: build.yml has no branches-ignore any more")
    return body[:m.end()] + "      - 'r19-q-m1*'\n" + body[m.end():]


def expected():
    out = {}
    for line in text("tools/mutations/expected.tsv").split("\n"):
        if line and not line.startswith("#"):
            fields = line.split("\t")
            if len(fields) != 9:
                sys.exit("expected.tsv: %d fields, not 9: %s" % (len(fields), line[:80]))
            out.setdefault(fields[0], []).append(fields)
    return out


def main():
    check = "--check" in sys.argv
    without = set()
    if "--without" in sys.argv:
        without = {w for w in sys.argv[sys.argv.index("--without") + 1].split(",") if w}
    ids = {i for place in PLACES for i in place[0]}
    table = expected()
    wrong = ["%s is in no table" % i for i in sorted(ids - set(table))] + ["%s of the table has no place" % i for i in sorted(set(table) - ids - {"none"})]
    wrong += ["%s: nothing to leave out" % i for i in sorted(without - ids)]
    bodies = {}
    for names, path, old, new in PLACES:
        if set(names) & without:
            if set(names) <= without:
                continue
            sys.exit("apply.py: %s share one place: leave out all or none" % ", ".join(names))
        body = bodies.get(path) or text(path)
        n = body.count(old)
        if check or n != 1:
            print("%s %-6s %s%s" % ("ok  " if n == 1 else "GONE", "+".join(names), path, "" if n == 1 else ": its text stands there %d times: %s" % (n, old.strip()[:90])))
        if n != 1:
            wrong.append("%s: %s" % ("+".join(names), path))
            continue
        bodies[path] = body.replace(old, new)
    for i, lines in sorted(table.items()):
        for fields in lines if i not in without else []:
            wrong += names_there(fields)
    flow = workflow()
    build = quiet_build(text(".github/workflows/build.yml"))
    if wrong:
        print("\n".join("apply.py: " + w for w in wrong))
        sys.exit(1)
    if check:
        print("apply.py: every place is there once, every test and message of expected.tsv too")
        return
    if os.path.exists(os.path.join(ROOT, APP + "Support/ZZMut.swift")):
        sys.exit("apply.py: the switches are in already (renew.sh starts from a clean base)")
    for path, body in bodies.items():
        write(path, body)
    write(APP + "Support/ZZMut.swift", SWITCH)
    write(".github/workflows/mutants.yml", flow)
    write(".github/workflows/build.yml", build)
    print("apply.py: %d mutations in %d files%s" % (len(ids - without), len(bodies), ", without " + ", ".join(sorted(without)) if without else ""))


def names_there(fields):
    """A test of the table that is gone, or whose words are no longer in it, would read as a mutation nobody saw."""
    ident, _, kind, what = fields[:4] # the words: fields[5]
    if kind == "photo":
        lines = text("tools/shots/ink_ref.tsv").split("\n")
        return [] if any(l.startswith(what + "\t") for l in lines) else ["%s: tools/shots/ink_ref.tsv has no line %s" % (ident, what)]
    cls, test = what.split("/")
    path = "Tests/TegakiCalendarUITests/%s.swift" % cls
    body = text(path) if os.path.exists(os.path.join(ROOT, path)) else ""
    m = re.search(r"    func %s\(\).*?\n    }\n" % test, body, re.S)
    if not m:
        return ["%s: no test %s" % (ident, what)]
    return ["%s: \"%s\" is not in %s" % (ident, w, what) for w in fields[5].split(" + ") if w != "-" and w not in body]


main()
