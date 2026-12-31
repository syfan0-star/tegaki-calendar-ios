import InkModel
import PencilKit
import QuartzCore
import UIKit

// 1.8 (docs/R1_8_CONTRACT.md, F6): a line just written that is in the drawing and saved, but not on the screen. PencilKit shows a
// stroke with a live picture while it is written and puts its tiles in that picture's place 50 to 150 ms after it told of the
// stroke. Now and then (on the simulators the first line on a month page, in 1 of 100 to 1 of 2 openings by how busy the machine is)
// the new line's tile gets no picture, for good, and no later line on it shows either; a pinch or another page brings them
// back. The app sets nothing meanwhile: it only takes the stroke. A change call that comes late makes it likely, but lines
// told of at once were lost as well, so the time of a call does not say it. What the canvas shows is looked at instead.

/// Looks after the lines just written on one canvas (the paper, the all-day band, a card's margin): once the writing pauses, each
/// is looked for in the canvas's own picture, and one that is not there twice is painted again: the drawing without it, then the
/// whole one (the same drawing again is no change to PencilKit and brought 7 of 27 back; without the line first, 27 of 27, and
/// nothing else blinks). A page that opened without a picture (none of its ink is there, now and then) stays bare after that; it
/// comes back when the empty drawing goes first. If that does not help either, the picture cannot be read: nothing is looked at any more.
/// The same happens to old lines when the joined window's drawing is set (a busy machine: a month's first column stayed bare after a card, a
/// turn and a swipe): those in view are looked for as well, `opening` later (`windowShown`).
/// The handwriting is not touched: no step of ↶, no page written, nothing under the pen or before a stroke on its way has come.
@MainActor
final class InkStays {
    /// The writing's pause before the look (s), and the one after a repaint: longer than the settle wait, and PencilKit's tiles are on
    /// the screen by then.
    static let pause: TimeInterval = 0.35
    /// Between two looks (s), and while something is on the canvas; after `quick` turns `slow`.
    static let again: TimeInterval = 0.15, slow: TimeInterval = 1
    static let quick = 20
    /// The turns one pause may wait (a finger resting on the paper, the marker's live picture: a minute); the next line starts them anew.
    static let looks = 80
    /// The lines in view of a window whose drawing was set are looked for after this (s), at most so many: a busy machine showed them up to
    /// 2 s after they were set.
    static let opening: TimeInterval = 3
    static let openingLines = 60
    /// A touch that left no stroke is not waited for after this (s): as long as 1.7 takes a wide erase PencilKit tells of late (the settle
    /// wait after the lift, then `EraserWayRecorder.lateness`). A repaint before that would put the erased lines back.
    static let flight: TimeInterval = InkCanvasView.settleDelay + EraserWayRecorder.lateness

    /// The canvas as its coordinator gives it.
    struct Host {
        var view: () -> PKCanvasView?
        var ledger: () -> InkLedger?
        /// Something is on the canvas or waits for it: nothing is looked at and nothing is set.
        var isBusy: () -> Bool
        /// The first drawing, then the second one, in one step in which nothing is compared; the ledger is bound to what the canvas
        /// holds and PencilKit's undo is emptied.
        var show: (PKDrawing, PKDrawing) -> Void
    }

    private let host: Host
    /// The new lines not looked at yet.
    private(set) var fresh: Set<String> = []
    /// Those of them that came with the window's drawing, and the ones no form brought to the picture (never looked for again).
    private var old: Set<String> = [], lost: Set<String> = []
    /// When the lines of the window's drawing are looked for (nil: they were).
    private var due: TimeInterval?
    /// The lines painted again since the canvas came (the tests).
    private(set) var repainted = 0
    /// Neither form brought a line to the picture (an iOS whose canvas cannot be read this way): no look any more until the app starts again.
    static var isBlind = false
    /// A line was seen on the picture since the app started: it can be read here.
    static var hasRead = false
    /// PencilKit's Ends whose stroke has not come.
    private var ends: [TimeInterval] = []
    private var generation = 0
    private var task: Task<Void, Never>?

