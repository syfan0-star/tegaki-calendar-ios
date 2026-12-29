import Layout
import PencilKit
import UIKit

// 1.8 (docs/R1_8_CONTRACT.md §3.4, §3.7, §3.8; role F): where a place of the paper is on the window, and the other way round. The
// frozen canvas tells the screen its x, its zoom and its width (`PaperViewport`), never its y, so this reads the canvas on the
// screen itself, as 1.7's `PaperSeen` does (a scroll view's points are its content's: the paper's lu × the zoom). Used by the
// card's face built in the double tap's wait when the canvas asked nothing at the finger's touch-down (hold then up is off), and
// by the light on the paper after 「その時刻へ」 and 「紙の上で見る」.
@MainActor
enum ReliefPaperPlace {
    /// The canvas on `window` (the largest canvas container on it that shows); nil before one is laid out.
    static func canvas(in window: UIWindow) -> PKCanvasView? {
        container(in: window)?.canvasView
    }

    private static func container(in window: UIWindow) -> InkCanvasContainerView? {
        var best: InkCanvasContainerView?
        var bestArea: CGFloat = 0
        var stack: [UIView] = [window]
        while let view = stack.popLast() {
            if let container = view as? InkCanvasContainerView {
                let area = container.bounds.width * container.bounds.height
                if !container.isHidden, area > bestArea {
                    best = container
                    bestArea = area
                }
                continue
            }
            stack.append(contentsOf: view.subviews)
        }
        return best
    }

    /// The paper's point (lu) under `point` (window pt) and the zoom, when the paper's canvas is what a finger touches there
    /// (never under the header, the band, a bar or a sheet of the same window).
    static func paperPoint(at point: CGPoint, in window: UIWindow) -> (point: CGPoint, zoom: CGFloat)? {
        guard let container = container(in: window), let hit = window.hitTest(point, with: nil), hit.isDescendant(of: container) else {
            return nil
        }
        return paperPoint(at: point, scroll: container.canvasView)
    }

    /// Does a finger at `point` (window pt) touch a canvas of the page: the paper's, or the all-day row's? Never under the header, a bar,
    /// a sheet or a card of the same window.
    static func takesInk(at point: CGPoint, in window: UIWindow) -> Bool {
        var view = window.hitTest(point, with: nil)
        while let here = view {
            if here is InkCanvasContainerView || here is BandInkContainer { return true }
            view = here.superview
        }
        return false
    }

    /// The paper's point (lu) of `scroll` under `point` (window pt); nil without a positive zoom.
    static func paperPoint(at point: CGPoint, scroll: UIScrollView) -> (point: CGPoint, zoom: CGFloat)? {
        let zoom = scroll.zoomScale
        guard zoom.isFinite, zoom > 0 else { return nil }
        let place = scroll.convert(point, from: nil)
        return (CGPoint(x: place.x / zoom, y: place.y / zoom), zoom)
    }

