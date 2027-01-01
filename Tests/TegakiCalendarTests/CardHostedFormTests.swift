import InkModel
import Layout
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §3.5 「カードの中の入力」, §3.6, §3.7; role D, fix of the integration's review R1/R2 must 1): in the
/// host's frame (`CardChromeForm.hosted`) the day card and the event card have no scroll of their own and no header row (the
/// frame's `CardScrollView` scrolls and its header holds the grip, ×, ‹ › and 「‹ 12月19日」); alone (`.own`, the default) they
/// keep theirs. The pressed event's row tells its place once (`DayCardActions.reveal`), and the event card's read bar follows
/// the frame's scroll (`CardReadProgress`).
@MainActor
final class CardHostedFormTests: XCTestCase {
    private let calendar = DayKey.deviceCalendar
    private let day = DayKey(year: 2027, month: 3, day: 3)
    private var window: UIWindow!

    override func setUp() async throws {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        try XCTSkipIf(scene == nil, "no window scene")
        window = UIWindow(windowScene: scene!)
        window.frame = CGRect(x: 0, y: 0, width: 720, height: 900)
        window.isHidden = false
    }

    override func tearDown() async throws {
        window?.isHidden = true
        window = nil
    }

    private func at(_ hour: Int) -> Date {
        day.startOfDay(in: calendar).addingTimeInterval(TimeInterval(hour * 3600))
    }

    private func events(_ count: Int) -> [LayoutEvent] {
        (0..<count).map { i in
            LayoutEvent(id: "e\(i)@1", title: "Event \(i)", allDay: false, start: at(8 + i), end: at(9 + i), colorHex: "#2563eb",
                        calendarId: "c")
        }
    }

