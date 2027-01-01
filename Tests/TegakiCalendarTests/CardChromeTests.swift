import CoreGraphics
import Layout
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.5, §5.4 CardChromeTests; RF-10, RF-11, RF-12; role F): the card's frame. One card at a time (a
// day's card may hold one event's card over it), the close paths (×, the header pulled down 60 pt or fast, the content pulled
// down 90 pt at its top, the curtain's tap but not after the Pencil, a Pencil touch or a palm, Esc, ⌘W, VoiceOver's escape),
// the steps (‹ › ← → and the header swiped sideways, a bounce at the ends), the counter 「2 / 7」, the curtain's darkness, and
// the events' changes (a card whose event is gone closes).

@MainActor
final class CardChromeTests: XCTestCase {
    private let day = DayKey(year: 2026, month: 10, day: 14)

    private func opening(_ subject: ReliefCardSubject, steps: [ReliefCardSubject] = []) -> ReliefCardOpening {
        ReliefCardOpening(subject: subject, source: .slab, from: CGRect(x: 10, y: 10, width: 50, height: 40), steps: steps)
    }

    func testOneCardAtATime() {
        var state = FlipCardState()
        XCTAssertFalse(state.isShown)
        XCTAssertTrue(state.open(opening(.day(day, pressed: "a"))))
        XCTAssertEqual(state.phase, .opening)
        XCTAssertFalse(state.open(opening(.event("b"))), "a second opening is refused")
        state.opened()
        XCTAssertEqual(state.phase, .open)
        XCTAssertEqual(state.top, .day(day, pressed: "a"))
        // 「開く ›」 puts one event's card over the day's, never a third.
        XCTAssertTrue(state.push(event: "e1"))
        XCTAssertFalse(state.push(event: "e2"))
        XCTAssertEqual(state.stack, [.day(day, pressed: "a"), .event("e1")])
        XCTAssertTrue(state.back())
        XCTAssertFalse(state.back())
        XCTAssertEqual(state.top, .day(day, pressed: "a"))
        XCTAssertTrue(state.close())
        XCTAssertEqual(state.phase, .closing)
        XCTAssertFalse(state.close())
        XCTAssertFalse(state.open(opening(.event("b"))), "no opening while the card closes (one at a time)")
        state.closed()
        XCTAssertEqual(state, FlipCardState())
        // An event's card holds no card over it.
        XCTAssertTrue(state.open(opening(.event("x"))))
        XCTAssertFalse(state.push(event: "y"))
    }

    func testTheClosePaths() {
        let calm = PencilRecency.Snapshot.calm
        for input in [CardChrome.Input.closeButton, .escape, .commandW, .accessibilityEscape] {
            XCTAssertEqual(CardChrome.action(input), .close, "\(input)")
        }
        XCTAssertEqual(CardChrome.action(.headerPulled(translation: CGVector(dx: 0, dy: 60), velocity: .zero)), .close)
        XCTAssertEqual(CardChrome.action(.headerPulled(translation: CGVector(dx: 0, dy: 59), velocity: .zero)), .none)
        XCTAssertEqual(CardChrome.action(.headerPulled(translation: CGVector(dx: 0, dy: 20), velocity: CGVector(dx: 0, dy: 600))), .close,
                       "fast")
        XCTAssertEqual(CardChrome.action(.contentPulledAtTop(CGVector(dx: 0, dy: 90))), .close)
        XCTAssertEqual(CardChrome.action(.contentPulledAtTop(CGVector(dx: 0, dy: 89))), .none)
        XCTAssertEqual(CardChrome.action(.curtainTapped(calm, pencil: false, radius: 10)), .close)
        XCTAssertEqual(CardChrome.action(.curtainTapped(calm, pencil: true, radius: 3)), .none, "a Pencil's touch")
        XCTAssertEqual(CardChrome.action(.curtainTapped(PencilRecency.Snapshot(pencilDown: false, sincePencilUp: 0.2, held: 0.05,
                                                                               secondTap: false), pencil: false, radius: 10)), .none,
                       "right after the Pencil")
        XCTAssertEqual(CardChrome.action(.curtainTapped(calm, pencil: false, radius: 80)), .none, "a palm")
        XCTAssertEqual(ReliefNumbers.dismissHeader, 60)
        XCTAssertEqual(ReliefNumbers.dismissContent, 90)
    }

