import CoreGraphics
import XCTest
@testable import TegakiCalendar

/// 1.7 (the wide erase): where a touch of the eraser went (`EraserWay`), as geometry only: which lines it came to and which it did
/// not. The ledger's use of it is in `InkLedgerWayTests`, the canvas's in `InkCanvasEraserWayTests`. The random ways are seeded.
final class EraserWayTests: XCTestCase {
    private func way(_ points: [CGPoint], reach: CGFloat) -> EraserWay {
        var way = EraserWay()
        for point in points { way.add(point, reach: reach) }
        return way
    }

    private func line(_ x: CGFloat, _ y: CGFloat, _ x2: CGFloat, _ y2: CGFloat) -> [CGPoint] {
        [CGPoint(x: x, y: y), CGPoint(x: x2, y: y2)]
    }

    /// At every zoom the app has, the eraser counts at least the marker's 7.2 lu and half as much again (what PencilKit itself takes,
    /// measured), and on the screen it stays about a finger wide (at most 60 pt). A zoom that is no zoom gives the paper's part.
    /// Fails if the reach were only on the screen (nothing left on the paper at a great zoom) or only on the paper.
    func testTheReachAtEveryZoom() {
        for zoom in [0.18, 0.27, 0.46, 0.58, 0.74, 1, 1.15, 2, 2.95, 3] as [CGFloat] {
            let reach = EraserWay.reach(zoom: zoom)
            // Lines within three quarters of it are guaranteed (the test after next).
            XCTAssertGreaterThanOrEqual(reach * 0.75, 7.2, "zoom \(zoom)")
            XCTAssertGreaterThanOrEqual(reach * zoom, 16, "zoom \(zoom)")
            XCTAssertLessThanOrEqual(reach * zoom, 60, "zoom \(zoom)")
        }
        for zoom in [0, -1, .nan, .infinity] as [CGFloat] { XCTAssertEqual(EraserWay.reach(zoom: zoom), EraserWay.paperReach) }
    }

    /// One straight pass: a line it crosses, one beside it within the reach, one that ends within it and one whose edge (half its
    /// width) comes within it are reached; one farther away on every side is not.
    func testOneStraightPass() {
        let pass = way(line(100, 500, 700, 500), reach: 40)
        XCTAssertTrue(pass.passes(line(300, 300, 320, 700), half: 0), "crossed")
        XCTAssertTrue(pass.passes(line(300, 528, 500, 528), half: 0), "beside it")
        XCTAssertTrue(pass.passes(line(300, 600, 300, 525), half: 0), "its end")
        XCTAssertTrue(pass.passes(line(725, 480, 725, 520), half: 0), "past the lift")
        XCTAssertFalse(pass.passes(line(300, 570, 500, 570), half: 0), "below")
        XCTAssertFalse(pass.passes(line(300, 430, 500, 430), half: 0), "above")
        XCTAssertFalse(pass.passes(line(770, 480, 770, 520), half: 0), "past the lift, too far")
        XCTAssertFalse(pass.passes(line(30, 480, 30, 520), half: 0), "before the touch")
        XCTAssertTrue(pass.passes(line(300, 570, 500, 570), half: 45), "a wide line's edge")
    }

    /// A straight way beside the touch's own: what lies on it is reached, the touch's own way goes on from its own last point (not
    /// from the end of the other), and a place that is none adds nothing.
    /// Fails if the join were left out, or if it moved the touch.
    func testAStraightWayBesideTheTouchsOwn() {
        var round = way([CGPoint(x: 100, y: 500), CGPoint(x: 100, y: 100), CGPoint(x: 700, y: 100), CGPoint(x: 700, y: 500)], reach: 40)
        let middle = line(380, 500, 420, 500)
        XCTAssertFalse(round.passes(middle, half: 0))
        round.join(CGPoint(x: 100, y: 500), CGPoint(x: 700, y: 500), reach: 40)
        XCTAssertTrue(round.passes(middle, half: 0), "on the straight way")
        XCTAssertFalse(round.passes(line(380, 300, 420, 300), half: 0), "inside, on neither")
        round.join(CGPoint(x: 100, y: 900), CGPoint(x: 300, y: 900), reach: 40)
        round.add(CGPoint(x: 1100, y: 500), reach: 40)
        XCTAssertTrue(round.passes(line(880, 500, 920, 500), half: 0), "on from the touch's own last point")
        XCTAssertFalse(round.passes(line(690, 700, 710, 700), half: 0), "not from the end of the join")
        let cells = round.cellCount
        for bad in [CGPoint(x: CGFloat.nan, y: 0), CGPoint(x: CGFloat.infinity, y: 0), CGPoint(x: 200_000, y: 0)] {
            round.join(bad, CGPoint(x: 1, y: 1), reach: 40)
            round.join(CGPoint(x: 1, y: 1), bad, reach: 40)
        }
        for reach in [0, -1, .nan, .infinity] as [CGFloat] { round.join(.zero, CGPoint(x: 9, y: 9), reach: reach) }
        XCTAssertEqual(round.cellCount, cells)
    }

