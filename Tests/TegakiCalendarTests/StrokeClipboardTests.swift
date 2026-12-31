import InkModel
import Layout
import PencilKit
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.9: a finger's tap brings PencilKit's menu only while the clipboard holds strokes copied in another app, for its 「ペースト」.
/// The clipboard here is a pasteboard of the test's own: nothing is read from the general one, and nothing is left on it.
@MainActor
final class StrokeClipboardTests: XCTestCase {
    private var board: UIPasteboard!
    private let strokes: [String: Any] = {
        let points = (0...4).map { PKStrokePoint(location: CGPoint(x: 10 * $0, y: 20), timeOffset: 0, size: CGSize(width: 4, height: 4), opacity: 1, force: 1, azimuth: 0, altitude: 1) }
        let stroke = PKStroke(ink: PKInk(.pen, color: .black), path: PKStrokePath(controlPoints: points, creationDate: Date(timeIntervalSince1970: 0)))
        return [PKAppleDrawingTypeIdentifier as String: PKDrawing(strokes: [stroke]).dataRepresentation()]
    }()
    private let text: [String: Any] = ["public.utf8-plain-text": "abc"], picture: [String: Any] = ["public.png": Data([1])]

    override func setUp() async throws { board = UIPasteboard.withUniqueName() }
    override func tearDown() async throws { UIPasteboard.remove(withName: board.name) }

    /// The app's question to the test's board, with all the time a busy machine needs.
    private func clipboard() -> StrokeClipboard {
        let board = board!
        return StrokeClipboard(longestWait: 10) { board.types }
    }

    // MARK: The question

    /// What a copy of a PKCanvasView leaves (three kinds in one item), a drawing alone, a drawing beside text; not text, not a picture, not
    /// nothing, not PencilKit's other kind alone, and not strokes behind something else: there PencilKit offers no 「ペースト」 either.
    func testStrokesAreTheFirstItemsDrawing() {
        let clipboard = clipboard(), theirs = "com.apple.pencilkit.strokes"
        XCTAssertFalse(clipboard.holdsStrokes(), "a new board")
        for (items, holds, what) in [([strokes], true, "strokes"), ([text], false, "text"),
                                     ([strokes.merging(picture) { a, _ in a }.merging([theirs: Data([1])]) { a, _ in a }], true, "a canvas's copy"),
                                     ([picture], false, "a picture"), ([strokes.merging(text) { a, _ in a }], true, "strokes and text in one"),
                                     ([[theirs: Data([1])]], false, "the other kind alone"), ([strokes, text], true, "strokes, then text"),
                                     ([text, strokes], false, "text, then strokes"), ([], false, "nothing")] as [([[String: Any]], Bool, String)] {
            board.items = items
            XCTAssertEqual(clipboard.holdsStrokes(), holds, what)
        }
    }

    /// Never on the main thread; once ahead at the start, once on the way back from another app, and at every finger.
    func testWhenAndWhereItIsAsked() {
        final class Asked: @unchecked Sendable {
            private let lock = NSLock()
            private var kept: [Bool] = []
            var onMain: [Bool] { lock.withLock { kept } }
            func note() { lock.withLock { kept.append(Thread.isMainThread) } }
        }
        let asked = Asked(), clipboard = StrokeClipboard { asked.note(); return [] }
        func wait(for count: Int, _ what: String) {
            let end = Date().addingTimeInterval(5)
            while asked.onMain.count < count, Date() < end { RunLoop.main.run(until: Date().addingTimeInterval(0.01)) }
            XCTAssertEqual(asked.onMain.count, count, what)
            RunLoop.main.run(until: Date().addingTimeInterval(0.1)) // the answer is there a moment after the question; till then no other is asked
        }
        wait(for: 1, "at the start")
        NotificationCenter.default.post(name: UIApplication.didBecomeActiveNotification, object: nil)
        wait(for: 2, "back in front")
        _ = clipboard.holdsStrokes()
        wait(for: 3, "a finger")
        XCTAssertFalse(asked.onMain.contains(true), "never on the main thread")
    }

    /// A clipboard on its way from another device: the finger waits once and briefly, the last answer counts, and the new one is there later.
    func testASlowClipboardHoldsNoFingerUp() {
        let gate = DispatchSemaphore(value: 0), kind = StrokeClipboard.kind
        let clipboard = StrokeClipboard { gate.wait(); return [kind] }
        defer { for _ in 0..<50 { gate.signal() } }
        var start = Date()
        XCTAssertFalse(clipboard.holdsStrokes(), "not known yet")
        XCTAssertLessThan(Date().timeIntervalSince(start), 1, "it does not wait for the answer")
        start = Date()
        for _ in 0..<200 { XCTAssertFalse(clipboard.holdsStrokes()) }
        XCTAssertLessThan(Date().timeIntervalSince(start), 200 * StrokeClipboard.longestWait / 2, "the same question makes nobody wait twice")
        gate.signal()
        let end = Date().addingTimeInterval(5)
        while !clipboard.holdsStrokes(), Date() < end { RunLoop.main.run(until: Date().addingTimeInterval(0.01)) }
        XCTAssertTrue(clipboard.holdsStrokes(), "the answer that came")
    }

    // MARK: The tap