    private func show(_ view: some View) -> UIView {
        let controller = UIHostingController(rootView: view)
        controller.view.frame = window.bounds
        window.rootViewController = controller
        controller.view.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.6))
        return controller.view
    }

    /// The scroll views that scroll (the memo's `UITextView`s do not: `isScrollEnabled` is off).
    private func scrolls(in view: UIView) -> Int {
        func all(_ v: UIView) -> [UIView] { [v] + v.subviews.flatMap(all) }
        return all(view).compactMap { $0 as? UIScrollView }.filter { !($0 is UITextView) }.count
    }

    private func dayCard(_ chrome: CardChromeForm, highlight: String? = nil, reveal: @escaping (CGRect) -> Void = { _ in }) -> some View {
        let model = DayCardModel.make(day: day, events: events(12), contents: DayContents(), highlightId: highlight, now: at(7),
                                      calendar: calendar)
        var actions = DayCardActions()
        actions.reveal = reveal
        return DayCardView(model: model, ink: CardInk(), items: [], imageSource: nil, sampleMap: true, actions: actions,
                           chrome: chrome) { Color.clear.frame(height: 160) }
    }

    func testTheHostedDayCardHasNoScrollOfItsOwn() {
        XCTAssertEqual(scrolls(in: show(dayCard(.hosted))), 0, "the frame's CardScrollView scrolls")
        XCTAssertGreaterThan(scrolls(in: show(dayCard(.own))), 0, "alone, the card scrolls itself")
    }

    /// Handwriting that belongs to no event has a part of its own; that of an event on another day (`moved`) takes no room at all.
    func testTheMarginOfAMovedEventTakesNoRoom() {
        let gone = CardPageKey.eventCard(seriesExternalId: "GONE", occurrenceDay: nil)
        var ink = CardInk()
        ink.eventMargins = [CardInkGroup(pageId: gone, source: .margin, strokes: [CardMarginBed.stroke("n", cell: CardPageKey.eventNoteCell(day))])]
        func height(_ ink: CardInk, _ moved: Set<String>) -> CGFloat {
            let model = DayCardModel.make(day: day, events: events(2), contents: DayContents(), now: at(7), calendar: calendar)
            let card = DayCardView(model: model, ink: ink, moved: moved, items: [], imageSource: nil, sampleMap: true, actions: DayCardActions(),
                                   chrome: .hosted) { Color.clear.frame(height: 160) }
            return UIHostingController(rootView: card).sizeThatFits(in: CGSize(width: 560, height: CGFloat.greatestFiniteMagnitude)).height
        }
        let without = height(CardInk(), [])
        XCTAssertGreaterThan(without, 160)
        XCTAssertGreaterThan(height(ink, []), without + 20)
        XCTAssertGreaterThan(height(ink, ["ec-else"]), without + 20)
        XCTAssertEqual(height(ink, [gone]), without)
    }

    /// 「この日のページへ」 stands in the head; a card taller than the screen shows has it at its end too, a short one not (two of them would be
    /// seen together).
    func testOnlyALongCardLeadsToTheDayAtItsEndToo() {
        func height(margin: CGFloat) -> CGFloat {
            let model = DayCardModel.make(day: day, events: events(1), contents: DayContents(), now: at(7), calendar: calendar)
            let card = DayCardView(model: model, ink: CardInk(), items: [], imageSource: nil, sampleMap: true, actions: DayCardActions(),
                                   chrome: .hosted) { Color.clear.frame(height: margin) }
            var told: CGFloat = 0
            // As the frame holds it (`ReliefCardContent`).
            _ = show(card.fixedSize(horizontal: false, vertical: true).onGeometryChange(for: CGFloat.self, of: { $0.size.height }, action: { told = $0 }))
            return told
        }
        let short = height(margin: 100)
        XCTAssertLessThan(short, 700)
        XCTAssertEqual(height(margin: 200), short + 100, accuracy: 0.5)
        XCTAssertGreaterThan(height(margin: 900), short + 800 + 40)
    }

    func testThePressedRowTellsItsPlaceOnceInTheFrame() {
        var told: [CGRect] = []
        _ = show(dayCard(.hosted, highlight: "e9@1") { told.append($0) })
        RunLoop.main.run(until: Date().addingTimeInterval(0.4))
        XCTAssertEqual(told.count, 1, "once")
        XCTAssertGreaterThan(told.first?.minY ?? 0, 300, "the tenth row is far down the card")
        var none: [CGRect] = []
        _ = show(dayCard(.hosted) { none.append($0) })
        RunLoop.main.run(until: Date().addingTimeInterval(0.4))
        XCTAssertTrue(none.isEmpty, "nothing pressed: nothing told")
    }

    func testTheHostedEventCardHasNoScrollAndItsBarFollowsTheFrame() {
        let facts = EventCardFacts(layoutId: "e@1", externalId: "X1", calendarItemIdentifier: "e", occurrenceDate: at(9), timeZone: nil,
                                   title: "Meeting", allDay: false, start: at(9), end: at(10), location: nil, coordinate: nil,
                                   notes: String(repeating: "A line of the memo.\n", count: 80), url: nil, alarms: [], calendarId: "c",
                                   calendarTitle: "Work", colorHex: "#2563eb", repeats: false, repeatShown: .none, hasAttendees: false,
                                   writable: true, isSaved: true)
        let model = EventCardModel.make(facts, now: at(7), calendar: calendar)
        let progress = CardReadProgress()
        let hosted = EventCardView(model: model, nearby: [], items: [], imageSource: nil, backTitle: nil, sampleMap: true,
                                   actions: EventCardActions(), chrome: .hosted, progress: progress) { Color.clear.frame(height: 160) }
        XCTAssertEqual(scrolls(in: show(hosted)), 0)
        progress.update(offset: 0, viewport: 800, content: 2_000)
        XCTAssertEqual(progress.ratio, 0)
        progress.update(offset: 600, viewport: 800, content: 2_000)
        XCTAssertEqual(progress.ratio, 0.5, accuracy: 0.0001)
        progress.update(offset: 0, viewport: 800, content: 600)
        XCTAssertEqual(progress.ratio, 1, "all of it shows: read")
    }
}
