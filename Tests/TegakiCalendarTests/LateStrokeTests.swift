import InkModel
import Layout
import PencilKit
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.9 (§3.2): the next stroke of a small letter that comes a moment after the tap of the first one opened a card: the rule (`LateStroke`), the
/// watch's part (`PencilRecency`), the card that goes again (`FlipCardController`), and the tap's dot, which stays until it is known. The
/// screen with real touches was tried by hand on a simulator.
@MainActor
final class LateStrokeTests: XCTestCase {
    private typealias Change = PencilRecencyObserver.Change
    private let p = CGPoint(x: 100, y: 200)

    private func down(_ id: Int, _ dx: CGFloat = 0, at time: TimeInterval, kind: PencilRecencyBook.Kind = .finger) -> Change {
        .began(id: id, kind: kind, at: CGPoint(x: p.x + dx, y: p.y), time: time)
    }

    private func up(_ id: Int, _ dx: CGFloat = 0, dy: CGFloat = 0, at time: TimeInterval, cancelled: Bool = false) -> Change {
        .ended(id: id, kind: .finger, at: CGPoint(x: p.x + dx, y: p.y + dy), time: time, cancelled: cancelled)
    }

    // MARK: The rule

    /// Which touches go through the card: in its first moment, near the tap, by their own times.
    func testWhichTouchesGoThrough() {
        XCTAssertEqual(LateStroke.within, 0.65)
        XCTAssertEqual(LateStroke.reach, 45)
        XCTAssertGreaterThan(LateStroke.within, 0.35 + 0.2, "later than UIKit tells the tap, by a slow hand's pause")
        let stroke = LateStroke(lifted: 10, place: p)
        for (dx, time, through) in [(0, 10.4, true), (44, 10.64, true), (0, 10.66, false), (46, 10.4, false), (0, 9.9, false)] as [(CGFloat, TimeInterval, Bool)] {
            XCTAssertEqual(stroke.lets(CGPoint(x: p.x + dx, y: p.y), at: time), through, "\(dx) pt, \(time)")
        }
        var held = stroke
        XCTAssertEqual(held.receive(down(2, at: 10.6)), .none)
        XCTAssertTrue(held.lets(CGPoint(x: 300, y: 700), at: 12), "the second finger of a scroll goes where the first did")
        XCTAssertEqual(held.receive(up(2, at: 12)), .tap)
        XCTAssertFalse(held.lets(p, at: 12))
    }

    /// What that touch was: a stroke once it went 6 pt, or at once where it came down 8 pt or more from the tap (the dots of 「：」); else a tap.
    func testWhatTheTouchWas() {
        func after(_ changes: [Change]) -> [LateStroke.Step] {
            var stroke = LateStroke(lifted: 10, place: p)
            return changes.map { stroke.receive($0) }
        }
        let move = { (dy: CGFloat) in Change.moved(id: 2, to: CGPoint(x: self.p.x + 3, y: self.p.y + dy)) }
        XCTAssertEqual(after([down(2, 3, at: 10.4), move(3), move(5.9), move(6)]), [.none, .none, .none, .stroke])
        XCTAssertEqual(after([down(2, 3, at: 10.4), up(2, 3, dy: 7, at: 10.42)]), [.none, .stroke], "a quick one is known by its lift")
        XCTAssertEqual(after([down(2, 3, at: 10.4), move(4), up(2, 3, at: 10.45)]), [.none, .none, .tap])
        XCTAssertEqual(after([down(2, 3, at: 10.4), up(2, 3, dy: 7, at: 10.45, cancelled: true)]), [.none, .tap])
        XCTAssertEqual(after([down(2, 8, at: 10.4)]), [.stroke])
        XCTAssertEqual(after([down(2, at: 10.4), down(3, 60, at: 10.41)]), [.none, .others], "two fingers scroll")
        XCTAssertEqual(after([down(2, at: 10.4, kind: .pencil)]), [.others])
        for other in [down(2, 8, at: 10.7), down(2, 60, at: 10.4), down(2, 8, at: 10.7, kind: .pencil), down(2, 8, at: 10.4, kind: .pointer), move(20), up(2, at: 10.5)] {
            XCTAssertEqual(after([other]), [.none], "\(other)")
        }
    }

    // MARK: The watch

    private final class Clock {
        var now: TimeInterval = 0
        var work: [(at: TimeInterval, run: @MainActor () -> Void)] = []

        @MainActor func go(to time: TimeInterval) {
            while let next = work.enumerated().filter({ $0.element.at <= time + 0.0001 }).min(by: { $0.element.at < $1.element.at }) {
                work.remove(at: next.offset)
                now = max(now, next.element.at)
                next.element.run()
            }
            now = max(now, time)
        }
    }

    private func watch(_ clock: Clock = Clock()) -> PencilRecency {
        let watch = PencilRecency()
        watch.fingerWrites = { true }
        watch.uptime = { clock.now }
        watch.after = { delay, work in clock.work.append((clock.now + delay, work)) }
        return watch
    }

    /// The second of two short strokes in a row is writing whatever took the first one (a bar) and the second (the row beside it): its own tap
    /// opens nothing, and neither does the dot after it. Two taps in one place, or far apart, are not.
    func testTheSecondOfTwoShortStrokesIsWriting() {
        for (dx, dy, gap, writes, next) in [(12, 7, 0.35, true, true), (3, 7, 0.2, true, true), (9, 0, 0.39, true, false), (3, 3, 0.35, false, false),
                                            (60, 7, 0.35, false, false), (12, 7, 0.44, true, true), (12, 7, 0.46, false, false)] as [(CGFloat, CGFloat, TimeInterval, Bool, Bool)] {
            let watch = watch()
            [down(1, at: 1), up(1, dy: 4, at: 1.05), down(2, dx, at: 1.05 + gap), up(2, dx, dy: dy, at: 1.1 + gap)].forEach(watch.receive)
            XCTAssertEqual(watch.snapshot().followsALine, writes, "\(dx) pt apart, \(dy) pt, \(gap) s")
            XCTAssertEqual(watch.book.followsALine(at: 1.9), next, "a hurried finger's third tap opens")
            XCTAssertFalse(watch.book.isRightAfterALine(at: 1.9), "a double tap made again is one")
        }
    }

