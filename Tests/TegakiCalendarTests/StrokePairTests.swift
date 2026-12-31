import InkModel
import Layout
import PencilKit
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §3.2, 0r-91): two short strokes of a writing finger in a row are no double tap (「い」, 「が」, "1."): the
/// day's page does not come, and no card or sheet comes in its place. The rule (`WrittenPair`), the paper's recogniser
/// (`PaperTapRecognizer`) and the week's all-day row's (`BandTapRecognizer`). UIKit is stood in for: the touches, then its tap
/// (`recognised`). The screen's canvas with real touches was tried by hand on a simulator.
@MainActor
final class StrokePairTests: XCTestCase {
    private var windows: [UIWindow] = []
    private let pen = CanvasTool.ink(InkPresets.defaultPen), marker = CanvasTool.ink(InkPresets.defaultMarker)

    override func tearDown() async throws {
        windows.forEach { $0.isHidden = true }
        windows = []
    }

    // MARK: The rule

    /// A pair of touches, each from its own place by `moves` (pt; the farthest, then back).
    private func wrote(_ moves: [CGFloat], followsALine: [Bool] = [false, false], writes: Bool = true) -> Bool {
        var pair = WrittenPair()
        for (move, follows) in zip(moves, followsALine) {
            let start = CGPoint(x: 100, y: 100)
            pair.began(at: writes ? start : nil, followsALine: follows)
            pair.went(to: [CGPoint(x: 100, y: 100 + move), CGPoint(x: 101, y: 100)])
        }
        return pair.wrote
    }

    /// Either touch that went 6 pt or more is a stroke; a finger held still, or rolling a little, taps.
    func testAPairWroteWhenEitherTouchWentSixPoints() {
        XCTAssertEqual(WrittenPair.movement, 6)
        XCTAssertLessThan(WrittenPair.movement, PencilRecencyBook.tapSlop, "a small letter's strokes in a month's cell")
        for still in [[0, 0], [4, 4], [5.9, 5.9]] as [[CGFloat]] { XCTAssertFalse(wrote(still), "\(still)") }
        for strokes in [[6, 0], [0, 6], [7.2, 6.9], [16, 1], [4, 17], [40, 44]] as [[CGFloat]] { XCTAssertTrue(wrote(strokes), "\(strokes)") }
        XCTAssertFalse(wrote([40, 44], writes: false), "no finger writes: the pair is UIKit's double tap")
    }

    /// The two dots of 「が」 hardly move: the line before the first one tells. A line before the second alone cannot be (it would be the
    /// first touch), so only the first is asked.
    func testAPairRightAfterALineWrote() {
        XCTAssertTrue(wrote([2, 2], followsALine: [true, true]))
        XCTAssertTrue(wrote([2, 2], followsALine: [true, false]), "the first touch tells")
        XCTAssertFalse(wrote([2, 2], followsALine: [false, true]))
        XCTAssertFalse(wrote([2, 2], followsALine: [true, true], writes: false))
    }

    /// The answer stays when UIKit resets the recogniser (it may before the tap is told), and the next pair starts anew.
    func testTheAnswerStaysUntilTheNextPair() {
        var pair = WrittenPair()
        pair.began(at: .zero, followsALine: false)
        pair.went(to: [CGPoint(x: 9, y: 0)])
        pair.began(at: CGPoint(x: 20, y: 0), followsALine: false)
        XCTAssertTrue(pair.wrote, "the first stroke tells, however still the second is")
        pair.over()
        XCTAssertTrue(pair.wrote)
        pair.went(to: [CGPoint(x: 90, y: 0)])
        pair.began(at: .zero, followsALine: false)
        XCTAssertFalse(pair.wrote, "the next pair")
    }

    /// 1.9: two still touches less than 8 pt apart are a finger that taps again in one place; farther apart they are the dots of 「：」.
    func testTwoTouchesInOnePlace() {
        XCTAssertEqual(WrittenPair.apart, 8)
        func pair(_ dx: CGFloat, writes: Bool = true) -> WrittenPair {
            var pair = WrittenPair()
            for x in [100, 100 + dx] { pair.began(at: writes ? CGPoint(x: x, y: 100) : nil, followsALine: false) }
            return pair
        }
        for near in [0, 3, 7.9] as [CGFloat] { XCTAssertTrue(pair(near).isInOnePlace, "\(near)") }
        for far in [8, 12, 40] as [CGFloat] { XCTAssertFalse(pair(far).isInOnePlace, "\(far)") }
        XCTAssertFalse(pair(0, writes: false).isInOnePlace, "no finger writes")
        var next = pair(0)
        next.over()
        next.began(at: .zero, followsALine: false)
        XCTAssertFalse(next.isInOnePlace, "one touch alone")
    }

