import CoreGraphics

/// 1.7 (docs/R1_7_CONTRACT.md, the wide erase): where one touch of the eraser went, in paper units, for the ledger's guard against
/// removals nobody asked for (docs/M7C_CONTRACT.md §3.4 (b)). PencilKit hands over what a whole touch erased at once, so how many
/// lines go says nothing; where they are does: a line the eraser came to was erased by the person.
///
/// Pure (no UIKit): the points come from `EraserWayRecorder`, the lines from the ledger. The way is a set of small square cells
/// (their side at most a quarter of the reach), so going over one place again adds nothing and a question costs the line's own
/// length, whatever the way was. Every line that comes within three quarters of the reach of where the touch went is told as
/// reached; none farther away than 1.4 times the reach is.
struct EraserWay {
    /// The eraser's own size, which PencilKit has on the paper at every zoom and never tells (`PKEraserTool.width` reads 0, whatever
    /// `InkPresets.eraserWidth` asks for). Measured with a finger's touches in the simulator (iOS 27.2: iPad 13, iPad mini, iPhone 17)
    /// at zoom 0.27 to 2.95, the same at every zoom: it takes a line whose edge is up to 1.7 lu (the pen) or 7.0 lu (the marker)
    /// from the touch's own points. The Pencil was not measured.
    static let paperReach: CGFloat = 12
    /// Room on the screen (pt) beside that. Where PencilKit leaves the touch's own path is noted as it happens (`join`).
    static let screenRoom: CGFloat = 16

    /// How far from the eraser's point a line's edge counts as reached (lu) at `zoom`.
    static func reach(zoom: CGFloat) -> CGFloat {
        guard zoom.isFinite, zoom > 0.0001 else { return paperReach }
        return paperReach + screenRoom / zoom
    }

    /// The cells of one size (2^power lu) and their bounds.
    private struct Grid {
        var cells: Set<UInt64> = []
        var box = CGRect.null
    }

    private var grids: [Int: Grid] = [:]
    private var last: CGPoint?
    private var lastReach: CGFloat = 0

    var isEmpty: Bool { grids.isEmpty }
    /// The cells kept (the tests and the timing read it).
    var cellCount: Int { grids.values.reduce(0) { $0 + $1.cells.count } }

    /// The next point of the touch in paper units, and how far from it a line counts as reached. The way between two points is
    /// straight; the first point is a dot. A value that is no number, or off any paper, is left out.
    mutating func add(_ point: CGPoint, reach: CGFloat) {
        guard Self.isPlace(point), reach.isFinite, reach >= 1, reach < 100_000 else { return }
        let from = last ?? point
        let dx = point.x - from.x, dy = point.y - from.y
        // A hand that rests, or a slow one: nothing new until it moved an eighth of the reach.
        if last != nil, dx * dx + dy * dy < reach * reach / 64, abs(reach - lastReach) < reach / 8 { return }
        last = point
        lastReach = reach
        mark(from, point, reach)
    }

    /// A straight way from `a` to `b` beside the touch's own, which goes on from its last point: where PencilKit's eraser went from
    /// one event of the touch to the next.
    mutating func join(_ a: CGPoint, _ b: CGPoint, reach: CGFloat) {
        guard Self.isPlace(a), Self.isPlace(b), reach.isFinite, reach >= 1, reach < 100_000 else { return }
        mark(a, b, reach)
    }

