import CoreGraphics
import InkModel
import Layout
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.1 rows 17 and 17a, §3.2, §3.4, §5.4 ReliefTapTests; RF-8, RF-9; role F): the guards on top of the
// hit. A card would open (an event's box, a day's slab), but the Pencil touches or lifted less than 0.5 s ago, the finger was held
// 0.25 s or more, or the tap is part of a double tap: `.quiet`. An event or an item selected: `.paper` (the tap only clears it).
// The date frames, the items and the paper are never made quiet (they are 1.0's and 1.7's taps).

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

    /// A selection only clears: no card while an event or an item is selected (1.7's R2, R3).
    func testASelectionOnlyClears() {
        XCTAssertEqual(target(boxCentre, selecting: true), .paper)
        XCTAssertEqual(target(boxCentre, selecting: true, recency: snapshot(down: true)), .paper, "the selection first")
    }

    /// The month's slab is made quiet the same way; its date frame, an item and the paper never are.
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

    /// The snapshot's own rules.
    func testTheSnapshotsRules() {
        XCTAssertFalse(PencilRecency.Snapshot.calm.quiet)
        XCTAssertTrue(snapshot(down: true).pencilQuiet)
        XCTAssertFalse(snapshot(since: -1).pencilQuiet, "a Pencil lift after the tap is not before it")
        XCTAssertFalse(snapshot(held: nil).heldStill)
    }
}
