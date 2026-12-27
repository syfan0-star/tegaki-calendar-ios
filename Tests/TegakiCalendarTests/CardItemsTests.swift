import XCTest
import Foundation
import CoreGraphics
import InkModel
import Layout
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §3.8, §5.4; role D): which items a card collects — the day card by the item's `day` from
/// the month, week and day pages (not the year, not the other week form), the event card by the 30% and +8 lu rules on
/// the box — their order on the paper, the source chips when the pages differ, and an item that has not arrived.
@MainActor
final class CardItemsTests: XCTestCase {
    private typealias T = ReliefDayIndexTests
    private let calendar = DayKey.deviceCalendar
    private let day = DayKey(year: 2027, month: 3, day: 3)

    private func item(_ n: Int, kind: PaperItemKind = .photo, cell: String = "grid", rect: CGRect, day: String?) -> PaperItem {
        PaperItem(id: String(format: "0f0e0d0c-0b0a-4000-8000-%012x", n), kind: kind, cell: cell, rect: rect,
                  t: 1_800_000_000_000 + Int64(n), day: day, img: String(repeating: "ab", count: 32), text: kind == .text ? "memo" : nil)
    }

    private func page(_ id: String, _ items: [PaperItem]) -> InkPage {
        var page = InkPage.empty(pageId: id)
        for item in items { page = PaperItemEdit.add(item.jsonValue, id: item.id, to: page, now: item.t) }
        return page
    }

    // MARK: - The rules of the box

    func testThirtyPercentOfTheItemOnTheBox() {
        let box = CGRect(x: 100, y: 100, width: 100, height: 100)
        // A 100 × 100 item whose left 30 lu lie on the box: exactly 30% → on it.
        XCTAssertTrue(CardItems.isNear(itemRect: CGRect(x: 170, y: 100, width: 100, height: 100), box: box))
        // 29 lu: 29%, and its centre (x 221) is outside the widened box → not on it.
        XCTAssertFalse(CardItems.isNear(itemRect: CGRect(x: 171, y: 100, width: 100, height: 100), box: box))
    }

    func testTheCentreInTheBoxWidenedByEightLu() {
        let box = CGRect(x: 100, y: 100, width: 100, height: 100)
        // A small item right of the box: its centre at x = 208 (the edge of the widened box) → on it.
        XCTAssertTrue(CardItems.isNear(itemRect: CGRect(x: 206, y: 140, width: 4, height: 4), box: box))
        XCTAssertFalse(CardItems.isNear(itemRect: CGRect(x: 206.5, y: 140, width: 4, height: 4), box: box), "208.5: outside")
        XCTAssertTrue(CardItems.isNear(itemRect: CGRect(x: 140, y: 90, width: 20, height: 4), box: box), "centre 8 lu above")
        XCTAssertFalse(CardItems.isNear(itemRect: .zero, box: box), "an empty rect is on nothing")
    }

    // MARK: - A picture that arrives, a group's page

    /// A tile takes `PaperItemImages.didArrive` for its own picture (one without a sha is about any), so 「まだ届いていません」 goes
    /// while the card shows.
    func testATileHearsItsOwnPictureArrive() {
        func note(_ info: [AnyHashable: Any]?) -> Notification { Notification(name: PaperItemImages.didArrive, object: nil, userInfo: info) }
        XCTAssertTrue(CardItems.arrived(note([PaperItemImages.shaKey: "aa"]), sha: "aa"))
        XCTAssertFalse(CardItems.arrived(note([PaperItemImages.shaKey: "aa"]), sha: "bb"))
        XCTAssertTrue(CardItems.arrived(note(nil), sha: "bb"))
        XCTAssertFalse(CardItems.arrived(note(nil), sha: nil), "a label has no picture")
    }

    /// 「元のページで見る」 (§3.6 2) is offered for a page of the calendar and its band, not for the cards' margins.
    func testOnlyAGroupWithAPageGoesToIt() {
        for id in ["m1-2027-03", "w-2027-03-01", "d-2027-03-03", "y1-2027"] {
            let group = CardInkGroup(pageId: id, source: CardSource(pageId: id), strokes: [])
            XCTAssertEqual(group.hasPage, CardSource(pageId: id) != nil, id)
        }
        XCTAssertTrue(CardInkGroup(pageId: "w-2027-03-01", source: nil, strokes: []).hasPage, "「このページ」 carries no chip")
        XCTAssertFalse(CardInkGroup(pageId: "dc-2027-03-03", source: .margin, strokes: []).hasPage)
        XCTAssertFalse(CardInkGroup(pageId: "x", source: nil, strokes: []).hasPage, "a page of no known form")
    }

    // MARK: - The day card