    /// ‹ › ← → and the header swiped sideways step; the ends bounce (no neighbour).
    func testTheSteps() {
        XCTAssertEqual(CardChrome.action(.arrowLeft), .step(.previous))
        XCTAssertEqual(CardChrome.action(.arrowRight), .step(.next))
        XCTAssertEqual(CardChrome.action(.stepButton(.next)), .step(.next))
        XCTAssertEqual(CardChrome.action(.backButton), .back)
        XCTAssertEqual(CardChrome.action(.headerSwiped(translation: CGVector(dx: -90, dy: 4), velocity: .zero, startedAfter: 0.1,
                                                       startX: 200, screenWidth: 1000)), .step(.next))
        XCTAssertEqual(CardChrome.action(.headerSwiped(translation: CGVector(dx: -90, dy: 4), velocity: .zero, startedAfter: 0.1,
                                                       startX: 5, screenWidth: 1000)), .none, "from the screen's edge")
        let days = (0..<3).map { ReliefCardSubject.day(day.adding(days: $0), pressed: nil) }
        var state = FlipCardState()
        state.open(opening(.day(day, pressed: "a"), steps: days))
        XCTAssertNil(state.neighbour(.next), "still opening")
        state.opened()
        XCTAssertEqual(state.position?.index, 0)
        XCTAssertEqual(CardChrome.counter(state.position), "1 / 3")
        XCTAssertNil(state.neighbour(.previous), "the first: a bounce")
        XCTAssertTrue(state.step(.next))
        XCTAssertEqual(state.top, days[1])
        XCTAssertTrue(state.step(.next))
        XCTAssertFalse(state.step(.next), "the last: a bounce")
        XCTAssertEqual(CardChrome.counter(state.position), "3 / 3")
        XCTAssertNil(CardChrome.counter((0, 1)), "one card: no counter")
        XCTAssertNil(CardChrome.counter(nil))
    }

    /// The counter is never cut (int3c, the lead's decision 2): in each of the ten languages the widest it can be, the last day of a
    /// month's 42 and of a year's 366, has its room between ‹ and › on the narrowest card (an iPhone's, 320 pt).
    func testTheCounterFitsInEveryLanguage() {
        XCTAssertEqual(UILanguage.allCases.count, 10)
        for language in UILanguage.allCases {
            for count in [42, 366] {
                let number = L.count(count, in: language)
                let words = KitStrings.fill(L.text("card.position", in: language), [number, number])
                XCTAssertTrue(words.contains(number), "\(language) \(words)")
                let label = UILabel()
                label.font = CardChrome.counterFont
                label.text = words
                let room = CardChrome.counterWidth(words)
                XCTAssertGreaterThanOrEqual(room, label.sizeThatFits(CGSize(width: 1_000, height: 36)).width, "\(language) \(words)")
                XCTAssertLessThanOrEqual(room, 320 - 2 * (12 + 36 + 8 + 36), "\(language) \(words): beside ‹ › and ×")
                if count == 42 { XCTAssertEqual(room, 80, "\(language): ‹ › stand still through a month") }
            }
        }
        XCTAssertEqual(CardChrome.counterWidth(nil), 80)
        XCTAssertGreaterThan(CardChrome.counterWidth(String(repeating: "0", count: 30)), 200, "longer words get their room")
    }

    func testTheCurtain() {
        XCTAssertEqual(CardChrome.curtainAlpha(reduceTransparency: false), 0.35)
        XCTAssertEqual(CardChrome.curtainAlpha(reduceTransparency: true), 0.6)
    }

    /// The events changed: an event card over a day's goes back to the day; a base card whose subject is gone closes.
    func testTheEventsChanged() {
        var state = FlipCardState()
        state.open(opening(.day(day, pressed: nil)))
        state.opened()
        state.push(event: "gone")
        XCTAssertTrue(state.keep { $0 != .event("gone") })
        XCTAssertEqual(state.stack, [.day(day, pressed: nil)])
        XCTAssertFalse(state.keep { _ in true })
        var single = FlipCardState()
        single.open(opening(.event("gone")))
        single.opened()
        XCTAssertTrue(single.keep { $0 != .event("gone") })
        XCTAssertEqual(single.phase, .closing)
    }