    /// The touch that turned a card back: its own tap, and the dots after it, open nothing for a second; a known one that lifted already too.
    func testTheStrokeThatTurnedACardBackIsWriting() {
        for lifted in [false, true] {
            let watch = watch()
            [down(1, at: 1), up(1, at: 1.05), down(2, 9, at: 1.5)].forEach(watch.receive)
            if lifted { watch.receive(up(2, 9, at: 1.55)) }
            XCTAssertFalse(watch.book.followsALine(at: 1.6))
            watch.strokeGoesOn()
            if !lifted { watch.receive(up(2, 9, at: 1.55)) }
            XCTAssertTrue(watch.snapshot().followsALine)
            XCTAssertTrue(watch.snapshot().wrote)
            XCTAssertTrue(watch.book.isRightAfterALine(at: 2.4), "the two dots of a longer letter are no double tap")
            XCTAssertFalse(watch.book.followsALine(at: 2.6))
        }
    }

    /// The last tap as a card may take it: by its lift and its place, two in one place from the first one's touch-down; none for a click.
    func testTheTapACardTakes() {
        let watch = watch()
        XCTAssertNil(watch.lateStroke)
        [down(1, at: 1), up(1, dy: 4, at: 1.05)].forEach(watch.receive)
        XCTAssertEqual(watch.lateStroke, LateStroke(lifted: 1.05, place: p))
        XCTAssertEqual(watch.tapsBegan.time, 1)
        XCTAssertEqual(watch.tapsBegan.touches, 1)
        XCTAssertFalse(watch.nextTouchIsHere)
        [down(2, 2, at: 1.25), up(2, 2, at: 1.3)].forEach(watch.receive)
        XCTAssertEqual(watch.lateStroke?.lifted, 1.3)
        XCTAssertEqual(watch.tapsBegan.time, 1)
        XCTAssertEqual(watch.tapsBegan.touches, 2)
        watch.receive(down(3, 2, at: 1.8))
        XCTAssertTrue(watch.nextTouchIsHere)
        // The second of the two may come while the first one's card turns. A dot written there long before is none of them.
        watch.receive(up(3, 2, at: 1.85))
        XCTAssertEqual(watch.tapsBegan.time, 1.25)
        XCTAssertFalse(watch.tappedAgain)
        [down(5, 2, at: 3), up(5, 2, at: 3.05)].forEach(watch.receive)
        XCTAssertEqual(watch.tapsBegan.time, 3)
        XCTAssertEqual(watch.tapsBegan.touches, 1)
        watch.receive(down(4, at: 5, kind: .pointer))
        XCTAssertNil(watch.lateStroke)
        XCTAssertFalse(watch.nextTouchIsHere)
    }

    /// A sheet comes 0.55 s after the tap's lift. A stroke that comes before stays, with no sheet; a finger that taps again opens it by its own
    /// tap; a touch elsewhere and a click change nothing; the Pencil on the glass keeps it away.
    func testASheetWaitsForTheNextStroke() {
        XCTAssertEqual(LateStroke.sheetAfter + LateStroke.grace, 0.55)
        func opened(_ changes: [(TimeInterval, Change)], again: Bool = false) -> (Int, PencilRecency) {
            let clock = Clock(), watch = watch(clock)
            var count = 0
            for change in [(1, down(1, at: 1)), (1.05, up(1, at: 1.05))] { (clock.now, _) = (change.0, watch.receive(change.1)) }
            clock.go(to: 1.4)
            watch.whenNoStrokeFollows { count += 1 }
            XCTAssertEqual(count, 0, "not yet")
            for (time, change) in changes {
                clock.go(to: time)
                watch.receive(change)
            }
            if again {
                clock.go(to: 1.95)
                watch.whenNoStrokeFollows { count += 1 }
            }
            clock.go(to: 4)
            return (count, watch)
        }
        XCTAssertEqual(opened([]).0, 1)
        let stroke = opened([(1.5, down(2, 3, at: 1.5)), (1.53, .moved(id: 2, to: CGPoint(x: p.x + 3, y: p.y + 7))), (1.56, up(2, 3, dy: 7, at: 1.56))])
        XCTAssertEqual(stroke.0, 0)
        XCTAssertTrue(stroke.1.snapshot().wrote, "its own tap opens nothing either")
        XCTAssertEqual(opened([(1.5, down(2, 3, at: 1.5)), (1.8, up(2, 3, dy: 7, at: 1.8))]).0, 0, "slow, but it came in time")
        XCTAssertEqual(opened([(1.5, down(2, 3, at: 1.5)), (1.55, up(2, 3, at: 1.55))]).0, 0)
        XCTAssertEqual(opened([(1.5, down(2, 3, at: 1.5)), (1.55, up(2, 3, at: 1.55))], again: true).0, 1, "once, by the second tap")
        XCTAssertEqual(opened([(1.5, down(2, 90, at: 1.5)), (1.55, up(2, 90, at: 1.55))]).0, 1)
        XCTAssertEqual(opened([(1.5, down(2, 3, at: 1.5, kind: .pencil))]).0, 0)
        XCTAssertEqual(opened([(1.7, down(2, 3, at: 1.7)), (1.75, up(2, 3, dy: 7, at: 1.75))]).0, 1, "too late")
        let click = watch()
        var count = 0
        click.receive(down(1, at: 1, kind: .pointer))
        click.whenNoStrokeFollows { count += 1 }
        XCTAssertEqual(count, 1, "at once")
    }