    func testTheDayCardTakesTheItemsOfTheDayInPaperOrder() {
        let month = page("m1-2027-03", [
            item(1, cell: "2027-03-03", rect: CGRect(x: 60, y: 40, width: 50, height: 40), day: "2027-03-03"),
            item(2, cell: "2027-03-03", rect: CGRect(x: 10, y: 40, width: 50, height: 40), day: "2027-03-03"),
            item(3, cell: "2027-03-03", rect: CGRect(x: 10, y: 10, width: 50, height: 40), day: "2027-03-03"),
            item(4, cell: "2027-03-04", rect: CGRect(x: 10, y: 10, width: 50, height: 40), day: "2027-03-04"),
        ])
        let items = CardItems.forDay(day, pages: [month], weekStart: .monday)
        XCTAssertEqual(items.map { $0.item.id }, [3, 2, 1].map { String(format: "0f0e0d0c-0b0a-4000-8000-%012x", $0) },
                       "top to bottom, then left to right; only the day's")
        XCTAssertTrue(items.allSatisfy { $0.source == nil }, "one page: no source chip")

        let weekMonday = page("w-2027-03-01", [item(5, kind: .text, rect: CGRect(x: 600, y: 900, width: 192, height: 60), day: "2027-03-03")])
        let weekSunday = page("w-2027-02-28", [item(6, rect: CGRect(x: 700, y: 900, width: 100, height: 80), day: "2027-03-03")])
        let dayPage = page("d-2027-03-03", [item(7, kind: .pdf, rect: CGRect(x: 100, y: 100, width: 120, height: 160), day: "2027-03-03")])
        let all = CardItems.forDay(day, pages: [dayPage, weekSunday, weekMonday, month], weekStart: .monday)
        XCTAssertEqual(all.map(\.pageId), ["m1-2027-03", "m1-2027-03", "m1-2027-03", "w-2027-03-01", "d-2027-03-03"],
                       "month, week, day; not the other week form")
        XCTAssertEqual(all.map(\.source), [.month, .month, .month, .week, .day], "pages differ: each item has its source chip")
        let parts = CardItems.split(all)
        XCTAssertEqual(parts.photos.count, 3)
        XCTAssertEqual(parts.documents.map(\.pageId), ["d-2027-03-03"])
        XCTAssertEqual(parts.labels.map(\.pageId), ["w-2027-03-01"])
    }

    // MARK: - The event card

    func testTheEventCardTakesTheItemsOnItsBox() throws {
        let start = day.startOfDay(in: calendar).addingTimeInterval(10 * 3600)
        let event = LayoutEvent(id: "ev@1", title: "A", allDay: false, start: start, end: start.addingTimeInterval(3600),
                                colorHex: "#2563eb", calendarId: "c")
        let layout = WeekLayoutEngine.layout(WeekLayoutInput(focus: day, events: [event], inkBottoms: [:], now: start,
                                                             calendar: calendar, weekStart: .monday))
        let box = try XCTUnwrap(layout.timedBoxes.first).frame
        let on = item(1, rect: CGRect(x: box.minX, y: box.minY, width: box.width, height: box.height), day: "2027-03-03")
        let beside = item(2, rect: CGRect(x: box.maxX + 2, y: box.midY - 2, width: 4, height: 4), day: "2027-03-03")
        let far = item(3, rect: CGRect(x: box.minX, y: box.maxY + 300, width: 40, height: 40), day: "2027-03-03")
        let week = page(layout.pageId, [far, beside, on])
        let items = CardItems.forEvent("ev@1", pages: [(week, .week(layout))])
        XCTAssertEqual(Set(items.map { $0.item.id }), [on.id, beside.id], "on the box and beside it within 8 lu; not the far one")
        XCTAssertTrue(CardItems.forEvent("other", pages: [(week, .week(layout))]).isEmpty, "never linked by id: no box, no item")

        let scores = ReliefDayScores.eventScores(boxes: layout.timedBoxes, page: .week(layout), own: [:],
                                                 items: PaperItems.items(in: week), strokes: [], cardInk: { _ in false })
        XCTAssertEqual(scores["ev@1"]?.nearPhotos, 2, "the slab counts the same items (1 each for a photo)")
    }

    // MARK: - Not arrived

    func testAnItemThatHasNotArrived() {
        let photo = CardItem(item: item(1, rect: CGRect(x: 0, y: 0, width: 10, height: 10), day: nil), pageId: "d-2027-03-03", source: nil)
        XCTAssertTrue(CardItems.notArrived(photo, source: StubImages(status: .notArrived)))
        XCTAssertFalse(CardItems.notArrived(photo, source: StubImages(status: .loading)))
        XCTAssertFalse(CardItems.notArrived(photo, source: nil), "no source: the frame, not 「まだ届いていません」")
        XCTAssertEqual(CardItems.tilt(0), -0.8)
        XCTAssertEqual(CardItems.tilt(1), 0.8)
        XCTAssertEqual(CardItems.columns(regular: false), 2)
        XCTAssertEqual(CardItems.columns(regular: true), 3)
    }
}

private final class StubImages: PaperItemImageSource {
    let fixed: PaperItemImageStatus
    init(status: PaperItemImageStatus) { fixed = status }
    func image(sha: String, pixels: CGFloat) -> CGImage? { nil }
    func loadImage(sha: String, pixels: CGFloat, fetchBody: Bool) async -> CGImage? { nil }
    func status(sha: String) -> PaperItemImageStatus { fixed }
}