    /// The controller: one face per opening, none at the closing; the content's ways out come back to the host.
    func testTheControllerMakesOneFacePerOpening() {
        let controller = FlipCardController()
        var subjects: [ReliefCardSubject] = []
        controller.content = { subject, actions in
            subjects.append(subject)
            return AnyView(Button("x") { actions.close() })
        }
        XCTAssertTrue(controller.open(opening(.event("e"))))
        XCTAssertEqual(controller.facesMade, 1)
        XCTAssertEqual(controller.state.phase, .open, "no view: the motion ends at once")
        XCTAssertFalse(controller.open(opening(.event("f"))))
        controller.input(.escape)
        XCTAssertEqual(controller.state.phase, .closed)
        XCTAssertEqual(controller.facesMade, 1, "the closing makes no face")
        XCTAssertEqual(subjects, [.event("e")])
        controller.open(opening(.day(day, pressed: nil)))
        controller.closeNow()
        XCTAssertFalse(controller.isShown)
    }

    /// The card's frame (§3.5): `CardSize` on the screen.
    func testTheCardsFrame() {
        let ipad = CardSize.frame(in: CGSize(width: 1032, height: 1376))
        XCTAssertLessThanOrEqual(ipad.width, CardSize.regularMaxWidth)
        let phone = CardSize.frame(in: CGSize(width: 402, height: 874))
        XCTAssertTrue(CGRect(x: 0, y: 0, width: 402, height: 874).contains(phone), "the card lies on the screen")
        XCTAssertTrue(CGRect(x: 0, y: 0, width: 1032, height: 1376).contains(ipad))
        let opening = ReliefCardOpening.windowRect(of: CGRect(x: 110, y: 220, width: 100, height: 50), paperPoint: CGPoint(x: 100, y: 200),
                                                   windowPoint: CGPoint(x: 400, y: 500), zoom: 2)
        XCTAssertEqual(opening, CGRect(x: 420, y: 540, width: 200, height: 100))
        XCTAssertNil(ReliefCardOpening.windowRect(of: .zero, paperPoint: .zero, windowPoint: .zero, zoom: 0))
    }

    /// 0r-120: the header's swipe and pull count from the touch-down. Fingers as they came on two simulators (iOS 27.3 and 27.2), where the pan's own
    /// translation was 0 to 32 pt: 80 pt at 1,500 pt/s, 60 pt at 1,500, 75 pt at 150.
    func testTheHeadersSwipeCountsFromTheTouchDown() {
        func action(_ dx: CGFloat, _ dy: CGFloat, _ v: CGPoint, startedAfter: TimeInterval = 0.05, from x: CGFloat = 200) -> CardChrome.Action {
            CardChrome.action(FlipCardHostView.headerInput(from: CGPoint(x: x, y: 100), to: CGPoint(x: x + dx, y: 100 + dy), velocity: v,
                                                           startedAfter: startedAfter, screenWidth: 402))
        }
        XCTAssertEqual(action(-80, 3, CGPoint(x: -1500, y: 0)), .step(.next))
        XCTAssertEqual(action(60, 3, CGPoint(x: 1500, y: 0)), .step(.previous))
        XCTAssertEqual(action(-75, 3, CGPoint(x: -150, y: 0), startedAfter: 0.3), .step(.next))
        XCTAssertEqual(action(-39, 3, CGPoint(x: -1500, y: 0)), .none, "too short")
        XCTAssertEqual(action(-65, 3, CGPoint(x: -150, y: 0)), .none, "too slow for its way")
        XCTAssertEqual(action(-80, 3, CGPoint(x: -1500, y: 0), startedAfter: 0.5), .none, "a finger that rested")
        XCTAssertEqual(action(80, 3, CGPoint(x: 1500, y: 0), from: 10), .none, "the screen's edge")
        XCTAssertEqual(action(3, 60, CGPoint(x: 0, y: 100)), .close)
        XCTAssertEqual(action(3, 30, CGPoint(x: 0, y: 100)), .none)
    }
}