    // MARK: The card

    @MainActor private struct Rig {
        let controller = FlipCardController()
        let clock = Clock()
        let view = FlipCardHostView(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        let window: UIWindow
        private final class Told { var answers: [Bool] = [] }
        private let told = Told()
        var answers: [Bool] { told.answers }

        init(reduced: Bool) throws {
            window = try XCTUnwrap((UIApplication.shared.connectedScenes.first as? UIWindowScene).map(UIWindow.init(windowScene:)))
            window.rootViewController = UIViewController()
            window.rootViewController?.view.addSubview(view)
            window.isHidden = false
            let clock = clock
            clock.now = 10.4
            controller.uptime = { clock.now }
            controller.after = { delay, work in clock.work.append((clock.now + delay, work)) }
            controller.reduceMotion = { reduced }
            view.controller = controller
            controller.host = view
        }

        @discardableResult func open(_ late: LateStroke?, id: String = "a", source: ReliefCardSource = .box) -> Bool {
            controller.open(ReliefCardOpening(subject: .event(id), source: source, from: source == .bar ? nil : CGRect(x: 60, y: 160, width: 120, height: 80)), late: late) { [told] in
                told.answers.append($0)
            }
        }

        /// Where a touch at `point` with its own time goes: true: to the paper.
        func through(_ point: CGPoint, at time: TimeInterval) -> Bool {
            let event = Event()
            event.time = time
            return view.hitTest(point, with: event) == nil
        }
    }

    private final class Event: UIEvent {
        var time: TimeInterval = 0
        override var timestamp: TimeInterval { time }
        override var type: UIEvent.EventType { .touches }
    }

    /// The card has just begun to turn: a stroke that comes goes to the paper, the card is gone, and the tap's dot stays (false).
    func testAStrokeTurnsTheCardBack() throws {
        for (reduced, source) in [(false, ReliefCardSource.box), (true, .box), (false, .bar)] {
            let rig = try Rig(reduced: reduced)
            defer { rig.window.isHidden = true }
            XCTAssertTrue(rig.open(LateStroke(lifted: 10, place: p), source: source))
            XCTAssertEqual(rig.controller.state.phase, .opening)
            XCTAssertFalse(rig.through(CGPoint(x: 200, y: 700), at: 10.45), "far from the tap the card takes it")
            XCTAssertFalse(rig.through(p, at: 10.7), "and later")
            rig.clock.now = 10.8 // The touch is told late: its own time counts, also for a view asked without an event.
            XCTAssertTrue(rig.through(CGPoint(x: p.x + 12, y: p.y), at: 10.5))
            XCTAssertNil(rig.view.hitTest(p, with: nil), "a finger writes there (`ReliefPaperPlace.takesInk`)")
            rig.controller.receive(down(2, 3, at: 10.5))
            XCTAssertTrue(rig.controller.isShown, "not known yet")
            rig.controller.receive(.moved(id: 2, to: CGPoint(x: p.x + 3, y: p.y + 7)))
            XCTAssertFalse(rig.controller.isShown)
            XCTAssertTrue(rig.view.isHidden)
            XCTAssertEqual(rig.answers, [false])
            rig.clock.go(to: 12)
            XCTAssertEqual(rig.answers, [false], "told once")
            XCTAssertTrue(rig.open(nil, id: "b"), "the next card")
            XCTAssertFalse(rig.through(p, at: 12))
            rig.controller.closeNow()
        }
    }

    /// No touch, one in the same place that did not move, and one that is the card's: the card stays, and the tap's dot goes (true).
    func testATapKeepsItsCard() throws {
        let rig = try Rig(reduced: true)
        defer { rig.window.isHidden = true }
        rig.open(LateStroke(lifted: 10, place: p))
        rig.clock.go(to: 10.69)
        XCTAssertEqual(rig.answers, [])
        rig.clock.go(to: 10.71)
        XCTAssertEqual(rig.answers, [true])
        XCTAssertTrue(rig.controller.isShown)
        rig.controller.closeNow()
        XCTAssertEqual(rig.answers, [true])

        let again = try Rig(reduced: true)
        defer { again.window.isHidden = true }
        again.open(LateStroke(lifted: 10, place: p))
        again.controller.receive(down(2, 3, at: 10.6))
        again.clock.go(to: 11)
        XCTAssertEqual(again.answers, [], "it is still down")
        again.controller.receive(up(2, 4, at: 11))
        XCTAssertEqual(again.answers, [true])
        XCTAssertTrue(again.controller.isShown)
        XCTAssertFalse(again.open(LateStroke(lifted: 11, place: p)), "its own tap opens no second card")
        XCTAssertEqual(again.answers, [true, true], "and its dot goes")
        XCTAssertFalse(again.open(nil))
        XCTAssertEqual(again.answers, [true, true])
        again.controller.closeNow()

        let gone = try Rig(reduced: true)
        defer { gone.window.isHidden = true }
        gone.open(LateStroke(lifted: 10, place: p))
        gone.controller.closeNow()
        XCTAssertEqual(gone.answers, [true], "another page, the account")
        gone.open(LateStroke(lifted: 10, place: p))
        gone.controller.receive(down(2, 3, at: 10.6))
        gone.controller.receive(down(3, 60, at: 10.61))
        XCTAssertFalse(gone.controller.isShown, "two fingers scroll the paper")
        XCTAssertEqual(gone.answers, [true, true])
        gone.open(LateStroke(lifted: 10, place: p))
        gone.controller.receive(down(2, 3, at: 10.6, kind: .pencil))
        XCTAssertFalse(gone.controller.isShown, "the Pencil writes there")
        XCTAssertEqual(gone.answers, [true, true, true])
    }

