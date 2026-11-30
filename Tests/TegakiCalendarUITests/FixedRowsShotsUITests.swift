import UIKit
import XCTest

/// 1.4.4 (docs/R1_4_4_CONTRACT.md §6.5, §5.5, §2.1, 0h-17): the photos of handwriting past a cell's bottom on a month and a
/// year — 1.4.4's look (no row grows, the strokes overlap the cell below) on the build of the branch, and 1.4.3's look (the
/// rows grow and 「土」's bottom bar splits off) on the throwaway branch r144-alt, whose `FixedRows.inkBottoms` hands its
/// engines every depth — for the confirmation page's before and after. Only a job that passes where to write and the
/// device's id runs it (`TEST_RUNNER_TEGAKI_FIXED_ROWS_SHOT_OUT`, `TEST_RUNNER_TEGAKI_FIXED_ROWS_SHOT_DEVICE`: ipad13 or
/// iphone69; xcodebuild hands them to the test runner without the prefix); anywhere else every test skips itself, so the
/// iPhone's UI test step only counts them as skipped (as `SpanMonthYearShotsUITests`). Which job runs it, its
/// `-only-testing` lines and its photos expected are C's (build.yml, §6.1); the photos are an artifact of their own, not
/// J-4's `screenshots` (§6.2).
///
/// Every photo is portrait, in screenshot mode on 2026-10 (the demo month; Monday first) with `--screenshot-overflow`
/// (§2.1: the focus month's demo adds 「土」 written fast across the line between the 8th and the 15th — its top bar and
/// vertical filed in the 8th, its bottom bar in the 15th — and a line from the last week's row, 11/5's cell, into the notes
/// area; the focus year's demo adds a word in 10/07 whose lower part is filed in 10/08), at the overview's zoom, 8 in all
/// (§6.5):
/// - `testTheMonthsOverflow`: `<device>-portrait-month-overflow-one-page` (`--screenshot-span off`, `path=one`, at the
///   page's opening: no offset) and `<device>-portrait-month-overflow-joined` (`--screenshot-span on`, `path=span`, the
///   window's overview with September's and October's boundary left of the middle, `--screenshot-offset-x -0.4`);
/// - `testTheYearsOverflow`: `<device>-portrait-year-overflow-one-page` and `<device>-portrait-year-overflow-joined` (the
///   window's overview with 2026's and 2027's boundary in the middle, `--screenshot-offset-x 0.5`).
/// The joined photo shows the neighbour beside the sample (the review of D1, should 1; the owner's 「横に繋げると、その美観は
/// 無視出来ません」, §1.2: on 1.4.3's look the neighbour's rows and separator line move too, §3.1 6). At the overview a
/// portrait 13-inch iPad and 6.9-inch iPhone show one month across, so the month opens 0.4 of a page left: October's 0 to
/// 840 lu and September's 840 to 1,400, 「土」 (x 630–710 lu, the nib's half more) and the line into the memo (640–760)
/// left of the edge. The year opens 0.5 of a page right: 2026 from 700 lu (October's column 1,064–1,176 and its 7th's
/// row) and 2027 to 700 lu with the same row.
/// Before each photo the same page at the same place without `--screenshot-overflow` is launched without a photo (the
/// plain demo, its paper's height the measure of "no row grew"). The month's PDF of the same sample (§6.5's ninth file) is
/// not a UI test's: a unit test writes it (the PDF's role P), into the same output folder when the job passes it.
///
/// Each launch waits for `span.state`'s path and kind, for the demo's rows (the probe's `ph` at least the plain demo's with
/// its events read: 7,063 lu for the month — its rows 175, 175, 188, 175, 175, 175 and the 6,000 lu notes area — and 1,896
/// for the year — 60 lu rows but row 16, 96), and for the canvas at rest (two reads 0.5 s apart agree, and again 1 s
/// later); a launch whose canvas never got there is made once more (FLAKE-1 of docs/M7C.md: a photo measures, it is not a
/// gate on behaviour). Each photo writes one line `fixed-rows shots:` — the window, the canvas's frame, the probe's zoom,
/// ox, oy and `ph`, the plain demo's `ph` (`plain=`), their difference (`grew=`, lu), the strokes added to the band
/// (`added=`, the probe's `ink` less the plain demo's: 4 for the month, 3 for the year), `ok=yes` when no row grew (`ph`
/// within 0.5 lu of the plain demo's) and `ok=no` otherwise (1.4.3's look: about +87.5 lu for the month, its 8th's row
/// 213.75 and its last row 223.75, and +25.75 for the year, its 7th's row 85.75), `span.state` and the probe — and the
/// plain launch one line `fixed-rows shots: <name> plain`. `ok=no` fails no test (the job warns; the lead looks at the
/// photos, §6.5: r144-alt's photos are all `ok=no`); a sample that is not on the page (`added=` not 4 or 3) or a canvas that
/// never settled fails the test, as its photo would show nothing of 1.4.4. Every line is printed and appended to
/// `<out>/lines/<device>.txt`.
@MainActor
final class FixedRowsShotsUITests: XCTestCase {
    private struct Setup {
        let out: URL
        let device: String
    }

