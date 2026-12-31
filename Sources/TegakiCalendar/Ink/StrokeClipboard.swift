import os
import PencilKit
import UIKit

/// 1.9: does the clipboard hold strokes copied in another app? While it does, PencilKit's own menu has a 「ペースト」 that works, and its strokes
/// stay on the page; so a finger's tap brings that menu then, and only then (`PaperTapRecognizer`).
///
/// Asked is which kinds lie there, never what lies there: `UIPasteboard.types` is one of the questions Apple names as free of the notice and of
/// the question to the person (the overview of UIPasteboard). They are the kinds of the first item, which is where PencilKit looks before it
/// offers 「ペースト」. A copy of a PKCanvasView is one item of three kinds: `com.apple.pencilkit.strokes`, `kind` and a picture; `kind` alone is
/// enough for PencilKit, the other two are not.
///
/// Asked once for each finger that comes down (`PaperTapRecognizer`), because a copy in an app beside ours is not told to us
/// (`changedNotification` stays silent; measured on 27.2 and 27.3). Never on the main thread: a clipboard still on its way from another device
/// could hold the finger up. The finger waits `longestWait` at most, then the last answer counts; the new one is there for the next tap. Asked
/// ahead at the start and on the way back from another app, so that such a clipboard has its time before the first tap.
@MainActor
final class StrokeClipboard {
    static let shared = StrokeClipboard { UIPasteboard.general.types }
    /// The data of a drawing (`PKDrawing.dataRepresentation()`).
    nonisolated static let kind = PKAppleDrawingTypeIdentifier as String
    /// How long a finger may wait for the answer (s): about one frame. It takes well under 1 ms, some 3 ms right after a copy (simulators).
    nonisolated static let longestWait: TimeInterval = 0.01

    private struct State {
        var holds = false
        var asking = false
        /// This question has made a finger wait `longestWait` already: no other call waits for it again.
        var late = false
    }

    private let kinds: @Sendable () -> [String]
    private let longestWait: TimeInterval
    private let state = OSAllocatedUnfairLock(initialState: State())
    private let answered = DispatchGroup()
    private let queue = DispatchQueue(label: "StrokeClipboard", qos: .userInteractive)
    private var active: NSObjectProtocol?

    init(longestWait: TimeInterval = StrokeClipboard.longestWait, kinds: @escaping @Sendable () -> [String]) {
        self.kinds = kinds
        self.longestWait = longestWait
        active = NotificationCenter.default.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.ask() }
        }
        ask()
    }

    deinit {
        if let active { NotificationCenter.default.removeObserver(active) }
    }

    /// Are there strokes now? The last answer when this one takes longer than `longestWait`.
    func holdsStrokes() -> Bool {
        ask()
        if !state.withLock({ $0.late }), answered.wait(timeout: .now() + longestWait) == .timedOut {
            state.withLock { $0.late = $0.asking }
        }
        return state.withLock { $0.holds }
    }

    /// Asks, unless a question is on its way.
    private func ask() {
        guard state.withLock({ state in
            defer { state.asking = true }
            return !state.asking
        }) else { return }
        answered.enter()
        queue.async { [kinds, state, answered] in
            let holds = kinds().contains(Self.kind)
            state.withLock { $0 = State(holds: holds) }
            answered.leave()
        }
    }
}
