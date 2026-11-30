import UIKit
import XCTest

/// 1.4.4 (docs/R1_4_4_CONTRACT.md §5.5, §6.1, §3.2, §3.3; 0h-2, 0h-3, the owner's request of 2026-11-30): handwriting no
/// longer makes a row of a month or a year taller (`FixedRows`), seen through UIKit, PencilKit and the real SwiftUI screen
/// on an iPhone (build.yml's ui-tests, the iPhone 17; its steps are the `fixed-rows UI:` lines) — what the unit tests of
/// `FixedRows`, `SpanSession` and the canvas cannot touch: a finger's real stroke, the canvas's settle after it (0.3 s,
/// `InkCanvasView.settleDelay`), its call for room (the frozen `InkLedger.needsMoreRoom` still says a line past a cell's
/// bottom needs room, §3.3) and the screen's relayout that answers it (`relayout()` → `makePaper` on one page,
/// `SpanSession.relayoutPages` on the joined path). Four tests, one launch each, the month and the year on each path:
/// - one page (`--screenshot-span off`, `path=one`: the setting off) and the joined pages (`--screenshot-span on`,
///   `path=span`), each opened 3 times its opening zoom (`--screenshot-zoom 3`, so the line is long on the screen and its
///   centre well inside its cell) with the cell's area at the top left (`--screenshot-offset`, the focus page's lu on
///   either path);
/// - the month (2026-10, the demo's; Monday first): one finger, a vertical line in Saturday 10/10's column (x 1,100 lu)
///   from y 235 to 400 lu. The 10th's row is 175…350 lu (the rows of the demo month with its events read: 175, 175, 188,
///   175, 175, 175 — the separator line at 1,063, the paper 7,063 lu with its 6,000 lu notes area); the line's centre
///   (317.5) is in the 10th, its end 50 lu inside the 17th. An older version (the engine given every depth) makes the
///   10th's row about 240 lu (the line's end 225 lu down the row, half the nib, 12 more); 1.4.4 keeps it 175;
/// - the year (2026, the demo's; 60 lu rows but row 16, 96 for 10/16's four all-day events: the paper 1,896 lu): a
///   vertical line in March's column (x 300 lu, the left 45 % of the cell that handwriting has; March has no demo event)
///   from y 543 to 619 lu. The 10th's row is 540…600; the centre (581) is in the 10th, the end 19 lu inside the 11th. An
///   older version makes the 10th's row about 93 lu on every month (79 lu down the row, half the nib, 12 more); 1.4.4
///   keeps it 60.
///
/// Each test reads the screen before the line (the canvas and the window settled, two reads alike, with the demo's rows,
/// the events read: the probe's `ph` is 7,063 or 1,896), draws it, waits for one stroke more (the probe's `pk`, and
/// `span.state`'s `last=`, the newest stroke of the pages on the screen: `<page>:<cell>:minx=…:maxx=…`), checks that the
/// line went where the step needs it (the focus page holds it, in the upper cell: a line filed in the cell below would never
/// have asked for room, even on an older version), waits 1 s and reads again until two reads agree, then once more 1 s
/// later. The paper and the window are what they were before the line:
/// - the probe's `ph` and `pw` (the paper's — on the joined path the band's — height and width, lu: the rows' heights end
///   there; the month's notes area keeps its 6,000), its `zoom`, its content offset `ox` / `oy` (0.5 pt) and the canvas's
///   frame (nothing moved or scrolled);
/// - `span.state`'s window: `path`, `session`, `kind`, `focus`, `origin` (the focus page's left edge in the band), `first`,
///   `pages`, `shifts`, `stops` and `hold`. `span.state` has no row of its own: the band's `ph` is the rows' measure on the
///   joined path (the window's rows are lined up on every page, form ア for the month, the year's rows, so a row that grew
///   anywhere would make the band taller). Its `version` may move (the canvas's call for room composes the window again:
///   the same rows, `windowVersion` + 1, §3.3); the lines print it, no test reads it.
///
/// The app runs in its screenshot mode (no onboarding, no EventKit, nothing saved; the demo month 2026-10 and its events)
/// with `--screenshot-probe`, 「指でも書く」 on and already chosen (one finger writes), in Japanese, in portrait. A band point
/// (lu) is on screen at frame.minX + x · zoom − ox, frame.minY + y · zoom − oy; a page's x is `origin` further in the
/// band (0 on one page). An iPhone only (the UI test step's iPhone 17); elsewhere these skip. The waits read once more after
/// their deadline and count their reads (docs/R1_4_1.md :463, R1_4_2_CONTRACT §1.5).
@MainActor
final class FixedRowsUITests: XCTestCase {
    /// One test's page and line: the kind, the path, the focus page, the paper of the demo with its events read, the two
    /// cells the line crosses (`CellKey.raw`: "YYYY-MM-DD" for a month's day, "MM-DD" for a year's), the line in the focus
    /// page's lu and the paper point the canvas opens at (`--screenshot-offset`).
    private struct Case {
        let kind: String
        let joined: Bool
        let pageId: String
        let paperHeight: CGFloat
        let upperCell: String
        let lowerCell: String
        let from: CGPoint
        let to: CGPoint
        let offset: String