    /// The canvas at rest: its probe, `span.state`, its frame.
    private struct Settled {
        let probe: [String: String]
        let raw: String
        let stateRaw: String
        let state: [String: String]
        let frame: CGRect

        func number(_ key: String) -> Double { probe[key].flatMap { Double($0) } ?? 0 }
        var ink: Int { probe["ink"].flatMap { Int($0) } ?? -1 }
    }

    /// A page kind of the photos: its `--screenshot-page` value, the paper of its plain demo with the events read (lu), the
    /// strokes `--screenshot-overflow` adds to its focus page (`ScreenshotMode.overflowMonthStrokes`, 4;
    /// `overflowYearStrokes`, 3) and the joined photo's `--screenshot-offset-x` (pages from the focus page's middle: the
    /// boundary with the neighbour beside the sample).
    private struct Kind {
        let name: String
        let rowsRead: Double
        let added: Int
        let joinedOffset: String

        static let month = Kind(name: "month", rowsRead: 7063, added: 4, joinedOffset: "-0.4")
        static let year = Kind(name: "year", rowsRead: 1896, added: 3, joinedOffset: "0.5")
    }

    private static let japanese = ["-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP"]
    /// §6.5: the 13-inch iPad and the 6.9-inch iPhone, portrait.
    private static let devices = ["ipad13", "iphone69"]
    /// How far (lu) a photo's paper may be from the plain demo's and still be "no row grew".
    private static let rowTolerance = 0.5
    /// How long a photo waits after the screen has settled (s): the sticky heading follows the canvas's report on a later
    /// turn (`BlankPaperShotsUITests.photoWait`).
    private let photoWait: TimeInterval = 1

    // MARK: The tests

    func testTheMonthsOverflow() throws {
        let setup = try setup()
        XCUIDevice.shared.orientation = .portrait
        for joined in [false, true] {
            photo(setup, kind: .month, joined: joined)
        }
    }

    func testTheYearsOverflow() throws {
        let setup = try setup()
        XCUIDevice.shared.orientation = .portrait
        for joined in [false, true] {
            photo(setup, kind: .year, joined: joined)
        }
    }

    // MARK: The photos

    /// The plain demo at the same place (no photo), then the photo with `--screenshot-overflow` and its line. The joined
    /// one opens at the boundary beside the sample (`kind.joinedOffset`), the plain demo too.
    private func photo(_ setup: Setup, kind: Kind, joined: Bool) {
        let name = "\(setup.device)-portrait-\(kind.name)-overflow-\(joined ? "joined" : "one-page")"
        let path = joined ? "span" : "one"
        let arguments = ["--screenshot-page", kind.name, "--screenshot-span", joined ? "on" : "off"]
            + (joined ? ["--screenshot-offset-x", kind.joinedOffset] : [])
        guard let plain = settledLaunch(setup, "\(name) plain", arguments: arguments, path: path, kind: kind, keep: false)?.view else {
            XCTFail("\(name): the plain demo never settled: no paper to set the photo beside")
            return
        }
        record(setup, "fixed-rows shots: \(name) plain ph=\(Self.number(plain.number("ph"))) ink=\(plain.ink) "
            + "frame=\(Self.text(plain.frame)) zoom=\(plain.probe["zoom"] ?? "?") state=\(plain.stateRaw) probe=\(plain.raw)")

        guard let launched = settledLaunch(setup, name, arguments: arguments + ["--screenshot-overflow"], path: path, kind: kind,
                                           keep: true) else {
            XCTFail("\(name): the page with the overflow sample never settled")
            return
        }
        let (app, view, attempt) = launched
        defer { app.terminate() }
        let file = "\(name).png"
        let how = takePhoto(app, setup, file: file)
        let ph = view.number("ph")
        let grew = ph - plain.number("ph")
        let added = view.ink - plain.ink
        let ok = abs(grew) <= Self.rowTolerance
        record(setup, "fixed-rows shots: \(name) photo=\(how) attempt=\(attempt) window=\(Self.text(app.windows.firstMatch.frame)) "
            + "frame=\(Self.text(view.frame)) zoom=\(view.probe["zoom"] ?? "?") ox=\(view.probe["ox"] ?? "?") oy=\(view.probe["oy"] ?? "?") "
            + "ph=\(Self.number(ph)) plain=\(Self.number(plain.number("ph"))) grew=\(Self.number(grew)) added=\(added) "
            + "ok=\(ok ? "yes" : "no") state=\(view.stateRaw) probe=\(view.raw)")
        if added != kind.added {
            XCTFail("\(name): \(added) strokes more than the plain demo, not the overflow sample's \(kind.added) (--screenshot-overflow not read?)")
        }
        if view.frame != plain.frame {
            record(setup, "fixed-rows shots: \(name) note: the canvas \(Self.text(view.frame)) is not the plain demo's \(Self.text(plain.frame))")
        }
    }