    private mutating func mark(_ a: CGPoint, _ b: CGPoint, _ reach: CGFloat) {
        let power = (reach / 4).exponent // the greatest power of 2 not over a quarter of the reach
        let side = CGFloat(sign: .plus, exponent: power, significand: 1)
        // A cell is taken when its middle is this near: half its diagonal, so no point within the reach is missed, and what the
        // steps of `passes` may miss.
        let near = reach + side * 0.75
        // Taken out and put back: with a second holder every insert would copy the whole set.
        var grid = grids.removeValue(forKey: power) ?? Grid()
        grid.box = grid.box.union(CGRect(x: min(a.x, b.x), y: min(a.y, b.y), width: abs(a.x - b.x), height: abs(a.y - b.y)).insetBy(dx: -near - side, dy: -near - side))
        let vx = b.x - a.x, vy = b.y - a.y
        let length = vx * vx + vy * vy
        let top = Int(((min(a.y, b.y) - near) / side).rounded(.down)), bottom = Int(((max(a.y, b.y) + near) / side).rounded(.down))
        for row in top...bottom {
            let y = (CGFloat(row) + 0.5) * side
            // The part of the way that can reach this row, so a long slanting jump does not walk its whole box.
            var t0: CGFloat = 0, t1: CGFloat = 1
            if abs(vy) > 0.000_001 {
                let u = (y - near - a.y) / vy, w = (y + near - a.y) / vy
                t0 = max(0, min(u, w)); t1 = min(1, max(u, w))
                if t0 > t1 { continue }
            }
            let x0 = a.x + vx * t0, x1 = a.x + vx * t1
            let left = Int(((min(x0, x1) - near) / side).rounded(.down)), right = Int(((max(x0, x1) + near) / side).rounded(.down))
            for column in left...right {
                let x = (CGFloat(column) + 0.5) * side
                let t = length > 0 ? max(0, min(1, ((x - a.x) * vx + (y - a.y) * vy) / length)) : 0
                let ex = x - (a.x + t * vx), ey = y - (a.y + t * vy)
                if ex * ex + ey * ey <= near * near { grid.cells.insert(Self.key(column, row)) }
            }
        }
        grids[power] = grid
    }

    /// Whether the eraser came to the line: `points` its points in paper units in their order, `half` half its width. The line's
    /// path is asked, never its box: a long line round the way was not reached.
    func passes(_ points: [CGPoint], half: CGFloat) -> Bool {
        guard !grids.isEmpty, let first = points.first else { return false }
        let half = half.isFinite && half > 0 ? min(half, 100) : 0
        for (power, grid) in grids {
            let side = CGFloat(sign: .plus, exponent: power, significand: 1)
            let box = grid.box.insetBy(dx: -half, dy: -half)
            if Self.holds(grid, first, half, side) { return true }
            for i in 1..<max(1, points.count) {
                let p = points[i - 1], q = points[i]
                guard Self.isPlace(p), Self.isPlace(q),
                      max(p.x, q.x) >= box.minX, min(p.x, q.x) <= box.maxX, max(p.y, q.y) >= box.minY, min(p.y, q.y) <= box.maxY else { continue }
                let dx = q.x - p.x, dy = q.y - p.y
                let steps = max(1, Int(((dx * dx + dy * dy).squareRoot() / side).rounded(.up)))
                for step in 1...steps {
                    let t = CGFloat(step) / CGFloat(steps)
                    if Self.holds(grid, CGPoint(x: p.x + dx * t, y: p.y + dy * t), half, side) { return true }
                }
            }
        }
        return false
    }

    /// The point, or the line's edge beside it on one of the four sides, is on the way.
    private static func holds(_ grid: Grid, _ p: CGPoint, _ half: CGFloat, _ side: CGFloat) -> Bool {
        guard isPlace(p) else { return false }
        func on(_ x: CGFloat, _ y: CGFloat) -> Bool {
            grid.cells.contains(key(Int((x / side).rounded(.down)), Int((y / side).rounded(.down))))
        }
        if on(p.x, p.y) { return true }
        guard half > 0 else { return false }
        return on(p.x - half, p.y) || on(p.x + half, p.y) || on(p.x, p.y - half) || on(p.x, p.y + half)
    }

    private static func isPlace(_ p: CGPoint) -> Bool {
        p.x.isFinite && p.y.isFinite && abs(p.x) < 100_000 && abs(p.y) < 100_000
    }

    private static func key(_ column: Int, _ row: Int) -> UInt64 {
        UInt64(UInt32(truncatingIfNeeded: column)) << 32 | UInt64(UInt32(truncatingIfNeeded: row))
    }
}