        var path: String { joined ? "span" : "one" }
        var name: String { "\(kind) \(joined ? "joined" : "one page")" }

        /// The month: Saturday 10/10's column of 2026-10 (Monday first: 1,000…1,200 lu), its row 175…350 lu, the 17th's
        /// below it. The line runs under the 10th's all-day lane (the 9th–13th's trip, 203…225 lu).
        static func month(joined: Bool) -> Case {
            Case(kind: "month", joined: joined, pageId: "m1-2026-10", paperHeight: 7063, upperCell: "2026-10-10", lowerCell: "2026-10-17",
                 from: CGPoint(x: 1100, y: 235), to: CGPoint(x: 1100, y: 400), offset: "900,150")
        }

        /// The year: March's column of 2026 (56 + 112 × 2 = 280…392 lu), the 10th's row 540…600 lu, the 11th's below it.
        static func year(joined: Bool) -> Case {
            Case(kind: "year", joined: joined, pageId: "y-2026", paperHeight: 1896, upperCell: "03-10", lowerCell: "03-11",
                 from: CGPoint(x: 300, y: 543), to: CGPoint(x: 300, y: 619), offset: "150,450")
        }
    }

    /// `span.state`'s fields that name the window: the same before the line and after it (not `version`, not `last`).
    private static let windowFields = ["path", "session", "kind", "focus", "origin", "first", "pages", "shifts", "stops", "hold"]
    /// The ratio to the opening zoom the tests open at (`--screenshot-zoom`): 0.86 on the iPhone 17 in portrait (its
    /// opening 402 ÷ 1,400 for a month and a year), under the largest zoom (4 × the fit).
    private static let zoomRatio = "3"
    /// How far (pt) the content offset may move between two reads that are "the same place".
    private static let offsetTolerance: CGFloat = 0.5
    /// A gesture whose synthesis took longer than this (s) beyond its own length met an overloaded simulator
    /// (YearTapUITests): it is tried once more.
    private let slowGesture: TimeInterval = 2.5

    // MARK: - Tests

    func testALineAcrossAMonthCellsBottomGrowsNoRowOnOnePage() throws {
        try skipUnlessPhone()
        lineAcrossTheBottom(.month(joined: false))
    }

    func testALineAcrossAMonthCellsBottomGrowsNoRowOnTheJoinedMonths() throws {
        try skipUnlessPhone()
        lineAcrossTheBottom(.month(joined: true))
    }

    func testALineAcrossAYearCellsBottomGrowsNoRowOnOnePage() throws {
        try skipUnlessPhone()
        lineAcrossTheBottom(.year(joined: false))
    }

    func testALineAcrossAYearCellsBottomGrowsNoRowOnTheJoinedYears() throws {
        try skipUnlessPhone()
        lineAcrossTheBottom(.year(joined: true))
    }

    // MARK: - The line