    /// One launch with `arguments`, settled on `path` and `kind` with the demo's rows (`kind.rowsRead`), made once more when
    /// it never settled. With `keep` the app stays up for the photo (the caller terminates it); without it the app is
    /// terminated here. nil (logged) when it did not settle twice.
    private func settledLaunch(_ setup: Setup, _ name: String, arguments: [String], path: String, kind: Kind,
                               keep: Bool) -> (app: XCUIApplication, view: Settled, attempt: Int)? {
        for attempt in 1...2 {
            XCUIDevice.shared.orientation = .portrait
            let app = launch(arguments)
            let state = waitForStateCounted(app, timeout: 45) { $0["path"] == path && $0["kind"] == kind.name }
            let rows = state == nil ? false : waitForRows(app, atLeast: kind.rowsRead, timeout: 30)
            let view = rows ? steady(app) : nil
            if let view {
                if !keep { app.terminate() }
                return (app, view, attempt)
            }
            record(setup, "fixed-rows shots: \(name) attempt=\(attempt) not settled (path \(state == nil ? "not \(path)" : path), "
                + "rows \(rows ? "read" : "not read")); state=\(stateLabel(app)) probe=\(probeValue(app))")
            app.terminate()
        }
        return nil
    }

    // MARK: Taking a photo

    /// Writes `file` (a path under the output folder): the app's screenshot (portrait). Returns how it was taken.
    private func takePhoto(_ app: XCUIApplication, _ setup: Setup, file: String) -> String {
        Thread.sleep(forTimeInterval: photoWait)
        let url = setup.out.appendingPathComponent(file)
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let shot = app.screenshot()
        do {
            try shot.pngRepresentation.write(to: url)
        } catch {
            XCTFail("\(file): the PNG was not written: \(error)")
        }
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = file
        attachment.lifetime = .deleteOnSuccess
        add(attachment)
        return "xcui"
    }

    // MARK: Reading the screen

