import InkModel
import Layout
import PencilKit
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.3, §3.4, §3.5, §3.7, §3.8; role F, fixes of the integration's reviews R1/R2): hold then up shows
// itself (the slab rises at the arm with its card's face made, tilts with the finger, sits down when nothing opens, goes on into
// the card when it flips), the light on the paper, ⌘Z while a card shows, a card that follows its event's new id and its
// neighbours as they are now, and a place of the paper on the window and back.

@MainActor
final class ReliefHeldFlipTests: XCTestCase {
    private let day = DayKey(year: 2026, month: 12, day: 19)

    // MARK: The face made under the held finger

    func testAHeldFaceStaysGoodWhileTheFingerIsDown() {
        let controller = FlipCardController()
        controller.uptime = { 100 }
        controller.liftArmed(.event("e"), at: nil)
        XCTAssertEqual(controller.facesMade, 1, "made at the arm")
        controller.liftTilted(0.5)
        controller.open(ReliefCardOpening(subject: .event("e"), source: .lift, from: nil))
        XCTAssertEqual(controller.facesMade, 1, "the flip takes it, whenever it comes")
        controller.closeNow()
        controller.liftArmed(.event("e"), at: nil)
        controller.liftEnded(springs: true)
        controller.open(ReliefCardOpening(subject: .event("e"), source: .box, from: nil))
        XCTAssertEqual(controller.facesMade, 3, "let go: dropped, a later tap makes its own")
        controller.liftArmed(.event("x"), at: nil)
        XCTAssertEqual(controller.facesMade, 3, "nothing while a card shows")
    }

    func testTheHeldBook() {
        var book = FlipPrebuild()
        book.hold(.event("e"))
        XCTAssertFalse(book.touchBegan(at: 1), "a held one is no tap's wait")
        XCTAssertFalse(book.take(.event("f"), at: 2), "another subject")
        XCTAssertFalse(book.take(.event("e"), at: 2), "taking empties the book")
        book.hold(.event("e"))
        XCTAssertTrue(book.take(.event("e"), at: 1_000))
        book.hold(.event("e"))
        XCTAssertTrue(book.candidate(.event("e"), liftedAt: 3), "a tap builds its own")
        XCTAssertNil(book.held)
        book.hold(.event("e"))
        book.drop()
        XCTAssertEqual(book, FlipPrebuild())
    }

    // MARK: On the window

    private func rig() throws -> (UIWindow, FlipCardController, FlipCardHostView) {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        try XCTSkipIf(scene == nil, "no window scene")
        let window = UIWindow(windowScene: scene!)
        window.frame = CGRect(x: 0, y: 0, width: 820, height: 1180)
        window.backgroundColor = .white
        window.isHidden = false
        let controller = FlipCardController()
        controller.reduceMotion = { false }
        controller.content = { _, _ in AnyView(Color.clear.frame(height: 400)) }
        let view = FlipCardHostView(frame: window.bounds)
        view.controller = controller
        controller.host = view
        window.addSubview(view)
        RunLoop.main.run(until: Date().addingTimeInterval(0.05))
        return (window, controller, view)
    }

    func testTheSlabRisesTiltsAndSitsDown() throws {
        let (window, controller, view) = try rig()
        defer { window.isHidden = true }
        let slab = CGRect(x: 100, y: 200, width: 120, height: 60)
        XCTAssertTrue(view.isHidden)
        controller.liftArmed(.event("e"), at: slab)
        let picture = try XCTUnwrap(view.lifted, "the slab's picture rises")
        XCTAssertFalse(view.isHidden)
        XCTAssertNil(view.hitTest(CGPoint(x: 150, y: 220), with: nil), "it takes no touch: the finger is the canvas's")
        XCTAssertFalse(controller.isShown)
        controller.liftTilted(1)
        XCTAssertTrue(CATransform3DEqualToTransform(picture.transform3D, FlipCardHostView.tilted(1, plan: .full)))
        controller.liftTilted(0)
        XCTAssertTrue(CATransform3DEqualToTransform(picture.transform3D, FlipCardHostView.tilted(0, plan: .full)), "back with the finger")
        controller.liftEnded(springs: true)
        XCTAssertNil(view.lifted)
        RunLoop.main.run(until: Date().addingTimeInterval(0.7))
        XCTAssertNil(picture.superview, "it sat down")
        XCTAssertTrue(view.isHidden, "nothing is left over the paper")
        // Reduced motion: it rises (its shadow) and does not tilt.
        controller.reduceMotion = { true }
        controller.liftArmed(.event("e"), at: slab)
        controller.liftTilted(1)
        XCTAssertTrue(CATransform3DEqualToTransform(try XCTUnwrap(view.lifted).transform3D, FlipCardHostView.tilted(0, plan: .reduced)))
        controller.closeNow()
        XCTAssertNil(view.lifted, "everything stops")
    }