    /// The steps of the type's comment for one case.
    private func lineAcrossTheBottom(_ c: Case) {
        continueAfterFailure = false
        let name = c.name
        let app = launch(c)
        defer { app.terminate() }
        guard let start = waitForRows(app, c) else { return }
        let from = start.probe.screen(CGPoint(x: start.origin + c.from.x, y: c.from.y))
        let to = start.probe.screen(CGPoint(x: start.origin + c.to.x, y: c.to.y))
        log("\(name): the line \(c.from) → \(c.to) lu of \(c.pageId) (origin \(start.origin)), on the screen \(from) → \(to); "
            + "zoom \(start.probe.zoom), the canvas \(start.probe.frame)")
        let inside = start.probe.frame.insetBy(dx: 4, dy: 4)
        guard inside.contains(from), inside.contains(to) else {
            return XCTFail("\(name): the line \(from) → \(to) is outside the canvas \(start.probe.frame) (probe \(start.probe.raw))")
        }

        let length = hypot(to.x - from.x, to.y - from.y)
        var drawn: FixedRowsSnapshot?
        for attempt in 1...2 {
            waitUntilResponsive(canvasElement(in: app))
            let took = drag(in: app, from: from, to: to, velocity: 250)
            drawn = waitFor(app, timeout: 6, "\(name): the line") {
                $0.probe.pk == start.probe.pk + 1 && $0.state["last"] != start.state["last"]
            }
            log("\(name): drew (attempt \(attempt), \(seconds(took)), \(Int(length)) pt): \(drawn != nil ? "1 stroke more" : "NOT drawn")")
            if drawn != nil || took <= length / 250 + 0.2 + slowGesture { break }
            log("\(name): RETRY the line (the simulator was overloaded)")
        }
        keepScreenshot(app, "\(name) — drawn")
        guard let drawn else {
            return XCTFail("\(name): a finger stroke with the pen did not add a line (probe \(probe(app)?.raw ?? "-"); span.state \(stateLabel(app)))")
        }
        attach(drawn.stateRaw, "\(name) — span.state drawn")
        guard let last = FixedRowsNewest(drawn.state["last"] ?? "-") else {
            return XCTFail("\(name): span.state has no newest stroke (\(drawn.stateRaw))")
        }
        log("\(name): the newest stroke is in \(last.pageId) \(last.cell), x \(last.minX) … \(last.maxX) of its cell")
        XCTAssertEqual(drawn.probe.ink, start.probe.ink + 1, "\(name): the ledger holds one stroke more (\(start.probe.ink) → \(drawn.probe.ink))")
        XCTAssertEqual(last.pageId, c.pageId, "\(name): the focus page holds the line (\(drawn.state["last"] ?? "-"))")
        guard last.cell == c.upperCell else {
            return XCTFail("\(name): the line is filed in \(last.cell), not in \(c.upperCell): its centre was not in the upper cell, so it "
                           + "never crossed a bottom this test can read (\(c.lowerCell) is the cell below; \(drawn.state["last"] ?? "-"))")
        }

        // The canvas settles (0.3 s), asks for room and the screen lays the page or the window out again.
        Thread.sleep(forTimeInterval: 1)
        guard let after = waitFor(app, timeout: 8, "\(name): settled 1 s after the line", until: { $0.probe.pk == drawn.probe.pk }) else {
            return XCTFail("\(name): the canvas never settled after the line (probe \(probe(app)?.raw ?? "-"); span.state \(stateLabel(app)))")
        }
        keepScreenshot(app, "\(name) — 1 s after")
        attach(after.stateRaw, "\(name) — span.state 1 s after")
        Thread.sleep(forTimeInterval: 1)
        let later = waitFor(app, timeout: 8, "\(name): settled 2 s after the line", until: { $0.probe.pk == drawn.probe.pk })
        log("\(name): ph \(start.probe.number("ph")) → \(after.probe.number("ph")) (1 s) → \(later.map { "\($0.probe.number("ph"))" } ?? "-") (2 s); "
            + "zoom \(start.probe.zoom) → \(after.probe.zoom); offset \(start.probe.offset) → \(after.probe.offset); "
            + "version \(start.state["version"] ?? "-") → \(after.state["version"] ?? "-")")
        log("\(name): before span.state \(start.stateRaw); probe \(start.probe.raw)")
        log("\(name): after span.state \(after.stateRaw); probe \(after.probe.raw)")

        // The checks below are independent: each one reports.
        continueAfterFailure = true
        assertSamePaper(after, as: start, "\(name), 1 s after the line")
        if let later {
            assertSamePaper(later, as: start, "\(name), 2 s after the line")
        } else {
            XCTFail("\(name): the canvas did not settle 2 s after the line (probe \(probe(app)?.raw ?? "-"); span.state \(stateLabel(app)))")
        }
        let grew = after.probe.paperHeight - start.probe.paperHeight
        log("\(name): \(abs(grew) <= 0.001 ? "no row grew" : "the paper moved by \(grew) lu (an older version's look: a row grew)")")
    }

    /// The paper and the window of `now` are those of `start` (the type's comment): the probe's `ph`, `pw`, `zoom`, offset
    /// and frame, and `span.state`'s window fields.
    private func assertSamePaper(_ now: FixedRowsSnapshot, as start: FixedRowsSnapshot, _ name: String) {
        XCTAssertEqual(now.probe.paperHeight, start.probe.paperHeight, accuracy: 0.001,
                       "\(name): the paper's height (ph, lu) is what it was: no row grew (\(start.probe.paperHeight) → \(now.probe.paperHeight))")
        XCTAssertEqual(now.probe.paperWidth, start.probe.paperWidth, accuracy: 0.001, "\(name): the paper's width (pw, lu)")
        XCTAssertEqual(now.probe.zoom, start.probe.zoom, accuracy: 0.00001, "\(name): the zoom (\(start.probe.zoom) → \(now.probe.zoom))")
        XCTAssertEqual(now.probe.offset.x, start.probe.offset.x, accuracy: Self.offsetTolerance, "\(name): ox, the paper did not move")
        XCTAssertEqual(now.probe.offset.y, start.probe.offset.y, accuracy: Self.offsetTolerance, "\(name): oy, the paper did not move")
        XCTAssertEqual(now.probe.frame, start.probe.frame, "\(name): the canvas's frame")
        for field in Self.windowFields {
            XCTAssertEqual(now.state[field], start.state[field], "\(name): span.state's \(field) (\(start.stateRaw) → \(now.stateRaw))")
        }
    }

    // MARK: - Launching and reading

    private func skipUnlessPhone() throws {
        try XCTSkipIf(UIDevice.current.userInterfaceIdiom != .phone, "the fixed rows' UI tests are for an iPhone")
    }

    /// The month page of 2026-10 or the year page of 2026 on `c`'s path, 3 times its opening zoom at `c`'s offset, in
    /// Japanese, 「指でも書く」 on and already chosen (YearTapUITests), in portrait.
    private func launch(_ c: Case) -> XCUIApplication {
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchArguments = [
            "--screenshot-mode", "--screenshot-month", "2026-10", "--screenshot-page", c.kind,
            "--screenshot-span", c.joined ? "on" : "off", "--screenshot-probe",
            "--screenshot-zoom", Self.zoomRatio, "--screenshot-offset", c.offset,
            "-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP",
            "-allowFingerDrawing", "YES", "-allowFingerDrawingChosen", "YES",
        ]
        app.launch()
        log("\(c.name): launched \(app.launchArguments.joined(separator: " "))")
        return app
    }

    /// The canvas on `c`'s path with the demo's rows (the probe's `ph` is `c.paperHeight`: the page's events read, and on
    /// the joined path the window of more than one page), settled. Fails and gives nil otherwise.
    private func waitForRows(_ app: XCUIApplication, _ c: Case) -> FixedRowsSnapshot? {
        let name = c.name
        let canvas = canvasElement(in: app)
        guard canvas.waitForExistence(timeout: 30) || canvas.exists else {
            log("\(name): no 「ink-canvas」 element. Elements:\n\(app.debugDescription)")
            XCTFail("\(name): the canvas probe (--screenshot-probe) is missing")
            return nil
        }
        log("\(name): waited \(waitUntilResponsive(canvas)) s for the app to answer quickly")
        guard let start = waitFor(app, timeout: 30, "\(name): the \(c.kind) with its rows", until: { snapshot in
            snapshot.state["path"] == c.path && snapshot.state["kind"] == c.kind && snapshot.state["focus"] == c.pageId
                && (c.joined ? snapshot.pages > 1 : snapshot.pages == 1)
                && abs(snapshot.probe.paperHeight - c.paperHeight) < 0.5
        }) else {
            log("\(name): Elements:\n\(app.debugDescription)")
            XCTFail("\(name): the screen did not settle on path=\(c.path) with the demo \(c.kind)'s rows (ph \(c.paperHeight)) "
                    + "(probe \(probe(app)?.raw ?? "-"); span.state \(stateLabel(app)))")
            return nil
        }
        log("\(name): window=\(app.windows.firstMatch.frame) canvas=\(start.probe.frame) span.state \(start.stateRaw); probe \(start.probe.raw)")
        keepScreenshot(app, "\(name) — start")
        return start
    }

    private func canvasElement(in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: "ink-canvas").firstMatch
    }

    private func stateElement(in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: "span.state").firstMatch
    }

