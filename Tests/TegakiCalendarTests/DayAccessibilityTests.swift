import Combine
import InkModel
import Layout
import PencilKit
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §2 (the Y row), §3.12, §3.14, §3.15, §5.4, §5.7 RF-22, §9 row 18; 0r-36; role Y): VoiceOver on the
/// days (`Paper/DayAccessibility.swift`).
/// - The name (ja, en): the date and the weekday, the holiday, the counts in the card's words, 「手書きあり」.
/// - The contents: the slab's rules (`ReliefDayScores`) — the events that touch the day, the open pages as they are, the other
///   pages from the table, the current week form only — and only the days whose score is above 0.
/// - The elements: a cell each (the paper rectangle × the zoom, the canvas as their container), the activation the day's card
///   (RF-22), one named action 「この日のページへ」.
/// - The list and the order: `day:YYYY-MM-DD` entries that change with the contents; a day, its events, its items, then the next
///   day; the events' and the items' own orders and names stay.
/// - Where VoiceOver finds them: PencilKit answers for a canvas itself, so a clear view over it gives the list (`SpokenPaperView`).
/// - The heading's dates (nothing changes without the environment's value), and the focus after the card.
@MainActor
final class DayAccessibilityTests: XCTestCase {
    private typealias T = ReliefDayIndexTests

    private static let repository = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent()

