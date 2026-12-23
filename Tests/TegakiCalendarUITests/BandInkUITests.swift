import UIKit
import XCTest

/// 1.8 (docs/R1_8_CONTRACT.md §5.5, §3.11, 0r-41): writing on the all-day row with a finger on the real screen of an iPhone (build.yml's
/// ui-tests, iPhone 17; 「指でも書く」 on), as `ReliefCardUITests` launches it.
///
/// 1. `testAFingersLineOnTheWeeksAllDayRowIsTheRowsAndUndoTakesItBack`: a line in 10/6's column (no all-day event) → `band.probe` has one
///    line more, the paper under it none; 「元に戻す」 takes it back.
/// 2. `testADayWithoutEventsHasAnAllDayRowToWriteOn`: the day of 10/7 without the demo's events (`--screenshot-empty`) → the row is there, at
///    least 48 pt high (`BandInkLayout.minWritablePoints`).
@MainActor
final class BandInkUITests: ReliefUITestCase {
    /// The least writable height (§3.11).
    private static let leastHeight: CGFloat = 48
    private static let phoneOnly = "the iPhone's form (§5.5)"

    func testAFingersLineOnTheWeeksAllDayRowIsTheRowsAndUndoTakesItBack() throws {
        try XCTSkipIf(UIDevice.current.userInterfaceIdiom == .pad, Self.phoneOnly)
        let app = launch(page: "week", at: Paper.weekTuesday, fingerWrites: true)
        defer { app.terminate() }
        let paper = try settled(app)
        let before = try row(app)

        // From 20 to 80 % of 10/6's column, down the middle of the row.
        let y = before.frame.midY
        let from = CGPoint(x: before.x(Paper.weekX(column: 1, across: 0.2)), y: y), to = CGPoint(x: before.x(Paper.weekX(column: 1, across: 0.8)), y: y)
        XCTAssertTrue(before.frame.contains(from) && before.frame.contains(to), "10/6's column is on the screen: \(text(from)) → \(text(to)) in \(text(of: before.frame))")
        log("write: \(text(from)) → \(text(to)) on the row \(text(of: before.frame))")
        coordinate(app, from).press(forDuration: 0.05, thenDragTo: coordinate(app, to))
        var after = before
        let written = wait(.ink) {
            after = self.lookAtRow(app) ?? after
            return after.lines == before.lines + 1 && after.drawn == before.drawn + 1 && !after.busy
        }
        keepScreenshot(app, "relief — a line on the all-day row")
        XCTAssertTrue(written, "one line more on the row (\(before.raw) → \(after.raw))")
        XCTAssertEqual(try settled(app).strokes, paper.strokes, "no line on the paper under the row")

        let undo = app.buttons.matching(NSPredicate(format: "label == %@", Words.undo)).firstMatch
        // On an iPhone it stands past the right end of the bar: `tap()` scrolls the bar to it.
        XCTAssertTrue(wait(.ink) { undo.exists }, "the bar has 「\(Words.undo)」")
        log("press: 「\(Words.undo)」")
        undo.tap()
        let undone = wait(.ink) {
            after = self.lookAtRow(app) ?? after
            return after.lines == before.lines && after.drawn == before.drawn && !after.busy
        }
        XCTAssertTrue(undone, "「\(Words.undo)」 took the line back (\(after.raw))")
        XCTAssertEqual(try settled(app).strokes, paper.strokes, "and nothing of the paper")
    }

    func testADayWithoutEventsHasAnAllDayRowToWriteOn() throws {
        try XCTSkipIf(UIDevice.current.userInterfaceIdiom == .pad, Self.phoneOnly)
        let app = launch(page: "day", at: .zero, fingerWrites: true, extra: ["--screenshot-empty"])
        defer { app.terminate() }
        let paper = try settled(app)
        XCTAssertEqual(paper.page, "d-2026-10-07")
        let row = try row(app)
        log("row: \(text(of: row.frame)): \(row.raw)")
        keepScreenshot(app, "relief — the all-day row of a day without events")
        XCTAssertGreaterThanOrEqual(row.frame.height, Self.leastHeight, "the row can be written on (\(text(of: row.frame)))")
        XCTAssertGreaterThanOrEqual(row.number("height"), Self.leastHeight, "its canvas too (\(row.raw))")
        XCTAssertLessThanOrEqual(row.frame.maxY, paper.frame.minY + 1, "it stands over the paper, not on it (\(text(of: paper.frame)))")
    }

    // MARK: - The row

    /// The all-day row's probe (`AllDayInkCoordinator.probeValue()`).
    private struct Row {
        let raw: String
        let frame: CGRect
        private let values: [String: String]

        init(raw: String, frame: CGRect) {
            self.raw = raw
            self.frame = frame
            values = ReliefUIScreen.fields(raw)
        }

        func number(_ key: String) -> CGFloat { values[key].flatMap { Double($0) }.map { CGFloat($0) } ?? 0 }
        /// The live lines of its page, and those its canvas draws.
        var lines: Int { values["ink"].flatMap { Int($0) } ?? -1 }
        var drawn: Int { values["pk"].flatMap { Int($0) } ?? -1 }
        var busy: Bool { values["busy"] != "0" }
        /// An x of the page (lu) on the screen (pt).
        func x(_ lu: CGFloat) -> CGFloat { frame.minX + lu * number("zoom") - number("ox") }
    }

    private func lookAtRow(_ app: XCUIApplication) -> Row? {
        guard let element = snapshot(app, Ids.band), let raw = element.value as? String else { return nil }
        return Row(raw: raw, frame: element.frame)
    }

    /// The row once it is there and at rest.
    private func row(_ app: XCUIApplication) throws -> Row {
        var last: Row?
        let there = wait(.launch) {
            last = self.lookAtRow(app)
            return last.map { $0.lines >= 0 && !$0.busy } ?? false
        }
        if !there { log("no 「\(Ids.band)」: \(app.debugDescription)") }
        XCTAssertTrue(there, "the all-day row (\(last?.raw ?? "no 「\(Ids.band)」"))")
        return try XCTUnwrap(last)
    }
}
