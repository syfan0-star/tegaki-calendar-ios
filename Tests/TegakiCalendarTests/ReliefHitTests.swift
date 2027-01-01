import CoreGraphics
import InkModel
import Layout
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.1, §3.2, §5.4 ReliefHitTests; RF-1, RF-2; role F): the layers of the tap on the paper, read by
// table: 予定 ＞ 写真・PDF・札 ＞ 日付の字の枠 ＞ 中身のある日の板 ＞ 紙. The frozen `tapTarget` is asked as it is; a week's box is
// its event, a month's bar or chip and a year's chip are their day's slab with the event pressed (a bar across days: the day
// under the finger), a date of a day with contents keeps its 1.0 frame (the small screen's month: the 44 pt square), the year's
// gutter number is always the date, a day without contents is today's date or paper.

@MainActor
final class ReliefHitTests: XCTestCase {
    private let wednesday = DayKey(year: 2026, month: 10, day: 14)
    private lazy var now = wednesday.startOfDay().addingTimeInterval(10 * 3600)
    private let calendar = DayKey.deviceCalendar
    private func at(_ day: DayKey, _ hour: Int) -> Date {
        day.startOfDay(in: calendar).addingTimeInterval(TimeInterval(hour) * 3600)
    }

    private var events: [LayoutEvent] {
        [
            LayoutEvent(id: "trip", title: "旅行", allDay: true, start: at(wednesday, 0), end: at(wednesday.adding(days: 2), 0),
                        colorHex: "#2563eb", calendarId: "c"),
            LayoutEvent(id: "meeting", title: "打合せ", allDay: false, start: at(wednesday, 10), end: at(wednesday, 11),
                        colorHex: "#16a34a", calendarId: "c"),
        ]
    }

    private func relief(_ layout: any PageLayout, _ point: CGPoint, zoom: CGFloat = 0.7371, small: Bool = false,
                        days: Set<DayKey> = [], placed: [ItemHit.Placed] = [], event: EventHit? = nil) -> ReliefTarget {
        ReliefTap.relief(layout: layout, point: point, zoom: zoom, smallScreen: small, allowFinger: false, currentMonth: 10,
                         event: event, placed: placed, days: ReliefDayMap(days: days))
    }

    private func centre(_ rect: CGRect) -> CGPoint {
        CGPoint(x: rect.midX, y: rect.midY)
    }

    /// The week's and the day's timed box is its event, and its slab is the box.
    func testATimedBoxIsItsEvent() throws {
        let week = WeekLayoutEngine.layout(WeekLayoutInput(focus: wednesday, events: events, inkBottoms: [:], now: now))
        let day = DayLayoutEngine.layout(DayLayoutInput(day: wednesday, events: events, inkBottoms: [:], now: now))
        for layout in [week as any PageLayout, day] {
            let box = try XCTUnwrap(layout.timedBoxes.first { $0.eventId == "meeting" })
            XCTAssertEqual(relief(layout, centre(box.frame)), .event("meeting"), "\(layout.kind)")
            let slab = try XCTUnwrap(ReliefTap.slab(layout: layout, point: centre(box.frame), zoom: 1, smallScreen: false,
                                                    allowFinger: false, currentMonth: 10, days: .none))
            XCTAssertEqual(slab, ReliefSlab(kind: .event("meeting"), paperRect: box.frame))
            XCTAssertEqual(relief(layout, CGPoint(x: box.frame.midX, y: box.frame.maxY + 400)), .paper, "the grid outside the boxes")
        }
    }