    /// The card knows the tap that opened it, from the face that is made in the double tap's wait to the last reading of its pages, however long it
    /// shows; a tap while it shows is not that one, and the next card does not inherit it.
    func testTheCardKnowsItsTap() throws {
        let rig = try Rig(reduced: true), card = rig.controller
        defer { rig.window.isHidden = true }
        func tap(_ began: Int) -> TapsMarks { TapsMarks(point: p, zoom: 0.5, marks: [TouchMark(began: began, told: began, places: [p])]) }
        func open(_ tap: TapsMarks?) -> Bool {
            card.open(ReliefCardOpening(subject: .event("a"), source: .box, from: CGRect(x: 60, y: 160, width: 120, height: 80)), tap: tap, late: LateStroke(lifted: 10, place: p))
        }
        card.prepare(.event("a"), liftedAt: 10, tap: tap(1))
        XCTAssertEqual(card.tap, tap(1), "the face is made with it")
        XCTAssertTrue(open(tap(1)))
        rig.clock.go(to: 20)
        XCTAssertTrue(card.isShown)
        XCTAssertEqual(card.tap, tap(1))
        card.prepare(.event("b"), liftedAt: 20, tap: tap(2))
        XCTAssertFalse(open(tap(2)))
        XCTAssertEqual(card.tap, tap(1))
        card.closeNow()
        XCTAssertTrue(open(nil))
        XCTAssertNil(card.tap)
        card.closeNow()
    }

    /// The first card's picture kept the app busy: the clock is past the time when it looks again, and the touch that came in time is told only
    /// now. It is a stroke all the same (tried by hand: both strokes were lost once in 24).
    func testAStrokeToldLateByABusyAppCounts() throws {
        let rig = try Rig(reduced: true)
        defer { rig.window.isHidden = true }
        rig.open(LateStroke(lifted: 10, place: p))
        rig.clock.now = 10.9
        rig.clock.go(to: 10.9)
        XCTAssertEqual(rig.answers, [])
        XCTAssertTrue(rig.through(p, at: 10.4))
        rig.controller.receive(down(2, 9, at: 10.4))
        XCTAssertFalse(rig.controller.isShown)
        XCTAssertEqual(rig.answers, [false])

        let clock = Clock(), watch = watch(clock)
        var count = 0
        [down(1, at: 1), up(1, at: 1.05)].forEach(watch.receive)
        clock.now = 1.4
        watch.whenNoStrokeFollows { count += 1 }
        clock.now = 1.9
        clock.go(to: 1.9)
        XCTAssertEqual(count, 0)
        watch.receive(down(2, 9, at: 1.5))
        clock.go(to: 3)
        XCTAssertEqual(count, 0)
        XCTAssertTrue(watch.book.followsALine(at: 1.6))
    }

    /// Without a writing finger's tap (「指でも書く」 off, the Pencil, VoiceOver, hold then up, the header) every touch is the card's from the first
    /// moment, as before.
    func testEveryOtherCardTakesItsTouchesAtOnce() throws {
        let rig = try Rig(reduced: false)
        defer { rig.window.isHidden = true }
        rig.open(nil)
        XCTAssertFalse(rig.through(p, at: 10.41))
        XCTAssertNotNil(rig.view.hitTest(p, with: nil))
        for change in [down(2, 9, at: 10.45), .moved(id: 2, to: CGPoint(x: 150, y: 260)), up(2, 60, at: 10.5)] { rig.controller.receive(change) }
        XCTAssertTrue(rig.controller.isShown)
        XCTAssertTrue(rig.clock.work.isEmpty)
        rig.controller.closeNow()
    }

    // MARK: The tap's dot

    /// The canvas leaves the dot of a tap that opened a card; the other answers are as they were.
    func testTheCanvasLeavesTheDotOfACardsTap() {
        let targets: [(ReliefTarget, Bool, Bool)] = [(.event("e"), true, false), (.daySlab(DayKey(year: 2026, month: 10, day: 7), pressed: nil), true, false),
                                                     (.quiet, false, false), (.paper, true, true), (.dateLabel(DayKey(year: 2026, month: 10, day: 7)), true, true)]
        for (target, before, now) in targets {
            for (keeps, answer) in [(false, before), (true, now)] {
                XCTAssertEqual(ReliefRouting.tapLeavesPage(base: { _, _ in true }, target: { _, _ in target }, keepsDot: { keeps })(p, 1), answer, "\(target) \(keeps)")
            }
        }
    }

    /// Then the items' controller takes it away with no step of ↶: what the tap drew, here already or still on its way; an older dot, a line and
    /// the other tap's dot stay.
    func testTheDotOfACardsTapGoes() throws {
        let day = ItemHitTests.dayLayout(14), place = CGPoint(x: 200, y: 600)
        func ink(_ rig: ItemDragRig, dx: CGFloat = 0, ago: TimeInterval) throws -> String {
            let grid = try XCTUnwrap(day.cells[.grid])
            let points = [0, dx].enumerated().map { i, x in
                InkPoint(x: place.x + x - grid.minX, y: place.y - grid.minY, dtMs: i * 60, sizeW: 3.5, sizeH: 3.5, opacity: 1, force: 1, azimuth: 0, altitude: 1)
            }
            let stroke = InkStroke(cell: .grid, tool: .pen, color: "#dc2626", t: Int(InkPage.itemClock(rig.clock.now.addingTimeInterval(-ago))), dev: "rig", points: points)
            rig.pages[day.pageId]?.strokes[stroke.id] = stroke
            rig.controller.noteOwnInk()
            return stroke.id
        }
        func left(_ rig: ItemDragRig) -> Set<String> { Set(rig.pages[day.pageId]?.strokes.keys.map { $0 } ?? []) }
        for (touches, stays) in [(1, 2), (2, 1)] {
            let rig = ItemDragRig(layout: day, pages: [InkPage(pageId: day.pageId)])
            let ids = try [ink(rig, ago: 1.5), ink(rig, ago: 0.9), ink(rig, ago: 0.7)]
            // The card that opens meanwhile reads the pages as they will be.
            let read = rig.controller.withoutTapsDot(Array(rig.pages.values) + [InkPage(pageId: "da-2028-02-20")], at: place, zoom: 0.5, since: 1, touches: touches)
            XCTAssertEqual(read.map { Set($0.strokes.keys.filter($0.isLive)) }, [Set(ids.prefix(stays)), []])
            XCTAssertEqual(left(rig).count, 3, "nothing is taken yet")
            rig.controller.takeTapsDot(at: place, zoom: 0.5, since: 1, touches: touches)
            XCTAssertEqual(left(rig), Set(ids.prefix(stays)), "\(touches) taps")
            XCTAssertNil(rig.controller.presentation)
        }
        let late = ItemDragRig(layout: day, pages: [InkPage(pageId: day.pageId)])
        late.controller.penDown()
        late.controller.takeTapsDot(at: place, zoom: 0.5, since: 0.8, touches: 1)
        let line = try ink(late, dx: 60, ago: 2)
        late.controller.penDown()
        late.clock.advance(0.2)
        _ = try ink(late, ago: 0.9)
        late.clock.advance(1.2)
        XCTAssertEqual(left(late), [line], "it came late")
        XCTAssertEqual(late.clock.waiting, 0)
    }

