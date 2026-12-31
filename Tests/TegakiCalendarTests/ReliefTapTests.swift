import CoreGraphics
import InkModel
import Layout
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.1 rows 17 and 17a, §3.2, §3.4, §5.4 ReliefTapTests; RF-8, RF-9; role F): the guards on top of the
// hit. A card would open (an event's box, a day's slab), but the Pencil touches or lifted less than 0.5 s ago, the finger was held
// 0.25 s or more, or the tap is part of a double tap: `.quiet`. An event or an item selected: `.paper` (the tap only clears it).
// The items and the paper are never made quiet (they are 1.0's and 1.7's taps), a date's frame only by what a finger wrote there.

@MainActor
final class ReliefTapTests: XCTestCase {
    private let wednesday = DayKey(year: 2026, month: 10, day: 14)
    private lazy var now = wednesday.startOfDay().addingTimeInterval(10 * 3600)
    private lazy var week: WeekPageLayout = {
        let start = wednesday.startOfDay().addingTimeInterval(10 * 3600)
        let event = LayoutEvent(id: "meeting", title: "打合せ", allDay: false, start: start, end: start.addingTimeInterval(3600),
                                colorHex: "#16a34a", calendarId: "c")
        return WeekLayoutEngine.layout(WeekLayoutInput(focus: wednesday, events: [event], inkBottoms: [:], now: now))
    }()

    private func target(_ point: CGPoint, layout: (any PageLayout)? = nil, days: Set<DayKey> = [], selecting: Bool = false,
                        recency: PencilRecency.Snapshot = .calm, placed: [ItemHit.Placed] = []) -> ReliefTarget {
        ReliefTap.target(layout: layout ?? week, point: point, zoom: 0.7, smallScreen: false, allowFinger: false, currentMonth: 10,
                         event: nil, placed: placed, days: ReliefDayMap(days: days), selecting: selecting, recency: recency)
    }

    private var boxCentre: CGPoint {
        let frame = week.timedBoxes.first { $0.eventId == "meeting" }!.frame
        return CGPoint(x: frame.midX, y: frame.midY)
    }

    private func snapshot(down: Bool = false, since: TimeInterval? = nil, held: TimeInterval? = 0.08, second: Bool = false)
        -> PencilRecency.Snapshot {
        PencilRecency.Snapshot(pencilDown: down, sincePencilUp: since, held: held, secondTap: second)
    }

    func testACalmFingerOpens() {
        XCTAssertEqual(target(boxCentre), .event("meeting"))
        XCTAssertEqual(target(boxCentre, recency: snapshot()), .event("meeting"))
    }

    /// The Pencil touching, or lifted less than 0.5 s ago (the border: 0.5 s opens).
    func testThePencilMakesItQuiet() {
        XCTAssertEqual(target(boxCentre, recency: snapshot(down: true)), .quiet)
        XCTAssertEqual(target(boxCentre, recency: snapshot(since: 0)), .quiet)
        XCTAssertEqual(target(boxCentre, recency: snapshot(since: 0.49)), .quiet)
        XCTAssertEqual(target(boxCentre, recency: snapshot(since: 0.5)), .event("meeting"))
        XCTAssertEqual(target(boxCentre, recency: snapshot(since: 3)), .event("meeting"))
        XCTAssertEqual(ReliefNumbers.pencilQuiet, 0.5)
    }

    /// A finger held 0.25 s or more opens nothing (§3.1 17a).
    func testAHeldFingerIsQuiet() {
        XCTAssertEqual(target(boxCentre, recency: snapshot(held: 0.24)), .event("meeting"))
        XCTAssertEqual(target(boxCentre, recency: snapshot(held: 0.25)), .quiet)
        XCTAssertEqual(target(boxCentre, recency: snapshot(held: 1.0)), .quiet)
        XCTAssertEqual(ReliefNumbers.holdNoOpen, 0.25)
    }