    func testTheLiftedSlabTurnsIntoTheCard() throws {
        let (window, controller, view) = try rig()
        defer { window.isHidden = true }
        let slab = CGRect(x: 100, y: 200, width: 120, height: 60)
        for reduced in [false, true] {
            controller.reduceMotion = { reduced }
            controller.liftArmed(.event("e"), at: slab)
            controller.liftTilted(1)
            let picture = try XCTUnwrap(view.lifted)
            controller.open(ReliefCardOpening(subject: .event("e"), source: .lift, from: slab))
            XCTAssertNil(view.lifted, "the opening has it")
            XCTAssertTrue(picture.superview === view, "the same picture turns on (\(reduced))")
            RunLoop.main.run(until: Date().addingTimeInterval(1.2))
            XCTAssertEqual(controller.state.phase, .open)
            XCTAssertNil(picture.superview)
            controller.closeNow()
            XCTAssertTrue(view.isHidden)
        }
    }

    func testTheLightOnThePaper() throws {
        let (window, controller, view) = try rig()
        defer { window.isHidden = true }
        controller.glow(CGRect(x: 10, y: 300, width: 400, height: 4))
        XCTAssertEqual(view.lightFrame, CGRect(x: 10, y: 300, width: 400, height: 4))
        XCTAssertFalse(view.isHidden)
        XCTAssertNil(view.hitTest(CGPoint(x: 50, y: 302), with: nil), "it takes no touch")
        controller.closeNow()
        XCTAssertFalse(view.isHidden, "no card to close: the light stays")
        RunLoop.main.run(until: Date().addingTimeInterval(1.2))
        XCTAssertNil(view.lightFrame, "it went out")
        XCTAssertTrue(view.isHidden)
    }

    /// Closed while it opens, then opened again: the first opening's stopped motions touch nothing of the second.
    func testClosingHalfWayLeavesTheNextOpeningAlone() throws {
        let (window, controller, view) = try rig()
        defer { window.isHidden = true }
        let slab = CGRect(x: 100, y: 200, width: 120, height: 60)
        controller.open(ReliefCardOpening(subject: .event("a"), source: .box, from: slab))
        RunLoop.main.run(until: Date().addingTimeInterval(0.15))
        controller.close()
        XCTAssertEqual(controller.state.phase, .closing)
        RunLoop.main.run(until: Date().addingTimeInterval(1.2))
        XCTAssertEqual(controller.state.phase, .closed)
        XCTAssertTrue(view.isHidden)
        controller.open(ReliefCardOpening(subject: .event("b"), source: .box, from: slab))
        RunLoop.main.run(until: Date().addingTimeInterval(1.2))
        XCTAssertEqual(controller.state.phase, .open)
        controller.closeNow()
    }

    // MARK: ⌘Z