    // MARK: A bar of the all-day row

    /// The band of two weeks with the bar 「trip」 on its first page, the watch, the card and the screen's own `openBar`: touches go in, the lines
    /// come as PencilKit tells them.
    @MainActor private final class BarRig {
        static let nov9 = DayKey(year: 2026, month: 11, day: 9)
        /// The window of the weeks that begin so many weeks after the first one.
        static func weeks(_ from: Int, _ to: Int) -> BandInkWindow {
            BandInkWindow(bands: (from...to).map { (band: BandBed.week(nov9.adding(days: 7 * $0)), origin: CGFloat($0 - from) * PaperSpec.weekWidth) })
        }

        let bed: SessionTestBed, session: BandInkSession, model: BandInkModel, card: Rig
        let watch = PencilRecency()
        var clock: Clock { card.clock }
        private(set) var columns: [DayKey] = []
        private(set) var settings = AllDayInkCoordinator.Settings(offsetX: 0, zoom: 0.6, width: 840, contentHeight: 60, visibleHeight: 60, maxDepth: 400,
                                                                  tool: .ink(InkPresets.defaultPen), allowFinger: true, readOnly: false, doubleTap: false, tapWaits: true)
        private var canvas: (coordinator: AllDayInkCoordinator, container: BandInkContainer)?
        private var touches = 0

        init() throws {
            bed = try SessionTestBed("LateStrokeTests")
            card = try Rig(reduced: true)
            let clock = card.clock
            session = BandInkSession(sync: bed.engine, sleep: { _ in try? await Task.sleep(for: .seconds(3600)) }, clock: { BandBed.now })
            session.isOn = { true }
            session.show(Self.weeks(0, 1))
            model = BandInkModel(session: session, deviceId: "late-stroke-tests", nowMs: { BandBed.nowMs + Int((clock.now * 1000).rounded()) }, uptime: { clock.now },
                                 sleep: { _ in })
            watch.uptime = { clock.now }
            watch.nowMs = { BandBed.nowMs + Int((clock.now * 1000).rounded()) }
            watch.after = { delay, work in clock.work.append((clock.now + delay, work)) }
            watch.fingerWrites = { [unowned self] in self.settings.allowFinger && !self.settings.readOnly }
            watch.onChange = { [card] in card.controller.receive($0) }
            newCanvas()
        }

        func end() {
            card.controller.closeNow()
            canvas?.coordinator.detach()
            card.window.isHidden = true
            bed.tearDown()
        }

        /// The band's canvas comes (again: a month was opened meanwhile).
        func newCanvas() {
            canvas?.coordinator.detach()
            canvas?.container.removeFromSuperview()
            let coordinator = AllDayInkCoordinator(model: model), container = BandInkContainer(), watch = watch
            canvas = (coordinator, container)
            coordinator.onColumnTap = { [unowned self] in self.columns.append($0) }
            coordinator.bars = BandBars(at: { place in
                let bar = CGRect(x: 60, y: 4, width: 300, height: 22)
                return bar.contains(place) ? BandBars.Place(eventId: "trip", rect: bar) : nil
            }, open: { [unowned self] in self.openBar($0) }, menu: { _ in nil })
            coordinator.pencil = BandPencil(writes: { watch.pencilWrites(within: $0) }, handTapped: { watch.tapIsTheWritingHands }, handDoubleTapped: { watch.doubleTapIsTheWritingHands },
                                            twoStrokes: { watch.tapIsOneOfTwoStrokes }, tappedAgain: { watch.tappedAgain }, whenNoStrokeFollows: { watch.whenNoStrokeFollows($0) },
                                            tapped: { watch.uptime() - watch.tapsBegan.time }, marks: { watch.marks(ofTapAt: $0, zoom: $1, taps: $2) })
            coordinator.attach(container, settings: settings)
            card.window.rootViewController?.view.insertSubview(container, at: 0)
            container.frame = CGRect(x: 0, y: 0, width: 840, height: 60)
            container.layoutIfNeeded()
        }

        /// The screen's `reliefOpenBar` (VoiceOver's word opens the bar by it too, with no tap).
        func openBar(_ id: String) {
            CalendarRootScreen.openBar(ReliefCardOpening(subject: .event(id), source: .bar, from: nil), late: settings.tapWaits ? watch.lateStroke : nil,
                                       on: card.controller, ink: model, recency: watch)
        }