    // MARK: The touches

    /// A finger with a time and a place (window pt).
    private final class StandInTouch: UITouch {
        var place: CGPoint
        let time: TimeInterval

        init(at place: CGPoint, time: TimeInterval) {
            self.place = place
            self.time = time
            super.init()
        }

        override var type: UITouch.TouchType { .direct }
        override var timestamp: TimeInterval { time }
        override func location(in view: UIView?) -> CGPoint { view?.convert(place, from: nil) ?? place }
        override func preciseLocation(in view: UIView?) -> CGPoint { location(in: view) }
    }

    /// An event with what the finger did since the last one.
    private final class StandInEvent: UIEvent {
        var samples: [UITouch]?
        override func coalescedTouches(for touch: UITouch) -> [UITouch]? { samples }
    }

    /// One finger through `tap` at `time`: down, along `moves` (pt from there), up at the last.
    private func finger(_ tap: UIGestureRecognizer, moves: [CGFloat], time: TimeInterval, at start: CGPoint = CGPoint(x: 200, y: 200)) {
        let touch = StandInTouch(at: start, time: time), event = StandInEvent()
        tap.touchesBegan([touch], with: event)
        for move in moves {
            touch.place = CGPoint(x: start.x, y: start.y + move)
            tap.touchesMoved([touch], with: event)
        }
        tap.touchesEnded([touch], with: event)
    }

    /// Who is told of a tap.
    private final class Listener: NSObject {
        var told: [UIGestureRecognizer] = []
        @objc func tapped(_ r: UITapGestureRecognizer) { told.append(r) }
    }

    // MARK: The paper

    @MainActor
    private struct Paper {
        let coordinator: InkCanvasView.Coordinator
        let container: InkCanvasContainerView
        let window: UIWindow
        let watch: PencilRecency
    }

    private func view(_ tool: CanvasTool, finger: Bool, readOnly: Bool) -> InkCanvasView {
        let day = DayKey(year: 2026, month: 10, day: 7), now = day.startOfDay().addingTimeInterval(10 * 3600)
        let layout = WeekLayoutEngine.layout(WeekLayoutInput(focus: day, events: [], inkBottoms: [:], now: now))
        return InkCanvasView(layout: layout, paper: .week(WeekPaperContent(layout: layout)), tool: tool, allowFinger: finger,
                             page: .constant(InkPage.empty(pageId: layout.pageId)), initialScrollY: 0, onTap: { _, _ in }, onInkBoundsChanged: {},
                             undoTrigger: 0, redoTrigger: 0, doubleTapEnabled: true, readOnly: readOnly)
    }