    func testTheUndoKeysAreTheScreensBook() {
        let controller = FlipCardController()
        let view = FlipCardHostView(frame: CGRect(x: 0, y: 0, width: 800, height: 1000))
        view.controller = controller
        XCTAssertFalse(view.keyCommands?.contains { $0.input == "z" } == true, "no book: the keys are not the card's")
        var undone = 0, redone = 0
        controller.onUndo = { undone += 1 }
        controller.onRedo = { redone += 1 }
        let keys = (view.keyCommands ?? []).filter { $0.input == "z" }
        XCTAssertEqual(keys.map(\.modifierFlags), [.command, [.command, .shift]])
        for key in keys { _ = view.perform(key.action) }
        XCTAssertEqual([undone, redone], [1, 1])
    }

    // MARK: The events changed

    func testACardFollowsItsEventsNewId() {
        let controller = FlipCardController()
        controller.open(ReliefCardOpening(subject: .event("a"), source: .box, from: nil, steps: [.event("a"), .event("b")]))
        controller.rename(event: "a", to: "a2")
        XCTAssertEqual(controller.state.stack, [.event("a2")])
        XCTAssertEqual(controller.state.steps, [.event("a2"), .event("b")])
        XCTAssertEqual(controller.facesMade, 1, "the same face: its margin stays open")
        controller.keep { $0 == .event("a2") }
        XCTAssertTrue(controller.isShown)
        controller.restep([.event("b"), .event("c"), .event("a2")])
        XCTAssertEqual(controller.state.position?.index, 2)
        controller.restep([.event("b")])
        XCTAssertEqual(controller.state.steps.count, 3, "without the card among them the old ones stay")
        controller.keep { $0 != .event("a2") }
        XCTAssertFalse(controller.isShown, "its event is gone")
        var state = FlipCardState()
        XCTAssertFalse(state.rename(event: "a", to: "b"), "nothing is shown")
        state.open(ReliefCardOpening(subject: .day(day, pressed: nil), source: .slab, from: nil))
        state.opened()
        state.push(event: "a")
        XCTAssertTrue(state.rename(event: "a", to: "b"))
        XCTAssertEqual(state.stack, [.day(day, pressed: nil), .event("b")])
    }

    // MARK: The days counted later (the day index built after the card opened)

    private func march(_ days: Int...) -> [ReliefCardSubject] { days.map { .day(DayKey(year: 2027, month: 3, day: $0), pressed: nil) } }

    private func all(_ view: UIView) -> [UIView] { view.subviews.flatMap { [$0] + all($0) } }

    /// 「2 / 7」 as the head says it now; nil while it says nothing.
    private func counter(_ view: FlipCardHostView) -> String? {
        all(view).compactMap { $0 as? UILabel }.first { $0.font == CardChrome.counterFont && !$0.isHidden }?.text
    }

    private func said(_ index: Int, of count: Int) -> String { L.format("card.position", L.count(index), L.count(count)) }

    private func until(_ what: String, _ done: () -> Bool) async {
        for _ in 0..<300 where !done() { try? await Task.sleep(for: .milliseconds(20)) }
        XCTAssertTrue(done(), what)
    }

