import UIKit
import UIKit.UIGestureRecognizerSubclass

/// 1.7 (docs/R1_7_CONTRACT.md, the wide erase): records where the eraser goes on the window of joined pages (`EraserWay`), for the
/// ledger's guard. A recogniser on the canvas's container that never takes part in recognition, in the form of `InkTouchObserver`
/// (which stays as it is): `.possible` while something touches, `.failed` when the last touch lifts; it holds nothing up, prevents
/// nothing and is prevented by nothing.
///
/// Every point is put into paper units as it comes, with the canvas's offset and zoom of that moment (all coalesced points): the
/// paper may move or zoom under the touch. PencilKit's eraser takes less: it goes straight from the touch's place in one event to
/// its place in the next (measured in the simulator, iOS 27.2: 1,797 lines of 30 fast touches, all within 11 lu of that). A busy app
/// gets many points in one event (33 were seen), and then that is another way than the hand's: the lines on it are gone from the
/// canvas too, so it is recorded as well. One way per touch, from its first point with the eraser: a touch that came down with
/// another tool counts from when the tool became the eraser. Whose way it is does not matter to the ledger, which is given all
/// that are kept: those of the touches still down, and of the lifted ones until canvas and ledger are known to agree again.
@MainActor
final class EraserWayRecorder: UIGestureRecognizer {
    /// The most ways kept (many quick touches with no rest between them): the oldest goes.
    static let limit = 32
    /// How long after its settle wait (s) a lifted touch's way still stands for a change PencilKit has not told of, with the eraser in
    /// hand: the next touch may be down by then. Measured in the simulator, the change comes 1 to 65 ms after the lift.
    static let lateness: TimeInterval = 3

    /// The canvas (its content is the paper times its zoom).
    weak var canvas: UIScrollView?
    /// Whether a touch of this type erases now (the tool is the eraser, and this type writes).
    var erases: (UITouch.TouchType) -> Bool = { _ in false }
    /// Seconds that only go forward (the tests pin it).
    var uptime: () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }

    private struct Trace {
        var touch: ObjectIdentifier?
        var way = EraserWay()
        /// Where the touch was in the event before (paper units).
        var at: CGPoint?
        /// When the settle wait after its lift was over.
        var settledAt: TimeInterval?
    }

    private var traces: [Trace] = []
    private var down: [ObjectIdentifier: UITouch.TouchType] = [:]

    /// The ways the ledger may be asked with (`InkLedger.applyCanvasChange(_:allowRemovals:ways:)`).
    var ways: [EraserWay] { traces.compactMap { $0.way.isEmpty ? nil : $0.way } }

    override init(target: Any?, action: Selector?) {
        super.init(target: target, action: action)
        allowedTouchTypes = [UITouch.TouchType.pencil, .direct, .indirectPointer].map { NSNumber(value: $0.rawValue) }
        cancelsTouchesInView = false
        delaysTouchesBegan = false
        delaysTouchesEnded = false
        requiresExclusiveTouchType = false
    }

    // MARK: What the canvas tells

    /// The drawing on the canvas was made from the ledger: nothing a lifted touch erased is still to come.
    func forgetLifted() {
        traces.removeAll { $0.touch == nil }
    }

    /// The settle wait is over and what the canvas held was taken: a lifted touch has nothing more to say — except with the eraser
    /// still in hand (`eraser`), when nothing was erased or PencilKit is late (a heavy page): until a touch `lateness` later.
    func settled(eraser: Bool) {
        if eraser {
            let now = uptime()
            for i in traces.indices where traces[i].touch == nil && traces[i].settledAt == nil { traces[i].settledAt = now }
        } else {
            forgetLifted()
        }
    }

    // MARK: Touches

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesBegan(touches, with: event)
        let oldest = uptime() - Self.lateness
        traces.removeAll { $0.settledAt.map { $0 <= oldest } ?? false }
        for touch in touches where down[ObjectIdentifier(touch)] == nil {
            down[ObjectIdentifier(touch)] = touch.type
        }
        note(touches, with: event)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesMoved(touches, with: event)
        note(touches, with: event)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesEnded(touches, with: event)
        note(touches, with: event)
        lift(touches)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesCancelled(touches, with: event)
        lift(touches)
    }

    override func reset() {
        super.reset()
        down.removeAll()
        for i in traces.indices { traces[i].touch = nil }
    }

    private func note(_ touches: Set<UITouch>, with event: UIEvent) {
        guard let canvas else { return }
        let zoom = canvas.zoomScale
        guard zoom.isFinite, zoom > 0.0001 else { return }
        for touch in touches {
            let key = ObjectIdentifier(touch)
            guard let type = down[key] else { continue }
            var index = traces.firstIndex { $0.touch == key }
            // A way once begun goes on to the touch's end, whatever the tool becomes: PencilKit keeps the tool of the touch.
            guard index != nil || erases(type) else { continue }
            if index == nil {
                traces.append(Trace(touch: key))
                if traces.count > Self.limit { traces.removeFirst() }
                index = traces.count - 1
            }
            let samples = event.coalescedTouches(for: touch) ?? [touch], reach = EraserWay.reach(zoom: zoom)
            // A scroll view's own coordinates are its content's.
            func paper(_ sample: UITouch) -> CGPoint {
                let place = sample.location(in: canvas)
                return CGPoint(x: place.x / zoom, y: place.y / zoom)
            }
            for sample in samples { traces[index!].way.add(paper(sample), reach: reach) }
            let place = paper(touch)
            if samples.count > 1, let before = traces[index!].at { traces[index!].way.join(before, place, reach: reach) }
            traces[index!].at = place
        }
    }

    private func lift(_ touches: Set<UITouch>) {
        for touch in touches {
            let key = ObjectIdentifier(touch)
            down[key] = nil
            for i in traces.indices where traces[i].touch == key { traces[i].touch = nil }
        }
        if down.isEmpty, state == .possible { state = .failed }
    }

    override func canPrevent(_ preventedGestureRecognizer: UIGestureRecognizer) -> Bool { false }
    override func canBePrevented(by preventingGestureRecognizer: UIGestureRecognizer) -> Bool { false }
}