    /// The canvas on a window with the window's watch, as the screen has them.
    private func paper(_ tool: CanvasTool, finger: Bool = true, readOnly: Bool = false) -> Paper {
        let view = view(tool, finger: finger, readOnly: readOnly)
        let container = InkCanvasContainerView(paperView: PaperView(content: view.paper))
        let coordinator = InkCanvasView.Coordinator(parent: view)
        coordinator.attach(container)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 834, height: 900))
        window.addSubview(container)
        container.frame = window.bounds
        windows.append(window)
        let watch = PencilRecency()
        watch.attach(to: window)
        return Paper(coordinator: coordinator, container: container, window: window, watch: watch)
    }

    /// The paper's double tap (`taps` 1: its single one), told to a listener of the test's.
    private func recogniser(on paper: Paper, taps: Int = 2) -> (tap: PaperTapRecognizer, listener: Listener) {
        let listener = Listener(), tap = PaperTapRecognizer(target: listener, action: #selector(Listener.tapped(_:)))
        tap.numberOfTapsRequired = taps
        tap.delegate = paper.coordinator
        paper.container.canvasView.addGestureRecognizer(tap)
        return (tap, listener)
    }

    /// UIKit takes two touches for a double tap: is the canvas told?
    private func isTold(_ paper: Paper, _ moves: [[CGFloat]], at time: TimeInterval = 100) -> Bool {
        let (tap, listener) = recogniser(on: paper)
        for (n, move) in moves.enumerated() { finger(tap, moves: move, time: time + 0.2 * TimeInterval(n)) }
        tap.recognised()
        XCTAssertTrue(listener.told.allSatisfy { $0 === tap })
        return listener.told.count == 1
    }

    /// With the pen and the marker: two strokes are not told, a finger that taps twice is.
    func testThePapersDoubleTapIsNotTwoStrokes() {
        for tool in [pen, marker] {
            let paper = paper(tool)
            XCTAssertTrue(isTold(paper, [[], []]), "a double tap")
            XCTAssertTrue(isTold(paper, [[3], [2, 4]]), "a finger that rolls")
            XCTAssertFalse(isTold(paper, [[5, 13], [4, 11]]), "「い」")
            XCTAssertFalse(isTold(paper, [[4, 7], [3, 7]]), "a small one in a month's cell")
            XCTAssertFalse(isTold(paper, [[10, 18], []]), "\"1.\"")
            XCTAssertFalse(isTold(paper, [[], [20, 40]]), "a dot, then the line of 「う」")
            XCTAssertFalse(isTold(paper, [[3], [8, 0]]), "there and back")
        }
    }

    /// 1.9: the second dot of 「：」 turned the card of the first one back (`goesOn`), and a press comes 0.2 s after it: no double tap, whoever
    /// UIKit told of that dot first, the window's watch or the canvas. Without the first dot the two are one.
    func testAPressAfterTheSecondDotIsNoDoubleTap() {
        for (isALetter, watchFirst) in [(true, true), (true, false), (false, true), (false, false)] {
            let paper = paper(pen), (tap, listener) = recogniser(on: paper), dot = CGPoint(x: 200, y: 200), press = CGPoint(x: 230, y: 204)
            func down(_ id: Int, _ place: CGPoint, _ time: TimeInterval) {
                paper.watch.receive(.began(id: id, kind: .finger, at: place, time: time))
                if id == 2, isALetter { paper.watch.strokeGoesOn() }
            }
            func up(_ id: Int, _ place: CGPoint, _ time: TimeInterval) { paper.watch.receive(.ended(id: id, kind: .finger, at: place, time: time, cancelled: false)) }
            if isALetter {
                down(1, CGPoint(x: 200, y: 191), 100)
                up(1, CGPoint(x: 200, y: 191), 100.04)
            }
            for (id, place, time) in [(2, dot, 100.5), (3, press, 100.74)] {
                if watchFirst { down(id, place, time) }
                finger(tap, moves: [], time: time, at: place)
                if !watchFirst { down(id, place, time) }
                up(id, place, time + 0.04)
            }
            tap.recognised()
            XCTAssertEqual(listener.told.count, isALetter ? 0 : 1, "the watch first: \(watchFirst)")
        }
    }

    /// The recogniser both share, with every state it was given.
    private final class Recorded: StrokePairTapRecognizer {
        var given: [UIGestureRecognizer.State] = []
        var waits = false
        override var fingerWrites: Bool { true }
        override var onlyWaits: Bool { waits }
        override var state: UIGestureRecognizer.State {
            get { super.state }
            set {
                given.append(newValue)
                super.state = newValue
            }
        }
    }

    /// Two strokes do not fail the double tap: the single tap of the first one waits for that, and would open a card or a sheet.
    func testTwoStrokesDoNotFailTheDoubleTap() {
        let tap = Recorded(target: nil, action: nil), window = UIWindow(frame: CGRect(x: 0, y: 0, width: 834, height: 900))
        windows.append(window)
        tap.numberOfTapsRequired = 2
        window.addGestureRecognizer(tap)
        finger(tap, moves: [5, 13], time: 1)
        finger(tap, moves: [4, 11], time: 1.2)
        XCTAssertTrue(tap.pair.wrote)
        XCTAssertFalse(tap.given.contains(.failed), "\(tap.given.map(\.rawValue))")
    }

    /// 1.9: where a double tap goes nowhere (the day's page, a bar) this recogniser only waits. Two strokes, and two dots apart, are taken and
    /// told to nobody; a finger that tapped twice in one place fails it as the second one lifts, so its single tap is told at once.
    func testWhereADoubleTapGoesNowhereItOnlyWaits() {
        for (moves, dx, fails) in [([0, 0], 2, true), ([3, 5], 7, true), ([0, 0], 9, false), ([7, 0], 0, false), ([0, 7], 2, false)] as [([CGFloat], CGFloat, Bool)] {
            for waits in [true, false] {
                let listener = Listener(), tap = Recorded(target: listener, action: #selector(Listener.tapped(_:)))
                tap.waits = waits
                tap.numberOfTapsRequired = 2
                let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 834, height: 900))
                windows.append(window)
                window.addGestureRecognizer(tap)
                for (n, move) in moves.enumerated() {
                    finger(tap, moves: [move], time: 1 + 0.2 * TimeInterval(n), at: CGPoint(x: 200 + dx * CGFloat(n), y: 200))
                    if n == 0 { XCTAssertFalse(tap.given.contains(.failed), "it waits for the second touch") }
                }
                XCTAssertEqual(tap.given.contains(.failed), waits && fails, "\(moves) \(dx) pt apart, waits \(waits)")
                tap.recognised()
                XCTAssertEqual(listener.told.count, waits || tap.pair.wrote ? 0 : 1, "\(moves) \(dx) pt apart, waits \(waits)")
            }
        }
        // A single tap knows nothing of it.
        let one = Recorded(target: nil, action: nil)
        one.waits = true
        finger(one, moves: [2], time: 1)
        XCTAssertFalse(one.given.contains(.failed))
    }

    /// The paper's: on the day's page alone, one page or a window of them.
    func testTheDaysPageOnlyWaits() throws {
        let day = DayKey(year: 2026, month: 10, day: 7), now = day.startOfDay().addingTimeInterval(10 * 3600)
        let page = DayLayoutEngine.layout(DayLayoutInput(day: day, events: [], inkBottoms: [:], now: now))
        let plan = SpanPlan(kind: .day, weekStart: .monday, deviceClass: .iPhone, orientation: .portrait)
        for layout in [page, SpanLayout(pages: [page], plan: plan, firstIndex: plan.index(containing: day))] as [any PageLayout] {
            let paper = paper(pen), double = try XCTUnwrap(paper.coordinator.doubleTapRecognizer as? StrokePairTapRecognizer)
            XCTAssertFalse(double.onlyWaits, "the week's double tap opens the day")
            var onDay = view(pen, finger: true, readOnly: false)
            onDay.layout = layout
            paper.coordinator.parent = onDay
            XCTAssertTrue(double.onlyWaits, layout.pageId)
            XCTAssertTrue(double.fingerWrites)
        }
    }

    /// What a fast stroke did between two events counts too, and where it lifted.
    func testAFastStrokesPlacesCount() {
        let paper = paper(pen), (tap, listener) = recogniser(on: paper)
        for (samples, lift) in [([0, 9, 0], 0), ([], 12)] as [([CGFloat], CGFloat)] {
            finger(tap, moves: [], time: 1)
            let touch = StandInTouch(at: CGPoint(x: 200, y: 200), time: 1.2), event = StandInEvent()
            tap.touchesBegan([touch], with: event)
            event.samples = samples.isEmpty ? nil : samples.map { StandInTouch(at: CGPoint(x: 200, y: 200 + $0), time: 1.2) }
            if !samples.isEmpty { tap.touchesMoved([touch], with: event) }
            touch.place.y += lift
            tap.touchesEnded([touch], with: event)
            tap.recognised()
            XCTAssertTrue(listener.told.isEmpty)
            tap.reset()
        }
        finger(tap, moves: [], time: 5)
        finger(tap, moves: [], time: 5.2)
        tap.recognised()
        XCTAssertEqual(listener.told.count, 1, "the next pair is a double tap again")
    }

    /// 「指でも書く」 off, a read-only page and the eraser (0q-153 has its own rule) are as they were: UIKit's double tap, however far
    /// within its own 45 pt the fingers went.
    func testNoFingerThatWritesNoChange() {
        for (tool, finger, readOnly) in [(pen, false, false), (pen, true, true), (.eraser, true, false), (.eraser, false, false)] as [(CanvasTool, Bool, Bool)] {
            let paper = paper(tool, finger: finger, readOnly: readOnly)
            lineEnds(paper.watch, at: 99.9)
            XCTAssertTrue(isTold(paper, [[11], [11]]), "\(tool) finger \(finger) readOnly \(readOnly)")
        }
    }

    /// The single tap is told as before, whatever its finger did (the card's rules are the screen's, `ReliefTap`).
    func testTheSingleTapIsToldAsBefore() {
        let paper = paper(pen), (tap, listener) = recogniser(on: paper, taps: 1)
        lineEnds(paper.watch, at: 99.9)
        finger(tap, moves: [20], time: 100)
        tap.recognised()
        XCTAssertEqual(listener.told.count, 1)
    }

    /// A finger's line on the paper that lifted at `time`, told to the window's watch.
    private func lineEnds(_ watch: PencilRecency, at time: TimeInterval) {
        watch.receive(.began(id: 900, kind: .finger, at: .zero, time: time - 0.2))
        watch.receive(.ended(id: 900, kind: .finger, at: CGPoint(x: 30, y: 0), time: time, cancelled: false))
    }

    /// The two dots of 「が」, right after its line: not told, whether the window's watch hears of the touch before the recogniser or
    /// after it. From 1.0 s after the line a double tap is one again.
    func testTheTwoDotsAfterALine() {
        for watchFirst in [true, false] {
            for (wait, told) in [(0.1, false), (0.99, false), (1.01, true)] {
                let paper = paper(pen), (tap, listener) = recogniser(on: paper)
                lineEnds(paper.watch, at: 100)
                for n in 0..<2 {
                    let time = 100 + wait + 0.2 * TimeInterval(n), point = CGPoint(x: 200 + 8 * CGFloat(n), y: 200)
                    let began = PencilRecencyObserver.Change.began(id: n, kind: .finger, at: point, time: time)
                    if watchFirst { paper.watch.receive(began) }
                    finger(tap, moves: [2], time: time, at: point)
                    if !watchFirst { paper.watch.receive(began) }
                    paper.watch.receive(.ended(id: n, kind: .finger, at: point, time: time + 0.05, cancelled: false))
                }
                tap.recognised()
                XCTAssertEqual(listener.told.count, told ? 1 : 0, "\(wait) s after the line, the watch first \(watchFirst)")
            }
        }
    }

    /// A double tap within 1.0 s after a line is that writing's two dots; made again it opens the day, however soon: the dots of the first one do
    /// not start the second again.
    func testADoubleTapMadeAgainAfterALineIsTold() {
        let paper = paper(pen), (tap, listener) = recogniser(on: paper)
        lineEnds(paper.watch, at: 100)
        for (n, (time, told)) in [(100.5, 0), (101.2, 1), (101.9, 2)].enumerated() {
            for k in 0..<2 {
                let down = time + 0.2 * TimeInterval(k), id = 2 * n + k, point = CGPoint(x: 200, y: 200)
                paper.watch.receive(.began(id: id, kind: .finger, at: point, time: down))
                finger(tap, moves: [2], time: down, at: point)
                paper.watch.receive(.ended(id: id, kind: .finger, at: point, time: down + 0.05, cancelled: false))
            }
            tap.recognised()
            tap.reset()
            XCTAssertEqual(listener.told.count, told, "\(time)")
        }
    }

    /// The canvas's own two taps are these recognisers, and the single one is told of a tap it takes.
    func testTheCanvasHasThem() throws {
        let paper = paper(pen)
        let double = try XCTUnwrap(paper.coordinator.doubleTapRecognizer as? StrokePairTapRecognizer)
        XCTAssertTrue(double.fingerWrites)
        finger(double, moves: [12], time: 1)
        finger(double, moves: [12], time: 1.2)
        XCTAssertTrue(double.pair.wrote)
        for (tool, finger, readOnly) in [(pen, false, false), (pen, true, true), (.eraser, true, false), (.lasso, true, false)] as [(CanvasTool, Bool, Bool)] {
            paper.coordinator.update(from: view(tool, finger: finger, readOnly: readOnly))
            XCTAssertFalse(double.fingerWrites, "\(tool) finger \(finger) readOnly \(readOnly)")
        }
    }
}