    /// While strokes lie there PencilKit's tap is 1.8's: it waits over an event where the finger does not write, and nowhere else. With text, a
    /// picture or nothing it waits everywhere. What is copied next changes the answer for the very next finger, with nothing told to us.
    func testTheTapLetsPencilKitsThroughWhileStrokesLieThere() async throws {
        let rig = try rig(), single = rig.single, theirs = rig.theirs
        single.clipboard = clipboard()
        /// A finger comes down: the tap before is over.
        func waits(event: Bool, finger: Bool) -> Bool {
            rig.show(event: event, finger: finger)
            single.reset()
            return single.shouldBeRequiredToFail(by: theirs)
        }
        for (items, held, what) in [([], true, "nothing"), ([strokes], false, "strokes"), ([text], true, "text"), ([strokes], false, "strokes again"),
                                    ([picture], true, "a picture")] as [([[String: Any]], Bool, String)] {
            board.items = items
            XCTAssertEqual(waits(event: false, finger: false), held, "\(what): the empty paper")
            XCTAssertEqual(waits(event: false, finger: true), held, "\(what): the empty paper, the finger writes")
            XCTAssertTrue(waits(event: true, finger: false), "\(what): over an event")
            XCTAssertEqual(waits(event: true, finger: true), held, "\(what): over an event, the finger writes")
            XCTAssertFalse(rig.double.shouldBeRequiredToFail(by: theirs), "\(what): never for the double tap")
        }
    }

    /// Read only (no subscription, no trial) there is no 「ペースト」 to bring: PencilKit's tap waits everywhere, whatever lies there.
    func testReadOnlyTheMenuNeverComes() throws {
        let rig = try rig()
        rig.single.clipboard = clipboard()
        board.items = [strokes]
        for (readOnly, event, finger, waits) in [(true, false, false, true), (true, false, true, true), (true, true, false, true), (true, true, true, true), (false, false, false, false)] {
            rig.show(event: event, finger: finger, readOnly: readOnly)
            rig.single.reset()
            XCTAssertEqual(rig.single.shouldBeRequiredToFail(by: rig.theirs), waits, "read only \(readOnly), over an event \(event), the finger writes \(finger)")
        }
    }

    /// PencilKit has four taps and UIKit asks about each: the clipboard is asked once for all of them, and again for the next finger.
    func testOneFingerAsksOnce() throws {
        final class Asked: @unchecked Sendable {
            private let lock = NSLock()
            private var kept = 0
            var count: Int { lock.withLock { kept } }
            func note() { lock.withLock { kept += 1 } }
        }
        let rig = try rig(), single = rig.single, asked = Asked(), kind = StrokeClipboard.kind
        single.clipboard = StrokeClipboard(longestWait: 10) { asked.note(); return [kind] }
        rig.show(event: false, finger: false)
        XCTAssertTrue(single.clipboard.holdsStrokes())
        for finger in 1...3 {
            let before = asked.count
            for _ in 0..<4 { XCTAssertFalse(single.shouldBeRequiredToFail(by: rig.theirs)) }
            XCTAssertEqual(asked.count, before + 1, "finger \(finger)")
            if finger == 1 { single.reset() } else { single.touchesBegan([UITouch()], with: UIEvent()) }
        }
    }

    /// The canvas's taps ask the one clipboard of the app.
    func testTheCanvasAsksTheAppsOwn() throws {
        let rig = try rig()
        XCTAssertTrue(rig.single.clipboard === StrokeClipboard.shared)
        XCTAssertTrue(rig.double.clipboard === StrokeClipboard.shared)
    }

    // MARK: The rig

    /// A day's canvas with a tap of PencilKit's kind in a view inside it.
    @MainActor
    private struct Rig {
        let coordinator: InkCanvasView.Coordinator, container: InkCanvasContainerView, view: InkCanvasView
        let single: PaperTapRecognizer, double: PaperTapRecognizer, theirs: UITapGestureRecognizer

        func show(event: Bool, finger: Bool, readOnly: Bool = false) {
            var next = view
            next.allowFinger = finger
            next.readOnly = readOnly
            next.eventAt = { _, _ in event ? EventHit(eventId: "e", paperRect: CGRect(x: 0, y: 0, width: 100, height: 100), kind: .timedBox) : nil }
            coordinator.update(from: next)
        }
    }

    private func rig() throws -> Rig {
        let day = DayKey(year: 2026, month: 10, day: 7)
        let layout = DayLayoutEngine.layout(DayLayoutInput(day: day, events: [], inkBottoms: [:], now: day.startOfDay().addingTimeInterval(10 * 3600)))
        let view = InkCanvasView(layout: layout, paper: .day(DayPaperContent(layout: layout)), tool: .ink(InkPresets.defaultPen), allowFinger: false,
                                 page: .constant(InkPage.empty(pageId: layout.pageId)), initialScrollY: 0, initialScrollX: 0, onTap: { _, _ in },
                                 onInkBoundsChanged: {}, undoTrigger: 0, redoTrigger: 0, onZoomRatioChange: { _ in })
        let coordinator = InkCanvasView.Coordinator(parent: view)
        let container = InkCanvasContainerView(paperView: PaperView(content: view.paper), canvasView: PKCanvasView())
        coordinator.attach(container)
        let inside = UIView(), theirs = UITapGestureRecognizer()
        container.canvasView.addSubview(inside)
        inside.addGestureRecognizer(theirs)
        return Rig(coordinator: coordinator, container: container, view: view, single: try XCTUnwrap(coordinator.tapRecognizer as? PaperTapRecognizer),
                   double: try XCTUnwrap(coordinator.doubleTapRecognizer as? PaperTapRecognizer), theirs: theirs)
    }
}
