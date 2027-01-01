import InkModel
import Layout
import PencilKit
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md 0r-132; RF-138): right after the Apple Pencil lifted, a finger that comes down on a photo, a PDF or a label and
// stays is taken: its press comes once `EventPress.palmHold` is over, if an item still lies under it. Over an event and an empty slot such a
// finger is refused as before (a writing hand's palm must not move an event), and so are a palm's size, another touch and a Pencil on the paper
// over a photo too. The canvas, its coordinator, the recogniser and the items' controller are the app's; the touches stand in for UIKit's.

@MainActor
final class ItemPressAfterPencilTests: XCTestCase {
    private final class Touch: UITouch {
        let kind: UITouch.TouchType, radius: CGFloat
        var point: CGPoint
        weak var space: UIView?

        init(_ kind: UITouch.TouchType = .direct, radius: CGFloat = 20, at point: CGPoint, in space: UIView) {
            self.kind = kind
            self.radius = radius
            self.point = point
            self.space = space
            super.init()
        }

        override var type: UITouch.TouchType { kind }
        override var majorRadius: CGFloat { radius }
        override var phase: UITouch.Phase { .began }
        override var view: UIView? { space }
        override var window: UIWindow? { space?.window }
        override func location(in view: UIView?) -> CGPoint { space?.convert(point, to: view) ?? point }
        override func preciseLocation(in view: UIView?) -> CGPoint { location(in: view) }
    }

    private final class Event: UIEvent {
        var touches: Set<UITouch> = []
        override var allTouches: Set<UITouch>? { touches }
        override func coalescedTouches(for touch: UITouch) -> [UITouch]? { nil }
    }

    private final class Log {
        var now = Date(timeIntervalSince1970: 1_790_000_000)
        /// Not nil: the canvas's clock is the device's, that much earlier (the test that waits for UIKit).
        var behind: TimeInterval?
        var clock: Date { behind.map { Date().addingTimeInterval(-$0) } ?? now }
        var gestures: [EventGesture] = []
        /// Why the press refused a touch as it came down.
        var refused: [EventPress.Refusal] = []
        var began: [EventHit?] {
            gestures.compactMap { gesture -> EventHit?? in
                if case .pressBegan(let hit, _, _, _) = gesture { return .some(hit) }
                return nil
            }
        }
    }

    /// One day with a photo, and an event's box lying over a part of the photo and beside it.
    @MainActor
    private struct Rig {
        let log: Log
        let items: ItemDragRig
        let coordinator: InkCanvasView.Coordinator
        let container: InkCanvasContainerView
        var press: EventPressRecognizer { coordinator.eventPressRecognizer }
        var canvas: PKCanvasView { container.canvasView }

        /// A finger comes down at a paper point (`others`: what else touches).
        @discardableResult
        func down(_ paper: CGPoint, radius: CGFloat = 20, others: [Touch] = []) -> (touch: Touch, event: Event) {
            let zoom = canvas.zoomScale
            let finger = Touch(radius: radius, at: CGPoint(x: paper.x * zoom, y: paper.y * zoom), in: canvas), event = Event()
            event.touches = Set(others + [finger])
            coordinator.touchObserved(.down(.direct))
            press.touchesBegan([finger], with: event)
            return (finger, event)
        }

        /// The Pencil writes and lifts; `ago` seconds go by.
        func pencil(liftedAgo ago: TimeInterval) {
            coordinator.touchObserved(.down(.pencil))
            coordinator.touchObserved(.up(.pencil))
            log.now += ago
        }
    }

    private let photo = CGRect(x: 100, y: 200, width: 200, height: 150)
    private let onPhoto = CGPoint(x: 150, y: 240), onEvent = CGPoint(x: 280, y: 330), onPaper = CGPoint(x: 600, y: 600)
    private var kept: [Any] = []

    override func tearDown() async throws {
        for case let rig as Rig in kept { rig.coordinator.detach() }
        kept = []
    }