    /// The second tap of a double tap (by the touches' times) opens nothing: the day's page goes the frozen double tap's way.
    func testADoubleTapIsQuiet() {
        XCTAssertEqual(target(boxCentre, recency: snapshot(second: true)), .quiet)
        XCTAssertEqual(ReliefNumbers.secondTapWithin, 0.3)
    }

    /// 1.9: on the day's page a tap that waited for a writing finger's next stroke has no double tap to give way to: twice in one place opens
    /// the box, two strokes in a row do not.
    func testWhereTheTapOnlyWaitedTwoTapsInOnePlaceOpen() {
        func target(_ recency: PencilRecency.Snapshot, onlyWaits: Bool) -> ReliefTarget {
            ReliefTap.target(layout: week, point: boxCentre, zoom: 0.7, smallScreen: false, allowFinger: true, currentMonth: 10, event: nil, placed: [],
                             days: ReliefDayMap(days: []), selecting: false, recency: recency, onlyWaits: onlyWaits)
        }
        var again = snapshot(second: true)
        XCTAssertEqual(target(again, onlyWaits: true), .quiet, "two dots of a letter")
        again.again = true
        XCTAssertEqual(target(again, onlyWaits: true), .event("meeting"))
        XCTAssertEqual(target(again, onlyWaits: false), .quiet, "a double tap goes to the day")
        for wrote in [PencilRecency.Snapshot(pencilDown: false, sincePencilUp: nil, held: 0.08, secondTap: false, strokeCame: true),
                      PencilRecency.Snapshot(pencilDown: false, sincePencilUp: nil, held: 0.08, secondTap: false, moved: 10)] {
            XCTAssertEqual(target(wrote, onlyWaits: true), .quiet)
        }
        XCTAssertEqual(target(snapshot(), onlyWaits: true), .event("meeting"), "one tap")
    }