        func set(tool: CanvasTool = .ink(InkPresets.defaultPen), finger: Bool = true, readOnly: Bool = false, spoken: Bool = false) {
            (settings.tool, settings.allowFinger, settings.readOnly) = (tool, finger, readOnly)
            settings.tapWaits = PaperItemRouting.inkWait(tool: tool, allowFinger: finger, readOnly: readOnly, doubleTap: false) != nil && !spoken
            canvas?.coordinator.update(settings)
        }

        /// A finger comes down on the band at `x` (pt), goes `by` pt down and lifts 0.07 s later; `resting`: what happens while it is down; `stands`:
        /// the app stands still so long (s) once the watch has heard of it, and is told of the lift after that.
        func finger(_ x: CGFloat, by: CGFloat = 0, stands: TimeInterval = 0, resting: () -> Void = {}) {
            touches += 1
            let start = CGPoint(x: x, y: 12), end = CGPoint(x: x, y: 12 + by), began = clock.now
            watch.receive(.began(id: touches, kind: .finger, at: start, time: began))
            resting()
            if by > 0 { watch.receive(.moved(id: touches, to: end)) }
            clock.go(to: began + max(0.07, stands + 0.01))
            watch.receive(.ended(id: touches, kind: .finger, at: end, time: began + 0.07, cancelled: false))
        }

        /// PencilKit tells of a line at `x` (pt) that began `ago` s before now; one point is a tap's dot.
        func line(_ x: CGFloat, ago: TimeInterval = 0.07, points: Int = 3) {
            guard let (coordinator, container) = canvas else { return }
            let new = BandBed.pen(at: CGPoint(x: x / 0.6, y: 20), second: clock.now - ago, count: points)
            container.canvas.drawing = PKDrawing(strokes: container.canvas.drawing.strokes + [new])
            coordinator.canvasViewDrawingDidChange(container.canvas)
        }

        /// The Pencil's line, from its touch to its lift.
        func pencil(_ x: CGFloat, ago: TimeInterval) async {
            guard let (coordinator, container) = canvas else { return }
            coordinator.canvasViewDidBeginUsingTool(container.canvas)
            line(x, ago: ago)
            coordinator.canvasViewDidEndUsingTool(container.canvas)
            await model.settled()
        }

        /// UIKit tells the last finger's tap at `x`: after its wait for a second one where a finger writes, else at once.
        func tell(_ x: CGFloat, waits: Bool = true) {
            if settings.tapWaits, waits { clock.go(to: clock.now + 0.35) }
            canvas?.coordinator.barTapped(at: CGPoint(x: x, y: 12), paper: CGPoint(x: x / 0.6, y: 20))
        }

        /// A tap on a day's free column, in the week's third one.
        func tapColumn(draws: Bool = true) {
            let x = PaperSpec.weekGutter + 2.5 * PaperSpec.weekColumnWidth
            finger(x * 0.6)
            if draws { line(x * 0.6, points: 1) }
            clock.go(to: clock.now + 0.35)
            canvas?.coordinator.fingerTapped(at: CGPoint(x: x, y: 20))
        }

        /// 「い」 on the bar: the finger is up for 0.37 s between its strokes, so the first one opens the card and the second turns it back. With
        /// `toldLate` for 0.45 s, on an app so busy that it tells the first one's tap when the second is there: no card.
        func letter(toldLate: Bool = false) {
            finger(80, by: 8)
            line(80)
            if toldLate {
                clock.go(to: clock.now + 0.45)
            } else {
                tell(80)
                XCTAssertTrue(card.controller.isShown)
                clock.go(to: clock.now + 0.02)
            }
            finger(93, by: 7) { if toldLate { tell(80, waits: false) } }
            line(93)
            XCTAssertFalse(card.controller.isShown)
        }

        func live(_ week: Int = 0) -> Int { session.page(CardPageKey.bandWeek(firstDay: Self.nov9.adding(days: 7 * week)))?.liveStrokeCount ?? -1 }
    }

    /// On a device that is busy just then PencilKit takes the finger in late, or tells of its dot long after the card is there: the dot does not
    /// stay in the row, and a line written there before does.
    func testTheDotOfABusyDeviceGoesFromTheRow() throws {
        for stands in [0, 0.3, 1, 3] as [TimeInterval] {
            for late in [nil, 0.5, 5] as [TimeInterval?] {
                let rig = try BarRig()
                defer { rig.end() }
                rig.finger(80, by: 8)
                rig.line(80)
                rig.clock.go(to: rig.clock.now + 2)
                rig.finger(200, stands: stands)
                let began = rig.clock.now - (stands > 0 ? 0.008 : 0.068)
                if late == nil { rig.line(200, ago: rig.clock.now - began, points: 1) }
                rig.tell(200)
                XCTAssertTrue(rig.card.controller.isShown)
                if let late {
                    rig.clock.go(to: rig.clock.now + late)
                    rig.line(200, ago: rig.clock.now - began, points: 1)
                }
                rig.clock.go(to: rig.clock.now + 2)
                XCTAssertEqual(rig.live(), 1, "stands still \(stands) s, ink \(late ?? 0) s late")
            }
        }
    }

