import InkModel
import Layout
import PencilKit
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.8 integration glue (r18-w-int2; docs/R1_8_CONTRACT.md §2.1, §3.5, §3.12, §3.15; the integration's reviews R1/R2 must 1–3):
// role F's host shows role D's cards in their hosted form with role M's margin (`ReliefCardContent`), in a real window: one
// scroll (the frame's `CardScrollView`, over the content's own height), the margin's canvas handed to that scroll with
// 「指でも書く」, the margin written when the face goes and thrown away at the account question and after 「全て消す」, its page
// from iCloud taken in, the facts read again when the events change. Off the window: every page written is told
// (`PageSlot.didWrite`, the day index's feed), and the screen's new lines are where the contract puts them (read from the
// source in code only, as 1.7's `ItemWiringTests`).

@MainActor
final class ReliefCardGlueTests: XCTestCase {
    private var bed: CardMarginBed!
    private var window: UIWindow?
    private let d2 = DayKey(year: 2027, month: 3, day: 2)

    override func setUp() async throws {
        bed = try CardMarginBed("ReliefCardGlueTests")
    }

    override func tearDown() async throws {
        window?.isHidden = true
        window = nil
        bed?.tearDown()
        bed = nil
        PageSlot.didWrite = nil
    }

    private func openWindow() throws -> UIWindow {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        try XCTSkipIf(scene == nil, "no window scene")
        let window = UIWindow(windowScene: scene!)
        window.frame = CGRect(x: 0, y: 0, width: 820, height: 1180)
        window.isHidden = false
        self.window = window
        return window
    }

    private func values(events: [LayoutEvent], facts: @escaping (String) -> EventCardFacts?, live: ReliefCardLive,
                        discard: Bool = false) -> ReliefCardValues {
        ReliefCardValues(events: { events }, facts: facts, weekStart: .monday, opener: .none, openPages: [], near: [],
                         source: InkPageFiles(store: bed.store), table: nil, imageSource: nil, sync: bed.engine, live: live,
                         compact: false, holidayName: { _ in nil }, now: CardMarginBed.now, sampleMap: true, step: { _ in },
                         discardMargin: { discard })
    }

    private func spin(_ seconds: TimeInterval) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    private func all(_ view: UIView) -> [UIView] {
        [view] + view.subviews.flatMap(all)
    }

    private func host(_ values: ReliefCardValues, in window: UIWindow) -> (FlipCardController, FlipCardHostView) {
        let controller = FlipCardController()
        controller.reduceMotion = { true }
        controller.content = { subject, actions in AnyView(ReliefCardContent(subject: subject, actions: actions, values: values)) }
        let view = FlipCardHostView(frame: window.bounds)
        view.controller = controller
        controller.host = view
        values.live.host = controller
        window.addSubview(view)
        return (controller, view)
    }

    private func facts(_ id: String, title: String = "Glue", saved: Bool = true) -> EventCardFacts {
        let start = d2.startOfDay().addingTimeInterval(9 * 3600)
        return EventCardFacts(layoutId: id, externalId: saved ? "X1" : nil, calendarItemIdentifier: "e", occurrenceDate: start,
                              timeZone: nil, title: title, allDay: false, start: start, end: start.addingTimeInterval(3600),
                              location: nil, coordinate: nil, notes: "memo", url: nil, alarms: [], calendarId: "c",
                              calendarTitle: "Work", colorHex: "#2563eb", repeats: false, repeatShown: .none, hasAttendees: false,
                              writable: true, isSaved: saved)
    }

    /// Must 1: the day card scrolls once, in the frame (no scroll of D's own), over the content's height; the margin's canvas
    /// and 「指でも書く」 are the frame's scroll's; the canvas goes with the face.
    func testTheDayCardScrollsOnceInTheFrameWithTheMargin() throws {
        let window = try openWindow()
        let start = d2.startOfDay()
        let events = (0..<3).map { i in
            LayoutEvent(id: "e\(i)@1", title: "Glue \(i)", allDay: false, start: start.addingTimeInterval(Double(8 + i) * 3600),
                        end: start.addingTimeInterval(Double(9 + i) * 3600), colorHex: "#2563eb", calendarId: "c")
        }
        // Three events with long memos (the day card shows each memo whole): taller than any card.
        let memo = (1...60).map { "Line \($0) of the memo." }.joined(separator: "\n")
        let read: (String) -> EventCardFacts? = { [unowned self] id in
            var facts = self.facts(id)
            facts.notes = memo
            return facts
        }
        let live = ReliefCardLive()
        live.allowFinger = true
        let (controller, view) = host(values(events: events, facts: read, live: live), in: window)
        XCTAssertTrue(controller.open(ReliefCardOpening(subject: .day(d2, pressed: nil), source: .slab, from: nil)))
        spin(1.5)
        let scrolling = all(view).compactMap { $0 as? UIScrollView }
            .filter { !($0 is PKCanvasView) && !($0 is UITextView) && $0.isScrollEnabled }
        XCTAssertEqual(scrolling.count, 1, "one scroll: \(scrolling.map { String(describing: type(of: $0)) })")
        let scroll = try XCTUnwrap(scrolling.first as? CardScrollView, "the frame's")
        XCTAssertGreaterThan(scroll.contentSize.height, scroll.bounds.height, "the content's own height (three long memos and the margin)")
        let canvases = all(view).compactMap { $0 as? PKCanvasView }
        XCTAssertEqual(canvases.count, 1, "M's margin")
        XCTAssertTrue(view.scrollMargin === canvases.first, "the margin's canvas is the frame's scroll's")
        XCTAssertTrue(view.scrollFingerWrites, "「指でも書く」")
        controller.closeNow()
        spin(0.5)
        XCTAssertTrue(all(view).compactMap { $0 as? PKCanvasView }.isEmpty, "the margin went with the face")
        XCTAssertNil(view.scrollMargin)
    }

    /// Must 1: the event card in the frame has no scroll of its own either; the facts are read again when the events change.
    func testTheEventCardIsHostedAndReadsItsFactsAgain() throws {
        let window = try openWindow()
        let live = ReliefCardLive()
        var reads = 0
        var title = "Before"
        let read: (String) -> EventCardFacts? = { [unowned self] id in
            reads += 1
            return self.facts(id, title: title)
        }
        let (controller, view) = host(values(events: [], facts: read, live: live), in: window)
        controller.open(ReliefCardOpening(subject: .event("e@1"), source: .box, from: nil))
        spin(1.5)
        let scrolling = all(view).compactMap { $0 as? UIScrollView }
            .filter { !($0 is PKCanvasView) && !($0 is UITextView) && $0.isScrollEnabled }
        XCTAssertEqual(scrolling.count, 1)
        XCTAssertTrue(scrolling.first is CardScrollView)
        XCTAssertEqual(all(view).compactMap { $0 as? PKCanvasView }.count, 1, "M's margin in the event card")
        let before = reads
        title = "After"
        live.eventsChanged()
        spin(0.3)
        XCTAssertGreaterThan(reads, before, "the shown card read its facts again")
        XCTAssertEqual(controller.facesMade, 1, "the same face")
        controller.closeNow()
    }

    /// The margin is written when its face goes; thrown away while the account question is pending, and after 「全て消す」
    /// (`ReliefCardLive.discardMargins`).
    func testTheMarginIsWrittenOrThrownAway() throws {
        let window = try openWindow()
        for way in ["close", "account", "erase"] {
            let live = ReliefCardLive()
            let (controller, view) = host(values(events: [], facts: { _ in nil }, live: live, discard: way == "account"), in: window)
            controller.open(ReliefCardOpening(subject: .day(d2, pressed: nil), source: .slab, from: nil))
            spin(1.5)
            let canvas = try XCTUnwrap(all(view).compactMap { $0 as? PKCanvasView }.first, way)
            let delegate = try XCTUnwrap(canvas.delegate as? CardMarginCoordinator, way)
            var drawing = canvas.drawing
            drawing.strokes.append(CardMarginBed.pen(at: CGPoint(x: 100, y: 60)))
            canvas.drawing = drawing
            delegate.canvasViewDrawingDidChange(canvas)
            if way == "erase" { live.discardMargins() }
            controller.closeNow()
            spin(0.5)
            let lines = bed.engine.load(CardPageKey.dayCard(d2)).liveStrokes.count
            XCTAssertEqual(lines, way == "close" ? 1 : 0, way)
            view.removeFromSuperview()
            bed.tearDown()
            bed = try CardMarginBed("ReliefCardGlueTests")
        }
    }

    /// An open margin takes its page from iCloud (`SyncEngine.onRemoteUpdate` → `ReliefCardLive.pageArrived`); another page
    /// is not its.
    func testAnOpenMarginTakesItsPageFromICloud() throws {
        let window = try openWindow()
        let live = ReliefCardLive()
        let (controller, view) = host(values(events: [], facts: { _ in nil }, live: live), in: window)
        controller.open(ReliefCardOpening(subject: .day(d2, pressed: nil), source: .slab, from: nil))
        spin(1.5)
        let canvas = try XCTUnwrap(all(view).compactMap { $0 as? PKCanvasView }.first)
        XCTAssertEqual(canvas.drawing.strokes.count, 0)
        let other = bed.model(.day(d2))
        XCTAssertTrue(CardMarginBed.write(other, at: CGPoint(x: 80, y: 40)))
        var elsewhere = other.session.page
        elsewhere.pageId = CardPageKey.dayCard(d2.adding(days: 1))
        live.pageArrived(elsewhere)
        spin(0.2)
        XCTAssertEqual(canvas.drawing.strokes.count, 0, "another page")
        live.pageArrived(other.session.page)
        spin(0.3)
        XCTAssertEqual(canvas.drawing.strokes.count, 1, "its own page came")
        other.closeWithoutSaving()
        controller.closeNow()
    }

    /// The app's boundaries write the open margin (resigning active, the background), heard by `ReliefCardLive` itself.
    func testTheBoundariesWriteTheOpenMargin() throws {
        let window = try openWindow()
        let live = ReliefCardLive()
        let center = NotificationCenter()
        live.followBoundaries(index: ReliefDayIndex(fileURL: bed.directory.appendingPathComponent("relief-days.json"),
                                                    source: InkPageFiles(store: bed.store)), center: center)
        let (controller, view) = host(values(events: [], facts: { _ in nil }, live: live), in: window)
        controller.open(ReliefCardOpening(subject: .day(d2, pressed: nil), source: .slab, from: nil))
        spin(1.5)
        let canvas = try XCTUnwrap(all(view).compactMap { $0 as? PKCanvasView }.first)
        let delegate = try XCTUnwrap(canvas.delegate as? CardMarginCoordinator)
        var drawing = canvas.drawing
        drawing.strokes.append(CardMarginBed.pen(at: CGPoint(x: 100, y: 60)))
        canvas.drawing = drawing
        delegate.canvasViewDrawingDidChange(canvas)
        XCTAssertEqual(bed.engine.load(CardPageKey.dayCard(d2)).liveStrokes.count, 0, "not written yet")
        center.post(name: UIApplication.willResignActiveNotification, object: nil)
        spin(0.2)
        XCTAssertEqual(bed.engine.load(CardPageKey.dayCard(d2)).liveStrokes.count, 1, "written at the boundary, the card still open")
        XCTAssertTrue(controller.isShown)
        controller.closeNow()
    }

    /// Must 3: every page written through `PageSlot.persist` is told after the write (the day index's feed); a failed write
    /// is not.
    func testEveryPageWrittenIsTold() {
        var told: [String] = []
        PageSlot.didWrite = { told.append($0.pageId) }
        let page = InkPage.empty(pageId: "d-2027-03-02")
        XCTAssertEqual(PageSlot.persist(page, added: [], mode: .release, willWrite: { _ in }, write: { _ in }), .saved)
        XCTAssertEqual(told, ["d-2027-03-02"])
        struct Refused: Error {}
        _ = PageSlot.persist(page, added: [], mode: .release, willWrite: { _ in }, write: { _ in throw Refused() })
        XCTAssertEqual(told, ["d-2027-03-02"], "not written: not told")
    }

    /// Must 2 and §3.3: the band's and the header's new values set on the same views.
    func testTheBandAndTheHeaderTakeTheirNewValues() {
        var opened: [String] = [], contents: [String] = []
        let layout = AllDayBandLayout(kind: .week, days: [], tones: [], paperWidth: 1_400, gutter: 64, columnMinX: [], columnWidth: 190,
                                      laneCount: 0, bars: [], todayColumn: nil)
        let viewport = PaperViewport(offsetX: 0, zoom: 0.5, width: 700)
        let band = AllDayBandView(band: layout, viewport: viewport, pageHeight: 400, onBarTap: { _ in }, onColumnTap: { _ in })
            .reliefSpoken(open: { opened.append($0) }, content: { contents.append($0) })
        band.onBarSpokenOpen?("a")
        band.onBarSpokenContent?("b")
        XCTAssertEqual(opened, ["a"])
        XCTAssertEqual(contents, ["b"])
        var frames: [DayKey: CGRect] = [:]
        let day = DayLayoutEngine.layout(DayLayoutInput(day: d2, events: [], inkBottoms: [:], now: CardMarginBed.now))
        let header = StickyHeaderView(paper: .day(DayPaperContent(layout: day)), now: CardMarginBed.now, viewport: viewport,
                                      onDayTap: { _ in }, onMonthTap: { _ in })
            .reliefDateFrames { frames = $0 }
        header.onDateFrames?([d2: CGRect(x: 1, y: 2, width: 3, height: 4)])
        XCTAssertEqual(frames[d2], CGRect(x: 1, y: 2, width: 3, height: 4))
    }

    // MARK: - The screen's new lines

    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private static func code(_ relative: String) throws -> String {
        let text = try String(contentsOf: repository.appendingPathComponent(relative), encoding: .utf8)
        return String(WeekMemoSpanTests.codeOnly(text)).split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    private static func body(of head: String, in code: String) throws -> String {
        let start = try XCTUnwrap(code.range(of: head), "\(head) is in the file")
        var depth = 1
        var end = start.upperBound
        while end < code.endIndex, depth > 0 {
            if code[end] == "{" { depth += 1 } else if code[end] == "}" { depth -= 1 }
            end = code.index(after: end)
        }
        return String(code[start.upperBound..<end])
    }

    private static func count(_ needle: String, in code: String) -> Int {
        code.components(separatedBy: needle).count - 1
    }

    func testTheScreensNewLinesAreInTheirPlaces() throws {
        let code = try Self.code("Sources/TegakiCalendar/Views/CalendarRootScreen.swift")
        let appear = try Self.body(of: "private func appear() {", in: code)
        XCTAssertTrue(appear.contains("mediaAppear() reliefAppear() Task { await MediaSync.shared.syncNow(.launch) }"), appear)
        let erase = try Self.body(of: "private func eraseAllInk() {", in: code)
        XCTAssertTrue(erase.contains("itemDrag.discardUndo() reliefErased() guard !ScreenshotMode.isActive else {"), erase)
        let choose = try Self.body(of: "private func chooseAccount(_ choice: AccountChangeChoice) {", in: code)
        XCTAssertTrue(choose.hasSuffix("reliefAccountAnswered(choice) }"), choose)
        XCTAssertEqual(Self.count(".reliefSpoken(open: { openEdit(eventId: $0) }, content: { reliefOpenBar($0) })", in: code), 1)
        XCTAssertEqual(Self.count(".reliefDateFrames { frames in headerSwipe.dateFrames =", in: code), 1)
        XCTAssertEqual(Self.count(".onChange(of: scenePhase)", in: code), 3, "no watch of the scene phase added (EventFetchWiringTests)")
        XCTAssertEqual(Self.count("reliefAppear()", in: code), 2, "the call and the function")
        let index = try Self.body(of: "func reliefAppear() {", in: code)
        for line in ["index.follow(PaperItemsBoard.shared)", "live.followBoundaries(index: index)", "PageSlot.didWrite = {", "index.pageArrived(page) live.pageArrived(page) updated?(page)",
                     "index.pageRemoved(pageId) live.pageRemoved(pageId) deleted?(pageId)"] {
            XCTAssertTrue(index.contains(line), line)
        }
    }
}
