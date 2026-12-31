import InkModel
import Layout
import XCTest
@testable import TegakiCalendar

/// 1.9 (the start hour): which columns of a week or a day get the sign that something lies above the chosen hour
/// (`EarlyMarks`), the board that keeps them by page (`EarlyMarksBoard`) and what VoiceOver says of them. The layer is in
/// `EarlyMarksLayerTests`.
@MainActor
final class EarlyMarksTests: XCTestCase {
    /// 2026-10-05, a Monday; the week shown is 10/05 to 10/11.
    private let monday = DayKey(year: 2026, month: 10, day: 5)
    private var now: Date { monday.startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(10 * 3600) }
    private var wednesday: DayKey { monday.adding(days: 2) }

    // MARK: Fixtures

    /// `from`, `to`: hours after the day's 0:00 (over 24: the next day).
    private func event(_ id: String, _ day: DayKey, _ from: Double, _ to: Double) -> LayoutEvent {
        let start = day.startOfDay(in: DayKey.deviceCalendar)
        return LayoutEvent(id: id, title: id, allDay: false, start: start.addingTimeInterval(from * 3600),
                           end: start.addingTimeInterval(to * 3600), colorHex: "#3b82f6", calendarId: "c")
    }

    private func week(_ events: [LayoutEvent] = []) -> WeekPageLayout {
        WeekLayoutEngine.layout(WeekLayoutInput(focus: monday, events: events, inkBottoms: [:], now: now, weekStart: .monday,
                                                extraFloor: 0, freeMemo: true))
    }

    private func day(_ events: [LayoutEvent] = []) -> DayPageLayout {
        DayLayoutEngine.layout(DayLayoutInput(day: wednesday, events: events, inkBottoms: [:], now: now))
    }

    /// A line from `x` to `x + 20` whose highest pixel is at `top` (its nib is 2 lu high).
    private func line(_ id: String, x: CGFloat, top: CGFloat, cell: CellKey = .grid) -> InkStroke {
        let points = (0..<3).map { InkPoint(x: x + CGFloat($0) * 10, y: top + 1 + CGFloat($0) * 5, dtMs: $0 * 16, sizeW: 2, sizeH: 2,
                                            opacity: 1, force: 0.5, azimuth: 0, altitude: 1.5) }
        return InkStroke(id: id, cell: cell, tool: .pen, color: "#1f2937", t: 1_800_000_000_000, points: points)
    }

    private func ink(_ page: any PageLayout, _ strokes: [InkStroke] = []) -> InkPage {
        var out = InkPage.empty(pageId: page.pageId)
        for stroke in strokes { out.add(stroke, at: 1_800_000_000_000) }
        return out
    }

    private func item(_ kind: PaperItemKind, _ rect: CGRect, on layout: any PageLayout) throws -> PaperItem {
        let place = try XCTUnwrap(PaperItems.place(paperRect: rect, layout: layout))
        return PaperItem(id: UUID().uuidString.lowercased(), kind: kind, cell: place.cell, rect: place.rect, t: 1, day: place.day,
                         text: kind == .text ? "a label" : nil)
    }

    private func marks(_ page: any PageLayout, _ hour: Int, _ strokes: [InkStroke] = [], _ items: [PaperItem] = []) -> [EarlyMarks.Mark] {
        EarlyMarks.marks(page, startHour: hour, ink: ink(page, strokes), items: items)
    }

    private func weekMark(_ index: Int, _ top: CGFloat, _ page: WeekPageLayout) -> EarlyMarks.Mark {
        EarlyMarks.Mark(day: monday.adding(days: index), rightX: page.columnFrame(index).maxX, topY: top)
    }

    // MARK: Events

    /// An event before the hour marks its own day only, one that has begun before the hour too (its name is above the edge); its
    /// top is the box's.
    func testAnEventThatBeginsBeforeTheHour() {
        for (from, to) in [(5.0, 5.5), (5.5, 9.0), (5.0, 24.0)] {
            let page = week([event("early", wednesday, from, to), event("late", monday, 9, 10)])
            XCTAssertEqual(marks(page, 6), [weekMark(2, from * 80 + 1, page)], "\(from)-\(to)")
            let one = day([event("early", wednesday, from, to)])
            XCTAssertEqual(marks(one, 6), [EarlyMarks.Mark(day: wednesday, rightX: 660, topY: from * 100 + 1)], "\(from)-\(to), the hours of the day page")
        }
    }

