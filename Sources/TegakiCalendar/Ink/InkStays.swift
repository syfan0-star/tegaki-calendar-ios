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
/// comes back when the empty drawing goes first. If that does not help either and no line was ever seen, the picture cannot be read: nothing is looked
/// at any more. (1.9: where some line was seen, only the one that did not come is left alone.)
/// The same happens to old lines whenever PencilKit makes its tiles (docs/R1_9_CONTRACT.md §3.12): it draws a tile into memory the system may empty
/// before the tile is on the screen, and takes its lines for drawn. Nothing but new tiles or an empty drawing brings them back, so the lines in
/// view are looked for too, `opening` after the canvas last got its drawing or its zoom or was moved (`windowShown`), all over the view; what is
/// missing and stays so for `calm` is painted again, the empty drawing first. Not sooner: PencilKit may still be at it, and its work would go.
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
    /// The lines in view are looked for so long (s) after the canvas came to rest, and what is missing once more `calm` later: a busy machine showed
    /// them up to 2 s after they were set.
    static let opening: TimeInterval = 2, calm: TimeInterval = 1
    /// How many of them: `perSquare` in each `square` (pt) of the view. A tile PencilKit leaves out is larger (256 pt, 170 on a phone).
    static let square: CGFloat = 120, perSquare = 2
    /// So often an old line is painted again without being seen (each time a longer wait after it); then it may be one that cannot be seen at all.
    static let rounds = 3
    /// A touch that left no stroke is not waited for after this (s): as long as 1.7 takes a wide erase PencilKit tells of late (the settle
    /// wait after the lift, then `EraserWayRecorder.lateness`). A repaint before that would put the erased lines back.
    static let flight: TimeInterval = InkCanvasView.settleDelay + EraserWayRecorder.lateness

    /// The canvas as its coordinator gives it.
    struct Host {
        /// The canvas in the app's log (`InkTrace`): P the paper, B the band, M a card's margin.
        var name = "P"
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
    /// When the lines in view are looked for (nil: they were).
    private var due: TimeInterval?
    /// How often a line that is still missing was painted again.
    private var tries: [String: Int] = [:]
    /// How many lines were looked for (the log).
    private var looked = 0
    /// The lines painted again since the canvas came (the tests).
    private(set) var repainted = 0
    /// Neither form brought a line to the picture, and none was ever seen (an iOS whose canvas cannot be read this way): no look any more until the
    /// app starts again.
    static var isBlind = false
    /// A line was seen on the picture since the app started: it can be read here.
    static var hasRead = false
    /// The canvases painted again before any line was seen.
    static var unread = 0
    /// PencilKit's Ends whose stroke has not come.
    private var ends: [TimeInterval] = []
    private var generation = 0
    private var isRunning = false
    private var task: Task<Void, Never>?

    /// The tests stand in for the clock, the wait and the canvas's picture (XCTest has no window that shows one).
    var uptime: () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }
    var sleep: @MainActor (TimeInterval) async -> Void = { try? await Task.sleep(for: .seconds($0)) }
    var painted: ([PKStroke], PKCanvasView) -> [Bool?] = { InkStays.painted($0, on: $1) }
    var live: (PKCanvasView) -> Bool = { InkStays.showsLivePicture($0.layer) }
    /// The app is away: its tiles may be gone, and none can be drawn there.
    var isAway: () -> Bool = { UIApplication.shared.applicationState == .background }
    /// A hand is on the glass, on this canvas or beside it.
    var isTouched: (PKCanvasView) -> Bool = { PencilRecency.on($0.window)?.book.isTouched ?? false }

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

    /// PencilKit makes its tiles now: the drawing was set, the canvas got a zoom or a size, or it moves. The lines in view are looked for too, once it
    /// has been at rest and PencilKit has had time. Said in every frame of a slide or a pinch.
    func windowShown() {
        guard !Self.isBlind else { return }
        let waits = isRunning && due != nil && fresh.isEmpty
        due = uptime() + Self.opening
        guard !waits else { return }
        // What was in view before is no concern any more.
        fresh.subtract(old)
        old = []
        start(after: fresh.isEmpty ? Self.opening : Self.pause)
    }

    private func start(after first: TimeInterval) {
        generation += 1
        let mine = generation
        isRunning = true
        looked = 0
        task = Task { @MainActor [weak self] in
            defer { if self?.generation == mine { self?.isRunning = false } }
            var missed: Set<String> = [], forms = 0, wait = first
            for turn in 0..<Self.looks {
                guard let sleep = self?.sleep else { return }
                await sleep(wait)
                wait = turn + 1 < Self.quick ? Self.again : Self.slow
                guard let self, self.generation == mine else { return }
                guard self.mayLook else {
                    missed = []
                    continue
                }
                let missing = self.look()
                guard !missing.isEmpty else {
                    guard let due = self.due else { return }
                    wait = max(Self.again, due - self.uptime())
                    missed = []
                    forms = 0
                    continue
                }
                // PencilKit may be between its two pictures: only what is missing twice. Old lines: as long as some of them come it is still at it.
                let aged = !missing.isDisjoint(with: self.old)
                guard aged ? missing == missed : !missed.isDisjoint(with: missing) else {
                    missed = missing
                    if aged { wait = Self.calm }
                    continue
                }
                if !Self.hasRead, aged ? Self.unread >= 2 : forms >= 2 {
                    Self.isBlind = true
                    InkTrace.note("YX")
                    return self.stop()
                }
                let spent = aged ? missing.filter { self.tries[$0, default: 0] >= Self.rounds } : forms >= 2 ? missing : []
                guard spent.isEmpty else {
                    // A line, old or new, may be one that cannot be seen at all: that says nothing of a canvas some line was seen on.
                    InkTrace.note("Yx\(self.host.name)\(spent.count)")
                    self.lost.formUnion(spent)
                    self.fresh.subtract(spent)
                    if self.fresh.isEmpty, self.due == nil { return }
                    continue
                }
                guard self.repaint(missing, emptyFirst: aged || forms == 1) else { return }
                forms += 1
                missed = []
                wait = aged ? Self.opening * Double(missing.compactMap { self.tries[$0] }.max() ?? 1) : Self.pause
            }
        }
    }

    /// The canvas goes.
    func stop() {
        generation += 1
        isRunning = false
        fresh = []
        due = nil
        ends = []
    }

    /// The end of the looks (the tests).
    func done() async { await task?.value }

    private var mayLook: Bool {
        guard let view = host.view(), !host.isBusy(), !view.isDragging, !view.isDecelerating, !view.isZooming, !view.isZoomBouncing,
              !live(view), !isAway() else { return false }
        // Old lines can wait for the hand to go: a look takes some ms, and the pen may be on another canvas or a finger may hold an event.
        if fresh.isSubset(of: old), isTouched(view) { return false }
        dropOldEnds()
        return ends.isEmpty
    }

    /// The lines that are in view and not on the picture; the others are done with.
    private func look() -> Set<String> {
        guard let view = host.view(), let ledger = host.ledger() else { return [] }
        if let at = due, uptime() >= at {
            due = nil
            old = linesInView(view, ledger).subtracting(fresh)
            fresh.formUnion(old)
        }
        let lines = ledger.strokes(ids: fresh.sorted())
        let strokes = lines.compactMap { line in
            ledger.layout.cells[line.cell].map { (id: line.id, stroke: StrokeGeometry.makePKStroke(line, cellOrigin: $0.origin, avoiding: [:])) }
        }
        guard !strokes.isEmpty else { fresh = []; return fresh }
        let seen = painted(strokes.map(\.stroke), view)
        if seen.contains(true) { Self.hasRead = true }
        let back = zip(strokes, seen).filter { $0.1 == true && tries.removeValue(forKey: $0.0.id) != nil }.count
        if back > 0 { InkTrace.note("Yo\(host.name)\(back)") }
        looked = max(looked, strokes.count)
        fresh = Set(zip(strokes, seen).filter { $0.1 == false }.map(\.0.id))
        return fresh
    }

    /// The lines looked for when the canvas has come to rest: `perSquare` of each square of the view, by the middle of what is in view of a line.
    private func linesInView(_ view: PKCanvasView, _ ledger: InkLedger) -> Set<String> {
        let zoom = max(view.zoomScale, 0.0001), seen = view.bounds.applying(CGAffineTransform(scaleX: 1 / zoom, y: 1 / zoom))
        var taken: [Int: Int] = [:], ids: Set<String> = []
        for stroke in view.drawing.strokes {
            let part = stroke.renderBounds.intersection(seen)
            guard !part.isNull else { continue }
            let square = Int((part.midX - seen.minX) * zoom / Self.square) * 1_000 + Int((part.midY - seen.minY) * zoom / Self.square)
            guard taken[square, default: 0] < Self.perSquare, Self.isPlain(stroke, zoom: zoom), let id = ledger.id(of: stroke), !lost.contains(id) else { continue }
            taken[square, default: 0] += 1
            ids.insert(id)
        }
        return ids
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
        for id in ids { tries[id, default: 0] += 1 }
        if !Self.hasRead { Self.unread += 1 }
        InkTrace.note("Y\(host.name)\(ids.count)/\(looked)\(emptyFirst ? "e" : "")")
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
    /// 1 pt around: a line is not there when three places in a row (a dot: all of its places) have no ink of any colour at all. A picture of one pixel
    /// a point comes first; a thin level or upright line can fall between its pixels (the thin pen on a phone's day is one of the screen's three), so what
    /// is not in it is looked for once more in the screen's own pixels.
    static func painted(_ strokes: [PKStroke], on view: PKCanvasView) -> [Bool?] {
        var seen = painted(strokes, on: view, scale: 1)
        let scale = view.traitCollection.displayScale, missed = seen.indices.filter { seen[$0] == false }
        guard scale > 1, !missed.isEmpty else { return seen }
        for (i, again) in zip(missed, painted(missed.map { strokes[$0] }, on: view, scale: scale)) { seen[i] = again }
        return seen
    }

    private static func painted(_ strokes: [PKStroke], on view: PKCanvasView, scale: CGFloat) -> [Bool?] {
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
        let width = Int(box.width * scale), height = Int(box.height * scale), reach = Int(scale)
        var alpha = [UInt8](repeating: 0, count: width * height)
        let drawn = alpha.withUnsafeMutableBytes { bytes -> Bool in
            guard let context = CGContext(data: bytes.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
                                          space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue) else { return false }
            context.translateBy(x: -box.minX * scale, y: box.maxY * scale)
            context.scaleBy(x: scale, y: -scale)
            view.layer.render(in: context)
            return true
        }
        guard drawn else { return strokes.map { _ in nil } }
        return places.map { line in
            guard !line.isEmpty else { return nil }
            var row = 0
            for place in line {
                let x = Int((place.x - box.minX) * scale), y = Int((place.y - box.minY) * scale)
                let ink = (max(0, y - reach)...min(height - 1, y + reach)).contains { y in (max(0, x - reach)...min(width - 1, x + reach)).contains { alpha[y * width + $0] > 2 } }
                row = ink ? 0 : row + 1
                if row >= min(3, line.count) { return false }
            }
            return true
        }
    }
}