    /// The tests stand in for the clock, the wait and the canvas's picture (XCTest has no window that shows one).
    var uptime: () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }
    var sleep: @MainActor (TimeInterval) async -> Void = { try? await Task.sleep(for: .seconds($0)) }
    var painted: ([PKStroke], PKCanvasView) -> [Bool?] = { InkStays.painted($0, on: $1) }
    var live: (PKCanvasView) -> Bool = { InkStays.showsLivePicture($0.layer) }
    /// The app is away: its tiles may be gone, and none can be drawn there.
    var isAway: () -> Bool = { UIApplication.shared.applicationState == .background }

    init(_ host: Host) { self.host = host }

    /// PencilKit's End: a stroke may be on its way.
    func lifted() {
        dropOldEnds()
        ends.append(uptime())
        // `InkStaysUITests`: the stroke's change call comes late, as on a busy machine (`--screenshot-ink-stall`).
        if let stall = ScreenshotMode.current?.inkStall, stall > 0 { DispatchQueue.main.async { Thread.sleep(forTimeInterval: stall) } }
    }

    private func dropOldEnds() {
        ends.removeAll { uptime() - $0 > Self.flight }
    }

    /// 1.9: a stroke whose touch lifted at `since` or later is on its way: PencilKit has not told of it.
    func isWaiting(since: TimeInterval) -> Bool {
        ends.contains { $0 >= since }
    }

    /// 1.9: the end of the settle wait: a drawing set before PencilKit told of a stroke takes that stroke along. It is still to come as long as
    /// PencilKit's live picture shows (from the End until it is told; after a touch that leaves no stroke the picture is gone within 0.2 s). A
    /// busy machine told of one a second after the lift; no longer than `PencilRecency.inkWait`.
    func strokeOnItsWay() async {
        let until = uptime() + PencilRecency.inkWait
        while uptime() < until, let view = host.view(), live(view), isWaiting(since: PencilRecency.on(view.window)?.book.writingSince ?? 0) { await sleep(0.05) }
    }

    /// The canvas told of a change and the ledger has it: `ids`, the new lines of it.
    func arrived(_ ids: [String]) {
        // The newest: what a scroll's touch left (it makes no stroke) stays the oldest.
        ends.removeLast(min(ends.count, ids.count))
        guard !ids.isEmpty, !Self.isBlind else { return }
        fresh.formUnion(ids)
        start(after: Self.pause)
    }

    /// The joined window's drawing was set (another page in the middle, a turn): the lines in view are looked for too, once PencilKit has had time.
    func windowShown() {
        guard !Self.isBlind else { return }
        due = uptime() + Self.opening
        start(after: fresh.isEmpty ? Self.opening : Self.pause)
    }

    private func start(after first: TimeInterval) {
        generation += 1
        let mine = generation
        task = Task { @MainActor [weak self] in
            var missed: Set<String> = [], forms = 0, wait = first
            for turn in 0..<Self.looks {
                guard let sleep = self?.sleep else { return }
                await sleep(wait)
                wait = turn + 1 < Self.quick ? Self.again : Self.slow
                guard let self, self.generation == mine else { return }
                guard self.mayLook else { continue }
                let missing = self.look()
                guard !missing.isEmpty else {
                    guard let due = self.due else { return }
                    wait = max(Self.again, due - self.uptime())
                    missed = []
                    forms = 0
                    continue
                }
                // PencilKit may be between its two pictures: only what is missing twice.
                guard !missed.isDisjoint(with: missing) else { missed = missing; continue }
                guard forms < 2 else {
                    // An old line may be one that cannot be seen at all: that says nothing of a canvas some line was seen on.
                    guard Self.hasRead, missing.isSubset(of: self.old) else { Self.isBlind = true; return self.stop() }
                    self.lost.formUnion(missing)
                    self.fresh = []
                    return
                }
                guard self.repaint(missing, emptyFirst: forms == 1) else { return }
                forms += 1
                missed = []
                wait = Self.pause
            }
        }
    }

    /// The canvas goes.
    func stop() {
        generation += 1
        fresh = []
        due = nil
        ends = []
    }

    /// The end of the looks (the tests).
    func done() async { await task?.value }

    private var mayLook: Bool {
        guard let view = host.view(), !host.isBusy(), !view.isDragging, !view.isDecelerating, !view.isZooming, !view.isZoomBouncing,
              !live(view), !isAway() else { return false }
        dropOldEnds()
        return ends.isEmpty
    }

    /// The lines that are in view and not on the picture; the others are done with.
    private func look() -> Set<String> {
        guard let view = host.view(), let ledger = host.ledger() else { return [] }
        if let at = due, uptime() >= at {
            due = nil
            let zoom = max(view.zoomScale, 0.0001), seen = view.bounds.applying(CGAffineTransform(scaleX: 1 / zoom, y: 1 / zoom))
            old = Set(view.drawing.strokes.lazy.filter { $0.renderBounds.intersects(seen) && Self.isPlain($0, zoom: zoom) }
                .prefix(Self.openingLines).compactMap { ledger.id(of: $0) }).subtracting(fresh).subtracting(lost)
            fresh.formUnion(old)
        }
        let lines = ledger.strokes(ids: fresh.sorted())
        let strokes = lines.compactMap { line in
            ledger.layout.cells[line.cell].map { (id: line.id, stroke: StrokeGeometry.makePKStroke(line, cellOrigin: $0.origin, avoiding: [:])) }
        }
        guard !strokes.isEmpty else { fresh = []; return fresh }
        let seen = painted(strokes.map(\.stroke), view)
        if seen.contains(true) { Self.hasRead = true }
        fresh = Set(zip(strokes, seen).filter { $0.1 == false }.map(\.0.id))
        return fresh
    }

    /// Long and wide enough on the screen to be told from nothing: a dot of the thin pen on a month seen whole has no ink to be found. A tile left bare
    /// has other lines, and is painted again whole.
    private static func isPlain(_ stroke: PKStroke, zoom: CGFloat) -> Bool {
        max(stroke.renderBounds.width, stroke.renderBounds.height) * zoom >= 8 && (stroke.path.first?.size.width ?? 0) * zoom >= 0.5
    }

    private func repaint(_ ids: Set<String>, emptyFirst: Bool) -> Bool {
        // The canvas holds a line the ledger has not heard of: it is not set over (its own change starts the looks anew).
        guard let view = host.view(), let ledger = host.ledger(), !ledger.ids(of: view.drawing.strokes).contains(nil) else { return false }
        let whole = ledger.drawing(), all = whole.strokes
        let rest = emptyFirst ? [] : zip(all, ledger.ids(of: all)).filter { !($1.map(ids.contains) ?? false) }.map(\.0)
        host.show(PKDrawing(strokes: rest), whole)
        repainted += ids.count
        InkTrace.note("Y\(ids.count)\(emptyFirst ? "e" : "")")
        return true
    }

    // MARK: The picture

    /// PencilKit's live picture (a Metal layer) is on the screen and not its tiles: a slow machine is not done with the stroke yet, and
    /// the marker's stays for a second and more. Nothing can be said of a line then.
    static func showsLivePicture(_ layer: CALayer) -> Bool {
        guard !layer.isHidden else { return false }
        return layer is CAMetalLayer || (layer.sublayers ?? []).contains(where: showsLivePicture)
    }

    /// PencilKit draws a pen point of size s 2s - 4 lu wide (`WebInkWidth`): nothing below 2, and little more than a pixel of a phone's month at 2.6, where
    /// a level or an upright line falls between the places looked at. A place that thin says nothing. The app's own pens begin at 2.67; the thin lines of
    /// the web version are drawn at 2.6.
    static let thinnest: CGFloat = 2.65

    /// Whether each stroke is on the canvas's picture (its tiles as they are, `CALayer.render`; PencilKit's live picture is not in
    /// it, `showsLivePicture`): nil when nothing of the stroke is in view, or all of it is too thin to be drawn. A place every 8 pt along the line, looked at
    /// 1 pt around: a line is not there when three places in a row (a dot: all of its places) have no ink of any colour at all.
    static func painted(_ strokes: [PKStroke], on view: PKCanvasView) -> [Bool?] {
        guard view.window != nil, view.zoomScale > 0 else { return strokes.map { _ in nil } }
        let zoom = view.zoomScale, inside = view.bounds.insetBy(dx: 4, dy: 4)
        let places = strokes.map { stroke -> [CGPoint] in
            let all = stroke.path.interpolatedPoints(by: .distance(8 / zoom)).prefix(256).compactMap { point -> CGPoint? in
                guard max(point.size.width, point.size.height) >= Self.thinnest else { return nil }
                let at = point.location.applying(stroke.transform)
                return CGPoint(x: at.x * zoom, y: at.y * zoom)
            }
            return all.filter { inside.contains($0) }
        }
        let box = places.joined().reduce(CGRect.null) { $0.union(CGRect(origin: $1, size: .zero)) }.insetBy(dx: -2, dy: -2).integral
        guard !box.isNull, box.width >= 1, box.height >= 1 else { return strokes.map { _ in nil } }
        let width = Int(box.width), height = Int(box.height)
        var alpha = [UInt8](repeating: 0, count: width * height)
        let drawn = alpha.withUnsafeMutableBytes { bytes -> Bool in
            guard let context = CGContext(data: bytes.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
                                          space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue) else { return false }
            context.translateBy(x: -box.minX, y: box.maxY)
            context.scaleBy(x: 1, y: -1)
            view.layer.render(in: context)
            return true
        }
        guard drawn else { return strokes.map { _ in nil } }
        return places.map { line in
            guard !line.isEmpty else { return nil }
            var row = 0
            for place in line {
                let x = Int(place.x - box.minX), y = Int(place.y - box.minY)
                let ink = (max(0, y - 1)...min(height - 1, y + 1)).contains { y in (max(0, x - 1)...min(width - 1, x + 1)).contains { alpha[y * width + $0] > 2 } }
                row = ink ? 0 : row + 1
                if row >= min(3, line.count) { return false }
            }
            return true
        }
    }
}