    /// The month: a bar or a chip is its day's slab with the event pressed; a bar across days answers the day under the finger.
    func testAMonthsBarAndChipAreTheirDaysSlab() throws {
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: events,
                                                               inkBottoms: [:], now: now))
        let chip = try XCTUnwrap(month.timedChips.first { $0.eventId == "meeting" })
        XCTAssertEqual(relief(month, centre(chip.frame), days: [wednesday]), .daySlab(wednesday, pressed: "meeting"))
        let bar = try XCTUnwrap(month.allDayBars.first { $0.eventId == "trip" })
        let thursday = wednesday.adding(days: 1)
        let cell15 = try XCTUnwrap(month.cells[.day(thursday)])
        let onThursday = CGPoint(x: cell15.midX, y: bar.frame.midY)
        XCTAssertTrue(bar.frame.contains(onThursday))
        XCTAssertEqual(relief(month, onThursday, days: [wednesday, thursday]), .daySlab(thursday, pressed: "trip"))
        // The slab of hold then up is the day's as the paper draws it: its cell less the paper around the slab.
        let slab = try XCTUnwrap(ReliefTap.slab(layout: month, point: onThursday, zoom: 1, smallScreen: false, allowFinger: false,
                                                currentMonth: 10, days: ReliefDayMap(days: [thursday])))
        XCTAssertEqual(slab, ReliefSlab(kind: .day(thursday, pressed: "trip"), paperRect: cell15.insetBy(dx: 4, dy: 4)))
    }

    /// The place a day's slab turns, sinks and swells at is the place it is drawn at, on the month, the year and a joined page.
    func testADaysSlabIsWhereItIsDrawn() throws {
        let day = wednesday, plan = ReliefStyle(dayLevels: [day: .two])
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [], inkBottoms: [:], now: now))
        let year = YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: [], inkBottoms: [:], now: now))
        for (layout, kind, zoom) in [(month as any PageLayout, PageKind.month, CGFloat(1)), (year, .year, 0.6065)] {
            let cell = try XCTUnwrap(ReliefTap.dayCell(layout, day)), geometry = try XCTUnwrap(ReliefSlabPlan.geometry(cell: cell, level: .two, kind: kind))
            let drawn = geometry.face.union(geometry.band)
            XCTAssertEqual(ReliefTap.slabRects(of: .day(day, pressed: nil), layout: layout), [drawn], "\(kind)")
            let slab = try XCTUnwrap(ReliefTap.slab(layout: layout, point: centre(cell), zoom: zoom, smallScreen: false, allowFinger: false, currentMonth: 10,
                                                    days: ReliefDayMap(days: [day])))
            XCTAssertEqual(slab.paperRect, drawn, "\(kind)")
            XCTAssertEqual(ReliefTap.slabs(of: plan, layout: layout).map(\.rect), [drawn], "\(kind)")
        }
    }

    /// 「+n件」 is its day's slab (not the date as today, RF-27).
    func testMoreChipsAreTheDaysSlab() throws {
        let d21 = DayKey(year: 2026, month: 10, day: 21)
        let many = (0..<12).map { n in
            LayoutEvent(id: "e\(n)", title: "予定\(n)", allDay: false, start: at(d21, 8 + n % 10), end: at(d21, 9 + n % 10),
                        colorHex: "#16a34a", calendarId: "c")
        }
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: many, inkBottoms: [:],
                                                               now: now))
        let more = try XCTUnwrap(month.timedChips.first { $0.isMore && $0.day == d21 }, "a 「+n件」 chip")
        XCTAssertEqual(month.hit(at: centre(more.frame)), .moreChips(d21))
        XCTAssertEqual(relief(month, centre(more.frame), days: [d21]), .daySlab(d21, pressed: nil))
        XCTAssertEqual(ReliefTap.leavesPage(relief(month, centre(more.frame), days: [d21])), true)
    }

    /// The month's date frames: a day with contents keeps its 1.0 frame (the date), its empty part is the slab; a day without
    /// contents is today's date (its frame) or paper (its empty part, never a slab).
    func testTheMonthsDateFrameAndTheSlab() throws {
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [], inkBottoms: [:],
                                                               now: now))
        let d20 = DayKey(year: 2026, month: 10, day: 20)
        let label = try XCTUnwrap(month.dateLabels.first { $0.day == d20 }).frame
        let cell = try XCTUnwrap(month.cells[.day(d20)])
        let number = CGPoint(x: label.minX + 6, y: label.midY)
        let empty = CGPoint(x: cell.midX, y: cell.maxY - 20)
        XCTAssertEqual(relief(month, number, days: [d20]), .dateLabel(d20), "1.0's frame of a day with contents")
        XCTAssertEqual(relief(month, empty, days: [d20]), .daySlab(d20, pressed: nil))
        XCTAssertEqual(relief(month, number), .dateLabel(d20), "a day without contents: the date as today")
        XCTAssertEqual(relief(month, empty), .paper, "a day without contents has no slab")
        XCTAssertNil(ReliefTap.slab(layout: month, point: empty, zoom: 1, smallScreen: false, allowFinger: false, currentMonth: 10,
                                    days: .none))
        // A date number of a day with contents lies on its slab for hold then up.
        XCTAssertEqual(ReliefTap.slab(layout: month, point: number, zoom: 1, smallScreen: false, allowFinger: false, currentMonth: 10,
                                      days: ReliefDayMap(days: [d20]))?.kind, .day(d20, pressed: nil))
        // The memo is paper.
        XCTAssertEqual(relief(month, centre(month.memo), days: [d20]), .paper)
    }

    /// The small screen's month (§3.1 row 8): the 44 pt square around the number, kept in the cell, is the date; the rest of the
    /// 1.0 frame (192 lu wide) is the slab.
    func testTheSmallScreensMonthDateIsA44PointSquare() throws {
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [], inkBottoms: [:],
                                                               now: now))
        let d20 = DayKey(year: 2026, month: 10, day: 20)
        let label = try XCTUnwrap(month.dateLabels.first { $0.day == d20 }).frame
        let cell = try XCTUnwrap(month.cells[.day(d20)])
        let zoom: CGFloat = 0.2871
        let square = ReliefTap.smallMonthTarget(label: label, cell: cell, zoom: zoom)
        XCTAssertEqual(square.width, 44 / zoom, accuracy: 0.01, "44 pt on the screen")
        XCTAssertTrue(cell.contains(square), "kept in the cell")
        let inSquare = CGPoint(x: square.maxX - 2, y: square.midY)
        let farInLabel = CGPoint(x: label.maxX - 2, y: label.midY)
        XCTAssertFalse(square.contains(farInLabel))
        XCTAssertEqual(relief(month, inSquare, zoom: zoom, small: true, days: [d20]), .dateLabel(d20))
        XCTAssertEqual(relief(month, farInLabel, zoom: zoom, small: true, days: [d20]), .daySlab(d20, pressed: nil))
        XCTAssertEqual(relief(month, farInLabel, zoom: 0.7371, small: false, days: [d20]), .dateLabel(d20), "the large screen's 1.0 frame")
    }

    /// The year: a chip (thick or thin) is its day's slab with the event pressed; the gutter number is always the date (and no
    /// slab); a cell of a day with contents is the slab, its 1.0 letter frame the date on a large screen, the slab on a small one.
    func testTheYear() throws {
        let year = YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: events, inkBottoms: [:], now: now))
        let chip = try XCTUnwrap(year.chips.first)
        XCTAssertEqual(relief(year, centre(chip.frame), days: [chip.day]), .daySlab(chip.day, pressed: chip.eventId))
        let d7 = DayKey(year: 2026, month: 10, day: 7)
        let cell = try XCTUnwrap(year.cellFrame(month: 10, day: 7))
        let letter = try XCTUnwrap(year.dateLabels.first { $0.day == d7 }).frame
        let middle = CGPoint(x: cell.midX, y: cell.maxY - 4)
        XCTAssertFalse(letter.contains(middle))
        XCTAssertEqual(relief(year, middle, zoom: 0.6065, days: [d7]), .daySlab(d7, pressed: nil))
        XCTAssertEqual(relief(year, centre(letter), zoom: 0.6065, days: [d7]), .dateLabel(d7), "1.0's letter frame, large screen")
        XCTAssertEqual(relief(year, centre(letter), zoom: 402.0 / 1400, small: true, days: [d7]), .daySlab(d7, pressed: nil),
                       "a small screen's year cell is all slab")
        XCTAssertEqual(relief(year, centre(letter), zoom: 0.6065), .dateLabel(d7), "a day without contents: today's date")
        let row15 = year.rows[14].frame
        let gutter = CGPoint(x: 28, y: row15.midY)
        let d15 = DayKey(year: 2026, month: 10, day: 15)
        XCTAssertEqual(relief(year, gutter, zoom: 0.6065, days: [d15]), .dateLabel(d15), "the gutter number is the date")
        XCTAssertNil(ReliefTap.slab(layout: year, point: gutter, zoom: 0.6065, smallScreen: false, allowFinger: false, currentMonth: 10,
                                    days: ReliefDayMap(days: [d15])), "the gutter has no slab")
        let slab = try XCTUnwrap(ReliefTap.slab(layout: year, point: middle, zoom: 0.6065, smallScreen: false, allowFinger: false,
                                                currentMonth: 10, days: ReliefDayMap(days: [d7])))
        XCTAssertEqual(slab, ReliefSlab(kind: .day(d7, pressed: nil), paperRect: cell.insetBy(dx: 2, dy: 2)))
    }

    /// An item (1.7) lies above the date frames, the slabs and the paper, under the events.
    func testAnItemIsAboveTheSlabAndUnderTheEvent() throws {
        let week = WeekLayoutEngine.layout(WeekLayoutInput(focus: wednesday, events: events, inkBottoms: [:], now: now))
        let box = try XCTUnwrap(week.timedBoxes.first { $0.eventId == "meeting" })
        let item = PaperItem(id: "photo-1", kind: .photo, cell: "grid", rect: CGRect(x: 0, y: 0, width: 1, height: 1), t: 1)
        let onPaper = CGRect(x: box.frame.minX, y: box.frame.maxY + 300, width: 120, height: 90)
        let overBox = CGRect(x: box.frame.minX, y: box.frame.minY, width: 40, height: 20)
        let placed = [ItemHit.Placed(pageId: week.pageId, item: item, rect: onPaper),
                      ItemHit.Placed(pageId: week.pageId, item: PaperItem(id: "photo-2", kind: .photo, cell: "grid",
                                                                         rect: CGRect(x: 0, y: 0, width: 1, height: 1), t: 2),
                                     rect: overBox)]
        XCTAssertEqual(relief(week, centre(onPaper), placed: placed), .item("photo-1"))
        XCTAssertEqual(relief(week, centre(overBox), placed: placed), .event("meeting"), "the event wins over the item")
        // The canvas's events' answer for an item (`EventHit.Kind.item`) is no event.
        let itemHit = ItemHit.eventHit(placed[0])
        XCTAssertEqual(relief(week, centre(onPaper), placed: placed, event: itemHit), .item("photo-1"))
    }

    /// On the month an item laid over a date's frame is the item, for a day with contents and for a day without (§3.2: 項目 ＞
    /// 日付の字の枠), also on the small screen's 44 pt square (R1 of the integration: the order was not pinned).
    func testAnItemOverAMonthsDateIsTheItem() throws {
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [], inkBottoms: [:],
                                                               now: now))
        let d20 = DayKey(year: 2026, month: 10, day: 20)
        let label = try XCTUnwrap(month.dateLabels.first { $0.day == d20 }).frame
        let number = CGPoint(x: label.minX + 6, y: label.midY)
        let over = CGRect(x: number.x - 10, y: number.y - 10, width: 20, height: 20)
        let placed = [ItemHit.Placed(pageId: month.pageId, item: PaperItem(id: "label-1", kind: .photo, cell: "grid",
                                                                           rect: CGRect(x: 0, y: 0, width: 1, height: 1), t: 1),
                                     rect: over)]
        XCTAssertEqual(relief(month, number, days: [d20], placed: placed), .item("label-1"), "a day with contents")
        XCTAssertEqual(relief(month, number, placed: placed), .item("label-1"), "a day without contents")
        XCTAssertEqual(relief(month, number, small: true, days: [d20], placed: placed), .item("label-1"), "the small screen's square")
        XCTAssertEqual(relief(month, number, days: [d20]), .dateLabel(d20), "without the item: the date")
    }

    /// Hold then up over an item turns no slab (§3.1 row 13, 0r-133): not the month's day, not on a joined window; beside the item the day
    /// turns as before, and an event over the item keeps its slab.
    func testHoldThenUpOverAnItemTurnsNoSlab() throws {
        let plan = SpanPlan(kind: .month, weekStart: .monday, deviceClass: .iPad11, orientation: .portrait)
        let index = plan.index(containing: wednesday)
        let pages: [any PageLayout] = (index - 1...index).map { at in
            let first = plan.firstDay(at: at)
            return MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: first.year, month: first.month), events: events, inkBottoms: [:], now: now))
        }
        let span = SpanLayout(pages: pages, plan: plan, firstIndex: index - 1), month = try XCTUnwrap(pages[1] as? MonthPageLayout)
        for (layout, x) in [(month as any PageLayout, CGFloat(0)), (span, span.origin(ofSlot: 1))] {
            let cell = try XCTUnwrap(month.cells[.day(wednesday)]).offsetBy(dx: x, dy: 0)
            let photo = CGRect(x: cell.minX + 20, y: cell.midY, width: 60, height: 40)
            let placed = [ItemHit.Placed(pageId: month.pageId, item: PaperItem(id: "photo-1", kind: .photo, cell: "grid", rect: photo, t: 1), rect: photo)]
            func slab(_ point: CGPoint, event: EventHit? = nil) -> ReliefSlab? {
                ReliefTap.slab(layout: layout, point: point, zoom: 1, smallScreen: false, allowFinger: false, currentMonth: 10,
                               days: ReliefDayMap(days: [wednesday]), event: event, placed: placed)
            }
            XCTAssertNil(slab(centre(photo)))
            XCTAssertEqual(slab(CGPoint(x: photo.maxX + 10, y: photo.midY))?.kind, .day(wednesday, pressed: nil), "beside the photo")
            XCTAssertNotNil(slab(centre(photo), event: EventHit(eventId: "trip", paperRect: photo, kind: .monthItem)), "an event over the photo")
        }
    }

    /// `leavesPage`: the relief's destinations are commands, quiet is not, the rest falls to the screen's closure.
    func testLeavesPage() {
        let day = DayKey(year: 2026, month: 10, day: 20)
        XCTAssertEqual(ReliefTap.leavesPage(.event("a")), true)
        XCTAssertEqual(ReliefTap.leavesPage(.daySlab(day, pressed: nil)), true)
        XCTAssertEqual(ReliefTap.leavesPage(.daySlab(day, pressed: "a")), true)
        XCTAssertEqual(ReliefTap.leavesPage(.quiet), false)
        XCTAssertNil(ReliefTap.leavesPage(.item("a")))
        XCTAssertNil(ReliefTap.leavesPage(.dateLabel(day)))
        XCTAssertNil(ReliefTap.leavesPage(.paper))
        XCTAssertTrue(ReliefTarget.event("a").opensCard)
        XCTAssertTrue(ReliefTarget.daySlab(day, pressed: nil).opensCard)
        for other in [ReliefTarget.item("a"), .dateLabel(day), .quiet, .paper] { XCTAssertFalse(other.opensCard) }
    }

    /// A joined window: the page under the point answers in its own lu; the slab's rect is the window's.
    func testAJoinedWindowAnswersThePageUnderThePoint() throws {
        let plan = SpanPlan(kind: .week, weekStart: .monday, deviceClass: .iPad11, orientation: .portrait)
        let centreIndex = plan.index(containing: wednesday)
        let pages: [any PageLayout] = (centreIndex - 1...centreIndex + 1).map {
            WeekLayoutEngine.layout(WeekLayoutInput(focus: plan.firstDay(at: $0), events: events, inkBottoms: [:], now: now))
        }
        let span = SpanLayout(pages: pages, plan: plan, firstIndex: centreIndex - 1)
        let box = try XCTUnwrap(pages[1].timedBoxes.first { $0.eventId == "meeting" })
        let origin = span.origin(ofSlot: 1)
        let point = CGPoint(x: origin + box.frame.midX, y: box.frame.midY)
        XCTAssertEqual(relief(span, point), .event("meeting"))
        let slab = try XCTUnwrap(ReliefTap.slab(layout: span, point: point, zoom: 1, smallScreen: false, allowFinger: false,
                                                currentMonth: 10, days: .none))
        XCTAssertEqual(slab.paperRect, box.frame.offsetBy(dx: origin, dy: 0))
    }

    // MARK: ‹ › and 「2 / 7」

    /// Each month's grid of 42 days shows days of its neighbours too: a joined window has them on two pages, the card's list has them once.
    /// › goes from day to day to the last one, over the months' borders, and never back.
    func testAJoinedMonthsDaysAreEachOnceInTheOrderOfTime() throws {
        let plan = SpanPlan(kind: .month, weekStart: .monday, deviceClass: .iPad11, orientation: .portrait)
        let centreIndex = plan.index(containing: wednesday)
        let pages: [any PageLayout] = (centreIndex - 1...centreIndex + 1).map {
            let first = plan.firstDay(at: $0)
            return MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: first.year, month: first.month), events: [], inkBottoms: [:], now: now))
        }
        func day(_ month: Int, _ day: Int) -> DayKey { DayKey(year: 2026, month: month, day: day) }
        let held = [day(9, 8), day(9, 30), day(10, 2), day(10, 11), day(10, 27), day(10, 28), day(11, 1), day(11, 3), day(11, 14), day(12, 6)]
        for shown in [day(10, 2), day(10, 28), day(11, 3)] {
            XCTAssertGreaterThan(pages.filter { ($0 as? MonthPageLayout)?.dateLabels.contains { $0.day == shown } == true }.count, 1, "\(shown) is on two pages")
        }
        let span = SpanLayout(pages: pages, plan: plan, firstIndex: centreIndex - 1)
        let steps = ReliefSteps.days(of: span, holding: ReliefDayMap(days: Set(held)))
        XCTAssertEqual(steps, held.map { .day($0, pressed: nil) })
        // As the reader does: from 10/2 to the end.
        var state = FlipCardState()
        state.open(ReliefCardOpening(subject: .day(day(10, 2), pressed: nil), source: .slab, steps: steps))
        state.opened()
        XCTAssertEqual(state.position?.index, 2)
        XCTAssertEqual(state.position?.count, held.count)
        for next in held.dropFirst(3) {
            state.step(.next)
            XCTAssertEqual(state.top, .day(next, pressed: nil))
        }
        XCTAssertNil(state.neighbour(.next), "the last one")
        // One page: its own 42 days (10/28 is the first page's there, 9/8 and 11/14 on no cell of it).
        XCTAssertEqual(ReliefSteps.days(of: pages[1], holding: ReliefDayMap(days: Set(held))),
                       held.filter { $0 > day(9, 27) && $0 < day(11, 9) }.map { .day($0, pressed: nil) })
    }

    /// The year: its days with contents, the last one of December too; a week has no list of days.
    func testAYearsDays() {
        let year = YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: [], inkBottoms: [:], now: now))
        let held = [DayKey(year: 2026, month: 1, day: 1), wednesday, DayKey(year: 2026, month: 12, day: 31), DayKey(year: 2027, month: 1, day: 1)]
        XCTAssertEqual(ReliefSteps.days(of: year, holding: ReliefDayMap(days: Set(held))), held.dropLast().map { .day($0, pressed: nil) })
        let week = WeekLayoutEngine.layout(WeekLayoutInput(focus: wednesday, events: events, inkBottoms: [:], now: now))
        XCTAssertEqual(ReliefSteps.days(of: week, holding: ReliefDayMap { _ in true }), [])
    }

    /// The events of a week or a day by their times: one that stands right of another comes before what is below the left one, and an event over
    /// midnight (two boxes) once.
    func testTheEventsAreInTheOrderOfTime() throws {
        func event(_ id: String, _ day: DayKey, _ from: Int, _ to: Int) -> LayoutEvent {
            LayoutEvent(id: id, title: id, allDay: false, start: at(day, from), end: at(day, to), colorHex: "#16a34a", calendarId: "c")
        }
        let next = wednesday.adding(days: 1)
        let list = [event("late", wednesday, 15, 16), event("right", wednesday, 11, 13), event("left", wednesday, 10, 12),
                    event("night", wednesday, 23, 26), event("morning", next, 9, 10)]
        let week = WeekLayoutEngine.layout(WeekLayoutInput(focus: wednesday, events: list, inkBottoms: [:], now: now))
        let boxes = Dictionary(week.timedBoxes.map { ($0.eventId, $0.frame) }, uniquingKeysWith: { a, _ in a })
        XCTAssertGreaterThan(try XCTUnwrap(boxes["right"]).minX, try XCTUnwrap(boxes["late"]).minX, "it stands right of the later one")
        XCTAssertEqual(week.timedBoxes.filter { $0.eventId == "night" }.count, 2, "one box a day")
        XCTAssertEqual(ReliefSteps.events(of: week), ["left", "right", "late", "night", "morning"].map { .event($0) })
        let day = DayLayoutEngine.layout(DayLayoutInput(day: wednesday, events: list, inkBottoms: [:], now: now))
        XCTAssertEqual(ReliefSteps.events(of: day), ["left", "right", "late", "night"].map { .event($0) })
    }

    /// A point that is not a number is paper and no slab.
    func testANonNumberPointIsPaper() {
        let week = WeekLayoutEngine.layout(WeekLayoutInput(focus: wednesday, events: events, inkBottoms: [:], now: now))
        XCTAssertEqual(relief(week, CGPoint(x: CGFloat.nan, y: 10)), .paper)
        XCTAssertNil(ReliefTap.slab(layout: week, point: CGPoint(x: 10, y: CGFloat.infinity), zoom: 1, smallScreen: false,
                                    allowFinger: false, currentMonth: 10, days: .none))
    }
}