    /// Seeded random ways of up to 40 points at the app's reaches, drawn with every point of a slow hand (so the thinning is at
    /// work), and random lines: whatever comes within three quarters of the reach of where the touch really went is reached, and
    /// nothing farther than 1.4 times the reach is.
    /// Fails if points were thinned too far, if a cell were asked at a wrong size, or if a fast jump left a gap.
    func testNothingNearIsMissedAndNothingFarIsTaken() {
        var random = Seeded(state: 0x1_7E2A5E)
        var near = 0, far = 0
        for round in 0..<60 {
            let reach = [17.4, 25.9, 39.6, 47.6, 71.3, 100.9][round % 6] as CGFloat
            var corners = [CGPoint(x: random.next(200, 1800), y: random.next(200, 1800))]
            for _ in 0..<(round % 40) {
                let last = corners[corners.count - 1]
                corners.append(CGPoint(x: last.x + random.next(-300, 300), y: last.y + random.next(-300, 300)))
            }
            // Every third way comes in small steps, the others in jumps.
            var samples = [corners[0]]
            for (p, q) in zip(corners, corners.dropFirst()) {
                let steps = round % 3 == 0 ? 60 : 1
                for i in 1...steps { samples.append(CGPoint(x: p.x + (q.x - p.x) * CGFloat(i) / CGFloat(steps), y: p.y + (q.y - p.y) * CGFloat(i) / CGFloat(steps))) }
            }
            let way = way(samples, reach: reach)
            for _ in 0..<120 {
                let about = samples[Int(random.next(0, CGFloat(samples.count) - 0.001))]
                let from = CGPoint(x: about.x + random.next(-4, 4) * reach, y: about.y + random.next(-4, 4) * reach)
                var points = [from]
                for _ in 0..<4 { points.append(CGPoint(x: points[points.count - 1].x + random.next(-2, 2) * reach, y: points[points.count - 1].y + random.next(-2, 2) * reach)) }
                let distance = Self.distance(points, samples)
                if distance <= reach * 0.75 {
                    near += 1
                    XCTAssertTrue(way.passes(points, half: 0), "round \(round): \(distance) of \(reach)")
                } else if distance > reach * 1.4 {
                    far += 1
                    XCTAssertFalse(way.passes(points, half: 0), "round \(round): \(distance) of \(reach)")
                }
            }
        }
        XCTAssertGreaterThan(near, 1000)
        XCTAssertGreaterThan(far, 1000)
    }

    /// A long line round the swept place (a frame drawn about a word) was not reached, though its box holds the whole way.
    /// Fails if the line's box were asked instead of its path.
    func testALineRoundTheWayWasNotReached() {
        let pass = way([CGPoint(x: 480, y: 500), CGPoint(x: 560, y: 500), CGPoint(x: 480, y: 510)], reach: 30)
        let frame = [CGPoint(x: 300, y: 300), CGPoint(x: 800, y: 300), CGPoint(x: 800, y: 700), CGPoint(x: 300, y: 700), CGPoint(x: 300, y: 300)]
        XCTAssertFalse(pass.passes(frame, half: 1.75))
        XCTAssertTrue(pass.passes(frame + [CGPoint(x: 520, y: 505)], half: 1.75), "the same line with its end on the way")
    }

    /// A touch that did not move is a dot; a line that is a dot is asked as one; a way or a line of no points reaches nothing.
    func testDots() {
        let dot = way([CGPoint(x: 400, y: 400)], reach: 20)
        XCTAssertFalse(dot.isEmpty)
        XCTAssertTrue(dot.passes([CGPoint(x: 412, y: 400)], half: 0))
        XCTAssertFalse(dot.passes([CGPoint(x: 430, y: 400)], half: 0))
        XCTAssertFalse(dot.passes([], half: 5))
        XCTAssertTrue(EraserWay().isEmpty)
        XCTAssertFalse(EraserWay().passes([CGPoint(x: 0, y: 0)], half: 100))
    }