    /// The letter that turned a bar's card back stays, whatever the person does then and however long after: a later tap on the bar takes
    /// nothing of it. (It took both strokes when the eraser was up, or no finger wrote any more: the first tap's place was still known.)
    func testNoLaterTapOnTheBarTakesTheLetter() throws {
        let ways: [(String, @MainActor (BarRig) -> Void)] = [
            ("the eraser", { $0.set(tool: .eraser) }),
            ("the lasso", { $0.set(tool: .lasso) }),
            ("no finger writes", { $0.set(finger: false) }),
            ("read only", { $0.set(readOnly: true) }),
            ("VoiceOver on", { $0.set(spoken: true) }),
            ("↶ ↷", { rig in
                XCTAssertTrue(rig.model.undoStep())
                XCTAssertEqual(rig.live(), 1)
                XCTAssertTrue(rig.model.redoStep())
                rig.set(tool: .eraser)
            }),
            ("the next week and back", { rig in
                rig.session.show(BarRig.weeks(1, 2))
                rig.session.show(BarRig.weeks(0, 1))
                rig.set(tool: .eraser)
            }),
            ("the day's page and back", { rig in
                rig.session.show(BandInkWindow(bands: [(band: BandBed.day(BarRig.nov9), origin: 0)]))
                rig.session.show(BarRig.weeks(0, 1))
                rig.set(tool: .eraser)
            }),
            ("one page", { rig in
                rig.session.show(BandInkWindow(kind: .week, focus: BarRig.nov9, weekStart: .monday))
                rig.set(tool: .eraser)
            }),
            ("a month and back", { rig in
                rig.session.show(.empty)
                rig.session.show(BarRig.weeks(0, 1))
                rig.newCanvas()
                rig.set(tool: .eraser)
            }),
            ("the sheet of a new event", { rig in
                rig.set(tool: .eraser)
                rig.tapColumn(draws: false)
                XCTAssertEqual(rig.columns, [BarRig.nov9.adding(days: 2)])
            }),
            ("the app away and back", { rig in
                rig.card.controller.tapEnds()
                rig.clock.go(to: rig.clock.now + 3_600)
                rig.set(tool: .eraser)
            })]
        let eraser = ways[0]
        for (way, change, toldLate) in ways.map({ ($0.0, $0.1, false) }) + [(eraser.0 + ", told late", eraser.1, true)] {
            let rig = try BarRig()
            defer { rig.end() }
            rig.letter(toldLate: toldLate)
            XCTAssertEqual(rig.live(), 2, way)
            rig.clock.go(to: rig.clock.now + 60)
            change(rig)
            XCTAssertEqual(rig.live(), 2, way)
            rig.finger(250)
            rig.tell(250)
            XCTAssertTrue(rig.card.controller.isShown, "\(way): the bar opens")
            XCTAssertEqual(rig.live(), 2, "\(way): the letter stays")
        }
    }

    /// The same when lines came from iCloud meanwhile, and when no tap opens the bar but VoiceOver's word.
    func testNeitherALineFromICloudNorASpokenBarTakesTheLetter() throws {
        for spoken in [false, true] {
            let rig = try BarRig()
            defer { rig.end() }
            rig.letter()
            var theirs = InkPage.empty(pageId: "wa-2026-11-09")
            theirs.add(BandBed.stroke("theirs", cell: CardPageKey.bandCell(BarRig.nov9), x: 80 / 0.6 - PaperSpec.weekGutter, y: 20))
            XCTAssertTrue(rig.session.applyRemote(theirs))
            XCTAssertEqual(rig.live(), 3)
            rig.set(finger: false, spoken: spoken)
            rig.clock.go(to: rig.clock.now + 5)
            if spoken {
                rig.openBar("trip")
            } else {
                rig.finger(250)
                rig.tell(250)
            }
            XCTAssertTrue(rig.card.controller.isShown)
            XCTAssertEqual(rig.live(), 3, "spoken \(spoken)")
        }
    }

    /// Nor is a letter taken that stands at the same place of another page.
    func testALetterOnAnotherPageStays() throws {
        let rig = try BarRig()
        defer { rig.end() }
        rig.letter()
        rig.session.show(BarRig.weeks(1, 2))
        rig.clock.go(to: rig.clock.now + 10)
        rig.line(80)
        rig.clock.go(to: rig.clock.now + 0.2)
        rig.line(93)
        rig.clock.go(to: rig.clock.now + 5)
        rig.set(tool: .eraser)
        rig.finger(250)
        rig.tell(250)
        XCTAssertEqual(rig.live(1), 2)
    }

    /// The page changes while the card turns: what the tap drew goes where it is now, and a line that stands at its place on the window stays.
    func testThePageChangesWhileTheCardTurns() throws {
        for (window, dots, line) in [(BarRig.weeks(1, 2), -1, 1), (BarRig.weeks(-1, 0), 0, -1), (BarRig.weeks(0, 1), 0, 1)] {
            let rig = try BarRig()
            defer { rig.end() }
            rig.line(PaperSpec.weekWidth * 0.6 + 80)
            rig.clock.go(to: rig.clock.now + 0.3)
            rig.finger(80)
            rig.line(80, points: 1)
            rig.tell(80)
            XCTAssertEqual([rig.live(0), rig.live(1)], [1, 1])
            rig.session.show(window)
            rig.card.controller.closeNow() // the screen, on another page
            XCTAssertEqual([rig.live(0), rig.live(1)], [dots, line], "\(window.pageIds)")
        }
    }

    /// The Pencil comes down beside the tap as the card begins to turn: the card goes, the finger's dot goes, and the Pencil's short line stays,
    /// though PencilKit's time of it is a little before the watch's. A finger's second tap in the same place is a tap: both dots go, also one
    /// told only then.
    func testThePencilsLineStaysAndASecondTapsDotGoes() async throws {
        for told in [false, true] {
            let rig = try BarRig()
            defer { rig.end() }
            rig.finger(80)
            rig.line(80, points: 1)
            rig.tell(80)
            rig.clock.go(to: rig.clock.now + 0.05)
            rig.watch.receive(.began(id: 90, kind: .pencil, at: CGPoint(x: 84, y: 12), time: rig.clock.now - 0.02))
            XCTAssertFalse(rig.card.controller.isShown)
            XCTAssertEqual(rig.live(), 0)
            rig.clock.go(to: rig.clock.now + 0.06)
            rig.watch.receive(.ended(id: 90, kind: .pencil, at: CGPoint(x: 88, y: 14), time: rig.clock.now, cancelled: false))
            if told { rig.clock.go(to: rig.clock.now + 0.3) }
            await rig.pencil(84, ago: told ? 0.38 : 0.08)
            XCTAssertEqual(rig.live(), 1, "told late: \(told)")
        }
        let rig = try BarRig()
        defer { rig.end() }
        rig.finger(80)
        rig.line(80, points: 1)
        rig.tell(80)
        rig.clock.go(to: rig.clock.now + 0.05)
        rig.finger(82)
        XCTAssertTrue(rig.card.controller.isShown)
        XCTAssertEqual(rig.live(), 0)
        rig.line(82, points: 1)
        XCTAssertEqual(rig.live(), 0)
    }

