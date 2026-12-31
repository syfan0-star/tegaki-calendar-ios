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
// from iCloud taken in, the facts read again when the events change, ↶ ↷ on the margin, the card that follows its event under a new
// id, the pages read again when their items change. Off the window: a label's page that is not open edited through the save path,
// where 「元のページで見る」 goes, every page written is told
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
        ReliefCardValues(events: { events }, facts: facts, weekStart: .monday, opener: .none, openPages: { [] }, near: { [] },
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

    /// §3.5 「シートの間」: the event of the card got another id (its time moved): the same face goes on with it, its margin open, its
    /// new facts shown and its actions on the new id.
    func testTheCardGoesOnWithItsEventUnderANewId() throws {
        let window = try openWindow()
        let live = ReliefCardLive()
        let start = d2.startOfDay().addingTimeInterval(9 * 3600)
        func event(_ id: String) -> LayoutEvent {
            LayoutEvent(id: id, title: "Glue", allDay: false, start: start, end: start.addingTimeInterval(3600), colorHex: "#2563eb", calendarId: "c")
        }
        var events = [event("e@1"), event("other@1")]
        var read: [String] = []
        var values = values(events: [], facts: { [unowned self] id in
            read.append(id)
            var facts = self.facts(id)
            if id.hasPrefix("other") { facts.externalId = "X2" }
            return facts
        }, live: live)
        values.events = { events }
        let (controller, view) = host(values, in: window)
        controller.open(ReliefCardOpening(subject: .event("e@1"), source: .box, from: nil, steps: [.event("e@1"), .event("other@1")]))
        spin(1.5)
        let canvas = try XCTUnwrap(all(view).compactMap { $0 as? PKCanvasView }.first)
        XCTAssertEqual(live.knownEvents, ["e@1", "other@1"])
        // The edit moved it: one new id has the same margin's page.
        events = [event("e@2"), event("other@1"), event("new@5")]
        let pages = { (id: String) -> String? in
            id.hasPrefix("e@") ? self.facts(id).cardPageId() : "ec-else"
        }
        XCTAssertEqual(live.successor(of: "e@1", among: events, cardPageId: pages), "e@2")
        XCTAssertNil(live.successor(of: "e@1", among: events, cardPageId: { _ in "ec-else" }), "deleted: none has its margin")
        XCTAssertNil(live.successor(of: "e@1", among: events, cardPageId: { _ in self.facts("e@1").cardPageId() }), "two have it: not known which")
        XCTAssertNil(live.successor(of: "x@1", among: events, cardPageId: pages), "no card of that event was read")
        live.follow("e@1", to: "e@2")
        controller.rename(event: "e@1", to: "e@2")
        read = []
        live.eventsChanged()
        spin(0.3)
        XCTAssertEqual(read, ["e@2"], "the shown card reads the new id")
        XCTAssertEqual(controller.state.top, .event("e@2"))
        XCTAssertEqual(controller.facesMade, 1)
        XCTAssertTrue(all(view).compactMap { $0 as? PKCanvasView }.first === canvas, "the margin stays open")
        // And back again (the edit undone).
        live.follow("e@2", to: "e@1")
        XCTAssertEqual(live.current("e@1"), "e@1")
        XCTAssertEqual(live.current("e@2"), "e@1")
        controller.closeNow()
        live.cardClosed()
        XCTAssertEqual(live.current("e@2"), "e@2")
    }

    /// §3.10: ↶ ↷ above the margin and ⌘Z take the margin's lines back and again; off while read only; a closed card's lines
    /// leave the row.
    func testUndoAndRedoOnTheMarginOfTheCard() throws {
        let window = try openWindow()
        let live = ReliefCardLive()
        let (controller, view) = host(values(events: [], facts: { _ in nil }, live: live), in: window)
        controller.onUndo = { live.undo() }
        controller.onRedo = { live.redo() }
        controller.open(ReliefCardOpening(subject: .day(d2, pressed: nil), source: .slab, from: nil))
        spin(1.5)
        let canvas = try XCTUnwrap(all(view).compactMap { $0 as? PKCanvasView }.first)
        let delegate = try XCTUnwrap(canvas.delegate as? CardMarginCoordinator)
        XCTAssertFalse(live.canUndo)
        for x in [100, 200] {
            var drawing = canvas.drawing
            drawing.strokes.append(CardMarginBed.pen(at: CGPoint(x: x, y: 60), second: TimeInterval(x)))
            canvas.drawing = drawing
            delegate.canvasViewDrawingDidChange(canvas)
        }
        XCTAssertTrue(live.canUndo)
        XCTAssertFalse(live.canRedo)
        XCTAssertEqual(live.undoBook.order.done, [.margin(CardPageKey.dayCard(d2)), .margin(CardPageKey.dayCard(d2))])
        live.undo()
        XCTAssertEqual(canvas.drawing.strokes.count, 1)
        let undoKey = try XCTUnwrap(view.keyCommands?.first { $0.input == "z" && $0.modifierFlags == .command })
        _ = view.perform(undoKey.action)
        XCTAssertEqual(canvas.drawing.strokes.count, 0)
        XCTAssertFalse(live.canUndo)
        live.redo()
        XCTAssertEqual(canvas.drawing.strokes.count, 1)
        live.readOnly = true
        XCTAssertFalse(live.canUndo)
        live.undo()
        XCTAssertEqual(canvas.drawing.strokes.count, 1, "read only: nothing is taken back")
        live.readOnly = false
        controller.closeNow()
        spin(0.5)
        XCTAssertFalse(live.canUndo, "the margin went: its lines are never taken back unseen")
        XCTAssertEqual(live.undoBook.order, SurfaceUndoOrder())
        XCTAssertEqual(bed.engine.load(CardPageKey.dayCard(d2)).liveStrokes.count, 1)
    }

    /// The measured width of the margin's slot and of a picture is kept in whole points: the rounding a layout leaves in it (as seen on
    /// an iPhone's day card, another one each time) must not ask for another layout, or the card never comes to rest.
    func testAMeasuredWidthIsKeptInWholePoints() {
        for measured in [342, 342.0000000000019, 342.0000000000471, 341.9999999999981, 342.3333333333333, 342.6666666666667, 342.5] as [CGFloat] {
            XCTAssertEqual(CardWidth.whole(measured), 342, "\(measured)")
        }
        XCTAssertEqual(CardWidth.whole(680), 680)
        for none in [0, -1, CGFloat.nan, .infinity] { XCTAssertEqual(CardWidth.whole(none), 0) }
    }

    /// An iPhone turned with its card open: the margin is as wide as the card's face again, wider and narrower.
    func testTheMarginIsAsWideAsTheCardAfterATurn() throws {
        let window = try openWindow()
        window.frame = CGRect(x: 0, y: 0, width: 874, height: 402)
        let (controller, view) = host(values(events: [], facts: { _ in nil }, live: ReliefCardLive()), in: window)
        XCTAssertTrue(controller.open(ReliefCardOpening(subject: .day(d2, pressed: nil), source: .slab, from: nil)))
        spin(1)
        var widths: [CGFloat] = []
        for size in [CGSize(width: 874, height: 402), CGSize(width: 402, height: 874), CGSize(width: 874, height: 402), CGSize(width: 402, height: 874)] {
            window.frame.size = size
            view.frame = CGRect(origin: .zero, size: size)
            spin(0.7)
            let canvas = try XCTUnwrap(all(view).compactMap { $0 as? PKCanvasView }.first), scroll = try XCTUnwrap(all(view).compactMap { $0 as? CardScrollView }.first)
            let shown = canvas.convert(canvas.bounds, to: scroll)
            XCTAssertGreaterThanOrEqual(shown.minX, scroll.bounds.minX, "\(size)")
            XCTAssertLessThanOrEqual(shown.maxX, scroll.bounds.maxX, "\(size): \(shown) in \(scroll.bounds)")
            XCTAssertGreaterThan(shown.width, scroll.bounds.width - 60, "\(size): \(shown) in \(scroll.bounds)")
            widths.append(shown.width)
        }
        XCTAssertGreaterThan(widths[0], widths[1] + 200)
        XCTAssertEqual(widths[0], widths[2], accuracy: 1)
        XCTAssertEqual(widths[1], widths[3], accuracy: 1)
    }

    /// The face that comes registers its margin before the one that goes leaves it: the row keeps the new one's.
    func testTheNextMarginsUndoOutlivesTheOneBefore() {
        final class Owner {}
        let live = ReliefCardLive()
        let first = Owner(), second = Owner()
        let surface = UndoSurface.margin("dc-2027-03-02")
        var undone: [String] = []
        func handlers(_ name: String) -> SurfaceUndoHandlers {
            SurfaceUndoHandlers(canUndo: { true }, canRedo: { true }, undo: { undone.append(name) }, redo: {})
        }
        live.registerUndo(surface, owner: first, handlers("first"))
        live.registerUndo(surface, owner: second, handlers("second"))
        live.wrote(on: surface)
        live.unregisterUndo(surface, owner: first)
        live.undo()
        XCTAssertEqual(undone, ["second"])
        live.wrote(on: surface)
        live.unregisterUndo(surface, owner: second)
        XCTAssertFalse(live.canUndo)
    }

    /// The items of a page changed while the card shows (the label sheet over it, §3.8): its pages are read again.
    func testTheCardReadsItsPagesAgainWhenTheirItemsChange() throws {
        let window = try openWindow()
        let live = ReliefCardLive()
        var values = values(events: [], facts: { _ in nil }, live: live)
        var asked = 0
        values.openPages = {
            asked += 1
            return []
        }
        let (controller, _) = host(values, in: window)
        controller.open(ReliefCardOpening(subject: .day(d2, pressed: nil), source: .slab, from: nil))
        spin(1.5)
        let before = asked
        NotificationCenter.default.post(name: PaperItemsBoard.didChange, object: nil, userInfo: [PaperItemsBoard.pageIdsKey: Set(["m1-2027-03"])])
        spin(0.3)
        XCTAssertGreaterThan(asked, before)
        // A page that is not open is not on the board: the screen tells the card itself (`reliefItemAppear`).
        let again = asked
        live.itemsChanged()
        spin(0.3)
        XCTAssertGreaterThan(asked, again)
        XCTAssertEqual(controller.facesMade, 1)
        controller.closeNow()
    }

    /// A read-only margin tells the screen of the Pencil (§3.5: the paper's notice).
    func testTheReadOnlyMarginTellsTheScreen() throws {
        let window = try openWindow()
        let live = ReliefCardLive()
        live.readOnly = true
        var values = values(events: [], facts: { _ in nil }, live: live)
        var told = 0
        values.blockedInput = { told += 1 }
        let (controller, view) = host(values, in: window)
        controller.open(ReliefCardOpening(subject: .day(d2, pressed: nil), source: .slab, from: nil))
        spin(1.5)
        let canvas = try XCTUnwrap(all(view).compactMap { $0 as? PKCanvasView }.first)
        let coordinator = try XCTUnwrap(canvas.delegate as? CardMarginCoordinator)
        XCTAssertTrue(coordinator.blockedInputRecognizer.isEnabled)
        coordinator.pencilBlocked()
        XCTAssertEqual(told, 1)
        controller.closeNow()
    }

    /// §3.8, K-3: a label on a page that is not open is edited through the save path — on the file as it is now, so a line that
    /// came since the card was opened stays.
    func testALabelOfAPageThatIsNotOpenIsSaved() throws {
        let id = "m1-2027-03"
        func label(_ n: Int, _ text: String) -> PaperItem {
            PaperItem(id: String(format: "0f0e0d0c-0b0a-4000-8000-%012x", n), kind: .text, cell: "2027-03-02",
                      rect: CGRect(x: 10, y: 10, width: 60, height: 20), t: 1_800_000_000_000 + Int64(n), day: "2027-03-02", img: nil, text: text)
        }
        let first = label(1, "one"), second = label(2, "two")
        try bed.engine.save(PaperItemEdit.add(first.jsonValue, id: first.id, to: InkPage.empty(pageId: id), now: first.t))
        XCTAssertEqual(PaperItems.items(in: ReliefLabelPage.page(id, sync: bed.engine)).map(\.text), ["one"])
        // Another label comes to the file meanwhile.
        try bed.engine.save(PaperItemEdit.add(second.jsonValue, id: second.id, to: bed.engine.load(id), now: second.t))
        let edited = ReliefLabelPage.edit(id, sync: bed.engine) { page in
            PaperItemEdit.replace(id: first.id, newId: label(3, "").id, in: page, now: 1_800_000_000_100) { $0["text"] = .string("three") }
        }
        XCTAssertEqual(edited.map { Set(PaperItems.items(in: $0).compactMap(\.text)) }, ["two", "three"])
        XCTAssertEqual(Set(PaperItems.items(in: bed.engine.load(id)).compactMap(\.text)), ["two", "three"], "in the file at once")
        XCTAssertNil(ReliefLabelPage.edit(id, sync: bed.engine) { $0 }, "nothing changed, nothing written")
    }

    /// 「元のページで見る」 and 「紙の上で見る」 (§3.6 2, §3.8): the page and the day it opens at.
    func testWhereTheSourceOfACardIs() {
        func place(_ id: String) -> String? {
            ReliefSourcePage.place(of: id, day: d2, weekStart: .monday).map { "\($0.kind) \($0.focus.description)" }
        }
        XCTAssertEqual(place(PageNavigation.pageId(.month, focus: d2)), "month 2027-03-02")
        XCTAssertEqual(place("m1-2027-02"), "month 2027-02-01", "a neighbour month that shows the day: its own first day")
        XCTAssertEqual(place(PageNavigation.pageId(.year, focus: d2)), "year 2027-03-02")
        XCTAssertEqual(place(PageNavigation.pageId(.week, focus: d2, weekStart: .monday)), "week 2027-03-02")
        XCTAssertEqual(place("d-2027-03-02"), "day 2027-03-02")
        XCTAssertEqual(place(CardPageKey.bandWeek(containing: d2, weekStart: .monday)), "week 2027-03-02")
        XCTAssertEqual(place(CardPageKey.bandDay(d2)), "day 2027-03-02")
        XCTAssertNil(place(CardPageKey.dayCard(d2)), "a margin has no page")
        XCTAssertNil(place("nothing"))
        XCTAssertEqual(ReliefSourcePage.day("2027-03-02"), d2)
        XCTAssertNil(ReliefSourcePage.day(nil))
        XCTAssertNil(ReliefSourcePage.day("2027-13-02"))
        XCTAssertEqual(ReliefSourcePage.around(minute: 630), 600...690)
        XCTAssertEqual(ReliefSourcePage.around(minute: 10), 0...70)
        XCTAssertEqual(ReliefSourcePage.around(minute: 1_430), 1_400...1_440)
        XCTAssertEqual(ReliefSourcePage.around(minute: 5_000), 1_410...1_440)
    }

    /// The card's steps ask every day of a year (three times that on a window of years): the one pass over the pages answers
    /// as `DayContents` and the table do one day at a time.
    func testEveryDayAtOnceAnswersAsOneDayAtATime() {
        let start = DayKey(year: 2027, month: 1, day: 1)
        func page(_ kind: PageKind, _ day: DayKey, lines: [CellKey], items: [DayKey]) -> InkPage {
            let id = PageNavigation.pageId(kind, focus: day, weekStart: .monday)
            var page = InkPage.empty(pageId: id)
            for (i, cell) in lines.enumerated() {
                let x: CGFloat = kind == .week ? 64 + (CGFloat(i % 7) + 0.5) * PaperSpec.weekColumnWidth : 20 // the middle of a column
                let stroke = CardMarginBed.stroke("\(id)-\(i)", cell: cell, x: x)
                page.strokes[stroke.id] = stroke
            }
            for (i, day) in items.enumerated() {
                let item = PaperItem(id: String(format: "0f0e0d0c-0b0a-4000-8000-%012x", i + 1), kind: .text, cell: day.description,
                                     rect: CGRect(x: 10, y: 10, width: 60, height: 20), t: 1_800_000_000_000, day: day.description, text: "a")
                page = PaperItemEdit.add(item.jsonValue, id: item.id, to: page, now: item.t)
            }
            return page
        }
        let open = [page(.year, d2, lines: [.yearDay(month: 2, day: 28), .yearDay(month: 12, day: 31)], items: [start]),
                    page(.month, d2, lines: [.day(d2), .day(DayKey(year: 2027, month: 4, day: 1))], items: [DayKey(year: 2027, month: 3, day: 9)]),
                    page(.week, DayKey(year: 2027, month: 6, day: 9), lines: Array(repeating: .grid, count: 4), items: [])]
        let other = [page(.day, DayKey(year: 2027, month: 8, day: 8), lines: [.grid], items: []),
                     page(.month, DayKey(year: 2027, month: 9, day: 1), lines: [.day(DayKey(year: 2027, month: 9, day: 3))], items: [])]
        let begin = DayKey(year: 2027, month: 10, day: 10).startOfDay()
        let events = [LayoutEvent(id: "a", title: "a", allDay: false, start: begin.addingTimeInterval(23 * 3600), end: begin.addingTimeInterval(26 * 3600), colorHex: "#2563eb", calendarId: "c"),
                      LayoutEvent(id: "b", title: "b", allDay: true, start: DayKey(year: 2027, month: 11, day: 1).startOfDay(), end: DayKey(year: 2027, month: 11, day: 3).startOfDay(), colorHex: "#2563eb", calendarId: "c")]
        for table in [nil, ReliefDayTable(reading: open + other)] {
            let every = ReliefDayMap.every(events: events, pages: open, table: table, weekStart: .monday)
            var held: [String] = []
            for n in 0..<365 {
                let day = start.adding(days: n)
                let more = table?.day(day, weekStart: .monday, excluding: Set(open.map(\.pageId)))
                let one = !DayContents.make(day: day.description, events: events, pages: open).isEmpty
                    || !(more?.inkPageIds.isEmpty ?? true) || (more?.items ?? 0) > 0
                XCTAssertEqual(every.hasContents(day), one, day.description)
                if one { held.append(day.description) }
            }
            XCTAssertEqual(held.count, table == nil ? 14 : 16, held.joined(separator: " "))
        }
    }

    /// The margin's page is the same from D's facts and from M's key (one event, one margin; R2).
    func testTheMarginsPageIsOneKey() {
        for saved in [true, false] {
            for repeats in [true, false] {
                for external in ["X1", "", nil] as [String?] {
                    for allDay in [true, false] {
                        var facts = facts("e@1", saved: saved)
                        facts.externalId = external
                        facts.repeats = repeats
                        facts.allDay = allDay
                        XCTAssertEqual(facts.marginIdentity.key(), facts.cardPageId(), "\(saved) \(repeats) \(external ?? "nil") \(allDay)")
                    }
                }
            }
        }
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

    /// Hold then up shows itself, the events' changes reach the card on the next turn, the items' menu and the label's page are
    /// wired once the items' controller is, and a notice shows over the card.
    func testTheCardsWiresAreInTheScreen() throws {
        let code = try Self.code("Sources/TegakiCalendar/Views/CalendarRootScreen.swift")
        let lifted = try Self.body(of: "private func reliefLifted(_ event: ReliefLiftEvent, joined: Bool) {", in: code)
        for line in ["case .armed(let slab): flipCard.liftArmed(", "case .tilted(_, let progress): flipCard.liftTilted(progress)",
                     "case .settled: flipCard.liftEnded(springs: true)", "case .cancelled: flipCard.liftEnded(springs: false)",
                     "case .flipped(let slab): openReliefCard("] {
            XCTAssertTrue(lifted.contains(line), line)
        }
        XCTAssertEqual(Self.count(".onChange(of: model.revision) { Task { @MainActor in reliefEventsChanged() } }", in: code), 1)
        XCTAssertEqual(Self.count(".onReceive(NotificationCenter.default.publisher(for: ReliefDayIndex.didChange)) { _ in "
            + "flipCard.daysChanged { reliefSteps(for: $0, joined: paths.path != .onePage) } }", in: code), 1, "the day index built after the card opened")
        let changed = try Self.body(of: "private func reliefEventsChanged() {", in: code)
        for line in ["reliefLive.follow(id, to: now) flipCard.rename(event: id, to: now)", "flipCard.keep {", "flipCard.restep("] {
            XCTAssertTrue(changed.contains(line), line)
        }
        let items = try Self.body(of: "private func itemAppear() {", in: code)
        XCTAssertTrue(items.contains("itemDrag.onEffect = { itemEffect($0) } reliefItemAppear() feedItems()"), items)
        let label = try Self.body(of: "func reliefItemAppear() {", in: code)
        XCTAssertTrue(label.contains("if edited != nil { reliefLive.itemsChanged() }"), label)
        let layer = try Self.body(of: "var reliefCardLayer: some View {", in: code)
        XCTAssertTrue(layer.contains("if flipCard.isShown, let toast { ToastView(message: toast,"), layer)
        let window = try Self.body(of: "private func reliefWindowArrived(_ window: UIWindow) {", in: code)
        for line in ["reliefTapped(at: point, in: $0)", "eventDrag.bandChose(.duplicate, eventId: id)", "reliefShowSource(pageId, day: day)",
                     "reliefGoToTime(day, minute: minute)", "card.onUndo = {", "card.onRedo = {"] {
            XCTAssertTrue(window.contains(line), line)
        }
    }

    /// L306 2: a page this device writes is told to the shown card; the page of the other form an event's card reads is laid out with
    /// the events of its own days, as the page itself asks for them; the day index's table is asked when the card reads.
    func testTheCardsOtherPagesAreWiredInTheScreen() throws {
        let code = try Self.code("Sources/TegakiCalendar/Views/CalendarRootScreen.swift")
        let appear = try Self.body(of: "func reliefAppear() {", in: code)
        XCTAssertTrue(appear.contains("PageSlot.didWrite = { page in index.pageSaved(page) book.pageWritten() live.pageWritten(page) }"), appear)
        for line in ["pageEvents: { Self.reliefPageEvents($0, focus: $1, weekStart: weekStart, model: model) }", "tableNow: { index.isBuilt ? index.table : nil }",
                     "shownEvents: { Self.reliefShownEvents($0, focus: $1, weekStart: weekStart, shown: reliefShownPages()) }",
                     "return AnyView(ReliefCardContent(subject: subject, actions: actions, values: values, opening: values.events()))"] {
            XCTAssertEqual(Self.count(line, in: code), 1, line)
        }
        // The demo month (October 2026): the week's and the day's own days, in both week starts.
        let name = "ReliefCardGlueTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { UserDefaults.standard.removePersistentDomain(forName: name) }
        let model = EventStoreModel(defaults: defaults, screenshot: true)
        let october = DayKey(year: 2026, month: 10, day: 7)
        for (kind, weekStart, from, to) in [(PageKind.week, WeekStart.monday, 5, 12), (.week, .sunday, 4, 11), (.day, .monday, 7, 8)] {
            let events = CalendarRootScreen.reliefPageEvents(kind, focus: october, weekStart: weekStart, model: model)
            XCTAssertEqual(events, model.events(from: DayKey(year: 2026, month: 10, day: from), to: DayKey(year: 2026, month: 10, day: to)), "\(kind) \(weekStart)")
            XCTAssertFalse(events.isEmpty)
            let days = PageNavigation.dayRange(kind, focus: october, weekStart: weekStart)
            XCTAssertEqual(days.start.day, from)
        }
    }

    /// L306 2: the page of the other form laid out with the screen's own events is the page as the calendar's own answer lays it out,
    /// when the screen's pages hold its days: the days of an open week, the weeks of an open month, a week of joined days. Else nil.
    func testTheScreensEventsLayOutTheOtherPageAsTheCalendarsDo() throws {
        let name = "ReliefCardGlueTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { UserDefaults.standard.removePersistentDomain(forName: name) }
        let first = DayKey(year: 2026, month: 9, day: 28), now = Date(timeIntervalSince1970: 1_791_000_000)
        var events: [LayoutEvent] = []
        for n in 0..<160 {
            let day = first.adding(days: (n * 37) % 45), from = Double((n * 5) % 47) / 2
            let start = day.startOfDay().addingTimeInterval(from * 3600)
            events.append(LayoutEvent(id: "e\(n)", title: n % 4 == 0 ? "same" : "e\(n)", allDay: false, start: start, end: start.addingTimeInterval(Double([0, 1, 3, 9][n % 4]) * 3600),
                                      colorHex: "#2563eb", calendarId: "c"))
        }
        events.append(LayoutEvent(id: "trip", title: "trip", allDay: true, start: first.adding(days: 6).startOfDay(), end: first.adding(days: 9).startOfDay(), colorHex: "#2563eb", calendarId: "c"))
        func model(_ kind: PageKind, _ focus: DayKey, _ weekStart: WeekStart) -> EventStoreModel {
            let model = EventStoreModel(defaults: defaults, screenshot: true, demoBook: DemoEventBook(events: events))
            model.load(kind: kind, focus: focus, weekStart: weekStart)
            return model
        }
        func frames(_ kind: PageKind, _ focus: DayKey, _ weekStart: WeekStart, _ events: [LayoutEvent]) -> [String: CGRect] {
            let near = CardPageReader.layout(CardNearPage(kind: kind, focus: focus, pageId: ""), bottoms: [:], events: events, now: now, weekStart: weekStart)
            return Dictionary((near?.timedBoxes ?? []).map { ("\($0.eventId) \($0.day)", $0.frame) }, uniquingKeysWith: { a, _ in a })
        }
        for weekStart in [WeekStart.monday, .sunday] {
            let focus = DayKey(year: 2026, month: 10, day: 7)
            let week = WeekLayoutEngine.layout(WeekLayoutInput(focus: focus, events: events, inkBottoms: [:], now: now, weekStart: weekStart))
            let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: events, inkBottoms: [:], now: now, weekStart: weekStart))
            let ofWeek = model(.week, focus, weekStart).events(from: week.days[0], to: week.days[6].adding(days: 1))
            for (page, held) in [(week as any PageLayout, ofWeek), (month, events)] {
                for day in week.days {
                    let own = model(.day, day, weekStart).events(from: day, to: day.adding(days: 1))
                    let shown = try XCTUnwrap(CalendarRootScreen.reliefShownEvents(.day, focus: day, weekStart: weekStart, shown: [(page, held)]))
                    XCTAssertEqual(Set(shown.map(\.id)), Set(own.map(\.id)))
                    XCTAssertFalse(own.isEmpty)
                    XCTAssertEqual(frames(.day, day, weekStart, shown), frames(.day, day, weekStart, own), "\(day) \(weekStart)")
                }
            }
            let shown = try XCTUnwrap(CalendarRootScreen.reliefShownEvents(.week, focus: focus, weekStart: weekStart, shown: [(month, events)]))
            XCTAssertEqual(frames(.week, focus, weekStart, shown), frames(.week, focus, weekStart, ofWeek))
            // Joined days: seven of them hold the week (an event on two of them once), six do not.
            let joined = week.days.map { day in (page: DayLayoutEngine.layout(DayLayoutInput(day: day, events: events, inkBottoms: [:], now: now)) as any PageLayout,
                                                 events: events.filter { $0.overlaps(day.startOfDay(), day.adding(days: 1).startOfDay()) }) }
            let days = try XCTUnwrap(CalendarRootScreen.reliefShownEvents(.week, focus: focus, weekStart: weekStart, shown: joined))
            XCTAssertEqual(days.count, Set(days.map(\.id)).count)
            XCTAssertEqual(frames(.week, focus, weekStart, days), frames(.week, focus, weekStart, ofWeek))
            XCTAssertNil(CalendarRootScreen.reliefShownEvents(.week, focus: focus, weekStart: weekStart, shown: Array(joined.dropLast())))
            XCTAssertNil(CalendarRootScreen.reliefShownEvents(.day, focus: week.days[6].adding(days: 1), weekStart: weekStart, shown: [(week, ofWeek)]))
            let year = YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: [], inkBottoms: [:], now: now))
            XCTAssertNil(CalendarRootScreen.reliefShownEvents(.day, focus: focus, weekStart: weekStart, shown: [(year, events)]), "a year's page holds its all-day events only")
        }
    }
}