    /// The second day of an event that runs past midnight begins at 0:00; the first day has nothing early.
    func testTheSecondDayOfANightEvent() {
        let page = week([event("night", wednesday, 22, 26)])
        XCTAssertEqual(marks(page, 6), [weekMark(3, 1, page)])
    }

    /// What begins at the hour or later is never marked, however long it is and however far it is scrolled away.
    func testThingsFromTheHourOnAreNeverMarked() throws {
        let page = week([event("at", wednesday, 6, 7), event("after", monday, 6.25, 23)])
        let photo = try item(.photo, CGRect(x: 300, y: 480, width: 100, height: 900), on: page)
        XCTAssertEqual(marks(page, 6, [line("a", x: 700, top: 480), line("b", x: 900, top: 1_800)], [photo]), [])
        let one = day([event("at", wednesday, 6, 7)])
        let label = try item(.text, CGRect(x: 700, y: 600, width: 100, height: 40), on: one)
        XCTAssertEqual(marks(one, 6, [line("a", x: 100, top: 600), line("b", x: 700, top: 601)], [label]), [])
    }

    // MARK: Handwriting

    /// Handwriting counts from more than 15 minutes above the hour (20 lu on a week, 25 on a day): 16 minutes, not 15 and not 14.
    func testHandwritingMoreThanAQuarterAboveTheHour() {
        let page = week(), one = day()
        for (minutes, isMarked) in [(16, true), (15, false), (14, false), (1, false)] {
            let onWeek = page.minutesToY(6 * 60 - minutes), onDay = one.minutesToY(6 * 60 - minutes)
            // The stored points are rounded to 0.1 lu, so the tops are given in those.
            let weekTop = (onWeek * 10).rounded(minutes == 15 ? .up : .toNearestOrAwayFromZero) / 10
            XCTAssertEqual(marks(page, 6, [line("a", x: 500, top: weekTop)]), isMarked ? [weekMark(2, weekTop, page)] : [], "\(minutes) minutes, week")
            let dayTop = (onDay * 10).rounded(minutes == 15 ? .up : .toNearestOrAwayFromZero) / 10
            XCTAssertEqual(marks(one, 6, [line("a", x: 300, top: dayTop)]),
                           isMarked ? [EarlyMarks.Mark(day: wednesday, rightX: 660, topY: dayTop)] : [], "\(minutes) minutes, day")
        }
    }

    /// A line belongs to the column its middle is in, whatever its ends: the border of two days, the hours' gutter (the first
    /// day) and past the paper's right end (the last).
    func testTheColumnUnderTheMiddle() {
        let page = week(), border = page.columnFrame(2).maxX
        XCTAssertEqual(marks(page, 6, [line("a", x: border - 11, top: 100)]), [weekMark(2, 100, page)])
        XCTAssertEqual(marks(page, 6, [line("a", x: border - 9, top: 100)]), [weekMark(3, 100, page)])
        XCTAssertEqual(marks(page, 6, [line("a", x: 5, top: 100)]), [weekMark(0, 100, page)])
        XCTAssertEqual(marks(page, 6, [line("a", x: 1_395, top: 100)]), [weekMark(6, 100, page)])
    }