    private func probe(_ app: XCUIApplication) -> FixedRowsProbe? {
        let canvas = canvasElement(in: app)
        guard canvas.exists, let raw = canvas.value as? String else { return nil }
        return FixedRowsProbe(raw: raw, frame: canvas.frame)
    }

    private func stateLabel(_ app: XCUIApplication) -> String {
        let state = stateElement(in: app)
        return state.exists ? state.label : "-"
    }

    /// `span.state` and the probe now; nil while either is missing or the canvas has no zoom yet.
    private func snapshot(_ app: XCUIApplication) -> FixedRowsSnapshot? {
        let label = stateLabel(app)
        guard label != "-", let probe = probe(app), probe.isReady else { return nil }
        return FixedRowsSnapshot(stateRaw: label, probe: probe)
    }

    /// Polls every 0.3 s until `until` holds on two reads in a row that agree (`isAlike`). The deadline is `timeout` s; it
    /// reads once more after it, and the reads are counted: at least `reads` in all, so a runner slow to answer the
    /// queries gets as many as a quick one. nil (logged) otherwise.
    private func waitFor(_ app: XCUIApplication, timeout: TimeInterval, reads: Int = 6, _ what: String,
                         until: (FixedRowsSnapshot) -> Bool) -> FixedRowsSnapshot? {
        let deadline = Date().addingTimeInterval(timeout)
        var previous: FixedRowsSnapshot?
        var last: FixedRowsSnapshot?
        var count = 0
        var pastDeadline = false
        while true {
            let now = snapshot(app)
            count += 1
            if let now {
                last = now
                if until(now), let previous, until(previous), now.isAlike(previous) { return now }
            }
            previous = now
            if pastDeadline, count >= reads { break }
            if Date() >= deadline { pastDeadline = true }
            Thread.sleep(forTimeInterval: 0.3)
        }
        log("\(what): not within \(seconds(timeout)) and \(count) reads; span.state \(last?.stateRaw ?? "-"); probe \(last?.probe.raw ?? "-")")
        return nil
    }

