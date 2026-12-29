import CoreGraphics
import Layout
import UIKit
import UIKit.UIGestureRecognizerSubclass

// 1.8 (docs/R1_8_CONTRACT.md §2 (the F rows), §3.1 row 11, §3.3, 0r-9, 0r-62, L288 4, L289; role F): the week's and the day's
// header date swiped up opens the day's card. One UIKit recogniser on the window, the same way on iOS 17 to 27 (no
// `UIGestureRecognizerRepresentable` way): no wait, up 22 pt with vertical ≥ horizontal (`HeaderSwipe.recognized`); before
// that a move down or sideways 10 pt (`HeaderSwipe.fails`), a lift, a cancel or a second finger fails it. It is never prevented
// and recognises with the others (the header's button holds the touch and still cannot stop it), receives only touches inside
// the header's date frames (`StickyHeaderView` tells them), takes a finger and a pointer but not the Pencil. The header button's
// tap that ends the swiped touch is swallowed once (`HeaderSwallow`: tied to the touch, not to a clock).

/// A date of the header on the screen (window pt).
struct HeaderDateFrame: Equatable {
    var day: DayKey
    var frame: CGRect
}

/// The window's recogniser (RP-5's form).
@MainActor
final class HeaderSwipeUpRecognizer: UIGestureRecognizer {
    private weak var finger: UITouch?
    private var start = CGPoint.zero
    /// Where the recognised touch began (window pt).
    private(set) var startPoint = CGPoint.zero

    override init(target: Any?, action: Selector?) {
        super.init(target: target, action: action)
        allowedTouchTypes = ([UITouch.TouchType.direct, .indirectPointer] + (MUT("RF-39.1") ? [.pencil] : [])).map { NSNumber(value: $0.rawValue) }
        cancelsTouchesInView = true
        delaysTouchesBegan = false
        delaysTouchesEnded = false
    }

    override func canBePrevented(by preventingGestureRecognizer: UIGestureRecognizer) -> Bool {
        MUT("RF-38")
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesBegan(touches, with: event)
        guard state == .possible else { return }
        guard finger == nil, touches.count == 1, let touch = touches.first else {
            state = .failed
            return
        }
        finger = touch
        start = touch.location(in: nil)
        startPoint = start
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesMoved(touches, with: event)
        guard state == .possible, let touch = finger, touches.contains(touch) else { return }
        move(to: touch.location(in: nil))
    }

    /// What a move of the finger means before it is recognised.
    enum Move: Equatable {
        case recognized, failed, possible
    }

    /// The finger from `start` to `point` (window pt): recognised (up 22 pt, vertical ≥ horizontal), failed (down or sideways
    /// 10 pt first) or still possible.
    static func move(from start: CGPoint, to point: CGPoint) -> Move {
        let translation = CGVector(dx: point.x - start.x, dy: point.y - start.y)
        if HeaderSwipe.recognized(translation: translation) { return .recognized }
        if HeaderSwipe.fails(translation: translation) { return .failed }
        return .possible
    }

    /// The finger at `point` (window pt).
    private func move(to point: CGPoint) {
        guard state == .possible else { return }
        switch Self.move(from: start, to: point) {
        case .recognized: state = .ended
        case .failed: state = .failed
        case .possible: break
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesEnded(touches, with: event)
        if state == .possible { state = .failed }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesCancelled(touches, with: event)
        if state == .possible { state = .failed }
    }

    override func reset() {
        super.reset()
        finger = nil
    }
}

/// The header's swipe on the screen's window: the recogniser, its delegate, the swallow's mark.
@MainActor
final class HeaderSwipeUp: NSObject, UIGestureRecognizerDelegate {
    let recognizer = HeaderSwipeUpRecognizer(target: nil, action: nil)
    /// The header's dates (window pt; `StickyHeaderView` tells them).
    var dateFrames: [HeaderDateFrame] = []
    /// The swipe on a date was recognised: the day and its frame (window pt; the card turns over from there).
    var onSwipe: (DayKey, CGRect) -> Void = { _, _ in }
    /// Off while the paper is covered (a card, a sheet, a question) and in the screenshots.
    var isEnabled: Bool {
        get { recognizer.isEnabled }
        set { recognizer.isEnabled = newValue }
    }
    private(set) var swallow = HeaderSwallow()
    /// How many header taps were swallowed and passed (the tests' little model counts them).
    private(set) var swallowed = 0
    private(set) var passed = 0

    override init() {
        super.init()
        recognizer.delegate = self
        recognizer.addTarget(self, action: #selector(fired(_:)))
    }

    /// On `window` (once; a move to another window moves it).
    func attach(to window: UIWindow) {
        guard recognizer.view !== window else { return }
        recognizer.view?.removeGestureRecognizer(recognizer)
        window.addGestureRecognizer(recognizer)
    }

    func detach() {
        recognizer.view?.removeGestureRecognizer(recognizer)
    }

    /// Any new touch began in the window (`PencilRecency.onTouchBegan`): the mark is cleared.
    func touchBegan() {
        swallow.touchBegan()
    }

    /// The swipe was recognised at `point` (window pt): the mark is set and the day's card is asked for.
    func recognized(at point: CGPoint) {
        swallow.recognized()
        guard let date = dateFrames.first(where: { $0.frame.contains(point) }) else { return }
        onSwipe(date.day, date.frame)
    }

    /// The header's date button was tapped: true when the tap goes on (today's day page), false when it is swallowed (the
    /// swiped touch's own tap, once).
    func dateTapPasses() -> Bool {
        if swallow.tapArrived() {
            swallowed += 1
            return false
        }
        passed += 1
        return true
    }

    @objc private func fired(_ recognizer: HeaderSwipeUpRecognizer) {
        guard recognizer.state == .ended else { return }
        recognized(at: recognizer.startPoint)
    }

    // MARK: UIGestureRecognizerDelegate

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        receives(touch.location(in: nil))
    }

    /// Only inside a date frame of the header.
    func receives(_ point: CGPoint) -> Bool {
        MUT("RF-39.2") || HeaderSwipe.receives(point: point, dateFrames: dateFrames.map(\.frame))
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                           shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        true
    }
}