    /// `rect` of the paper (lu) on the window (pt), cut to what `scroll` shows; nil when none of it shows. A line (no height or
    /// no width) counts.
    static func windowRect(of rect: CGRect, scroll: UIScrollView) -> CGRect? {
        let zoom = scroll.zoomScale
        guard zoom.isFinite, zoom > 0, !rect.isNull, !rect.isInfinite else { return nil }
        let place = CGRect(x: rect.minX * zoom, y: rect.minY * zoom, width: rect.width * zoom, height: rect.height * zoom)
        let seen = scroll.bounds
        let minX = max(place.minX, seen.minX), maxX = min(place.maxX, seen.maxX)
        let minY = max(place.minY, seen.minY), maxY = min(place.maxY, seen.maxY)
        guard minX <= maxX, minY <= maxY else { return nil }
        return scroll.convert(CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY), to: nil)
    }

    /// What the paper's canvas shows of `rect` (window pt), and the sides it cuts (the header, the band and the screen's edges lie
    /// there); nil when none of it shows. Without a canvas on the window: all of it.
    static func shown(_ rect: CGRect, in window: UIWindow) -> (rect: CGRect, cut: UIRectEdge)? {
        guard let scroll = canvas(in: window) else { return (rect, []) }
        let seen = scroll.convert(scroll.bounds, to: nil).intersection(window.bounds)
        let place = rect.intersection(seen)
        guard !place.isNull, place.width > 0, place.height > 0 else { return nil }
        var cut: UIRectEdge = []
        if rect.minX < seen.minX - 0.5 { cut.insert(.left) }
        if rect.maxX > seen.maxX + 0.5 { cut.insert(.right) }
        if rect.minY < seen.minY - 0.5 { cut.insert(.top) }
        if rect.maxY > seen.maxY + 0.5 { cut.insert(.bottom) }
        return (place, cut)
    }

    /// The ones of `rects` (paper lu) that show, where they show now.
    static func places(of rects: [CGRect], corner: CGFloat, in window: UIWindow) -> [ReliefSlabPlace] {
        guard let scroll = canvas(in: window) else { return [] }
        let zoom = scroll.zoomScale
        guard zoom.isFinite, zoom > 0 else { return [] }
        let seen = scroll.convert(scroll.bounds, to: nil).intersection(window.bounds)
        return rects.compactMap { rect in
            let place = scroll.convert(CGRect(x: rect.minX * zoom, y: rect.minY * zoom, width: rect.width * zoom, height: rect.height * zoom), to: nil)
            return shown(place, in: window).map {
                ReliefSlabPlace(rect: $0.rect, corner: corner, isMiddleShown: MUT("RF-105.2") || seen.contains(CGPoint(x: place.midX, y: place.midY)))
            }
        }
    }

    /// What the paper has at `rect` (window pt), without what lies over it (a card and its curtain); nil beside the paper.
    static func picture(of rect: CGRect, in window: UIWindow) -> UIView? {
        guard let container = container(in: window) else { return nil }
        let place = container.convert(rect, from: nil)
        guard MUT("RF-108.2") || container.bounds.insetBy(dx: -1, dy: -1).contains(place) else { return nil }
        return container.resizableSnapshotView(from: place, afterScreenUpdates: false, withCapInsets: .zero)
    }

    /// The sides of `rect` (window pt, what `shown` left of a slab) on the edge of what the paper's canvas shows: the slab goes on there.
    static func cut(_ rect: CGRect, in window: UIWindow) -> UIRectEdge {
        guard let scroll = canvas(in: window) else { return [] }
        let seen = scroll.convert(scroll.bounds, to: nil).intersection(window.bounds)
        guard seen.intersects(rect) else { return [] }
        var cut: UIRectEdge = []
        if rect.minX <= seen.minX + 0.01, !MUT("RF-96.3") { cut.insert(.left) }
        if rect.maxX >= seen.maxX - 0.01 { cut.insert(.right) }
        if rect.minY <= seen.minY + 0.01 { cut.insert(.top) }
        if rect.maxY >= seen.maxY - 0.01 { cut.insert(.bottom) }
        return cut
    }

    /// The first of `rects` (paper lu) that the canvas shows whole, on the window (pt).
    static func whole(_ rects: [CGRect], in window: UIWindow) -> CGRect? {
        guard let scroll = canvas(in: window) else { return nil }
        for rect in rects {
            guard let shown = windowRect(of: rect, scroll: scroll) else { continue }
            let zoom = scroll.zoomScale
            if shown.width >= rect.width * zoom - 0.5, shown.height >= rect.height * zoom - 0.5, window.bounds.contains(shown) { return shown }
        }
        return nil
    }

    /// The one of `slabs` (paper lu) the canvas shows whole, large enough to see and nearest its middle, on the window (pt).
    static func middle(_ slabs: [(rect: CGRect, level: ReliefLevel)], in window: UIWindow, least: CGFloat = 20) -> (rect: CGRect, level: ReliefLevel)? {
        guard let scroll = canvas(in: window) else { return nil }
        let seen = scroll.convert(scroll.bounds, to: nil)
        var best: (rect: CGRect, level: ReliefLevel)?
        var bestDistance = CGFloat.infinity
        for slab in slabs {
            guard let rect = whole([slab.rect], in: window), min(rect.width, rect.height) >= least else { continue }
            let distance = hypot(rect.midX - seen.midX, rect.midY - seen.midY)
            if distance < bestDistance { (best, bestDistance) = ((rect, slab.level), distance) }
        }
        return best
    }

    /// Does the paper lie still under a finger (no scroll, no fling, no zoom)?
    static func rests(in window: UIWindow) -> Bool {
        guard let scroll = canvas(in: window) else { return false }
        return !scroll.isDragging && !scroll.isDecelerating && !scroll.isZooming && !scroll.isZoomBouncing
    }

    /// `rect` (paper lu) on the window once the paper brought it on screen and rests (the page just opened lays its canvas out
    /// first): the same place on two looks, `every` apart, at most `tries` looks; nil when it never shows.
    static func settledRect(of rect: CGRect, in window: UIWindow, tries: Int = 24, every: Duration = .milliseconds(60)) async -> CGRect? {
        var last: CGRect?
        for _ in 0..<tries {
            try? await Task.sleep(for: every)
            if Task.isCancelled { return nil }
            let now = canvas(in: window).flatMap { windowRect(of: rect, scroll: $0) }
            if let now, now == last { return now }
            last = now
        }
        return nil
    }
}

/// What shows of a slab now, on the window (pt).
struct ReliefSlabPlace: Equatable {
    var rect: CGRect
    /// How round its corners are.
    var corner: CGFloat = 0
    /// The slab's middle shows: a card that did not come out of it may go there.
    var isMiddleShown = true

    /// The same place: the same middle, and as large but for the margin a date of the heading gets with its slab.
    func isAt(_ other: ReliefSlabPlace) -> Bool {
        distance(to: CGPoint(x: other.rect.midX, y: other.rect.midY)) < 0.5
            && abs(rect.width - other.rect.width) < 5 && abs(rect.height - other.rect.height) < 5
    }

    func distance(to point: CGPoint) -> CGFloat { hypot(rect.midX - point.x, rect.midY - point.y) }
}