    /// Going to and fro over one place a hundred times keeps no more than going twice: what is kept follows the paper that was
    /// swept, not how long it took. A resting finger keeps one dot.
    func testGoingOverAPlaceAgainKeepsNoMore() {
        let once = [CGPoint(x: 100, y: 100), CGPoint(x: 600, y: 120), CGPoint(x: 100, y: 140)]
        let twice = way(once + once, reach: 40)
        let hundred = way((0..<100).flatMap { _ in once }, reach: 40)
        XCTAssertEqual(hundred.cellCount, twice.cellCount)
        XCTAssertEqual(way(Array(repeating: CGPoint(x: 5, y: 5), count: 1000), reach: 40).cellCount, way([CGPoint(x: 5, y: 5)], reach: 40).cellCount)
        // A whole iPad page swept edge to edge at the smallest zoom's reach: 1,400 x 3,000 lu.
        let page = way((0..<100).flatMap { i in [CGPoint(x: 0, y: CGFloat(i) * 30), CGPoint(x: 1400, y: CGFloat(i) * 30 + 15)] }, reach: 40)
        XCTAssertLessThan(page.cellCount, 80_000)
    }

    /// The paper zoomed under the touch: both parts of the way count, each with the reach of its own zoom.
    func testTheReachMayChangeOnTheWay() {
        var way = EraserWay()
        way.add(CGPoint(x: 100, y: 100), reach: 80)
        way.add(CGPoint(x: 400, y: 100), reach: 80)
        way.add(CGPoint(x: 420, y: 100), reach: 20)
        way.add(CGPoint(x: 900, y: 100), reach: 20)
        XCTAssertTrue(way.passes(line(200, 155, 250, 155), half: 0), "the first part, 55 lu away")
        XCTAssertFalse(way.passes(line(700, 155, 750, 155), half: 0), "the second part, 55 lu away")
        XCTAssertTrue(way.passes(line(700, 112, 750, 112), half: 0))
    }

    /// Values that are no numbers, or lie off any paper, add nothing, reach nothing and cost nothing.
    func testValuesThatAreNoPlaces() {
        let bad = way([CGPoint(x: CGFloat.nan, y: 0), CGPoint(x: 0, y: CGFloat.infinity), CGPoint(x: 1e12, y: 0)], reach: 40)
        XCTAssertTrue(bad.isEmpty)
        var none = EraserWay()
        for reach in [0, -5, .nan, .infinity, 1e9] as [CGFloat] { none.add(CGPoint(x: 10, y: 10), reach: reach) }
        XCTAssertTrue(none.isEmpty)
        let pass = way(line(100, 500, 700, 500), reach: 40)
        XCTAssertFalse(pass.passes([CGPoint(x: CGFloat.nan, y: 500), CGPoint(x: 1e12, y: 500)], half: .nan))
        XCTAssertTrue(pass.passes([CGPoint(x: CGFloat.nan, y: 500), CGPoint(x: 290, y: 500), CGPoint(x: 300, y: 500)], half: .infinity))
    }

    // MARK: The exact distance, by hand

    /// The distance between two polylines: 0 where they cross, else the least from an end of a segment to the other's segment.
    private static func distance(_ a: [CGPoint], _ b: [CGPoint]) -> CGFloat {
        func segment(_ p: CGPoint, _ q: CGPoint, _ r: CGPoint) -> CGFloat {
            let dx = r.x - q.x, dy = r.y - q.y, length = dx * dx + dy * dy
            let t = length == 0 ? 0 : max(0, min(1, ((p.x - q.x) * dx + (p.y - q.y) * dy) / length))
            return hypot(p.x - q.x - t * dx, p.y - q.y - t * dy)
        }
        func side(_ p: CGPoint, _ q: CGPoint, _ r: CGPoint) -> CGFloat { (q.x - p.x) * (r.y - p.y) - (q.y - p.y) * (r.x - p.x) }
        var best = CGFloat.infinity
        for i in 0..<max(1, a.count - 1) {
            let p = a[i], q = a[min(i + 1, a.count - 1)]
            for j in 0..<max(1, b.count - 1) {
                let r = b[j], s = b[min(j + 1, b.count - 1)]
                if side(p, q, r) * side(p, q, s) < 0, side(r, s, p) * side(r, s, q) < 0 { return 0 }
                best = min(best, segment(p, r, s), segment(q, r, s), segment(r, p, q), segment(s, p, q))
            }
        }
        return best
    }
}

/// SplitMix64, so that every run asks the same ways.
private struct Seeded {
    var state: UInt64

    mutating func next(_ from: CGFloat, _ to: CGFloat) -> CGFloat {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        z ^= z >> 31
        return from + (to - from) * CGFloat(z >> 11) / CGFloat(UInt64(1) << 53)
    }
}
