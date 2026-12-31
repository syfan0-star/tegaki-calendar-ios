import PencilKit
import UIKit
import UIKit.UIGestureRecognizerSubclass

// 1.8 (docs/R1_8_CONTRACT.md §2 (the F rows), §3.5, 0r-12, 0r-64, L288 9, L289, RF-43, RF-57; role F): the card's vertical
// scroll, in UIKit (SwiftUI's scroll cannot tell the fingers apart by their count and where they began). With 「指でも書く」 on,
// one finger that began in the margin writes (the scroll's pan does not begin for it); one finger outside and two fingers
// scroll. When a second finger touches a touch group that began in the margin, every recogniser under the margin's
// `PKCanvasView` (the view tree walked; no private API, no private class name) is turned off once and on again, so the stroke
// being written is dropped and the two fingers scroll (start4, RP-10: 6/6 on 4 devices). Guard: when the walk finds no other
// recogniser of the `drawingGestureRecognizer`'s type besides the public one, nothing is turned off (today's form) and one line
// is written to `InkTrace` once. The margin itself is role M's; it registers here (`margin`).

/// The passive watch of the card's touches: where the group's first touch came down, how many are down. Never recognises,
/// prevents nothing, is prevented by nothing.
@MainActor
final class CardTouchTracker: UIGestureRecognizer {
    /// The count of touches down, the group's first point and the points of those that came down just now (in the tracker's view).
    var onTouches: (Int, CGPoint?, [CGPoint]) -> Void = { _, _, _ in }
    private(set) var first: CGPoint?
    private(set) var count = 0

    override init(target: Any?, action: Selector?) {
        super.init(target: target, action: action)
        cancelsTouchesInView = false
        delaysTouchesBegan = false
        delaysTouchesEnded = false
    }

    override func canPrevent(_ preventedGestureRecognizer: UIGestureRecognizer) -> Bool { false }
    override func canBePrevented(by preventingGestureRecognizer: UIGestureRecognizer) -> Bool { false }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesBegan(touches, with: event)
        let landed = touches.map { $0.location(in: view) }
        if first == nil { first = landed.first }
        count += touches.count
        onTouches(count, first, landed)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesEnded(touches, with: event)
        count -= touches.count
        if count <= 0 { state = .failed }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesCancelled(touches, with: event)
        count -= touches.count
        if count <= 0 { state = .failed }
    }

    override func reset() {
        super.reset()
        first = nil
        count = 0
    }
}

@MainActor
final class CardScrollView: UIScrollView {
    /// 「指でも書く」.
    var fingerWrites = false
    /// The margin's canvas (role M's `PKCanvasView`, in this scroll view's content).
    weak var margin: UIView?
    /// The margin's drawing recogniser (the public `PKCanvasView.drawingGestureRecognizer`).
    var marginDrawing: () -> UIGestureRecognizer? = { nil }
    /// The content was pulled down while it was at its top (the translation at the pull's end): the card closes past 90 pt.
    var onPulledAtTop: (CGVector) -> Void = { _ in }
    /// The guard's one line (`InkTrace`; the tests count it).
    var note: (String) -> Void = { InkTrace.note($0) }
    let tracker = CardTouchTracker(target: nil, action: nil)
    /// The touch group began in the margin.
    private(set) var startedInMargin = false
    /// The content was at its top when the pan began.
    private var pullFromTop = false
    /// The guard's line was written (once per app run, §3.5).
    static var guardNoted = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        addGestureRecognizer(tracker)
        tracker.onTouches = { [weak self] count, first, landed in self?.touches(count, first: first, landed: landed) }
        panGestureRecognizer.addTarget(self, action: #selector(panned(_:)))
        marginDrawing = { [weak self] in (self?.margin as? PKCanvasView)?.drawingGestureRecognizer }
    }

    required init?(coder: NSCoder) {
        nil
    }

    /// The tracker's count changed: the first touch tells where the group began; the second (once) runs start4. 1.9: two fingers may land at
    /// the same instant, or the second one alone in the margin: a finger there drew a line, and nothing scrolled (`landed`: what came down now).
    func touches(_ count: Int, first: CGPoint?, landed: [CGPoint] = []) {
        let new = landed.isEmpty ? first.map { [$0] } ?? [] : landed, before = count - max(1, landed.count)
        let onMargin = margin.map { margin in new.contains { margin.convert(margin.bounds, to: self).contains($0) } } ?? false
        if before == 0 { startedInMargin = onMargin }
        if before < 2, count >= 2, fingerWrites, startedInMargin || onMargin, let margin, let drawing = marginDrawing() {
            Self.start4(margin: margin, drawing: drawing, note: note)
        }
    }

    /// What start4 did.
    enum Start4: Equatable {
        /// This many recognisers were turned off and on.
        case toggled(Int)
        /// The guard: none of the drawing recogniser's type besides it was found; nothing was touched.
        case guarded
    }

    /// Every recogniser under `margin` turned off once and on again (start4), unless the guard holds.
    @discardableResult
    static func start4(margin: UIView, drawing: UIGestureRecognizer, note: (String) -> Void) -> Start4 {
        var all: [UIGestureRecognizer] = []
        func walk(_ view: UIView) {
            all.append(contentsOf: view.gestureRecognizers ?? [])
            view.subviews.forEach(walk)
        }
        walk(margin)
        let drawingType = type(of: drawing)
        let twins = all.filter { $0 !== drawing && type(of: $0) == drawingType }
        guard !twins.isEmpty else {
            if !guardNoted {
                guardNoted = true
                note("relief.card.start4 guard recognizers=\(all.count)")
            }
            return .guarded
        }
        var toggled = 0
        for recognizer in all where recognizer.isEnabled {
            recognizer.isEnabled = false
            recognizer.isEnabled = true
            toggled += 1
        }
        return .toggled(toggled)
    }

    /// One finger that began in the margin writes (「指でも書く」 on): the scroll's pan does not begin for it.
    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if gestureRecognizer === panGestureRecognizer, fingerWrites, startedInMargin, panGestureRecognizer.numberOfTouches < 2 {
            return false
        }
        return super.gestureRecognizerShouldBegin(gestureRecognizer)
    }

    /// Is the content at its top (the inset included)?
    var atTop: Bool {
        contentOffset.y <= -adjustedContentInset.top + 0.5
    }

    @objc private func panned(_ pan: UIPanGestureRecognizer) {
        switch pan.state {
        case .began:
            pullFromTop = atTop
        case .ended:
            let t = pan.translation(in: self)
            if pullFromTop, t.y > 0 { onPulledAtTop(CGVector(dx: t.x, dy: t.y)) }
            pullFromTop = false
        case .cancelled, .failed:
            pullFromTop = false
        default:
            break
        }
    }
}