    /// 「指でも書く」: UIKit tells a finger's touch as a tap up to 45 pt, so a short line on a slab would open its card in the middle of a
    /// letter. A finger that went 10 pt or more has written: nothing opens, and its line stays.
    func testAShortLineOfAWritingFingerIsQuiet() throws {
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [], inkBottoms: [:],
                                                               now: now))
        let d20 = DayKey(year: 2026, month: 10, day: 20)
        let cell = try XCTUnwrap(month.cells[.day(d20)])
        func answer(_ moved: CGFloat, writes: Bool, held d: Set<DayKey>? = nil) -> ReliefTarget {
            let watch = PencilRecency()
            watch.receive(.began(id: 1, kind: .finger, at: CGPoint(x: 100, y: 100), time: 10))
            watch.receive(.moved(id: 1, to: CGPoint(x: 100 + moved, y: 100)))
            watch.receive(.ended(id: 1, kind: .finger, at: CGPoint(x: 100 + moved, y: 100), time: 10.1, cancelled: false))
            return ReliefTap.target(layout: month, point: CGPoint(x: cell.midX, y: cell.maxY - 20), zoom: 0.7, smallScreen: false,
                                    allowFinger: writes, currentMonth: 10, event: nil, placed: [], days: ReliefDayMap(days: d ?? [d20]),
                                    selecting: false, recency: watch.snapshot())
        }
        XCTAssertEqual(answer(0, writes: true), .daySlab(d20, pressed: nil))
        XCTAssertEqual(answer(9.5, writes: true), .daySlab(d20, pressed: nil))
        for moved: CGFloat in [10, 26, 44] {
            XCTAssertEqual(answer(moved, writes: true), .quiet, "\(moved) pt")
            XCTAssertEqual(ReliefTap.leavesPage(answer(moved, writes: true)), false, "the line stays (\(moved) pt)")
            XCTAssertEqual(answer(moved, writes: false), .daySlab(d20, pressed: nil), "a finger that does not write: UIKit's own tap")
        }
        XCTAssertEqual(answer(26, writes: true, held: []), .paper, "a day without contents: as today")
        XCTAssertEqual(PencilRecencyBook.tapSlop, 10)
    }

    /// A tap that opens a card takes its dot off the paper; a quiet one keeps it; the rest is the screen's and the items' to answer (RF-2, RF-34).
    func testWhichTapsLeaveThePage() {
        let d20 = DayKey(year: 2026, month: 10, day: 20)
        for target: ReliefTarget in [.event("e"), .daySlab(d20, pressed: nil), .daySlab(d20, pressed: "e")] {
            XCTAssertTrue(target.opensCard, "\(target)")
            XCTAssertEqual(ReliefTap.leavesPage(target), true, "\(target)")
        }
        XCTAssertEqual(ReliefTap.leavesPage(.quiet), false)
        for target: ReliefTarget in [.item("i"), .dateLabel(d20), .paper] {
            XCTAssertFalse(target.opensCard, "\(target)")
            XCTAssertNil(ReliefTap.leavesPage(target), "\(target)")
        }
    }

    /// 「指でも書く」: 「い」, a dakuten, a full stop. A dot that comes down less than 1.0 s after a finger's line — a short one, or one too long
    /// for UIKit's tap — is part of the writing: no card, and the dot stays; the dot itself starts the second again. A scroll of two
    /// fingers and a cancelled touch are no lines, and a finger that does not write opens as ever.
    func testADotAfterAWritingFingersLineIsQuiet() throws {
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [], inkBottoms: [:],
                                                               now: now))
        let d20 = DayKey(year: 2026, month: 10, day: 20)
        let cell = try XCTUnwrap(month.cells[.day(d20)])
        let slab = CGPoint(x: cell.midX, y: cell.maxY - 20)
        let label = try XCTUnwrap(month.dateLabels.first { $0.day == d20 }).frame
        let p = CGPoint(x: 100, y: 100)
        var id = 0
        func line(_ watch: PencilRecency, _ length: CGFloat, liftedAt end: TimeInterval, cancelled: Bool = false) {
            id += 1
            watch.receive(.began(id: id, kind: .finger, at: p, time: end - 0.2))
            watch.receive(.moved(id: id, to: CGPoint(x: p.x + length, y: p.y)))
            watch.receive(.ended(id: id, kind: .finger, at: CGPoint(x: p.x + length, y: p.y), time: end, cancelled: cancelled))
        }
        func dot(_ watch: PencilRecency, at time: TimeInterval) {
            id += 1
            watch.receive(.began(id: id, kind: .finger, at: p, time: time))
            watch.receive(.ended(id: id, kind: .finger, at: p, time: time + 0.08, cancelled: false))
        }
        func answer(_ watch: PencilRecency, writes: Bool = true, at point: CGPoint? = nil, layout: (any PageLayout)? = nil) -> ReliefTarget {
            ReliefTap.target(layout: layout ?? month, point: point ?? slab, zoom: 0.7, smallScreen: false, allowFinger: writes, currentMonth: 10,
                             event: nil, placed: [], days: ReliefDayMap(days: [d20]), selecting: false, recency: watch.snapshot())
        }
        for length: CGFloat in [10, 26, 60, 200] {
            let watch = PencilRecency()
            line(watch, length, liftedAt: 10)
            dot(watch, at: 10.99)
            XCTAssertEqual(answer(watch), .quiet, "\(length) pt, 0.99 s")
            XCTAssertEqual(ReliefTap.leavesPage(answer(watch)), false, "the dot stays")
            XCTAssertEqual(answer(watch, at: boxCentre, layout: week), .quiet, "an event's box of the week and the day")
            XCTAssertEqual(answer(watch, writes: false), .daySlab(d20, pressed: nil), "a finger that does not write scrolled")
            XCTAssertEqual(answer(watch, at: CGPoint(x: label.minX + 6, y: label.midY)), .quiet, "a date's frame too")
            XCTAssertEqual(answer(watch, writes: false, at: CGPoint(x: label.minX + 6, y: label.midY)), .dateLabel(d20), "as in 1.7")
            let later = PencilRecency()
            line(later, length, liftedAt: 10)
            dot(later, at: 11)
            XCTAssertEqual(answer(later), .daySlab(d20, pressed: nil), "\(length) pt, 1.0 s: a tap")
        }
        // A dakuten: two dots, the second 1.5 s after the line and 0.5 s after the first; then a rest, and a tap.
        let pair = PencilRecency()
        line(pair, 26, liftedAt: 20)
        dot(pair, at: 20.9)
        XCTAssertEqual(answer(pair), .quiet)
        dot(pair, at: 21.5)
        XCTAssertEqual(answer(pair), .quiet, "the dot starts the second again")
        dot(pair, at: 22.6)
        XCTAssertEqual(answer(pair), .daySlab(d20, pressed: nil), "1.02 s after the last dot")
        dot(pair, at: 23.2)
        XCTAssertEqual(answer(pair), .daySlab(d20, pressed: nil), "a tap starts nothing")
        // A cancelled touch, and the two fingers of a scroll or a pinch, whichever lifts first.
        let cancelled = PencilRecency()
        line(cancelled, 60, liftedAt: 30, cancelled: true)
        dot(cancelled, at: 30.5)
        XCTAssertEqual(answer(cancelled), .daySlab(d20, pressed: nil), "cancelled")
        let scroll = PencilRecency()
        for finger in [901, 902] { scroll.receive(.began(id: finger, kind: .finger, at: p, time: 39 + Double(finger - 901) * 0.02)) }
        for finger in [901, 902] { scroll.receive(.moved(id: finger, to: CGPoint(x: p.x, y: p.y - 120))) }
        scroll.receive(.ended(id: 902, kind: .finger, at: CGPoint(x: p.x, y: p.y - 120), time: 39.9, cancelled: false))
        scroll.receive(.ended(id: 901, kind: .finger, at: CGPoint(x: p.x, y: p.y - 120), time: 40, cancelled: false))
        dot(scroll, at: 40.5)
        XCTAssertEqual(answer(scroll), .daySlab(d20, pressed: nil), "a scroll of two fingers")
        // A swipe on the header or a card is no line.
        let header = PencilRecency()
        header.writesAt = { _ in false }
        line(header, 120, liftedAt: 50)
        header.writesAt = { _ in true }
        dot(header, at: 50.4)
        XCTAssertEqual(answer(header), .daySlab(d20, pressed: nil), "a swipe that began off the paper")
        XCTAssertEqual(ReliefNumbers.fingerLineQuiet, 1.0)
    }

    /// 「指でも書く」: a letter in the first line of a month's cell sets out on the number's frame, which is as wide as the cell. A stroke of 6 pt
    /// or more, a dot right after a line, a dot the next stroke follows: the day's page does not come and the ink stays. A finger that taps
    /// the number opens the day, and so it does where no finger writes.
    func testAStrokeBesideADaysNumberIsQuiet() throws {
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [], inkBottoms: [:],
                                                               now: now))
        let year = YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: [], inkBottoms: [:], now: now))
        let d20 = DayKey(year: 2026, month: 10, day: 20)
        let label = try XCTUnwrap(month.dateLabels.first { $0.day == d20 }).frame, row = try XCTUnwrap(year.cellFrame(month: 10, day: 20))
        let p = CGPoint(x: 100, y: 100)
        var id = 0
        /// One finger on `watch` from `time` (0.08 s), `moved` pt.
        func finger(_ watch: PencilRecency, _ moved: CGFloat, at time: TimeInterval) {
            id += 1
            watch.receive(.began(id: id, kind: .finger, at: p, time: time))
            watch.receive(.moved(id: id, to: CGPoint(x: p.x, y: p.y + moved)))
            watch.receive(.ended(id: id, kind: .finger, at: CGPoint(x: p.x, y: p.y + moved), time: time + 0.08, cancelled: false))
        }
        // The number and the far end of its frame, on an iPhone (`small`: a day with contents has the 44 pt around its number) and on an iPad;
        // the year's gutter number.
        let held = ReliefDayMap(days: [d20]), number = CGPoint(x: label.minX + 6, y: label.midY), far = CGPoint(x: label.maxX - 6, y: label.midY)
        let places: [(layout: any PageLayout, point: CGPoint, small: Bool, days: ReliefDayMap)] = [
            (month, number, true, held), (month, number, true, .none), (month, far, true, .none), (month, far, false, held), (month, far, false, .none),
            (year, CGPoint(x: 28, y: row.midY), false, held), (year, CGPoint(x: 28, y: row.midY), false, .none),
        ]
        func answers(_ watch: PencilRecency, readOnly: Bool = false, selecting: Bool = false) -> [ReliefTarget] {
            places.map { place in
                ReliefTap.target(layout: place.layout, point: place.point, zoom: place.small ? 0.29 : 0.7, smallScreen: place.small, allowFinger: true, currentMonth: 10,
                                 event: nil, placed: [], days: place.days, selecting: selecting, recency: watch.snapshot(), readOnly: readOnly)
            }
        }
        let opens = places.map { _ in ReliefTarget.dateLabel(d20) }, quiet = places.map { _ in ReliefTarget.quiet }
        for (moved, wrote) in [(0, false), (4, false), (5.9, false), (6, true), (8, true), (19, true), (44, true)] as [(CGFloat, Bool)] {
            let watch = PencilRecency()
            finger(watch, moved, at: 10)
            XCTAssertEqual(answers(watch), wrote ? quiet : opens, "\(moved) pt")
            XCTAssertEqual(ReliefTap.leavesPage(answers(watch)[0]), wrote ? false : nil, "\(moved) pt: the stroke stays")
            XCTAssertEqual(answers(watch, readOnly: true), opens, "\(moved) pt, read only: the finger scrolled")
            XCTAssertEqual(answers(watch, selecting: true), opens, "\(moved) pt: the tap clears the selection, as before")
        }
        // 「1.」, 「が」: the dot within 1.0 s after the line.
        for (wait, wrote) in [(0.4, true), (0.99, true), (1.01, false)] {
            let watch = PencilRecency()
            finger(watch, 30, at: 10)
            finger(watch, 0, at: 10.08 + wait)
            XCTAssertEqual(answers(watch), wrote ? quiet : opens, "\(wait) s after a line")
        }
        // The tap on the number made again: the dot before it does not start the second again.
        let again = PencilRecency()
        finger(again, 30, at: 10)
        finger(again, 0, at: 10.6)
        XCTAssertEqual(answers(again), quiet)
        finger(again, 0, at: 11.2)
        XCTAssertEqual(answers(again), opens, "1.12 s after the line, 0.52 s after the dot")
        // A dot, and the next touch down before its tap is told (UIKit waits 0.35 s for a second tap).
        for (wait, wrote) in [(0.2, true), (0.33, true), (0.5, false)] {
            let watch = PencilRecency()
            finger(watch, 0, at: 10)
            watch.receive(.began(id: 900, kind: .finger, at: p, time: 10.08 + wait))
            XCTAssertEqual(answers(watch), wrote ? quiet : opens, "the next touch \(wait) s after it")
        }
    }

    /// Between 0.3 s (`ReliefNumbers.secondTapWithin`) and UIKit's 0.35 s: a dot, then a line too long for a second tap, which has UIKit tell the
    /// dot's tap under the drawing finger. No card. Where no finger writes the numbers are as they were.
    func testADotTheNextStrokeFollowsIsQuiet() {
        for (wait, target) in [(0.29, ReliefTarget.quiet), (0.33, .quiet), (0.35, .quiet), (0.45, .event("meeting"))] {
            let watch = PencilRecency()
            watch.receive(.began(id: 1, kind: .finger, at: .zero, time: 10))
            watch.receive(.ended(id: 1, kind: .finger, at: .zero, time: 10.05, cancelled: false))
            watch.receive(.began(id: 2, kind: .finger, at: .zero, time: 10.05 + wait))
            func answer(writes: Bool, readOnly: Bool = false) -> ReliefTarget {
                ReliefTap.target(layout: week, point: boxCentre, zoom: 0.7, smallScreen: false, allowFinger: writes, currentMonth: 10, event: nil, placed: [],
                                 days: .none, selecting: false, recency: watch.snapshot(), readOnly: readOnly)
            }
            XCTAssertEqual(answer(writes: true), target, "\(wait) s")
            for calm in [answer(writes: false), answer(writes: true, readOnly: true)] { XCTAssertEqual(calm, wait <= 0.3 ? .quiet : .event("meeting"), "\(wait) s, no finger writes") }
        }
    }

    /// Read only with 「指でも書く」 on: the finger that went far scrolled the paper, it wrote nothing; the next tap opens its card at once.
    func testReadOnlyAScrollIsNoLine() {
        let watch = PencilRecency()
        watch.receive(.began(id: 1, kind: .finger, at: .zero, time: 10))
        watch.receive(.ended(id: 1, kind: .finger, at: CGPoint(x: 0, y: 200), time: 10.3, cancelled: false))
        watch.receive(.began(id: 2, kind: .finger, at: .zero, time: 10.8))
        watch.receive(.ended(id: 2, kind: .finger, at: .zero, time: 10.85, cancelled: false))
        for (readOnly, target) in [(false, ReliefTarget.quiet), (true, .event("meeting"))] {
            XCTAssertEqual(ReliefTap.target(layout: week, point: boxCentre, zoom: 0.7, smallScreen: false, allowFinger: true, currentMonth: 10, event: nil,
                                            placed: [], days: .none, selecting: false, recency: watch.snapshot(), readOnly: readOnly), target, "read only \(readOnly)")
        }
    }

    /// A selection only clears: no card while an event or an item is selected (1.7's R2, R3).
    func testASelectionOnlyClears() {
        XCTAssertEqual(target(boxCentre, selecting: true), .paper)
        XCTAssertEqual(target(boxCentre, selecting: true, recency: snapshot(down: true)), .paper, "the selection first")
    }

    /// The month's slab is made quiet the same way; its date frame, an item and the paper never are by the Pencil.
    func testOnlyTheReliefsDestinationsAreMadeQuiet() throws {
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [], inkBottoms: [:],
                                                               now: now))
        let d20 = DayKey(year: 2026, month: 10, day: 20)
        let label = try XCTUnwrap(month.dateLabels.first { $0.day == d20 }).frame
        let cell = try XCTUnwrap(month.cells[.day(d20)])
        let pencil = snapshot(down: true)
        XCTAssertEqual(target(CGPoint(x: cell.midX, y: cell.maxY - 20), layout: month, days: [d20], recency: pencil), .quiet)
        XCTAssertEqual(target(CGPoint(x: label.minX + 6, y: label.midY), layout: month, days: [d20], recency: pencil), .dateLabel(d20))
        XCTAssertEqual(target(CGPoint(x: month.memo.midX, y: month.memo.midY), layout: month, recency: pencil), .paper)
        let photo = PaperItem(id: "p", kind: .photo, cell: "grid", rect: CGRect(x: 0, y: 0, width: 1, height: 1), t: 1)
        let rect = CGRect(x: boxCentre.x, y: boxCentre.y + 400, width: 100, height: 100)
        XCTAssertEqual(target(CGPoint(x: rect.midX, y: rect.midY), recency: pencil,
                              placed: [ItemHit.Placed(pageId: week.pageId, item: photo, rect: rect)]), .item("p"))
    }

    // MARK: The press's own dot (「指でも書く」)

    /// A finger's touch through the window's watch, and what the screen keeps of it.
    private func press(_ watch: PencilRecency, _ days: ReliefPressDays, at time: TimeInterval, id: Int = 1, holds: ReliefDayMap?) {
        watch.onChange = { change in days.receive(change) { holds } }
        watch.receive(.began(id: id, kind: .finger, at: CGPoint(x: 100, y: 100), time: time))
        watch.receive(.ended(id: id, kind: .finger, at: CGPoint(x: 100, y: 100), time: time + 0.08, cancelled: false))
    }

    /// The dot the press itself left (the tap is told about 0.35 s after it) makes no day one with contents: an empty cell stays
    /// paper (the dot stays, as in 1.7) and an empty date stays the date; a day that held something opens its card.
    func testThePresssOwnDotIsNoContents() throws {
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [], inkBottoms: [:],
                                                               now: now))
        let d20 = DayKey(year: 2026, month: 10, day: 20), d21 = DayKey(year: 2026, month: 10, day: 21)
        let cell = try XCTUnwrap(month.cells[.day(d20)])
        let label = try XCTUnwrap(month.dateLabels.first { $0.day == d20 }).frame
        let empty = CGPoint(x: cell.midX, y: cell.maxY - 20)
        let watch = PencilRecency(), kept = ReliefPressDays()
        let withTheDot = ReliefDayMap(days: [d20, d21])
        func answer(_ point: CGPoint) -> ReliefTarget {
            ReliefTap.target(layout: month, point: point, zoom: 0.7, smallScreen: false, allowFinger: true, currentMonth: 10, event: nil,
                             placed: [], days: kept.days(ofTapAt: watch.tapBegan) ?? withTheDot, selecting: false,
                             recency: watch.snapshot())
        }
        XCTAssertEqual(answer(empty), .daySlab(d20, pressed: nil), "the days now: the dot counts")
        press(watch, kept, at: 10, holds: ReliefDayMap(days: [d21]))
        XCTAssertEqual(answer(empty), .paper)
        XCTAssertNil(ReliefTap.leavesPage(answer(empty)), "today's answer for paper: the dot stays")
        XCTAssertEqual(answer(CGPoint(x: label.minX + 6, y: label.midY)), .dateLabel(d20))
        press(watch, kept, at: 20, id: 2, holds: withTheDot)
        XCTAssertEqual(answer(empty), .daySlab(d20, pressed: nil), "it held something before the press")
        press(watch, kept, at: 30, id: 3, holds: nil)
        XCTAssertEqual(answer(empty), .daySlab(d20, pressed: nil), "nothing is kept where a press leaves no dot")
    }

    /// The days are the tap's own touch-down's, whatever touched after it; the last few touches are kept.
    func testThePressDaysAreTheTapsOwn() {
        let d1 = DayKey(year: 2026, month: 10, day: 1), d2 = d1.adding(days: 1)
        let kept = ReliefPressDays()
        func began(_ kind: PencilRecencyBook.Kind, _ time: TimeInterval, _ day: DayKey) {
            kept.receive(.began(id: Int(time), kind: kind, at: .zero, time: time)) { ReliefDayMap(days: [day]) }
        }
        XCTAssertNil(kept.days(ofTapAt: nil))
        began(.finger, 1, d1)
        began(.finger, 2, d2)
        XCTAssertEqual(kept.days(ofTapAt: 1)?.hasContents(d1), true)
        XCTAssertEqual(kept.days(ofTapAt: 1)?.hasContents(d2), false)
        XCTAssertEqual(kept.days(ofTapAt: 2)?.hasContents(d2), true)
        XCTAssertNil(kept.days(ofTapAt: 1.5), "a touch it did not see")
        // The Pencil's own touches keep nothing; the pointer's click is no tap of the watch, so it answers until the next touch.
        began(.pencil, 3, d1)
        XCTAssertNil(kept.days(ofTapAt: 3))
        began(.pointer, 4, d1)
        XCTAssertEqual(kept.days(ofTapAt: 2)?.hasContents(d1), true)
        began(.finger, 5, d2)
        XCTAssertEqual(kept.days(ofTapAt: 5)?.hasContents(d2), true)
        for time in 6...9 { began(.finger, TimeInterval(time), d2) }
        XCTAssertNil(kept.days(ofTapAt: 5))
        XCTAssertNotNil(kept.days(ofTapAt: 6))
        XCTAssertEqual(ReliefPressDays.limit, 4)
    }

    /// The snapshot's own rules.
    func testTheSnapshotsRules() {
        XCTAssertFalse(PencilRecency.Snapshot.calm.quiet)
        XCTAssertTrue(snapshot(down: true).pencilQuiet)
        XCTAssertFalse(snapshot(since: -1).pencilQuiet, "a Pencil lift after the tap is not before it")
        XCTAssertFalse(snapshot(held: nil).heldStill)
    }
}