    // MARK: - Gestures, waiting, logs (as SpanMonthYearUITests)

    /// One finger: down at `from` (screen points), 0.05 s still, to `to` at `velocity` pt/s, `hold` s still, up.
    /// Returns how long the synthesis took.
    @discardableResult
    private func drag(in app: XCUIApplication, from: CGPoint, to: CGPoint, velocity: CGFloat, hold: TimeInterval = 0.05) -> TimeInterval {
        let origin = app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0))
        let start = origin.withOffset(CGVector(dx: from.x, dy: from.y))
        let end = origin.withOffset(CGVector(dx: to.x, dy: to.y))
        let started = Date()
        start.press(forDuration: 0.05, thenDragTo: end, withVelocity: XCUIGestureVelocity(rawValue: velocity), thenHoldForDuration: hold)
        return Date().timeIntervalSince(started)
    }

    /// Waits (at most `timeout` seconds) until a query of `element` answers within 1 s (a freshly booted simulator
    /// can be busy for a minute or two). Returns the seconds waited, rounded.
    @discardableResult
    private func waitUntilResponsive(_ element: XCUIElement, timeout: TimeInterval = 60) -> Int {
        let start = Date()
        while Date().timeIntervalSince(start) < timeout {
            let queried = Date()
            _ = element.frame
            if Date().timeIntervalSince(queried) < 1 { break }
            Thread.sleep(forTimeInterval: 1)
        }
        return Int(Date().timeIntervalSince(start).rounded())
    }

    private func keepScreenshot(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func attach(_ text: String, _ name: String) {
        let attachment = XCTAttachment(string: text)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func seconds(_ value: TimeInterval) -> String {
        String(format: "%.2f s", value)
    }

    private func log(_ line: String) {
        print("fixed-rows UI: \(line)")
        NSLog("fixed-rows UI: %@", line)
    }
}

// MARK: - What the screen reads out

/// `key=value` pairs joined by `;` (the probe and `span.state`); a value may hold `=` and `:` (`last=`).
private func fixedRowsFields(_ raw: String) -> [String: String] {
    var values: [String: String] = [:]
    for part in raw.split(separator: ";") {
        guard let equals = part.firstIndex(of: "=") else { continue }
        values[String(part[..<equals])] = String(part[part.index(after: equals)...])
    }
    return values
}

/// The canvas's probe (`InkCanvasView.Coordinator.probeValue()`): on the joined path `page=` is the band's own id,
/// `ox` / `oy` and `pw` / `ph` are the band's, `pk` / `ink` the band's strokes.
private struct FixedRowsProbe {
    let raw: String
    /// The canvas on screen.
    let frame: CGRect
    let values: [String: String]

    init(raw: String, frame: CGRect) {
        self.raw = raw
        self.frame = frame
        values = fixedRowsFields(raw)
    }

    /// A number of the probe (0 when it is missing or not a number).
    func number(_ key: String) -> CGFloat {
        values[key].flatMap { Double($0) }.map { CGFloat($0) } ?? 0
    }

    var zoom: CGFloat { number("zoom") }
    var offset: CGPoint { CGPoint(x: number("ox"), y: number("oy")) }
    var pk: Int { values["pk"].flatMap { Int($0) } ?? -1 }
    var ink: Int { values["ink"].flatMap { Int($0) } ?? -1 }
    /// The paper's (the band's) height and width, lu.
    var paperHeight: CGFloat { number("ph") }
    var paperWidth: CGFloat { number("pw") }
    var isReady: Bool { zoom > 0 && frame.width > 0 && frame.height > 0 }

    /// A band point (lu) on screen (pt).
    func screen(_ band: CGPoint) -> CGPoint {
        CGPoint(x: frame.minX + band.x * zoom - offset.x, y: frame.minY + band.y * zoom - offset.y)
    }
}

/// One read of `span.state` (`ScreenPaths.stateLabel`) with the probe of the same moment.
private struct FixedRowsSnapshot {
    let stateRaw: String
    let state: [String: String]
    let probe: FixedRowsProbe

    init(stateRaw: String, probe: FixedRowsProbe) {
        self.stateRaw = stateRaw
        state = fixedRowsFields(stateRaw)
        self.probe = probe
    }

    /// The focus page's left edge in the band (lu); 0 on one page.
    var origin: CGFloat { state["origin"].flatMap { Double($0) }.map { CGFloat($0) } ?? 0 }
    var pages: Int { state["pages"].flatMap { Int($0) } ?? -1 }

    /// The same window and the same paper: `span.state` as a whole (its version moves with each composition), the probe's
    /// zoom, offset, height, frame and strokes.
    func isAlike(_ other: FixedRowsSnapshot) -> Bool {
        stateRaw == other.stateRaw && probe.zoom == other.probe.zoom && probe.offset == other.probe.offset
            && probe.paperHeight == other.probe.paperHeight && probe.frame == other.probe.frame
            && probe.pk == other.probe.pk && probe.ink == other.probe.ink
    }
}

/// `last=<page>:<cell>:minx=<lu>:maxx=<lu>`: the newest stroke of the pages on the screen, its x range in its own cell.
private struct FixedRowsNewest {
    let pageId: String
    let cell: String
    let minX: CGFloat
    let maxX: CGFloat

    init?(_ raw: String) {
        let parts = raw.split(separator: ":").map(String.init)
        guard parts.count >= 4, let minPart = parts.first(where: { $0.hasPrefix("minx=") }),
              let maxPart = parts.first(where: { $0.hasPrefix("maxx=") }),
              let minX = Double(minPart.dropFirst(5)), let maxX = Double(maxPart.dropFirst(5)) else { return nil }
        pageId = parts[0]
        cell = parts[1]
        self.minX = CGFloat(minX)
        self.maxX = CGFloat(maxX)
    }
}