    private static func code(_ path: String) throws -> String {
        try String(contentsOf: repository.appendingPathComponent(path), encoding: .utf8)
            .components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }.joined(separator: " ")
    }

    // MARK: Data: March 2027 (3/8 is a Monday)

    private let mar8 = DayKey(year: 2027, month: 3, day: 8)
    private let mar10 = DayKey(year: 2027, month: 3, day: 10)
    private let mar11 = DayKey(year: 2027, month: 3, day: 11)

    private func at(_ day: DayKey, _ h: Int, _ m: Int = 0) -> Date {
        day.startOfDay().addingTimeInterval(TimeInterval(h * 3_600 + m * 60))
    }

    private func event(_ id: String, _ title: String, _ start: Date, _ end: Date, allDay: Bool = false) -> LayoutEvent {
        LayoutEvent(id: id, title: title, allDay: allDay, start: start, end: end, colorHex: "#3366CC", calendarId: "cal-1")
    }

    /// 3/8: two timed events; 3/10–3/12: an all-day one; 3/10: a timed one before it in the day.
    private var events: [LayoutEvent] {
        [
            event("standup", "朝会", at(mar8, 9), at(mar8, 9, 30)),
            event("review", "見直し", at(mar8, 13), at(mar8, 14)),
            event("trip", "出張", mar10.startOfDay(), DayKey(year: 2027, month: 3, day: 13).startOfDay(), allDay: true),
            event("call", "電話", at(mar10, 10), at(mar10, 11)),
        ]
    }

    private func month(_ m: Int = 3, _ events: [LayoutEvent]) -> MonthPageLayout {
        MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2027, month: m), events: events, inkBottoms: [:],
                                                  now: at(mar8, 12), weekStart: .monday))
    }

    private func contents(_ days: [DayKey], events: [LayoutEvent] = [], yearTimed: [DayKey: Int] = [:], open: [InkPage] = [],
                          table: [InkPage]? = nil, weekStart: WeekStart = .monday) -> [DayKey: DaySpokenContents] {
        DayAccessibility.contents(of: Set(days), events: events, yearTimed: yearTimed, openPages: open,
                                  table: table.map { ReliefDayTable(reading: $0) }, weekStart: weekStart)
    }

    private func words(_ text: String) -> String {
        text.replacingOccurrences(of: "\u{202F}", with: " ").replacingOccurrences(of: "\u{00A0}", with: " ")
    }

    // MARK: Names

    /// §3.15's name, and §9 row 18's: ja and en; one of a thing and more; the items of the other pages, whose kind the table does
    /// not tell, in their own words.
    func testTheNames() {
        let dec19 = DayKey(year: 2026, month: 12, day: 19)
        let full = DaySpokenContents(events: 3, ink: true, photos: 2)
        XCTAssertEqual(DayAccessibility.name(dec19, contents: full), "12月19日 土曜日、予定 3、手書きあり、写真 2")
        XCTAssertEqual(DayAccessibility.name(dec19, contents: full, language: .ja), "12月19日 土曜日、予定 3、手書きあり、写真 2")
        XCTAssertEqual(words(DayAccessibility.name(dec19, contents: full, language: .en)),
                       "Saturday, December 19, 3 events, handwriting, 2 photos")
        XCTAssertEqual(DayAccessibility.name(mar8, contents: DaySpokenContents(events: 2, ink: true)), "3月8日 月曜日、予定 2、手書きあり",
                       "§9 row 18")
        XCTAssertEqual(words(DayAccessibility.name(mar8, contents: DaySpokenContents(events: 1, documents: 1, labels: 1), language: .en)),
                       "Monday, March 8, 1 event, 1 document, 1 label")
        XCTAssertEqual(DayAccessibility.name(mar8, contents: DaySpokenContents(photos: 1, documents: 2, labels: 3, others: 4)),
                       "3月8日 月曜日、写真 1、書類 2、札 3、ほかのページの写真・PDF・札 4")
        XCTAssertEqual(words(DayAccessibility.name(mar8, contents: DaySpokenContents(others: 1), language: .en)),
                       "Monday, March 8, 1 photo, PDF, or label on other pages")
        XCTAssertEqual(DayAccessibility.name(mar8, contents: DaySpokenContents(ink: true)), "3月8日 月曜日、手書きあり", "handwriting only")
        XCTAssertEqual(DayAccessibility.name(DayKey(year: 2026, month: 10, day: 12), holiday: "スポーツの日", contents: DaySpokenContents(events: 1)),
                       "10月12日 月曜日、スポーツの日、予定 1", "the holiday after the date, as the heading's date has it")
        XCTAssertEqual(DayAccessibility.name(mar8, holiday: "", contents: DaySpokenContents(events: 1)), "3月8日 月曜日、予定 1")
    }

    /// The name does not follow the device's time zone or its calendar's day change: every day of a year reads its own date.
    func testEveryDayReadsItsOwnDate() {
        for n in 0..<366 {
            let day = DayKey(year: 2027, month: 1, day: 1).adding(days: n)
            XCTAssertTrue(DayAccessibility.name(day, contents: DaySpokenContents(ink: true)).hasPrefix("\(day.month)月\(day.day)日 "), "\(day)")
        }
    }

    // MARK: Contents

    /// The counts of 3/8 and 3/10 on the month page: the events that touch the day, the page's own line and items (unsaved ones
    /// too), the other pages' from the table with the open page left out, and no day without contents.
    func testTheContentsAreTheSlabsRules() throws {
        var open = T.page("m1-2027-03", [T.stroke(1, cell: .day(mar8))])
        T.paste(&open, 1, cell: "2027-03-10", day: "2027-03-10")
        T.paste(&open, 2, cell: "2027-03-10", day: "2027-03-10", kind: .pdf)
        let label = PaperItem(id: "0f0e0d0c-0b0a-4000-8000-000000000003", kind: .text, cell: "2027-03-10",
                              rect: CGRect(x: 10, y: 10, width: 100, height: 40), t: 1_800_000_000_003, day: "2027-03-10", text: "札",
                              color: "sage", size: 16)
        open = PaperItemEdit.add(label.jsonValue, id: label.id, to: open, now: label.t)
        var day = T.page("d-2027-03-11", [T.stroke(2, cell: .grid)])
        T.paste(&day, 4, day: "2027-03-11")
        T.paste(&day, 5, day: "2027-03-11", kind: .pdf)
        let days = month(3, events).dateLabels.map(\.day)
        let found = contents(days, events: events, open: [open], table: [open, day])
        XCTAssertEqual(found[mar8], DaySpokenContents(events: 2, ink: true))
        XCTAssertEqual(found[mar10], DaySpokenContents(events: 2, photos: 1, documents: 1, labels: 1), "the all-day one and the timed one")
        XCTAssertEqual(found[mar11], DaySpokenContents(events: 1, ink: true, others: 2), "from the table: how many, not what")
        XCTAssertEqual(found[DayKey(year: 2027, month: 3, day: 12)], DaySpokenContents(events: 1), "the all-day event's last day")
        XCTAssertNil(found[DayKey(year: 2027, month: 3, day: 13)], "its end is exclusive")
        XCTAssertEqual(found.count, 4, "no entry for a day without contents")

        // The table not built yet: the other pages are not counted.
        XCTAssertEqual(contents(days, events: events, open: [open])[mar11], DaySpokenContents(events: 1))
        // An event that comes twice in a joined window counts once.
        XCTAssertEqual(contents(days, events: events + events)[mar8], DaySpokenContents(events: 2))
        // The year's timed events (its page reads the all-day ones only).
        XCTAssertEqual(contents(days, events: [events[2]], yearTimed: [mar8: 2, mar10: 1, mar11: 0])[mar8], DaySpokenContents(events: 2))
        XCTAssertEqual(contents(days, events: [events[2]], yearTimed: [mar8: 2, mar10: 1, mar11: 0])[mar10], DaySpokenContents(events: 2))
        XCTAssertEqual(contents(days, yearTimed: [DayKey(year: 2028, month: 1, day: 1): 1]).count, 0, "only the days asked for")
        XCTAssertEqual(contents([], events: events), [:])
    }

    /// The screenshot procedure's year page holds its timed events too, and the notes count them: the year's days are spoken with each
    /// event once, as many as the month's page of the same events.
    func testTheYearsTimedEventsAreCountedOnce() {
        let days = [mar8, mar10]
        let notes = ReliefEventNotes.demo(events)
        let timed = notes.yearTimed().mapValues(\.count)
        XCTAssertEqual(timed[mar8], 2)
        let year = contents(days, events: ReliefPaperInput.countedEvents(events, kind: .year), yearTimed: timed)
        let month = contents(days, events: ReliefPaperInput.countedEvents(events, kind: .month))
        XCTAssertEqual(year, month)
        XCTAssertEqual(year[mar8], DaySpokenContents(events: 2))
        XCTAssertEqual(year[mar10], DaySpokenContents(events: 2), "the all-day one and the timed one")
        XCTAssertEqual(ReliefPaperInput.countedEvents(events, kind: .year).map(\.id), ["trip"], "the page's own events are its all-day ones")
        for kind in [PageKind.month, .week, .day] { XCTAssertEqual(ReliefPaperInput.countedEvents(events, kind: kind), events) }
    }

    /// The days with an entry are exactly the slabs' days (s > 0), and the events and the items are the score's, for both week
    /// forms and with every page open or in the table (`ReliefDayIndexTests.pages`: both week forms, a band, a card margin).
    func testTheDaysAreTheSlabsDays() {
        let days = month(3, events).dateLabels.map(\.day)
        for weekStart in [WeekStart.monday, .sunday] {
            for openCount in [0, 2, T.pages.count] {
                let open = Array(T.pages.prefix(openCount)), table = ReliefDayTable(reading: T.pages)
                let scores = ReliefDayScores.dayScores(days: days, events: events, openPages: open, table: table, weekStart: weekStart)
                let found = DayAccessibility.contents(of: Set(days), events: events, openPages: open, table: table, weekStart: weekStart)
                for day in days {
                    let what = "\(day) \(weekStart) open \(openCount)"
                    XCTAssertEqual(found[day] != nil, (scores[day]?.score ?? 0) > 0, what)
                    let mine = found[day] ?? DaySpokenContents()
                    XCTAssertEqual(mine.events, scores[day]?.events, what)
                    XCTAssertEqual(mine.ink, (scores[day]?.inkPlaces ?? 0) > 0, what)
                    XCTAssertEqual(mine.photos + mine.documents + mine.labels + mine.others, scores[day]?.items, what)
                }
            }
        }
        // 2027-02-28 begins a Sunday week only: its page's Wednesday line does not count on Monday weeks.
        let sunday = T.page("w-2027-02-28", [T.stroke(5, cell: .grid, x: 64 + 3.5 * PaperSpec.weekColumnWidth, y: 300)])
        let mar3 = DayKey(year: 2027, month: 3, day: 3)
        XCTAssertNil(contents([mar3], open: [sunday])[mar3])
        XCTAssertNil(contents([mar3], table: [sunday])[mar3])
        XCTAssertEqual(contents([mar3], table: [sunday], weekStart: .sunday)[mar3]?.ink, true)
    }

    // MARK: The list

    /// The month's entries: one per cell with contents, the whole cell, `day:YYYY-MM-DD`, in the cells' order, the next month's
    /// faded days too; the week and the day have none.
    func testTheMonthsEntries() throws {
        let april = DayKey(year: 2027, month: 4, day: 2)
        let all = events + [event("april", "四月", at(april, 9), at(april, 10))]
        let page = month(3, all)
        let cells = DayAccessibility.cells(page)
        XCTAssertEqual(cells.map(\.day), page.dateLabels.map(\.day).sorted(), "every cell, in order")
        let items = DayAccessibility.items(cells, contents: contents(cells.map(\.day), events: all))
        XCTAssertEqual(items.map(\.eventId), ["day:2027-03-08", "day:2027-03-10", "day:2027-03-11", "day:2027-03-12", "day:2027-04-02"])
        XCTAssertEqual(items[0].paperRect, try XCTUnwrap(page.cells[.day(mar8)]), "the whole cell")
        XCTAssertEqual(items[0].label, "3月8日 月曜日、予定 2")
        XCTAssertEqual(items.compactMap { ReliefCanvasWiring.day(of: $0.eventId) }.count, 5, "the canvas's days")

        let week = WeekLayoutEngine.layout(WeekLayoutInput(focus: mar8, events: all, inkBottoms: [:], now: at(mar8, 12)))
        XCTAssertEqual(DayAccessibility.cells(week), [], "the week's days are in the heading")
        let day = DayLayoutEngine.layout(DayLayoutInput(day: mar8, events: all, inkBottoms: [:], now: at(mar8, 12)))
        XCTAssertEqual(DayAccessibility.cells(day), [])
    }

    /// The frozen canvas makes its elements again only when the list changed: a change of a day's contents (a line, an item, an
    /// event of the year) changes it, the same contents do not.
    func testAChangeOfTheContentsChangesTheList() {
        let cells = DayAccessibility.cells(month(3, []))
        func list(_ page: InkPage) -> [EventSpokenItem] {
            DayAccessibility.items(cells, contents: contents(cells.map(\.day), open: [page]))
        }
        let empty = T.page("m1-2027-03", [])
        XCTAssertEqual(list(empty), [], "no list without contents: the canvas's elements stay alone")
        var page = T.page("m1-2027-03", [T.stroke(1, cell: .day(mar8))])
        let one = list(page)
        XCTAssertEqual(one.count, 1)
        XCTAssertEqual(list(page), one, "the same contents: the same list")
        page.add(T.stroke(2, cell: .day(mar8)), at: 1_800_000_000_001)
        XCTAssertEqual(list(page), one, "a second line says nothing new")
        T.paste(&page, 1, cell: "2027-03-08", day: "2027-03-08")
        XCTAssertNotEqual(list(page), one)
        XCTAssertEqual(list(page).first?.label, "3月8日 月曜日、手書きあり、写真 1")
    }

    /// The year's entries: month by month, the cell of the month's column and the day's row.
    func testTheYearsEntries() throws {
        let events = [event("trip", "出張", mar10.startOfDay(), mar11.startOfDay(), allDay: true)]
        let year = YearLayoutEngine.layout(YearLayoutInput(year: 2027, events: events, inkBottoms: [:], now: at(mar8, 12)))
        let cells = DayAccessibility.cells(year)
        XCTAssertEqual(cells.count, 365)
        let jan31 = DayKey(year: 2027, month: 1, day: 31)
        let page = T.page("y-2027", [T.stroke(3, cell: .yearDay(month: 1, day: 31))])
        let items = DayAccessibility.items(cells, contents: contents(cells.map(\.day), events: events, yearTimed: [mar8: 3], open: [page]))
        XCTAssertEqual(items.map(\.eventId), ["day:2027-01-31", "day:2027-03-08", "day:2027-03-10"])
        XCTAssertEqual(items.map(\.paperRect), try [jan31, mar8, mar10].map { try XCTUnwrap(year.cellFrame(month: $0.month, day: $0.day)) })
        XCTAssertEqual(items[1].label, "3月8日 月曜日、予定 3")
    }

    /// A joined window of months: the middle page first, then the right one, then the left one; the cells in the window's lu.
    func testAJoinedWindowStartsOnTheMiddlePage() throws {
        let plan = SpanPlan(kind: .month, weekStart: .monday, deviceClass: .iPad11, orientation: .portrait)
        let centre = plan.index(containing: mar8)
        let pages: [any PageLayout] = [month(2, events), month(3, events), month(4, events)]
        let span = SpanLayout(pages: pages, plan: plan, firstIndex: centre - 1)
        XCTAssertEqual(span.middleSlot, 1)
        let cells = DayAccessibility.cells(span)
        XCTAssertEqual(cells.count, 126)
        XCTAssertEqual(cells.first?.day, DayKey(year: 2027, month: 3, day: 1))
        XCTAssertEqual(cells[42].day, DayKey(year: 2027, month: 3, day: 29), "the right page: April's first cell")
        XCTAssertEqual(cells[84].day, DayKey(year: 2027, month: 2, day: 1), "the left page last")
        let march = try XCTUnwrap(pages[1] as? MonthPageLayout)
        XCTAssertEqual(cells.first { $0.day == mar8 }?.rect, try XCTUnwrap(march.cells[.day(mar8)]).offsetBy(dx: span.origin(ofSlot: 1), dy: 0))
    }

    // MARK: The elements

    private final class Screen {
        var log: [String] = []
        var frames: [CGRect] = []
        var answer = true

        var perform: (DayKey, DaySpokenAction, CGRect) -> Bool {
            { day, action, frame in
                self.log.append("\(action.rawValue) \(day)")
                self.frames.append(frame)
                return self.answer
            }
        }
    }

    private func item(_ id: String, _ rect: CGRect, _ label: String = "") -> EventSpokenItem {
        EventSpokenItem(eventId: id, paperRect: rect, label: label, actions: [.open])
    }

    /// RF-22: the activation opens the day's card, never its page; the one named action 「この日のページへ」 goes to the page; each
    /// asks the screen once, with the cell on the window. The activation answers true either way (VoiceOver never taps the paper).
    func testTheActivationIsTheCardAndTheActionIsThePage() throws {
        let canvas = UIScrollView(frame: CGRect(x: 0, y: 0, width: 400, height: 600))
        let screen = Screen()
        let made = DayAccessibility.elements([item("day:2027-03-08", CGRect(x: 100, y: 200, width: 60, height: 40), "3月8日 月曜日、予定 2")],
                                             zoom: 0.5, container: canvas, perform: screen.perform)
        let element = try XCTUnwrap(made.first as? DaySpokenElement)
        XCTAssertEqual(element.day, mar8)
        XCTAssertTrue(element.isAccessibilityElement)
        XCTAssertEqual(element.accessibilityLabel, "3月8日 月曜日、予定 2")
        XCTAssertTrue(element.accessibilityTraits.contains(.button))
        XCTAssertTrue((element.accessibilityContainer as AnyObject?) === canvas)
        XCTAssertEqual(element.accessibilityFrameInContainerSpace, CGRect(x: 50, y: 100, width: 30, height: 20))

        XCTAssertTrue(element.accessibilityActivate())
        XCTAssertEqual(screen.log, ["card 2027-03-08"], "RF-22: the day's card")
        let action = try XCTUnwrap(element.accessibilityCustomActions?.first)
        XCTAssertEqual(element.accessibilityCustomActions?.map(\.name), ["この日のページへ"])
        XCTAssertEqual(action.actionHandler?(action), true)
        XCTAssertEqual(screen.log, ["card 2027-03-08", "page 2027-03-08"])

        screen.answer = false
        XCTAssertTrue(element.accessibilityActivate(), "under a sheet: handled, nothing opened")
        XCTAssertEqual(action.actionHandler?(action), false)
        XCTAssertEqual(DayAccessibility.elements([item("e1", .zero), item("item:1", .zero)], zoom: 1, container: canvas,
                                                 perform: screen.perform).count, 0, "only the days' entries")
    }

    /// The card turns over from where the cell is on the window now (scrolled), not from its place on the paper.
    func testTheCellsPlaceFollowsTheScroll() throws {
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else {
            throw XCTSkip("the test host has no window scene")
        }
        let window = UIWindow(windowScene: scene)
        let canvas = UIScrollView(frame: CGRect(x: 0, y: 40, width: 400, height: 600))
        window.addSubview(canvas)
        let screen = Screen()
        let element = try XCTUnwrap(DayAccessibility.elements([item("day:2027-03-08", CGRect(x: 100, y: 200, width: 60, height: 40))], zoom: 0.5,
                                                              container: canvas, perform: screen.perform).first)
        _ = element.accessibilityActivate()
        canvas.contentOffset = CGPoint(x: 0, y: 90)
        _ = element.accessibilityActivate()
        XCTAssertEqual(screen.frames, [CGRect(x: 50, y: 140, width: 30, height: 20), CGRect(x: 50, y: 50, width: 30, height: 20)])
    }

    /// The canvas's reading order on the month of March 2027: 3/8's day, its events, its photo; 3/10's day, the all-day bar that
    /// begins there and the timed chip; 3/11 and 3/12 (the bar passes over them) alone; then what is in no day's cell. The events
    /// keep their own order, names, frames and actions (`EventAccessibility`), and without days the list is 1.7's.
    func testADayThenItsEventsThenItsItems() throws {
        let page = month(3, events)
        let zoom: CGFloat = 0.5
        let canvas = UIScrollView()
        let days = DayAccessibility.cells(page)
        let dayItems = DayAccessibility.items(days, contents: contents(days.map(\.day), events: events))
        let eventItems = EventAccessibility.items(for: page, events: events, refusal: { _ in nil })
        let cell = try XCTUnwrap(page.cells[.day(mar8)])
        let photos = [item("item:memo", CGRect(x: 20, y: page.size.height - 40, width: 30, height: 30)),
                      item("item:photo", CGRect(x: cell.maxX - 40, y: cell.maxY - 40, width: 60, height: 60))]
        let made = DayAccessibility.elements(dayItems, zoom: zoom, container: canvas) { _, _, _ in true }
            + EventAccessibility.elements(eventItems, zoom: zoom, container: canvas) { _, _ in true }
            + photos.map { ItemSpokenElement(item: $0, itemId: String($0.eventId.dropFirst(5)), zoom: zoom, container: canvas, value: nil) { _, _ in true } }
        func ids(_ elements: [UIAccessibilityElement]) -> [String] {
            elements.map { element in
                (element as? DaySpokenElement).map { "day \($0.day)" } ?? (element as? EventSpokenElement)?.eventId
                    ?? (element as? ItemSpokenElement)?.itemId ?? "?"
            }
        }
        let read = DayAccessibility.inCellOrder(made)
        XCTAssertEqual(ids(read), ["day 2027-03-08", "standup", "review", "photo", "day 2027-03-10", "trip", "call",
                                   "day 2027-03-11", "day 2027-03-12", "memo"])
        XCTAssertEqual(read.count, made.count)
        XCTAssertTrue(made.allSatisfy { one in read.contains { $0 === one } }, "the same elements")
        XCTAssertEqual(ids(read.filter { $0 is EventSpokenElement }), eventItems.map(\.eventId), "the events' own order")
        let events = made.filter { !($0 is DaySpokenElement) }
        XCTAssertEqual(ids(DayAccessibility.inCellOrder(events)), ids(events), "without days: as it was")
    }

    /// The canvas's whole chain (`withRelief`, then `withItems`): the list has the days first, then the events and the items as
    /// before; the elements come in reading order; an event and an item keep their makers.
    func testTheCanvasReadsTheDaysWithTheirEvents() throws {
        let page = month(3, events)
        let cells = DayAccessibility.cells(page)
        let screen = Screen()
        var view = InkCanvasView(layout: page, paper: try XCTUnwrap(PaperSpan.paperContent(of: page)), tool: CanvasTool.ink(InkPresets.defaultPen),
                                 allowFinger: false, page: .constant(InkPage.empty(pageId: page.pageId)), initialScrollY: 0,
                                 onTap: { _, _ in }, onInkBoundsChanged: {}, undoTrigger: 0, redoTrigger: 0)
        let eventItems = EventAccessibility.items(for: page, events: events, refusal: { _ in nil })
        view.eventSpoken = eventItems
        view.makeEventElements = { items, zoom, canvas in EventAccessibility.elements(items, zoom: zoom, container: canvas) { _, _ in true } }
        let plain = PaperItemRouting.elements(base: view.makeEventElements, items: PaperItemDragController())
        let wiring = ReliefCanvasWiring(paperRelief: nil, slabAt: { _, _ in nil }, liftMode: .off, onLift: { _ in }, target: { _, _ in .paper },
                                        open: { _ in false },
                                        daySpoken: DayAccessibility.items(cells, contents: contents(cells.map(\.day), events: events)),
                                        makeDayElements: { items, zoom, canvas in
                                            DayAccessibility.elements(items, zoom: zoom, container: canvas, perform: screen.perform)
                                        })
        let relief = view.withRelief(wiring)
        XCTAssertEqual(Array(relief.eventSpoken.dropFirst(4)), eventItems, "the events' entries as they were, after the days")
        let make = PaperItemRouting.elements(base: relief.makeEventElements, items: PaperItemDragController())
        let canvas = UIScrollView()
        let made = make(relief.eventSpoken, 1, canvas)
        XCTAssertEqual(made.map { ($0 as? DaySpokenElement)?.day.description ?? ($0 as? EventSpokenElement)?.eventId },
                       ["2027-03-08", "standup", "review", "2027-03-10", "trip", "call", "2027-03-11", "2027-03-12"])
        _ = made[0].accessibilityActivate()
        XCTAssertEqual(screen.log, ["card 2027-03-08"])
        // Without days (VoiceOver off, the week and the day): the events' elements as in 1.7.
        XCTAssertEqual(plain(eventItems, 1, canvas).map { $0.accessibilityLabel ?? "" }, eventItems.map(\.label))
        var none = wiring
        none.daySpoken = []
        XCTAssertEqual(view.withRelief(none).eventSpoken, eventItems)
    }

    // MARK: The clear view over the canvas

    /// A canvas that answers `accessibilityElements` itself, as PencilKit's does on iOS 27 with VoiceOver on (its lines), or with
    /// what it was given (`answer` nil).
    private final class AnsweringCanvas: PKCanvasView {
        var answer: [Any]?
        override var accessibilityElements: [Any]? {
            get { answer ?? super.accessibilityElements }
            set { super.accessibilityElements = newValue }
        }
        var gestures: [UIAccessibilityScrollDirection] = []
        override func accessibilityScroll(_ direction: UIAccessibilityScrollDirection) -> Bool {
            gestures.append(direction)
            return true
        }
    }

    /// The elements put on a canvas that answers with its own lines are given by the clear view over it: the same list, in the
    /// canvas's coordinates, gone when the canvas's is; one view a canvas, just above it, that takes no touch.
    func testTheClearViewGivesWhatTheCanvasWasGiven() throws {
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else {
            throw XCTSkip("the test host has no window scene")
        }
        let window = UIWindow(windowScene: scene)
        let host = UIView(frame: CGRect(x: 0, y: 30, width: 400, height: 500)), canvas = AnsweringCanvas(frame: host.bounds), above = UIView()
        canvas.contentInsetAdjustmentBehavior = .never
        window.addSubview(host)
        [canvas, above].forEach(host.addSubview)
        canvas.contentSize = CGSize(width: 400, height: 2_000)
        let lines = [UIAccessibilityElement(accessibilityContainer: canvas)]
        canvas.answer = lines

        let place = try XCTUnwrap(SpokenPaperView.place(for: canvas) as? SpokenPaperView)
        XCTAssertTrue(SpokenPaperView.place(for: canvas) === place, "one view a canvas")
        XCTAssertEqual(host.subviews.count, 3)
        XCTAssertTrue(host.subviews[1] === place, "just above the canvas")
        XCTAssertNil(place.accessibilityElements, "nothing given yet")
        XCTAssertFalse(place.isAccessibilityElement)
        XCTAssertTrue(host.hitTest(CGPoint(x: 100, y: 100), with: nil)?.isDescendant(of: canvas) == true, "the touches are the canvas's")

        let screen = Screen()
        let made = DayAccessibility.onPaper(canvas) { container in
            XCTAssertTrue(container === place, "the elements' container")
            return EventAccessibility.elements([item("e1", CGRect(x: 10, y: 1_010, width: 20, height: 10))], zoom: 1, container: container) { _, _ in true }
                + DayAccessibility.elements([item("day:2027-03-08", CGRect(x: 0, y: 1_000, width: 60, height: 40))], zoom: 1, container: container,
                                            perform: screen.perform)
        }
        XCTAssertEqual(made.map { $0 is DaySpokenElement }, [true, false], "in reading order")
        canvas.accessibilityElements = made
        XCTAssertTrue(canvas.accessibilityElements?.first as AnyObject? === lines[0], "the canvas reads its lines")
        XCTAssertEqual(place.accessibilityElements?.count, 2)
        XCTAssertTrue(place.accessibilityElements?.first as AnyObject? === made[0])

        canvas.contentOffset = CGPoint(x: 0, y: 900)
        _ = made[0].accessibilityActivate()
        XCTAssertEqual(screen.frames, [CGRect(x: 0, y: 130, width: 60, height: 40)], "where the cell is on the window, scrolled")

        // VoiceOver's element made again under a card: found in the view's list now.
        XCTAssertTrue(SpokenFocus.current(made[1]) === made[1])

        canvas.answer = nil
        XCTAssertNil(place.accessibilityElements, "a canvas that gives its list itself: each element once")
        canvas.answer = []
        XCTAssertEqual(place.accessibilityElements?.count, 2, "no lines: the list all the same")
        canvas.accessibilityElements = nil
        XCTAssertNil(place.accessibilityElements, "taken off the canvas: gone")
    }

    /// The week and the day have no days' elements: their events and items are given where VoiceOver finds them all the same.
    func testAPageWithoutDaysIsGivenByTheClearViewToo() throws {
        let host = UIView(frame: CGRect(x: 0, y: 0, width: 400, height: 500)), canvas = AnsweringCanvas(frame: host.bounds)
        host.addSubview(canvas)
        canvas.answer = []
        let make = PaperItemRouting.elements(base: { items, zoom, container in
            EventAccessibility.elements(items, zoom: zoom, container: container) { _, _ in true }
        }, items: PaperItemDragController())
        canvas.accessibilityElements = make([item("e1", CGRect(x: 10, y: 10, width: 20, height: 10))], 1, canvas)
        let place = try XCTUnwrap(host.subviews.compactMap { $0 as? SpokenPaperView }.first)
        let given = try XCTUnwrap(place.accessibilityElements?.first as? UIAccessibilityElement)
        XCTAssertTrue(given.accessibilityContainer as AnyObject? === place)
        XCTAssertEqual(canvas.accessibilityElements?.count, 0, "the canvas itself gives only its lines")
    }

    /// 1.7's mirror of the items (`PaperItemSpokenMirror`) stands beside the canvas and stands in where the canvas loses them. The clear
    /// view gives them now, so the mirror is silent: over the whole window each item is read once, whoever gives it.
    func testTheItemsAreReadOnce() throws {
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else {
            throw XCTSkip("the test host has no window scene")
        }
        let page = month(3, events), board = PaperItemsBoard(), controller = PaperItemDragController(board: board)
        let cell = try XCTUnwrap(page.cells[CellKey.day(mar8)])
        let items = try (1...2).map { n -> PaperItem in
            let place = try XCTUnwrap(PaperItems.place(paperRect: CGRect(x: cell.minX + 10, y: cell.minY + CGFloat(n * 30), width: 60, height: 24), layout: page))
            return PaperItem(id: ItemHitTests.id(n), kind: .text, cell: place.cell, rect: place.rect, t: Int64(n), dev: "tests", day: place.day, text: "label \(n)")
        }
        board.set(pageId: page.pageId, items: items)
        controller.layout = page
        XCTAssertEqual(controller.placements().count, 2)

        let window = UIWindow(windowScene: scene)
        let host = UIView(frame: CGRect(x: 0, y: 30, width: 400, height: 500)), canvas = AnsweringCanvas(frame: host.bounds)
        let mirror = PaperItemSpokenMirror.MirrorView(frame: host.frame)
        mirror.controller = controller
        window.addSubview(host)
        host.addSubview(canvas)
        window.addSubview(mirror)
        /// The items VoiceOver finds in the window, by who gives them.
        func read() -> [(item: String, from: UIView?)] {
            var found: [(String, UIView?)] = [], views: [UIView] = [window]
            while let view = views.popLast() {
                found += (view.accessibilityElements ?? []).compactMap { ($0 as? ItemSpokenElement).map { ($0.itemId, view) } }
                views += view.subviews
            }
            return found.sorted { $0.0 < $1.0 }
        }
        let ids = items.map(\.id).sorted()

        canvas.answer = [UIAccessibilityElement(accessibilityContainer: canvas)]
        XCTAssertEqual(read().map(\.item), ids, "nothing given to the canvas yet: the mirror's")
        XCTAssertTrue(read().allSatisfy { $0.from === mirror })

        let make = PaperItemRouting.elements(base: { spoken, zoom, container in
            EventAccessibility.elements(spoken, zoom: zoom, container: container) { _, _ in true }
        }, items: controller)
        let spoken = PaperItemAccessibilityHook.spokenItems(controller.placements(), readOnly: false)
        XCTAssertEqual(spoken.count, 2)
        canvas.accessibilityElements = make([item("e1", CGRect(x: 10, y: 10, width: 20, height: 10))] + spoken, 1, canvas)
        let place = try XCTUnwrap(host.subviews.compactMap { $0 as? SpokenPaperView }.first)
        XCTAssertEqual(read().map(\.item), ids, "the lines are the canvas's, the items the clear view's: each once")
        XCTAssertTrue(read().allSatisfy { $0.from === place })

        canvas.answer = nil
        XCTAssertEqual(read().map(\.item), ids, "a canvas that gives its list itself")
        XCTAssertTrue(read().allSatisfy { $0.from === canvas })

        canvas.answer = []
        canvas.accessibilityElements = nil
        XCTAssertEqual(read().map(\.item), ids, "taken off the canvas: the mirror's again")
        XCTAssertTrue(read().allSatisfy { $0.from === mirror })
    }

    /// VoiceOver goes to a day out of sight (a zoomed page): the paper comes to it by the least move, the element is told of once, and the
    /// view's coordinates stay the canvas's. A day in sight, the element of another view and a notice without one move nothing.
    func testThePaperFollowsVoiceOver() throws {
        let host = UIView(frame: CGRect(x: 0, y: 0, width: 400, height: 500)), canvas = AnsweringCanvas(frame: host.bounds)
        canvas.contentInsetAdjustmentBehavior = .never
        host.addSubview(canvas)
        canvas.contentSize = CGSize(width: 1_200, height: 2_000)
        canvas.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 60, right: 0)
        let place = try XCTUnwrap(SpokenPaperView.place(for: canvas) as? SpokenPaperView)
        var told: [UIAccessibilityElement] = []
        func focus(_ element: Any?) {
            NotificationCenter.default.post(name: UIAccessibility.elementFocusedNotification, object: nil,
                                            userInfo: element.map { [UIAccessibility.focusedElementUserInfoKey: $0] })
        }
        place.moved = {
            told.append($0)
            focus($0)  // VoiceOver is on it again
        }
        func day(_ rect: CGRect, in container: UIView) throws -> UIAccessibilityElement {
            try XCTUnwrap(DayAccessibility.elements([item("day:2027-03-08", rect)], zoom: 2, container: container) { _, _, _ in true }.first)
        }

        let right = try day(CGRect(x: 300, y: 50, width: 80, height: 60), in: place)  // on the canvas: 600…760, 100…220
        focus(right)
        XCTAssertEqual(canvas.contentOffset, CGPoint(x: 360, y: 0))
        XCTAssertEqual(place.bounds.origin, canvas.contentOffset)
        XCTAssertEqual(told.count, 1)
        XCTAssertTrue(told.first === right)
        focus(right)
        XCTAssertEqual(told.count, 1, "it is on the screen")

        focus(try day(CGRect(x: 100, y: 900, width: 80, height: 60), in: place))  // 200…360, 1800…1920
        XCTAssertEqual(canvas.contentOffset, CGPoint(x: 200, y: 1_480), "clear of the inset at the bottom")
        focus(try day(CGRect(x: 0, y: 930, width: 500, height: 40), in: place))  // wider than the screen, which it fills
        XCTAssertEqual(canvas.contentOffset, CGPoint(x: 200, y: 1_500))
        XCTAssertEqual(told.count, 3)

        focus(try day(CGRect(x: 0, y: 0, width: 80, height: 60), in: canvas))
        focus(UIView())
        focus(nil)
        XCTAssertEqual(canvas.contentOffset, CGPoint(x: 200, y: 1_500), "not this view's")
        XCTAssertEqual(told.count, 3)

        XCTAssertTrue(place.accessibilityScroll(.down))
        XCTAssertEqual(canvas.gestures, [.down], "three fingers scroll the paper")
    }

    /// The least move along each side: none for a frame in sight or one that fills the screen, else the nearer edge.
    func testTheLeastMoveToAFrame() {
        let shown = CGRect(x: 100, y: 100, width: 300, height: 400)
        func step(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CGVector {
            SpokenPaperView.step(toShow: CGRect(x: x, y: y, width: w, height: h), in: shown)
        }
        XCTAssertEqual(step(120, 150, 100, 100), .zero)
        XCTAssertEqual(step(100, 100, 300, 400), .zero)
        XCTAssertEqual(step(60, 80, 100, 100), CGVector(dx: -40, dy: -20))
        XCTAssertEqual(step(350, 450, 100, 100), CGVector(dx: 50, dy: 50))
        XCTAssertEqual(step(0, 0, 900, 900), .zero, "it fills the screen")
        XCTAssertEqual(step(500, 100, 600, 400), CGVector(dx: 400, dy: 0), "from its near edge")
        XCTAssertEqual(step(-900, 100, 600, 400), CGVector(dx: -700, dy: 0))
        for frame in [CGRect(x: 60, y: 80, width: 100, height: 100), CGRect(x: 500, y: 100, width: 600, height: 400), CGRect(x: -900, y: 0, width: 600, height: 20)] {
            let by = SpokenPaperView.step(toShow: frame, in: shown)
            XCTAssertEqual(SpokenPaperView.step(toShow: frame, in: shown.offsetBy(dx: by.dx, dy: by.dy)), .zero, "there after one move")
        }
        XCTAssertEqual(SpokenPaperView.step(toShow: .null, in: shown), .zero)
        XCTAssertEqual(SpokenPaperView.step(toShow: CGRect(x: 0, y: 0, width: 9, height: 9), in: .zero), .zero)
    }

    /// A plain view (the tests') and a canvas alone stay the elements' container themselves.
    func testWhichContainersGetTheView() {
        let scroll = UIScrollView(), host = UIView()
        host.addSubview(scroll)
        XCTAssertTrue(SpokenPaperView.place(for: scroll) === scroll)
        XCTAssertEqual(host.subviews.count, 1)
        let alone = PKCanvasView()
        XCTAssertTrue(SpokenPaperView.place(for: alone) === alone)
        // Before VoiceOver came on, too (PencilKit's own answer is loaded with it; the elements are not made again then).
        host.addSubview(alone)
        XCTAssertTrue(SpokenPaperView.place(for: alone) is SpokenPaperView)
    }

    /// The days get elements while VoiceOver or Switch Control is on, never in the screenshots (the UI tests' tree stays).
    func testWhenTheDaysSpeak() {
        XCTAssertFalse(DayAccessibility.speaks(voiceOver: false, switchControl: false, screenshot: false))
        XCTAssertTrue(DayAccessibility.speaks(voiceOver: true, switchControl: false, screenshot: false))
        XCTAssertTrue(DayAccessibility.speaks(voiceOver: false, switchControl: true, screenshot: false))
        XCTAssertFalse(DayAccessibility.speaks(voiceOver: true, switchControl: true, screenshot: true))
    }

    // MARK: The heading

    /// The names of the heading's dates: only the days with contents (the others keep 「…（日表示へ）」).
    func testTheHeadingsNames() {
        let week = WeekLayoutEngine.layout(WeekLayoutInput(focus: mar8, events: events, inkBottoms: [:], now: at(mar8, 12)))
        let names = DaySpokenHeader.names(week.dateLabels, contents: contents(week.dateLabels.map(\.day), events: events))
        XCTAssertEqual(names.count, 4)
        XCTAssertEqual(names[mar8], "3月8日 月曜日、予定 2")
        XCTAssertEqual(names[mar10], "3月10日 水曜日、予定 2")
        XCTAssertNil(names[DayKey(year: 2027, month: 3, day: 9)])
    }

    /// The heading's five date cells take the days after their spoken names (whose words stay), and the default value is nil.
    func testTheHeadingsDatesTakeTheNamesAndTheWordsStay() throws {
        XCTAssertNil(EnvironmentValues().daySpokenHeader, "nil: the heading as it was")
        let flat = try Self.code("Sources/TegakiCalendar/Views/StickyHeaderView.swift")
        func count(_ text: String) -> Int { flat.components(separatedBy: text).count - 1 }
        XCTAssertEqual(count(".modifier(DaySpokenDate("), 5)
        XCTAssertEqual(count(".accessibilityLabel(L.format(\"header.day.spoken\", Self.dayLabel(label))) .modifier(DaySpokenDate(day: label.day))"), 2,
                       "the week's, one page and joined")
        XCTAssertEqual(count(".accessibilityLabel(label.map { Self.dayLabel($0) } ?? \"\") .modifier(DaySpokenDate(day: label?.day))"), 1, "the day's")
        XCTAssertEqual(count(".accessibilityLabel(Self.dayLabel(label, language: language)) .modifier(DaySpokenDate(day: label.day))"), 2,
                       "the joined days', full and thin")
    }

    /// The heading with names draws the same pixels: only VoiceOver's reading changes.
    func testTheHeadingsPixelsStay() throws {
        let week = WeekLayoutEngine.layout(WeekLayoutInput(focus: mar8, events: events, inkBottoms: [:], now: at(mar8, 12)))
        let names = DaySpokenHeader.names(week.dateLabels, contents: contents(week.dateLabels.map(\.day), events: events))
        func picture(_ header: DaySpokenHeader?) throws -> Data {
            let view = StickyHeaderView(paper: .week(WeekPaperContent(layout: week)), now: at(mar8, 12),
                                        viewport: PaperViewport(offsetX: 0, zoom: 0.5, width: 700), onDayTap: { _ in }, onMonthTap: { _ in })
                .environment(\.daySpokenHeader, header)
                .frame(width: 700)
            let renderer = ImageRenderer(content: view)
            renderer.scale = 2
            let image = try XCTUnwrap(renderer.cgImage)
            return try XCTUnwrap(image.dataProvider?.data as Data?)
        }
        let plain = try picture(nil)
        XCTAssertEqual(try picture(DaySpokenHeader(names: names, offersPage: true) { _, _ in }), plain)
    }

    // MARK: The focus

    private final class Focus {
        var now: Any?
        var posted: [AnyObject?] = []
    }

    private func focus(_ log: Focus) -> SpokenFocus {
        let focus = SpokenFocus()
        focus.focused = { log.now }
        focus.post = { log.posted.append($0.map { $0 as AnyObject }) }
        focus.later = { $0() }
        return focus
    }

    /// The card's state is followed at once (before the screen is covered, when VoiceOver is still on the element), and the same
    /// state told again changes nothing: the element kept is the one from before the card, never one of the card's.
    func testTheFocusIsKeptBeforeTheScreenIsCovered() {
        let log = Focus(), focus = focus(log)
        let day = NSObject(), inCard = NSObject()
        let shown = CurrentValueSubject<Bool, Never>(false)
        focus.follow(shown)
        XCTAssertEqual(log.posted.count, 0, "no card yet")
        log.now = day
        shown.send(true)
        log.now = inCard
        shown.send(true)
        XCTAssertEqual(log.posted.count, 0)
        shown.send(false)
        XCTAssertEqual(log.posted.count, 1)
        XCTAssertTrue(log.posted.first! === day)
        shown.send(false)
        XCTAssertEqual(log.posted.count, 1, "once per card")

        // The controller's own state, as the screen gives it.
        let controller = FlipCardController()
        focus.follow(controller.$state.map(\.isShown))
        log.now = day
        XCTAssertTrue(controller.open(ReliefCardOpening(subject: .day(mar8, pressed: nil), source: .other, from: nil, steps: [])))
        log.now = inCard
        controller.close()
        XCTAssertEqual(log.posted.count, 2)
        XCTAssertTrue(log.posted.last! === day)
    }

    /// The card gone: back to the element VoiceOver was on; the canvas's elements made again under the card: the new one of the
    /// same day (or event); the canvas gone: the top; VoiceOver off: nothing.
    func testTheFocusGoesBackToTheElement() throws {
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else {
            throw XCTSkip("the test host has no window scene")
        }
        let window = UIWindow(windowScene: scene)
        let canvas = UIScrollView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
        window.addSubview(canvas)
        window.isHidden = false
        defer { window.isHidden = true }
        func made(_ label: String) -> [UIAccessibilityElement] {
            DayAccessibility.elements([item("day:2027-03-08", CGRect(x: 0, y: 0, width: 10, height: 10), label),
                                       item("day:2027-03-10", CGRect(x: 20, y: 0, width: 10, height: 10), label)], zoom: 1, container: canvas) { _, _, _ in true }
                + EventAccessibility.elements([item("e1", CGRect(x: 0, y: 0, width: 5, height: 5), label)], zoom: 1, container: canvas) { _, _ in true }
        }
        canvas.accessibilityElements = made("a")
        let log = Focus()
        let focus = focus(log)

        focus.cardShown(true)
        focus.cardShown(false)
        XCTAssertEqual(log.posted.count, 0, "VoiceOver off")

        let old = try XCTUnwrap(canvas.accessibilityElements as? [UIAccessibilityElement])
        log.now = old[1]
        focus.cardShown(true)
        log.now = NSObject()  // the card's own elements now
        focus.cardShown(false)
        XCTAssertEqual(log.posted.count, 1)
        XCTAssertTrue(log.posted[0] === old[1], "the same element")
        focus.cardShown(false)
        XCTAssertEqual(log.posted.count, 1, "once per card")

        for index in [1, 2] {
            canvas.accessibilityElements = old
            log.now = old[index]
            focus.cardShown(true)
            let new = made("b")
            canvas.accessibilityElements = new
            focus.cardShown(false)
            XCTAssertTrue(log.posted.last! === new[index], "the new one of the same day or event")
        }

        canvas.accessibilityElements = old
        log.now = old[0]
        focus.cardShown(true)
        canvas.removeFromSuperview()
        focus.cardShown(false)
        XCTAssertEqual(log.posted.count, 4)
        XCTAssertNil(log.posted.last!, "another page: the top of the screen")

        let bar = NSObject()  // a SwiftUI element (a bar of the band, a date of the heading)
        log.now = bar
        focus.cardShown(true)
        focus.cardShown(false)
        XCTAssertTrue(log.posted.last! === bar)
    }

    /// The joined months show a day at their seam twice, and an event's bar has an element in each week and page: made again under a card, the
    /// focus goes to the one that lies where VoiceOver was, not to the first of them.
    func testTheFocusGoesBackToTheNearerOfTwo() throws {
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else {
            throw XCTSkip("the test host has no window scene")
        }
        let window = UIWindow(windowScene: scene)
        let canvas = UIScrollView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
        window.addSubview(canvas)
        window.isHidden = false
        defer { window.isHidden = true }
        func made(_ label: String, moved: CGFloat = 0) -> [UIAccessibilityElement] {
            let left = CGRect(x: 0, y: 200, width: 20, height: 20), right = CGRect(x: 150 + moved, y: 10 + moved, width: 20, height: 20)
            return DayAccessibility.elements([item("day:2027-03-01", left, label), item("day:2027-03-01", right, label)], zoom: 1, container: canvas) { _, _, _ in true }
                + EventAccessibility.elements([item("e1", left, label), item("e1", right, label)], zoom: 1, container: canvas) { _, _ in true }
        }
        for index in 0..<4 {
            let log = Focus(), focus = focus(log)
            let old = made("a")
            canvas.accessibilityElements = old
            log.now = old[index]
            focus.cardShown(true)
            // The event moved a little: its new elements lie beside the old ones.
            let new = made("b", moved: 6)
            canvas.accessibilityElements = new
            focus.cardShown(false)
            XCTAssertTrue(log.posted.last! === new[index], "element \(index)")
        }
    }

    // MARK: The screen

    /// The screen hands the days to both canvases and the heading, whatever 「立体のマス」 says (§3.14: the taps open the cards
    /// with it off too), asks for the counts of the year's timed events, and gives the focus back.
    func testTheScreensLines() throws {
        let code = try Self.code("Sources/TegakiCalendar/Views/CalendarRootScreen.swift")
        func count(_ text: String) -> Int { code.components(separatedBy: text).count - 1 }
        XCTAssertEqual(count("daySpoken: reliefDaySpoken(joined: joined),"), 1)
        XCTAssertEqual(count("DayAccessibility.elements(items, zoom: zoom, container: canvas) { reliefDaySpoke($0, $1, from: $2, joined: joined) }"), 1)
        XCTAssertEqual(count(".environment(\\.daySpokenHeader, reliefSpokenHeader)"), 1)
        XCTAssertEqual(count("DayAccessibility.speaks(voiceOver: voiceOverOn, switchControl: switchControlOn, "
                             + "screenshot: ScreenshotMode.isActive)"), 1)
        // Both are the environment's, which draws the screen again when one is turned on or off while the app runs.
        XCTAssertEqual(count("@Environment(\\.accessibilityVoiceOverEnabled) private var voiceOverOn"), 1)
        XCTAssertEqual(count("@Environment(\\.accessibilitySwitchControlEnabled) private var switchControlOn"), 1)
        XCTAssertEqual(count("isSwitchControlRunning"), 0)
        // With 「立体のマス」 off too: no way to the days' names asks for the relief.
        for from in ["private var reliefDaysSpeak: Bool", "private func reliefDaySpoken(joined: Bool)", "private var reliefSpokenHeader: DaySpokenHeader?",
                     "private func reliefDaySpoke("] {
            let body = try XCTUnwrap(code.components(separatedBy: from).dropFirst().first?.components(separatedBy: " private ").first, from)
            for asks in ["reliefStyle", "reliefOn", "ReliefSettings", "relief ==", "relief !="] { XCTAssertFalse(body.contains(asks), "\(from) asks \(asks)") }
        }
        XCTAssertEqual(count(".onAppear { spokenFocus.follow(flipCard.$state.map(\\.isShown)) }"), 1)
        // Under a card the screen is not read; with nobody to read it, nothing changes (the UI tests' tree).
        XCTAssertEqual(count(".accessibilityAddTraits(flipCard.isShown && reliefDaysSpeak ? .isModal : [])"), 1)
        let spoke = try XCTUnwrap(code.components(separatedBy: "private func reliefDaySpoke(").dropFirst().first?.prefix(900))
        XCTAssertTrue(spoke.contains("guard !reliefCovered else { return false }"), "nothing under a card or a sheet")
        XCTAssertTrue(spoke.contains("case .card: reviewTask?.cancel() let subject = ReliefCardSubject.day(day, pressed: nil) return flipCard.open("))
        XCTAssertTrue(spoke.contains("case .page: show(kind: .day, focus: day) return true"))
    }
}
