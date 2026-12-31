import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.11, §18.3 S8; role B): the band's lines of the screen, read from the source in code only
// (`WeekMemoSpanTests.codeOnly`, as `ItemWiringTests`): what no unit test can press.

@MainActor
final class BandInkWiringTests: XCTestCase {
    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private func code(_ relative: String) throws -> String {
        let text = try String(contentsOf: Self.repository.appendingPathComponent("Sources/TegakiCalendar/" + relative), encoding: .utf8)
        return String(WeekMemoSpanTests.codeOnly(text)).split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    private func body(of head: String, in code: String) throws -> String {
        let start = try XCTUnwrap(code.range(of: head), "\(head) is in the file")
        var depth = 1
        var end = start.upperBound
        while end < code.endIndex, depth > 0 {
            if code[end] == "{" { depth += 1 } else if code[end] == "}" { depth -= 1 }
            end = code.index(after: end)
        }
        return String(code[start.upperBound..<end])
    }

    private func count(_ needle: String, in code: String) -> Int { code.components(separatedBy: needle).count - 1 }

    private static let screen = "Views/CalendarRootScreen.swift"

    /// The band's canvas is on the band of the screen, and only there; the paper's height knows its row.
    func testTheBandIsWrittenOnOnTheScreen() throws {
        let code = try code(Self.screen)
        XCTAssertEqual(count(".bandInk(bandInkHost)", in: code), 1)
        XCTAssertEqual(count("bandInkRoom(size)", in: try body(of: "private func updatePaperArea(_ size: CGSize) {", in: code)), 1)
        XCTAssertEqual(count(".onChange(of: bandInkRoom(area.size)) { updatePaperArea(area.size) }", in: code), 1)
        // 0r-29: the frozen canvas is not used a second time.
        XCTAssertFalse(try self.code("Views/AllDayInkCanvas.swift").contains("InkCanvasView("))
    }

    /// The band is on before the first page opens, so its first page is read; never in the screenshot procedure (1.7's photos).
    func testTheBandIsOnBeforeTheFirstPageOpens() throws {
        let code = try code(Self.screen)
        let appear = try body(of: "private func appear() {", in: code)
        let on = try XCTUnwrap(appear.range(of: "bandInkAppear()"))
        let opens = try XCTUnwrap(appear.range(of: "show(kind: kind, focus: focus)"))
        XCTAssertLessThan(on.lowerBound, opens.lowerBound)
        XCTAssertTrue(try body(of: "private func bandInkAppear() {", in: code).contains("paths.band.isOn = { ReliefFeatures.bandInk && ScreenshotMode.showsBandInk() }"))
        // The band's own note of ink is not the paper's: it comes after the paths' own.
        let paths = try XCTUnwrap(appear.range(of: "paths.onOwnInk = {"))
        XCTAssertLessThan(paths.lowerBound, on.lowerBound)
        let made = try body(of: "private func bandInkAppear() {", in: code)
        XCTAssertTrue(made.contains("let ownInk = paths.onOwnInk paths.onOwnInk = { at in ownInk?(at) undoLine.paperInk() } paths.band.onOwnInk = { ownInk?($0) }"))
    }

    /// ↶ ↷ ask the line right before the paper's trigger, after the item's and the event's own.
    func testUndoAsksTheLineBeforeThePaper() throws {
        let code = try code(Self.screen)
        XCTAssertTrue(try body(of: "private func undo() {", in: code)
            .contains("if itemDrag.undo() { return } if eventDrag.undo() { return } if undoLine.takesUndo() { return } undoTrigger += 1"))
        XCTAssertTrue(try body(of: "private func redo() {", in: code).contains("if undoLine.takesRedo() { return } redoTrigger += 1"))
        XCTAssertEqual(count("undoLine.paperInk()", in: code), 2, "the one page's writer and the window's")
        XCTAssertTrue(try body(of: "private func historyChanged(canUndo newCanUndo: Bool, canRedo newCanRedo: Bool) {", in: code)
            .hasPrefix(" undoLine.paperHistory("), "before the guard: every report counts")
        XCTAssertEqual(count(".undoing(alsoItem: itemMirror.undoable) .undoing(line: undoLine.buttons, readOnly: readOnly)", in: code), 2, "the bar and the folded bar")
        XCTAssertTrue(code.contains("undoLine.isCovered = { [flipCard] in flipCard.isShown }"))
    }

    /// The parts of three roles meet in the screen: one row of ↶ ↷ for the paper, the band and the cards' margins (before the line asks
    /// whether a card is up), the settings' row asks the band's question once its sheet is gone and is there only with such handwriting,
    /// the days' cards and VoiceOver read the band's pages too, and
    /// the band's relief is the band's own (inside the writable row, which draws the band three times).
    func testTheBandMeetsTheCardsAndTheSettings() throws {
        let code = try code(Self.screen)
        XCTAssertTrue(try body(of: "private func bandInkAppear() {", in: code)
            .contains("undoLine.attach(ink) undoLine.use(reliefLive.undoBook) undoLine.isCovered = "))
        XCTAssertEqual(count(".restoringBand(bandRestoreAsk)", in: code), 1)
        XCTAssertEqual(try body(of: "private var bandRestoreAsk: (() -> Void)? {", in: code),
                       " guard bandRestore.has(on: bandRestorePage, laneCount: ownBandLanes) else { return nil } return { showSettings = false "
                       + "Task { @MainActor in try? await Task.sleep(for: .seconds(Self.sheetGap)) askBandRestore() } } }")
        XCTAssertEqual(count("openPages: { reliefWithoutTapsDot(paths.openPages) }", in: code), 1)
        XCTAssertTrue(try body(of: "private func reliefDayContents(_ days: Set<DayKey>, joined: Bool) -> [DayKey: DaySpokenContents] {", in: code)
            .contains("openPages: paths.openPages,"))
        XCTAssertEqual(count(".inRelief(reliefStyle(joined: paths.path != .onePage)) .bandInk(bandInkHost)", in: code), 1)
        // The writing hand opens nothing from the band (§3.2, §3.11).
        XCTAssertTrue(try body(of: "private var bandInkHost: BandInkHost? {", in: code)
            .contains("pencil: BandPencil(writes: { [pencilRecency] in pencilRecency.pencilWrites(within: $0) }, handTapped: { [pencilRecency] in pencilRecency.tapIsTheWritingHands }, handDoubleTapped: { [pencilRecency] in pencilRecency.doubleTapIsTheWritingHands }, twoStrokes: { [pencilRecency] in pencilRecency.tapIsOneOfTwoStrokes }, tappedAgain: { [pencilRecency] in pencilRecency.tappedAgain }, whenNoStrokeFollows: { [pencilRecency] in pencilRecency.whenNoStrokeFollows($0) }, tapped: { [pencilRecency] in pencilRecency.uptime() - pencilRecency.tapsBegan.time }, marks: { [pencilRecency] in pencilRecency.marks(ofTapAt: $0, zoom: $1, taps: $2) }), tapWaits: tapWaitsForAStroke)"))
        XCTAssertTrue(try body(of: "private func reliefOpenBar(_ eventId: String) {", in: code)
            .hasPrefix(" guard !pencilRecency.pencilWrites(within: ReliefNumbers.pencilQuiet), !eventDrag.tap(on: eventId) else { return paths.bandInk.takeTapsDot() }"),
                      "nothing opens, and the tap's dot goes all the same")
    }

    /// The screenshot procedure: the writable row with `--screenshot-relief on` only, its sample handwriting with `--screenshot-band-ink`.
    func testTheScreenshotsBand() throws {
        func config(_ arguments: [String]) throws -> ScreenshotMode.Config {
            try XCTUnwrap(ScreenshotMode.parse(["app", "--screenshot-mode", "--screenshot-month", "2026-10"] + arguments))
        }
        XCTAssertTrue(ScreenshotMode.showsBandInk(nil), "a person's")
        XCTAssertFalse(ScreenshotMode.showsBandInk(try config([])), "1.7's photo")
        XCTAssertTrue(ScreenshotMode.showsBandInk(try config(["--screenshot-relief", "on"])))
        let paths = try self.code("Span/ScreenPaths.swift")
        XCTAssertEqual(count("return screenshot ? sampleBand(pageId) : sync.load(pageId)", in: paths), 1)
        XCTAssertTrue(try body(of: "private func sampleBand(_ pageId: String) -> InkPage {", in: paths).contains("guard let shot, shot.bandInk else { return InkPage(pageId: pageId) }"))
    }

    /// A restore is a write: read only stops it, and it goes through the one function that saves the band first.
    func testARestoreIsGated() throws {
        let code = try code(Self.screen)
        let restore = try body(of: "private func restoreBand(_ ids: Set<String>, of pageId: String) {", in: code)
        XCTAssertTrue(restore.hasPrefix(" guard isAllowed(.draw) else { blocked(.draw); return } switch paths.restoreBand("))
        XCTAssertTrue(restore.contains("case .restored: undoLine.redoEnds() relayout() "), "no ↷ writes one of these lines on the paper again")
        XCTAssertEqual(count("BandRestore.restore(", in: try self.code("Views/BandRestore.swift")), 1)
        XCTAssertEqual(count(".onChange(of: offeredBandLines.isEmpty) { if offeredBandLines.isEmpty { bandRestore.rowGone() } }", in: code), 1)
        XCTAssertEqual(try body(of: "private var bandRestorePage: InkPage? {", in: code), " !readOnly && paths.band.isShown ? paths.bandGridPage : nil }")
        XCTAssertEqual(count("bandRestore.offered(on: bandRestorePage, ", in: code), 1)
        XCTAssertEqual(count("bandRestore.ask(on: bandRestorePage, ", in: code), 1)
    }

    func testThePDFHasTheBandsHandwriting() throws {
        let export = try body(of: "private func runExport(_ exportKind: ExportKind) {", in: try code(Self.screen))
        let band = try XCTUnwrap(export.range(of: "builder.band = paths.bandGridPage.flatMap { paths.pdfBand(of: $0.pageId) }"))
        let first = try XCTUnwrap(export.range(of: "builder.exportPDF("))
        XCTAssertLessThan(band.lowerBound, first.lowerBound)
    }
}