    private func makeRig(duration: TimeInterval = 0.5) -> Rig {
        let layout = ItemHitTests.dayLayout(14), log = Log(), sleeper = TestSleeper()
        let item = PaperItem(id: ItemHitTests.id(1), kind: .photo, cell: "grid", rect: photo, t: 1_790_000_000_000, dev: "tests", day: "2028-02-14",
                             img: String(repeating: "ab", count: 32), iw: 400, ih: 300, ib: 1_000)
        let page = PaperItemEdit.add(item.jsonValue, id: item.id, to: InkPage(pageId: layout.pageId), now: item.t)
        let items = ItemDragRig(layout: layout, pages: [page])
        let placed = items.controller.placements()[0].rect
        let box = EventHit(eventId: "meeting", paperRect: CGRect(x: placed.minX + 160, y: placed.minY + 110, width: 300, height: 80), kind: .timedBox)
        let paper = PaperContent.day(DayPaperContent(layout: layout))
        let view = InkCanvasView(
            layout: layout, paper: paper, tool: .ink(InkPresets.defaultPen), allowFinger: false, page: .constant(page), initialScrollY: 0,
            onTap: { _, _ in }, onInkBoundsChanged: {}, undoTrigger: 0, redoTrigger: 0, initialSelectionIds: [], doubleTapEnabled: false,
            readOnly: false, span: nil, sleep: { await sleeper.sleep($0) }, clock: { log.clock }, onSpanStop: { _ in },
            eventAt: PaperItemRouting.eventAt(base: { point, _ in box.paperRect.contains(point) ? box : nil }, items: items.controller),
            eventPressMode: .on(duration: duration, edgeInsets: .zero), onEventGesture: { log.gestures.append($0) }, eventSelection: nil,
            holdForEvent: false, eventSpoken: [], makeEventElements: { _, _, _ in [] })
        let coordinator = InkCanvasView.Coordinator(parent: view), container = InkCanvasContainerView(paperView: PaperView(content: paper))
        coordinator.attach(container)
        container.frame = CGRect(x: 0, y: 0, width: 1376, height: 773)
        container.layoutSubviews()
        coordinator.eventPressRecognizer.onRefused = { log.refused.append($0) }
        let rig = Rig(log: log, items: items, coordinator: coordinator, container: container)
        kept += [rig, sleeper]
        XCTAssertEqual(placed.origin, photo.origin, "the photo lies where these points are")
        return rig
    }

    /// The press's marks of the record while `body` runs.
    private func marks(_ body: () -> Void) -> [String] {
        InkTrace.note("Z-sentinel")
        body()
        let lines = InkTrace.entries.map { String($0.split(separator: "@")[0]) }
        return (lines.lastIndex(of: "Z-sentinel").map { Array(lines[($0 + 1)...]) } ?? lines).filter { $0.hasPrefix("EP") }
    }

    /// The pure rule: until 0.05 s past the 1.5 s, never less than the press's own time; nothing where the palm rule refuses for another reason.
    func testTheWaitOverAnItem() throws {
        let now = Date(timeIntervalSince1970: 1_790_000_000)
        func hold(_ ago: TimeInterval?, own: TimeInterval = 0.5, radius: CGFloat = 20, pencils: Int = 0, others: Int = 0) -> TimeInterval? {
            EventPress.itemHold(duration: own, touchRadius: radius, pencilsDown: pencils, otherTouches: others,
                                lastPencilUp: ago.map { now.addingTimeInterval(-$0) }, now: now)
        }
        for (ago, own, expected) in [(0.0, 0.5, 1.55), (0.2, 0.5, 1.35), (0.7, 0.5, 0.85), (1.1, 0.5, 0.5), (1.49, 0.5, 0.5),
                                     (0.7, 0.7, 0.85), (1.0, 0.7, 0.7), (1.49, 0.7, 0.7)] {
            XCTAssertEqual(try XCTUnwrap(hold(ago, own: own), "\(ago) \(own)"), expected, accuracy: 0.001, "\(ago) \(own)")
            // The second asking then comes past the 1.5 s.
            XCTAssertNil(EventPress.refusal(touchRadius: 20, pencilsDown: 0, otherTouches: 0, lastPencilUp: now.addingTimeInterval(-ago),
                                            now: now.addingTimeInterval(expected)), "\(ago) \(own)")
        }
        for (what, none) in [("1.5 s", hold(1.5)), ("2 s", hold(2)), ("no lift", hold(nil)), ("the clock set back", hold(-1)), ("a palm", hold(1, radius: 120)),
                             ("no size", hold(1, radius: .nan)), ("another touch", hold(1, others: 1)), ("a Pencil down", hold(1, pencils: 1))] {
            XCTAssertNil(none, what)
        }
        XCTAssertNotNil(hold(1, radius: 68), "the largest finger")
    }