    /// The start on a slow device: a day's card opens while the day index is not built, so it counts the shown page's days alone. Once the
    /// index is there the open card counts the other pages' days too, on the same day with the same face, and › goes to the day it went past.
    func testACardOpenedBeforeTheDayIndexCountsTheOtherPagesDaysOnceItIsBuilt() async throws {
        let (window, controller, view) = try rig()
        defer { window.isHidden = true }
        controller.reduceMotion = { true }
        typealias T = ReliefDayIndexTests
        let days = [3, 10].map { DayKey(year: 2027, month: 3, day: $0) }
        let shown = T.page("m1-2027-03", days.enumerated().map { T.stroke($0.offset + 1, cell: .day($0.element)) })
        let others = [T.page("d-2027-03-05", [T.stroke(11, cell: .grid)]), T.page("d-2027-03-20", [T.stroke(12, cell: .grid)])]
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("ReliefHeldFlipTests-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let index = ReliefDayIndex(fileURL: folder.appendingPathComponent("relief-days.json"), source: CountingPages([shown] + others), clock: { 1_900_000_000_000 })
        let paper = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2027, month: 3), events: [], inkBottoms: [:], now: Date(timeIntervalSince1970: 1_803_000_000), weekStart: .monday))
        // As the screen counts them, and as it hears the index (`CalendarRootScreen.reliefSteps`, `reliefObservers`).
        let steps = { ReliefSteps.days(of: paper, holding: .every(events: [], pages: [shown], table: index.isBuilt ? index.table : nil, weekStart: .monday)) }
        let told = NotificationCenter.default.addObserver(forName: ReliefDayIndex.didChange, object: index, queue: .main) { _ in
            MainActor.assumeIsolated { controller.daysChanged { _ in steps() } }
        }
        defer { NotificationCenter.default.removeObserver(told) }

        XCTAssertTrue(controller.open(ReliefCardOpening(subject: march(10)[0], source: .slab, from: nil, steps: steps())))
        await until("the card is open") { controller.state.phase == .open }
        view.layoutIfNeeded()
        XCTAssertEqual(counter(view), said(2, of: 2), "the shown page's days alone")
        await index.start()
        await until("the other pages' days are counted") { controller.state.steps.count == 4 }
        view.layoutIfNeeded()
        XCTAssertEqual(counter(view), said(3, of: 4))
        XCTAssertEqual(controller.state.stack, march(10), "the same day")
        XCTAssertEqual(controller.facesMade, 1, "the same face")
        controller.input(.stepButton(.previous))
        XCTAssertEqual(controller.state.stack, march(5), "the day ‹ went past")
        controller.closeNow()
    }

    /// Nothing changed: nothing is published (the screen is not drawn again), nothing moves. An event's card has no days to count.
    func testDaysThatAreTheSameTellNobody() async throws {
        let (window, controller, _) = try rig()
        defer { window.isHidden = true }
        controller.reduceMotion = { true }
        controller.open(ReliefCardOpening(subject: march(3)[0], source: .slab, from: nil, steps: march(3, 5)))
        await until("the card is open") { controller.state.phase == .open }
        var told = 0, asked = 0
        let watch = controller.objectWillChange.sink { told += 1 }
        defer { watch.cancel() }
        for _ in 0..<5 { controller.daysChanged { _ in asked += 1; return self.march(3, 5) } }
        await until("counted") { !controller.countsDays }
        XCTAssertEqual([asked, told], [1, 0], "many pages at once are counted once")
        controller.daysChanged { _ in asked += 1; return self.march(5, 7) }
        await until("counted") { !controller.countsDays }
        XCTAssertEqual([asked, told], [2, 0], "without the card's day among them the old ones stay")
        controller.closeNow()
        controller.daysChanged { _ in self.march(3, 5) }
        XCTAssertFalse(controller.countsDays, "no card")
        controller.open(ReliefCardOpening(subject: .event("e"), source: .box, from: nil, steps: [.event("e")]))
        controller.daysChanged { _ in self.march(3, 5) }
        XCTAssertFalse(controller.countsDays, "an event's card steps along the page's events")
        controller.closeNow()
    }

    /// The days come while the card turns over, while a hand is on it and while it closes: it takes them when it lies still, and a closing
    /// card not at all. In no frame does it leave its place.
    func testTheDaysWaitUntilTheCardRests() async throws {
        let (window, controller, view) = try rig()
        defer { window.isHidden = true }
        let slab = CGRect(x: 100, y: 200, width: 120, height: 60)
        let card = { try XCTUnwrap(view.subviews.first { $0.accessibilityIdentifier == "card.day" }) }
        controller.open(ReliefCardOpening(subject: march(3)[0], source: .slab, from: slab, steps: march(3, 5)))
        XCTAssertTrue(controller.isTurning)
        controller.daysChanged { _ in self.march(1, 3, 5) }
        var turning = 0
        while controller.isTurning {
            XCTAssertEqual(controller.state.steps.count, 2, "not while it turns")
            turning += 1
            try await Task.sleep(for: .milliseconds(10))
        }
        XCTAssertGreaterThan(turning, 10)
        await until("it lies still") { controller.state.steps.count == 3 }
        view.layoutIfNeeded()
        XCTAssertEqual(counter(view), said(2, of: 3))

        // A finger on the content.
        let scroll = try XCTUnwrap(all(view).compactMap { $0 as? CardScrollView }.first), place = try card().frame
        let touch: Set<UITouch> = [UITouch()]
        scroll.tracker.touchesBegan(touch, with: UIEvent())
        controller.daysChanged { _ in self.march(1, 2, 3, 5) }
        try await Task.sleep(for: .seconds(0.4))
        XCTAssertEqual(controller.state.steps.count, 3, "not under a finger")
        scroll.tracker.touchesEnded(touch, with: UIEvent())
        await until("let go") { controller.state.steps.count == 4 }
        view.layoutIfNeeded()
        XCTAssertEqual(try card().frame, place, "the card stays where it is")
        XCTAssertEqual(controller.facesMade, 1)

        // The step to a neighbour runs.
        controller.step(.next)
        XCTAssertEqual(view.isAtRest, false)
        controller.daysChanged { _ in self.march(3, 5) }
        XCTAssertEqual(controller.state.steps.count, 4)
        await until("the neighbour lies there") { controller.state.steps.count == 2 }
        XCTAssertTrue(view.isAtRest)
        XCTAssertEqual(controller.state.stack, march(5))

        // It closes: nothing. The next card has its own days.
        controller.daysChanged { _ in XCTFail("a closing card counts nothing"); return self.march(1, 5) }
        controller.close()
        XCTAssertEqual(controller.state.phase, .closing)
        controller.daysChanged { _ in XCTFail("a closing card counts nothing"); return self.march(1, 5) }
        await until("closed") { controller.state.phase == .closed && !controller.countsDays }
        controller.open(ReliefCardOpening(subject: march(5)[0], source: .slab, from: nil, steps: march(5, 7, 9)))
        XCTAssertEqual(controller.state.position?.count, 3)
        controller.closeNow()
    }

    // MARK: The first card (its first layout and the keys take long the first time)

    private final class Asked { var count = 0 }

    /// A content that counts how often its size is asked and tells its height, as the card's does.
    private struct Told: Layout {
        let asked: Asked
        func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
            asked.count += 1
            return CGSize(width: proposal.width ?? 300, height: 640)
        }
        func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
            for view in subviews { view.place(at: bounds.origin, proposal: ProposedViewSize(bounds.size)) }
        }
    }

    /// The face made in the double tap's wait is laid out there, a turn after the finger's own; one a second touch dropped is not. The card
    /// that opens with it is the card of an opening without it: its content tells its height after the opening, not into the wait.
    func testTheFaceMadeInTheWaitIsLaidOutThereToo() async throws {
        let (window, controller, view) = try rig()
        defer { window.isHidden = true }
        controller.reduceMotion = { true }
        let asked = Asked()
        controller.content = { _, actions in
            AnyView(Told(asked: asked) { GeometryReader { size in Color.clear.onAppear { actions.contentHeight(size.size.height) } } })
        }
        let frame = { try XCTUnwrap(view.subviews.first { $0.accessibilityIdentifier == "card.day" }).frame }
        controller.open(ReliefCardOpening(subject: march(3)[0], source: .slab, from: nil))
        await until("open") { controller.state.phase == .open }
        let without = try frame()
        XCTAssertGreaterThan(without.height, 640)
        controller.closeNow()

        controller.uptime = { 5.35 }
        asked.count = 0
        controller.prepare(march(3)[0], liftedAt: 5)
        controller.touchBegan(at: 5.2)
        try await Task.sleep(for: .milliseconds(60))
        XCTAssertEqual(asked.count, 0, "a double tap: nothing is laid out for it")
        controller.uptime = { 6.35 }
        controller.prepare(march(3)[0], liftedAt: 6)
        XCTAssertEqual(asked.count, 0, "not in the finger's own turn")
        await until("laid out in the wait") { asked.count > 0 }
        XCTAssertTrue(view.isHidden)
        let made = controller.facesMade
        controller.open(ReliefCardOpening(subject: march(3)[0], source: .slab, from: nil))
        await until("open") { controller.state.phase == .open }
        XCTAssertEqual(controller.facesMade, made)
        XCTAssertEqual(try frame(), without)
        controller.closeNow()
    }

    /// The keys (Esc, ⌘Z) are the card's just after it began to turn, long before it lies: taken before, they kept the first card waiting.
    func testTheKeysAreTheCardsOnceItTurns() async throws {
        let (window, controller, view) = try rig()
        defer { window.isHidden = true }
        controller.open(ReliefCardOpening(subject: march(3)[0], source: .slab, from: CGRect(x: 100, y: 200, width: 120, height: 60)))
        XCTAssertFalse(view.isFirstResponder)
        await until("the card has the keys") { view.isFirstResponder }
        XCTAssertTrue(controller.isTurning)
        controller.input(.escape)
        XCTAssertEqual(controller.state.phase, .closing)
        controller.closeNow()
        XCTAssertFalse(view.isFirstResponder)
        controller.open(ReliefCardOpening(subject: march(3)[0], source: .slab, from: nil))
        controller.closeNow()
        try await Task.sleep(for: .milliseconds(100))
        XCTAssertFalse(view.isFirstResponder, "closed before: nothing is taken")
    }

    // MARK: The paper's place

    func testAPlaceOfThePaperOnTheWindowAndBack() throws {
        let (window, _, _) = try rig()
        defer { window.isHidden = true }
        let scroll = PKCanvasView(frame: CGRect(x: 40, y: 100, width: 600, height: 800))
        window.addSubview(scroll)
        scroll.contentSize = CGSize(width: 2_000, height: 4_000)
        scroll.contentOffset = CGPoint(x: 100, y: 500)
        let place = try XCTUnwrap(ReliefPaperPlace.paperPoint(at: CGPoint(x: 50, y: 110), scroll: scroll))
        XCTAssertEqual(place.zoom, scroll.zoomScale)
        XCTAssertEqual(place.point.x * place.zoom, 110, accuracy: 0.01)
        XCTAssertEqual(place.point.y * place.zoom, 510, accuracy: 0.01)
        let rect = try XCTUnwrap(ReliefPaperPlace.windowRect(of: CGRect(x: 110, y: 510, width: 50, height: 20), scroll: scroll))
        XCTAssertEqual(rect, CGRect(x: 50, y: 110, width: 50, height: 20))
        XCTAssertEqual(ReliefPaperPlace.windowRect(of: CGRect(x: 0, y: 510, width: 5_000, height: 0), scroll: scroll)?.width, 600, "cut to what shows")
        XCTAssertNil(ReliefPaperPlace.windowRect(of: CGRect(x: 0, y: 3_000, width: 10, height: 10), scroll: scroll), "not on screen")
        XCTAssertNil(ReliefPaperPlace.canvas(in: window), "no paper on this window")
        XCTAssertNil(ReliefPaperPlace.paperPoint(at: CGPoint(x: 50, y: 110), in: window))
    }

    func testAPlaceOnAJoinedPageStaysInsideThatPage() {
        XCTAssertEqual(ScreenPaths.onPage(CGRect(x: 0, y: 300, width: 1_000, height: 40), origin: 2_000, width: 1_000),
                       CGRect(x: 2_050, y: 300, width: 900, height: 40))
        XCTAssertEqual(ScreenPaths.onPage(CGRect(x: 400, y: 10, width: 100, height: 40), origin: 1_000, width: 1_000),
                       CGRect(x: 1_400, y: 10, width: 100, height: 40))
    }

    func testTheItemMenusDay() {
        XCTAssertNotEqual(L.text("item.menu.dayContents"), "item.menu.dayContents")
        let extra = PaperItemMenuAction.extra(id: "dayContents", title: L.text("item.menu.dayContents"))
        XCTAssertEqual(extra.identifier, "item.menu.dayContents")
        XCTAssertNil(extra.gate, "one may look while read only")
    }
}