    /// The app goes to the background as the card opens: what the tap drew goes then, before the pages are saved, and nothing after it.
    func testTheBackgroundEndsTheTap() throws {
        let rig = try BarRig()
        defer { rig.end() }
        rig.finger(80)
        rig.line(80, points: 1)
        rig.tell(80)
        XCTAssertEqual(rig.live(), 1)
        rig.card.controller.tapEnds()
        XCTAssertEqual(rig.live(), 0)
        XCTAssertTrue(rig.card.controller.isShown)
        XCTAssertFalse(rig.card.through(CGPoint(x: 80, y: 12), at: rig.clock.now))
        rig.clock.go(to: rig.clock.now + 0.1)
        rig.line(80)
        rig.clock.go(to: rig.clock.now + 3_600)
        XCTAssertEqual(rig.live(), 1)
    }

    /// A new event's sheet that waits does not come when the person turned the page, took another tool or left the app meanwhile, and a tap
    /// after that opens its own.
    func testNoSheetComesOverAnotherPage() throws {
        let ways: [(String, @MainActor (PaperItemDragController) -> Void)] = [
            ("▶, 「今日」, another tool", { $0.leaveForScreen() }), ("another kind of page", { $0.pageWillOpen(dropsUndo: true) }), ("the background", { $0.appWentToBackground() })]
        for (way, leave) in ways {
            let rig = try BarRig(), items = ItemDragRig(layout: ItemHitTests.dayLayout(14), pages: [])
            defer { rig.end() }
            items.controller.onLeave = { [watch = rig.watch] in watch.dropWaiting() } // as the screen wires it
            rig.tapColumn()
            rig.clock.go(to: rig.clock.now + 0.07) // 0.42 s after the lift
            leave(items.controller)
            rig.clock.go(to: rig.clock.now + 5)
            XCTAssertEqual(rig.columns, [], way)
            rig.tapColumn()
            rig.clock.go(to: rig.clock.now + 5)
            XCTAssertEqual(rig.columns, [BarRig.nov9.adding(days: 2)], way)
        }
    }

    // MARK: The screen

    func testTheScreenWiresIt() throws {
        let root = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let text = try String(contentsOf: root.appendingPathComponent("Sources/TegakiCalendar/Views/CalendarRootScreen.swift"), encoding: .utf8)
        let code = String(WeekMemoSpanTests.codeOnly(text)).split(whereSeparator: \.isWhitespace).joined(separator: " ")
        for (line, times) in [("private var lateStroke: LateStroke? { tapWaitsForAStroke ? pencilRecency.lateStroke : nil }", 1),
                              ("keepsDot: { lateStroke != nil },", 1),
                              ("openPages: { reliefWithoutTapsDot(paths.openPages) }, near: { reliefNearPages() },", 1),
                              ("guard let page = page.flatMap({ reliefWithoutTapsDot([$0]).first }) else { return nil }", 1),
                              ("if target.opensCard, lateStroke != nil { if pencilRecency.nextTouchIsHere { pencilRecency.strokeGoesOn() return true }", 1),
                              ("else { return paths.bandInk.takeTapsDot() } Self.openBar(ReliefCardOpening(subject: .event(eventId), source: .bar, from: nil, steps: reliefSteps(for: .event(eventId), joined: paths.path != .onePage)), late: lateStroke, on: flipCard, ink: paths.bandInk, recency: pencilRecency) }", 1),
                              ("let dot = ink.tapsDot if late == nil { ink.take(dot) } else if recency.nextTouchIsHere { return recency.strokeGoesOn() } card.open(opening, late: late) { wasATap in", 1),
                              ("if scenePhase == .background { flipCard.tapEnds() } if scenePhase == .background { itemDrag.dropInkTap() }", 1),
                              ("itemDrag.onLeave = { [pencilRecency] in pencilRecency.dropWaiting() }", 1),
                              ("tap: reliefTapsMarks(), late: lateStroke) { [itemDrag, pencilRecency] wasATap in", 1),
                              ("if let subject { card.prepare(subject, liftedAt: time, tap: reliefTapsMarks()) }", 1),
                              ("guard let tap = flipCard.tap else { return pages } return itemDrag.withoutTapsDot(pages, at: tap.point, zoom: tap.zoom, since: 0, touches: tap.marks.count, marks: tap.marks)", 1),
                              ("card.bouncer.receive(change) card.receive(change)", 1),
                              ("whenNoStrokeFollows: { [pencilRecency] in pencilRecency.whenNoStrokeFollows($0) },", 1),
                              ("let now = pencilRecency.tapsBegan if let tap, now.touches > touches { flipCard.tap?.marks = pencilRecency.marks(ofTapAt: tap.paper, zoom: tap.zoom) } if let tap { itemDrag.takeTapsDot(at: tap.paper, zoom: tap.zoom, since: pencilRecency.uptime() - began + 0.1, touches: now.time == began ? now.touches : touches, marks: now.touches > touches ? pencilRecency.marks(ofTapAt: tap.paper, zoom: tap.zoom) : marks) }", 1),
                              ("guard wasATap else { return pencilRecency.strokeGoesOn() }", 1),
                              ("if wasATap { ink.take(dot, again: recency.lateStroke != late) { recency.marks(ofTapAt: $0, zoom: $1) } } else { recency.strokeGoesOn() }", 1)] {
            XCTAssertEqual(code.components(separatedBy: line).count - 1, times, line)
        }
    }
}
