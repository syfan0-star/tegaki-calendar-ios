import CoreGraphics
import Foundation
import InkModel

// 1.9 (§3.2): the mark a finger's press left. Where a finger writes, PencilKit makes ink of a press too, and that ink goes when the press
// opened something. Until 1.8 every small stroke of the last second near the press was taken for it, so a short stroke written beside a
// day's number went with the number's press. Now only the stroke that very touch made goes: it begins where the touch came down, when it
// did. Nothing else is looked at, not its size and not how near it is.

/// One touch, as the stroke it made is known by (pure; a table tests it).
struct TouchMark: Equatable {
    /// When it came down, and when the app was told of it (a busy one later), by the clock of the strokes (ms).
    let began: Int, told: Int
    /// Where it came down on the canvas it touched (lu); of two taps the canvas tells one place, and it may be either one's.
    let places: [CGPoint]
    /// How far it went from there (pt on the screen).
    var moved: CGFloat = 0

    /// How far a stroke's own time may lie before the touch, and after the app was told of it (ms). Of 615 strokes on iOS 27.3: 3 ms before
    /// to 10 ms after it was told.
    static let early = 30, late = 60
    /// How far from the touch the stroke may begin (pt on the screen): it begins at the very place, but for the rounding.
    static let reach: CGFloat = 2

    /// How far from this touch (lu) a stroke that began at `t` (ms) at `point` (lu) lies; nil: it is not this touch's.
    func distance(t: Int, from point: CGPoint, zoom: CGFloat) -> CGFloat? {
        guard t >= began - Self.early, t <= told + Self.late,
              let nearest = places.map({ hypot($0.x - point.x, $0.y - point.y) }).min(), nearest <= Self.reach / max(zoom, 0.0001) else { return nil }
        return nearest
    }

    /// The strokes that `marks` made, of `strokes` (their first points in lu): one for each at most, the nearest; of two in one place the newer.
    static func strokes(of marks: [TouchMark], in strokes: [(id: String, t: Int, from: CGPoint)], zoom: CGFloat) -> [String] {
        var ids: [String] = []
        for mark in marks {
            let mine = strokes.compactMap { stroke in
                ids.contains(stroke.id) ? nil : mark.distance(t: stroke.t, from: stroke.from, zoom: zoom).map { (id: stroke.id, t: stroke.t, far: $0) }
            }
            if let best = mine.min(by: { ($0.far, -$0.t, $0.id) < ($1.far, -$1.t, $1.id) }) { ids.append(best.id) }
        }
        return ids
    }

    /// The same touch seen from a page whose corner lies at `x` on the canvas.
    func onPage(at x: CGFloat) -> TouchMark {
        TouchMark(began: began, told: told, places: places.map { CGPoint(x: $0.x - x, y: $0.y) }, moved: moved)
    }
}

extension InkStroke {
    /// What a touch's mark is known by; nil without a point.
    func start(cellOrigin: CGPoint) -> (id: String, t: Int, from: CGPoint)? {
        points.first.map { (id, t, CGPoint(x: $0.x + cellOrigin.x, y: $0.y + cellOrigin.y)) }
    }
}