    private func setup() throws -> Setup {
        let env = ProcessInfo.processInfo.environment
        guard let out = env["TEGAKI_FIXED_ROWS_SHOT_OUT"], !out.isEmpty, let device = env["TEGAKI_FIXED_ROWS_SHOT_DEVICE"], !device.isEmpty else {
            throw XCTSkip("only in a job that takes the fixed rows' photos")
        }
        guard Self.devices.contains(device) else {
            throw XCTSkip("the overflow photos are taken on the 13-inch iPad and the 6.9-inch iPhone, not on \(device)")
        }
        let folder = URL(fileURLWithPath: out, isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return Setup(out: folder, device: device)
    }

    /// One launch in screenshot mode on 2026-10 (the 7th, a Wednesday) with the probe, in Japanese.
    private func launch(_ arguments: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--screenshot-mode", "--screenshot-month", "2026-10", "--screenshot-probe"] + arguments + Self.japanese
        app.launch()
        return app
    }

    private func element(_ app: XCUIApplication, _ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    private func stateLabel(_ app: XCUIApplication) -> String {
        let state = element(app, "span.state")
        return state.exists ? state.label : "-"
    }

    private func probeValue(_ app: XCUIApplication) -> String {
        let canvas = element(app, "ink-canvas")
        return canvas.exists ? (canvas.value as? String ?? "-") : "-"
    }

    /// `span.state`'s fields once `condition` holds, read every 0.4 s; the deadline is `timeout` s, read once more after
    /// it, and at least `reads` reads in all (docs/R1_4_1.md :463, R1_4_2_CONTRACT §1.5). nil otherwise.
    private func waitForStateCounted(_ app: XCUIApplication, timeout: TimeInterval, reads: Int = 6,
                                     _ condition: ([String: String]) -> Bool) -> [String: String]? {
        let state = element(app, "span.state")
        let deadline = Date().addingTimeInterval(timeout)
        var count = 0
        var pastDeadline = false
        while true {
            count += 1
            if state.exists {
                let read = fields(state.label)
                if condition(read) { return read }
            }
            if pastDeadline, count >= reads { return nil }
            if Date() >= deadline { pastDeadline = true }
            Thread.sleep(forTimeInterval: 0.4)
        }
    }

    /// Whether the probe's `ph` reached `least` (lu, less 0.5): the page's events read. Read every 0.4 s, once more after
    /// the deadline, at least `reads` reads.
    private func waitForRows(_ app: XCUIApplication, atLeast least: Double, timeout: TimeInterval, reads: Int = 6) -> Bool {
        let canvas = element(app, "ink-canvas")
        let deadline = Date().addingTimeInterval(timeout)
        var count = 0
        var pastDeadline = false
        while true {
            count += 1
            if canvas.exists, let raw = canvas.value as? String, let ph = Double(fields(raw)["ph"] ?? ""), ph >= least - Self.rowTolerance {
                return true
            }
            if pastDeadline, count >= reads { return false }
            if Date() >= deadline { pastDeadline = true }
            Thread.sleep(forTimeInterval: 0.4)
        }
    }

    /// The canvas at rest (`settledCounted`), and the same 1 s later (no late read of the window's pages or events moved
    /// it); tried three times. nil when it never held.
    private func steady(_ app: XCUIApplication) -> Settled? {
        for _ in 1...3 {
            guard let first = settledCounted(app) else { return nil }
            Thread.sleep(forTimeInterval: 1)
            guard let second = settledCounted(app) else { return nil }
            if Self.same(first, second) { return second }
        }
        return nil
    }

    /// The canvas once two reads 0.5 s apart agree on the probe's zoom, offset, height and strokes, the canvas's frame and
    /// `span.state`'s window and version; the deadline read once more after it and at least `reads` reads in all; nil
    /// otherwise.
    private func settledCounted(_ app: XCUIApplication, timeout: TimeInterval = 30, reads: Int = 8) -> Settled? {
        let canvas = element(app, "ink-canvas")
        let state = element(app, "span.state")
        let deadline = Date().addingTimeInterval(timeout)
        var last: Settled?
        var count = 0
        var pastDeadline = false
        while true {
            count += 1
            var now: Settled?
            if canvas.exists, let raw = canvas.value as? String, Double(fields(raw)["zoom"] ?? "") ?? 0 > 0, state.exists {
                let frame = canvas.frame
                let label = state.label
                if frame.width > 0 {
                    now = Settled(probe: fields(raw), raw: raw, stateRaw: label, state: fields(label), frame: frame)
                }
            }
            if let now, let previous = last, Self.same(previous, now) { return now }
            last = now
            if pastDeadline, count >= reads { return nil }
            if Date() >= deadline { pastDeadline = true }
            Thread.sleep(forTimeInterval: 0.5)
        }
    }

    private static func same(_ a: Settled, _ b: Settled) -> Bool {
        a.frame == b.frame
            && ["zoom", "ox", "oy", "ph", "pk", "ink"].allSatisfy { a.probe[$0] == b.probe[$0] }
            && ["path", "session", "kind", "focus", "first", "pages", "version", "hold", "shifts"].allSatisfy { a.state[$0] == b.state[$0] }
    }

    /// `key=value` pairs joined by `;` (the probe and `span.state`).
    private func fields(_ raw: String) -> [String: String] {
        var values: [String: String] = [:]
        for part in raw.split(separator: ";") {
            guard let equals = part.firstIndex(of: "=") else { continue }
            values[String(part[..<equals])] = String(part[part.index(after: equals)...])
        }
        return values
    }

    // MARK: Writing

    /// A line for the job: printed and logged, and appended to `<out>/lines/<device>.txt`.
    private func record(_ setup: Setup, _ line: String) {
        print(line)
        NSLog("%@", line)
        let folder = setup.out.appendingPathComponent("lines", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent("\(setup.device).txt")
        let data = Data((line + "\n").utf8)
        if let handle = try? FileHandle(forWritingTo: url) {
            handle.seekToEndOfFile()
            handle.write(data)
            handle.closeFile()
        } else {
            try? data.write(to: url)
        }
    }

    private static func number(_ value: Double) -> String {
        String(format: "%.2f", value)
    }

    /// "x,y,w,h" with one decimal (no spaces: the job splits the lines on them).
    private static func text(_ rect: CGRect) -> String {
        [rect.minX, rect.minY, rect.width, rect.height].map { String(format: "%.1f", Double($0)) }.joined(separator: ",")
    }
}