    /// The day page's 「メモ」 is a column of its own: what is written in it from its top marks it and not the hours, and the other
    /// way round; the border is x 660.
    func testTheDaysMemoIsItsOwnColumn() throws {
        let page = day()
        let hours = EarlyMarks.Mark(day: wednesday, rightX: 660, topY: 200), memo = EarlyMarks.Mark(day: wednesday, rightX: 1_000, topY: 30)
        XCTAssertEqual(marks(page, 7, [line("m", x: 700, top: 30), line("n", x: 700, top: 900)]), [memo])
        XCTAssertEqual(marks(page, 7, [line("h", x: 200, top: 200)]), [hours])
        XCTAssertEqual(marks(page, 7, [line("h", x: 200, top: 200), line("m", x: 700, top: 30)]), [hours, memo])
        XCTAssertEqual(marks(page, 7, [line("a", x: 649, top: 30)]).map(\.rightX), [660])
        XCTAssertEqual(marks(page, 7, [line("a", x: 651, top: 30)]).map(\.rightX), [1_000])
        let photo = try item(.photo, CGRect(x: 680, y: 30, width: 200, height: 100), on: page)
        XCTAssertEqual(marks(page, 7, [], [photo]), [memo])
    }

    /// The free memo below 24:00 never counts, though its lines begin at 0 in their own cell.
    func testTheFreeMemoNeverCounts() throws {
        for page in [week() as any PageLayout, day()] {
            let extra = try XCTUnwrap(page.cells[.extra])
            let photo = try item(.photo, CGRect(x: 300, y: extra.minY + 20, width: 100, height: 100), on: page)
            XCTAssertEqual(photo.cell, "extra")
            XCTAssertEqual(marks(page, 12, [line("a", x: 300, top: 5, cell: .extra)], [photo]), [], page.pageId)
        }
    }

    /// An erased line does not count, nor does the line of another page (a page just opened can still hold the last one's).
    func testErasedLinesAndAnotherPagesDoNotCount() {
        let page = week()
        var held = ink(page, [line("a", x: 500, top: 100), line("b", x: 500, top: 200)])
        held.remove(ids: ["a"], at: 1_800_000_000_001)
        XCTAssertEqual(EarlyMarks.marks(page, startHour: 6, ink: held, items: []), [weekMark(2, 200, page)])
        held.remove(ids: ["b"], at: 1_800_000_000_002)
        XCTAssertEqual(EarlyMarks.marks(page, startHour: 6, ink: held, items: []), [])
        XCTAssertEqual(EarlyMarks.marks(page, startHour: 6, ink: ink(day(), [line("a", x: 500, top: 100)]), items: []), [])
        // `remove` takes the line out of the page; one that is still there beside its own erasure does not count either.
        let both = InkPage(pageId: page.pageId, strokes: ["a": line("a", x: 500, top: 100)], deleted: ["a": 1_800_000_000_001])
        XCTAssertEqual(EarlyMarks.marks(page, startHour: 6, ink: both, items: []), [])
    }

    // MARK: Items

    /// A photo, a PDF or a label whose top is above the hour, on the day its middle is on.
    func testAPastedItemWhoseTopIsAboveTheHour() throws {
        let page = week()
        for kind in [PaperItemKind.photo, .pdf, .text] {
            let over = try item(kind, CGRect(x: 500, y: 470, width: 100, height: 200), on: page)
            XCTAssertEqual(marks(page, 6, [], [over]), [weekMark(2, 470, page)], "\(kind)")
            let at = try item(kind, CGRect(x: 500, y: 480, width: 100, height: 200), on: page)
            XCTAssertEqual(marks(page, 6, [], [at]), [], "\(kind)")
        }
    }

    // MARK: All of them

    /// One mark a column, at the highest of its things, left to right.
    func testTheHighestOfAColumnAndTheOrder() throws {
        let page = week([event("e", wednesday, 5, 6), event("f", monday.adding(days: 6), 3, 4)])
        let photo = try item(.photo, CGRect(x: 500, y: 350, width: 60, height: 60), on: page)
        let high = line("a", x: 500, top: 300)
        XCTAssertEqual(marks(page, 6, [high], [photo]), [weekMark(2, 300, page), weekMark(6, 241, page)])
        XCTAssertEqual(marks(page, 6, [], [photo]), [weekMark(2, 350, page), weekMark(6, 241, page)])
        XCTAssertEqual(marks(page, 6), [weekMark(2, 401, page), weekMark(6, 241, page)])
    }