    /// 1 s after the Pencil lifted: a finger on the photo is taken and the record says that it waits; on the event over the photo, on the
    /// event beside it and on the empty paper it is refused, and the press's time stays.
    func testTheFingerIsTakenOnThePhotoOnly() {
        let taken = makeRig()
        taken.pencil(liftedAgo: 1)
        var finger: (touch: Touch, event: Event)?
        XCTAssertEqual(marks { finger = taken.down(onPhoto) }, ["EPw20.0h"])
        XCTAssertNotNil(finger)
        XCTAssertTrue(taken.press.pressTouch === finger?.touch)
        XCTAssertEqual(taken.log.refused, [])
        XCTAssertEqual(taken.press.minimumPressDuration, 0.55, accuracy: 0.001)
        for (place, what) in [(onEvent, "the event over the photo"), (CGPoint(x: 500, y: 330), "the event"), (onPaper, "an empty slot")] {
            let rig = makeRig()
            rig.pencil(liftedAgo: 1)
            var refused: (touch: Touch, event: Event)?
            XCTAssertEqual(marks { refused = rig.down(place) }, [], what)
            XCTAssertNil(rig.press.pressTouch, what)
            XCTAssertEqual(rig.log.refused, [.pencilRecent], what)
            XCTAssertEqual(rig.press.minimumPressDuration, 0.5, what)
            withExtendedLifetime(refused) {}
        }
        withExtendedLifetime(finger) {}
    }

    /// Over the photo too: a palm's size, another touch and a Pencil on the paper refuse the finger at once, as before.
    func testAPalmStaysAPalmOnThePhoto() {
        let palm = makeRig()
        palm.pencil(liftedAgo: 1)
        palm.down(onPhoto, radius: 120)
        XCTAssertNil(palm.press.pressTouch, "120 pt")
        let crowd = makeRig()
        crowd.pencil(liftedAgo: 1)
        crowd.down(onPhoto, others: [Touch(at: .zero, in: crowd.canvas)])
        XCTAssertNil(crowd.press.pressTouch, "another touch")
        let writing = makeRig()
        writing.pencil(liftedAgo: 1)
        writing.coordinator.touchObserved(.down(.pencil))
        writing.down(onPhoto)
        XCTAssertNil(writing.press.pressTouch, "a Pencil on the paper")
        XCTAssertEqual([palm, crowd, writing].map(\.log.refused), [[.pencilRecent], [.pencilRecent], [.pencilDown]])
        XCTAssertEqual([palm, crowd, writing].map(\.press.minimumPressDuration), [0.5, 0.5, 0.5])
        // After the 1.5 s the photo takes a finger as before: 0.5 s, no wait.
        let late = makeRig()
        late.pencil(liftedAgo: 1.6)
        let finger = late.down(onPhoto)
        XCTAssertTrue(late.press.pressTouch === finger.touch)
        XCTAssertEqual(late.press.minimumPressDuration, 0.5)
    }

    /// The second asking stays: before the 1.5 s are over it refuses, after them it admits; a Pencil that touched while the finger waited, or
    /// a second finger now, keeps the press from beginning.
    func testTheSecondAskingAfterTheWait() {
        func asked(after wait: TimeInterval, _ meanwhile: (Rig) -> Void = { _ in }) -> Bool {
            let rig = makeRig()
            rig.pencil(liftedAgo: 1)
            let finger = rig.down(onPhoto)
            meanwhile(rig)
            rig.log.now += wait
            return withExtendedLifetime(finger) { rig.coordinator.gestureRecognizerShouldBegin(rig.press) }
        }
        XCTAssertFalse(asked(after: 0.45), "1.45 s after the lift")
        XCTAssertTrue(asked(after: 0.55), "1.55 s after the lift")
        XCTAssertFalse(asked(after: 5) { rig in
            rig.coordinator.touchObserved(.down(.pencil))
            rig.coordinator.touchObserved(.up(.pencil))
        }, "the Pencil wrote meanwhile")
        XCTAssertFalse(asked(after: 0.55) { $0.coordinator.touchObserved(.down(.direct)) }, "a second finger")
    }