    /// Never at 0:00, on a month or on a year, nor for a joined window as a whole.
    func testNoMarks() throws {
        let events = [event("e", wednesday, 0, 6)]
        XCTAssertEqual(marks(week(events), 0, [line("a", x: 500, top: 0)]), [])
        XCTAssertEqual(marks(day(events), 0, [line("a", x: 500, top: 0)]), [])
        XCTAssertEqual(marks(week(events), -1), [])
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: events, inkBottoms: [:], now: now))
        let year = YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: events, inkBottoms: [:], now: now))
        XCTAssertEqual(marks(month, 6, [line("a", x: 500, top: 0, cell: .day(wednesday))]), [])
        XCTAssertEqual(marks(year, 6), [])
    }

    /// Lit while the top is more than 1 lu above the edge.
    func testWhenAMarkIsLit() {
        let mark = EarlyMarks.Mark(day: monday, rightX: 100, topY: 401)
        for (edge, isLit) in [(0.0, false), (401, false), (402, false), (402.5, true), (480, true), (7_000, true)] {
            XCTAssertEqual(EarlyMarks.isLit(mark, edge: edge), isLit, "\(edge)")
        }
    }

    // MARK: The board

    private func posts(of board: EarlyMarksBoard, _ body: () throws -> Void) rethrows -> [Set<String>] {
        var out: [Set<String>] = []
        let key = EarlyMarksBoard.pageIdsKey
        let token = NotificationCenter.default.addObserver(forName: EarlyMarksBoard.didChange, object: board, queue: nil) {
            out.append($0.userInfo?[key] as? Set<String> ?? [])
        }
        try body()
        NotificationCenter.default.removeObserver(token)
        return out
    }

    /// The board tells its papers only of a change, and which pages it was.
    func testTheBoardPostsOnlyAChange() {
        let board = EarlyMarksBoard(), mark = EarlyMarks.Mark(day: monday, rightX: 100, topY: 10)
        XCTAssertEqual(posts(of: board) { board.set(pageId: "a", marks: []) }, [])
        XCTAssertEqual(posts(of: board) { board.set(pageId: "a", marks: [mark]) }, [["a"]])
        XCTAssertEqual(posts(of: board) { board.set(pageId: "a", marks: [mark]) }, [])
        XCTAssertEqual(board.marks(pageId: "a"), [mark])
        XCTAssertEqual(board.marks(pageId: "b"), [])
        XCTAssertEqual(posts(of: board) { board.set(pageId: "b", marks: [mark]) }, [["b"]])
        XCTAssertEqual(board.pageIds, ["a", "b"])
        XCTAssertEqual(posts(of: board) { board.removeAll() }, [["a", "b"]])
        XCTAssertTrue(board.isEmpty)
        XCTAssertEqual(posts(of: board) { board.removeAll() }, [])
    }

    /// Fed again with the same page the board neither reads its lines nor posts; an event moved is seen without reading them; a
    /// line written or erased is read.
    func testTheBoardReadsThePagesLinesOnlyWhenTheyChanged() {
        let board = EarlyMarksBoard(), empty = week()
        var held = ink(empty, [line("a", x: 500, top: 100)])
        func feed(_ page: WeekPageLayout) { board.feed(page, startHour: 6, ink: held, items: []) }
        XCTAssertEqual(posts(of: board) { feed(empty) }, [[empty.pageId]])
        XCTAssertEqual(board.inkReadCount, 1)
        XCTAssertEqual(posts(of: board) { feed(empty) }, [])
        XCTAssertEqual(board.inkReadCount, 1)
        let moved = week([event("e", monday, 5, 6)])
        XCTAssertEqual(posts(of: board) { feed(moved) }, [[empty.pageId]])
        XCTAssertEqual(board.marks(pageId: empty.pageId), [weekMark(0, 401, moved), weekMark(2, 100, moved)])
        XCTAssertEqual(board.inkReadCount, 1)
        held.add(line("b", x: 500, top: 50), at: 1_800_000_000_001)
        feed(moved)
        XCTAssertEqual(board.marks(pageId: empty.pageId), [weekMark(0, 401, moved), weekMark(2, 50, moved)])
        XCTAssertEqual(board.inkReadCount, 2)
        held.remove(ids: ["a"], at: 1_800_000_000_002)
        held.remove(ids: ["b"], at: 1_800_000_000_002)
        feed(empty)
        XCTAssertEqual(board.marks(pageId: empty.pageId), [])
        XCTAssertEqual(board.inkReadCount, 3)
    }

    /// Another hour: the marks of every page are for the old one, also of a page not shown now. None chosen, or 0:00: none.
    func testTheBoardWithAnotherHour() {
        let board = EarlyMarksBoard(), page = week([event("e", wednesday, 5, 6)]), one = day([event("e", wednesday, 5, 6)])
        func feed(_ page: any PageLayout, _ hour: Int?) { board.feed(page, startHour: hour, ink: ink(page), items: []) }
        feed(page, 6)
        feed(one, 6)
        XCTAssertEqual(board.pageIds, [page.pageId, one.pageId])
        feed(page, 5)
        XCTAssertEqual(board.pageIds, [])
        feed(page, 7)
        XCTAssertEqual(board.pageIds, [page.pageId])
        XCTAssertEqual(posts(of: board) { feed(page, nil) }, [[page.pageId]])
        XCTAssertTrue(board.isEmpty)
        feed(page, 7)
        feed(page, 0)
        XCTAssertTrue(board.isEmpty)
        XCTAssertEqual(posts(of: board) { feed(page, nil) }, [])
    }

    /// A page just opened can come with the last page's lines: they do not count, and its own are read when they come.
    func testTheBoardWaitsForThePagesOwnLines() {
        let board = EarlyMarksBoard(), page = week()
        board.feed(page, startHour: 6, ink: ink(day(), [line("a", x: 500, top: 100)]), items: [])
        XCTAssertTrue(board.isEmpty)
        board.feed(page, startHour: 6, ink: ink(page, [line("b", x: 500, top: 200)]), items: [])
        XCTAssertEqual(board.marks(pageId: page.pageId), [weekMark(2, 200, page)])
    }

    // MARK: VoiceOver

    /// The part comes last in the day's name, joined as the others, and only when it is given.
    func testTheSpokenPartComesLast() {
        let held = DaySpokenContents(events: 3, ink: true)
        let plain = DayAccessibility.name(wednesday, contents: held, language: .ja)
        XCTAssertEqual(plain, "10月7日 水曜日、予定 3、手書きあり")
        XCTAssertEqual(DayAccessibility.name(wednesday, contents: held, early: "6:00より前に予定か手書きか写真などがあります", language: .ja),
                       "10月7日 水曜日、予定 3、手書きあり、6:00より前に予定か手書きか写真などがあります")
        XCTAssertEqual(DayAccessibility.name(wednesday, contents: held, early: nil, language: .ja), plain)
    }

    /// The heading's dates: the days of `early` end with the sentence of `day.spoken.early`, the others are as they were, and a
    /// day without contents gets no name by it.
    func testTheHeadingsNamesWithEarlyDays() {
        let page = week(), days = page.dateLabels.map(\.day)
        let contents = [days[0]: DaySpokenContents(events: 1), days[2]: DaySpokenContents(ink: true)]
        let plain = DaySpokenHeader.names(page.dateLabels, contents: contents)
        XCTAssertEqual(DaySpokenHeader.names(page.dateLabels, contents: contents, early: [], hour: "6:00"), plain)
        let names = DaySpokenHeader.names(page.dateLabels, contents: contents, early: [days[2], days[4]], hour: "6:00")
        XCTAssertEqual(Set(names.keys), [days[0], days[2]])
        XCTAssertEqual(names[days[0]], plain[days[0]])
        let part = DayAccessibility.earlyText("6:00")
        XCTAssertFalse(part.isEmpty)
        XCTAssertEqual(names[days[2]], DayAccessibility.name(days[2], holiday: page.dateLabels[2].holidayName, contents: DaySpokenContents(ink: true),
                                                             early: part))
        XCTAssertTrue(names[days[2]]?.hasSuffix(part) ?? false)
    }
}