    /// The finger may slide up to 10 pt while it waits: what lies under it when the press begins is asked again. Slid onto the event or onto the
    /// empty paper it takes nothing, as a finger that came down there; slid along the photo it takes the photo. A press that waited for
    /// nothing (no Pencil just before) takes what lies under the finger, as before.
    func testAFingerThatSlidOffThePhotoWhileItWaitedTakesNothing() {
        func asked(ago: TimeInterval, from: CGPoint, to: CGPoint) -> Bool {
            let rig = makeRig()
            rig.pencil(liftedAgo: ago)
            let finger = rig.down(from), zoom = rig.canvas.zoomScale
            XCTAssertTrue(rig.press.pressTouch === finger.touch, "\(ago) \(from)")
            finger.touch.point = CGPoint(x: to.x * zoom, y: to.y * zoom)
            rig.log.now += 1.55
            return withExtendedLifetime(finger) { rig.coordinator.gestureRecognizerShouldBegin(rig.press) }
        }
        let aboveTheEvent = CGPoint(x: 280, y: 306), onTheEvent = CGPoint(x: 280, y: 314)
        let inside = CGPoint(x: 104, y: 240), outside = CGPoint(x: 96, y: 240)
        // 1.2 s after the lift the wait is the press's own 0.5 s: the same rule.
        for ago in [0.2, 1, 1.2] {
            XCTAssertFalse(asked(ago: ago, from: aboveTheEvent, to: onTheEvent), "\(ago) s after the lift, onto the event")
            XCTAssertFalse(asked(ago: ago, from: inside, to: outside), "\(ago) s after the lift, onto the empty paper")
            XCTAssertTrue(asked(ago: ago, from: inside, to: CGPoint(x: 112, y: 240)), "\(ago) s after the lift, along the photo")
        }
        XCTAssertTrue(asked(ago: 1.6, from: aboveTheEvent, to: onTheEvent), "no wait, onto the event")
        XCTAssertTrue(asked(ago: 1.6, from: inside, to: outside), "no wait, onto the empty paper")
    }

    /// The longer wait is this finger's alone: UIKit's reset gives the press's own time back, or the time the screen set meanwhile.
    func testThePressesOwnTimeComesBack() {
        let rig = makeRig(duration: 0.7)
        rig.press.use(duration: 0.7)
        rig.pencil(liftedAgo: 0.2)
        let finger = rig.down(onPhoto)
        XCTAssertEqual(rig.press.minimumPressDuration, 1.35, accuracy: 0.001)
        rig.press.reset()
        XCTAssertEqual(rig.press.minimumPressDuration, 0.7)
        let changed = makeRig()
        changed.pencil(liftedAgo: 0.2)
        let second = changed.down(onPhoto)
        changed.press.use(duration: 0.7)
        XCTAssertEqual(changed.press.minimumPressDuration, 1.35, accuracy: 0.001, "a press keeps its own")
        changed.press.reset()
        XCTAssertEqual(changed.press.minimumPressDuration, 0.7)
        changed.press.reset()
        XCTAssertEqual(changed.press.minimumPressDuration, 0.7)
        withExtendedLifetime([finger, second]) {}
    }

    /// With UIKit's own timer, on the screen: 0.6 s after the Pencil lifted the finger comes down on the photo and stays. The press begins on
    /// the photo, once, and not before the 1.5 s are over (UIKit reads `minimumPressDuration` as the touch comes down: set later, the press
    /// would come at 0.5 s, be refused and never come again).
    func testUIKitWaitsTheLongerTime() async throws {
        let rig = makeRig()
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let window = UIWindow(windowScene: scene)
        window.addSubview(rig.container)
        window.isHidden = false
        defer { window.isHidden = true }
        rig.press.isEnabled = true
        rig.log.behind = 0.6
        rig.coordinator.touchObserved(.down(.pencil))
        rig.coordinator.touchObserved(.up(.pencil))
        rig.log.behind = 0
        let lifted = Date().addingTimeInterval(-0.6), finger = rig.down(onPhoto)
        XCTAssertTrue(rig.press.pressTouch === finger.touch)
        while rig.log.began.isEmpty, Date().timeIntervalSince(lifted) < 8 { try await Task.sleep(for: .milliseconds(10)) }
        XCTAssertEqual(rig.log.began.map { $0?.kind }, [.item])
        XCTAssertGreaterThanOrEqual(Date().timeIntervalSince(lifted), EventPress.palmHold)
        withExtendedLifetime(finger) {}
    }
}
