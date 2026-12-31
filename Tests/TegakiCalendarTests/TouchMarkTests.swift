import InkModel
import Layout
import PencilKit
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.9 (§3.2): of the ink near a press only the mark that very touch left goes (`TouchMark`); what a person wrote beside it stays, however small
/// and however shortly before. On the paper of every kind of page, on an item, and in the all-day row. The screen with real touches was tried
/// by hand on a simulator.
@MainActor
final class TouchMarkTests: XCTestCase {
    // MARK: The rule

    func testWhichStrokeIsATouchs() {
        let mark = TouchMark(began: 10_000, told: 10_040, places: [CGPoint(x: 100, y: 200)])
        for (t, x, zoom, far) in [(10_000, 100, 1, 0), (9_970, 101, 1, 1), (9_969, 100, 1, nil), (10_100, 102, 1, 2), (10_101, 100, 1, nil), (10_000, 102.1, 1, nil),
                                  (10_000, 104, 0.5, 4), (10_000, 101.1, 2, nil)] as [(Int, CGFloat, CGFloat, CGFloat?)] {
            XCTAssertEqual(mark.distance(t: t, from: CGPoint(x: x, y: 200), zoom: zoom), far, "\(t) \(x) \(zoom)")
        }
        // One for each touch: the nearest, of two in one place the newer; the same stroke is no two touches'.
        func at(_ id: String, _ t: Int, _ x: CGFloat) -> (id: String, t: Int, from: CGPoint) { (id, t, CGPoint(x: x, y: 200)) }
        XCTAssertEqual(TouchMark.strokes(of: [mark], in: [at("a", 10_000, 101), at("b", 10_010, 100), at("c", 10_020, 100), at("d", 10_030, 99)], zoom: 1), ["c"])
        XCTAssertEqual(TouchMark.strokes(of: [mark, mark], in: [at("a", 10_000, 100)], zoom: 1), ["a"])
        XCTAssertEqual(TouchMark.strokes(of: [], in: [at("a", 10_000, 100)], zoom: 1), [])
        XCTAssertEqual(mark.onPage(at: 60).places, [CGPoint(x: 40, y: 200)])
    }

    // MARK: The watch

    private func watch() -> PencilRecency {
        let watch = PencilRecency()
        watch.nowMs = { Int((watch.uptime() * 1_000).rounded()) }
        return watch
    }

    private func touch(_ watch: PencilRecency, _ id: Int, at place: CGPoint, by: CGFloat = 0, from: TimeInterval, held: TimeInterval = 0.07, told: TimeInterval = 0,
                       kind: PencilRecencyBook.Kind = .finger) {
        let end = CGPoint(x: place.x, y: place.y + by)
        watch.uptime = { from + told }
        watch.receive(.began(id: id, kind: kind, at: place, time: from))
        watch.uptime = { from + held + told }
        watch.receive(.ended(id: id, kind: kind, at: end, time: from + held, cancelled: false))
    }

    /// The marks of a tap: of its one touch, of the two that tapped in one place, of a double tap's two; by the clock of the strokes, and as far
    /// from each other as the fingers came down.
    func testTheMarksOfATap() {
        let place = CGPoint(x: 50, y: 60), on = CGPoint(x: 500, y: 600)
        let one = watch()
        XCTAssertEqual(one.marks(ofTapAt: on, zoom: 1), [], "no touch, no mark")
        touch(one, 1, at: CGPoint(x: 80, y: 60), by: 7, from: 9)
        touch(one, 2, at: place, by: 3, from: 10, told: 0.2)
        one.uptime = { 10.5 }
        XCTAssertEqual(one.marks(ofTapAt: on, zoom: 0.5), [TouchMark(began: 10_000, told: 10_200, places: [on], moved: 3)], "the last one, told late")
        let two = watch()
        touch(two, 1, at: place, from: 10)
        touch(two, 2, at: CGPoint(x: 54, y: 60), from: 10.5)
        two.uptime = { 11 }
        for taps in [1, 2] {
            XCTAssertEqual(two.marks(ofTapAt: on, zoom: 0.5, taps: taps).map(\.places), [[on, CGPoint(x: 492, y: 600)], [CGPoint(x: 508, y: 600), on]], "\(taps)")
        }
        let after = watch()
        touch(after, 1, at: CGPoint(x: 43, y: 60), by: 7, from: 10)
        touch(after, 2, at: place, by: 5, from: 10.2)
        touch(after, 3, at: place, from: 10.6)
        XCTAssertEqual(after.marks(ofTapAt: on, zoom: 1).map(\.began), [10_600], "the second stroke of a letter is no first tap")
        let apart = watch()
        touch(apart, 1, at: place, from: 10)
        touch(apart, 2, at: CGPoint(x: 70, y: 60), from: 10.3)
        XCTAssertEqual(apart.marks(ofTapAt: on, zoom: 1).map(\.began), [10_300], "two places: another tap")
        XCTAssertEqual(apart.marks(ofTapAt: on, zoom: 1, taps: 2).map(\.began), [10_000, 10_300])
        touch(apart, 3, at: place, from: 11.5)
        XCTAssertEqual(apart.marks(ofTapAt: on, zoom: 1, taps: 2).map(\.began), [11_500], "the one before is long over")
        touch(apart, 4, at: place, from: 12, kind: .pointer)
        XCTAssertEqual(apart.marks(ofTapAt: on, zoom: 1).map(\.began), [12_000], "a click draws a dot too")
    }

    // MARK: The paper

    private final class Listener: NSObject {
        var told = 0
        @objc func tapped(_ r: UITapGestureRecognizer) { told += 1 }
    }

    private static let day = DayKey(year: 2028, month: 2, day: 16)
    private static func layouts() -> [(name: String, layout: any PageLayout, paper: PaperContent)] {
        let now = day.startOfDay().addingTimeInterval(36_000)
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2028, month: 2), events: [], inkBottoms: [:], now: now))
        let week = WeekLayoutEngine.layout(WeekLayoutInput(focus: day, events: [], inkBottoms: [:], now: now))
        let year = YearLayoutEngine.layout(YearLayoutInput(year: 2028, events: [], inkBottoms: [:], now: now))
        return [("month", month, .month(MonthPaperContent(layout: month, labels: month.dateLabels, bars: month.allDayBars, chips: month.timedChips, holidayNames: [:]))), ("week", week, .week(WeekPaperContent(layout: week))),
                ("year", year, .year(YearPaperContent(layout: year, monthNames: [])))]
    }

    /// The gaps (s) between the last small stroke and the press.
    private static let gaps: [TimeInterval] = [0.1, 0.2, 0.35, 0.5, 0.8, 1.2]

    /// The canvas's own rule (every small stroke of the last second near the tap) finds none any more when UIKit tells of a tap or a double tap,
    /// on every kind of page and however shortly after the strokes; a stroke of later is known to it as before.
    func testTheCanvasTakesNoSmallStrokeForADot() throws {
        for (name, layout, content) in Self.layouts() {
            for gap in Self.gaps where gap < InkCanvasView.Coordinator.singleTapDotWindow {
                for taps in [1, 2] {
                    let cell = try XCTUnwrap(layout.cells.first { $0.value.width > 100 && $0.value.height > 40 })
                    var page = InkPage.empty(pageId: layout.pageId)
                    for (i, id) in ["a", "b", "later"].enumerated() {
                        page.add(InkStroke(id: id, cell: cell.key, tool: .pen, color: "#111111", t: 1, dev: "d", points: [0, 6].map {
                            InkPoint(x: 20 + CGFloat(i) * 5, y: 20 + $0, dtMs: Int($0), sizeW: 2, sizeH: 2, opacity: 1, force: 1, azimuth: 0, altitude: 1)
                        }))
                    }
                    let view = InkCanvasView(layout: layout, paper: content, tool: .ink(InkPresets.defaultPen), allowFinger: true, page: .constant(page), initialScrollY: 0,
                                             onTap: { _, _ in }, onInkBoundsChanged: {}, undoTrigger: 0, redoTrigger: 0, doubleTapEnabled: true, tapLeavesPage: { _, _ in true })
                    let container = InkCanvasContainerView(paperView: PaperView(content: content)), coordinator = InkCanvasView.Coordinator(parent: view)
                    coordinator.attach(container)
                    let listener = Listener(), tap = PaperTapRecognizer(target: listener, action: #selector(Listener.tapped(_:)))
                    tap.numberOfTapsRequired = taps
                    tap.delegate = coordinator
                    container.canvasView.addGestureRecognizer(tap)
                    coordinator.uptime = { 100 }
                    for id in ["a", "b"] { coordinator.noteRecentAdd(id, at: 100 - gap) }
                    let near = CGPoint(x: cell.value.minX + 25, y: cell.value.minY + 23), what = "\(name), \(gap) s, \(taps) taps"
                    XCTAssertEqual(coordinator.dotStrokeIds(near: near, zoom: 1, within: 1).count, 2, what)
                    tap.recognised()
                    XCTAssertEqual(listener.told, 1, what)
                    XCTAssertEqual(coordinator.dotStrokeIds(near: near, zoom: 1, within: 1), [], what)
                    coordinator.uptime = { 100.2 }
                    coordinator.noteRecentAdd("later", at: 100.1)
                    XCTAssertEqual(coordinator.dotStrokeIds(near: near, zoom: 1, within: 1), ["later"], what)
                }
            }
        }
    }

    /// A finger on one page: its touches go to the watch, its strokes to the page as PencilKit makes them.
    @MainActor private final class Hand {
        let rig: ItemDragRig, watch = PencilRecency(), layout: any PageLayout, zoom: CGFloat, corner: CGFloat, page: any PageLayout
        private var touches = 0
        init(_ layout: any PageLayout, on page: (any PageLayout)? = nil, corner: CGFloat = 0, zoom: CGFloat, pages: [InkPage]? = nil) {
            self.layout = layout
            self.page = page ?? layout
            self.corner = corner
            self.zoom = zoom
            rig = ItemDragRig(layout: layout, pages: pages ?? [InkPage(pageId: self.page.pageId)])
            let clock = rig.clock
            watch.uptime = { clock.now.timeIntervalSince1970 - 1_789_000_000 }
            watch.nowMs = { Int(InkPage.itemClock(clock.now)) }
            watch.after = { delay, work in _ = clock.schedule(after: delay) { MainActor.assumeIsolated { work() } } }
            watch.fingerWrites = { true }
            rig.controller.tapsMarks = { [watch] in watch.marks(ofTapAt: $0, zoom: $1) }
            rig.controller.tapFollowsALine = { [watch] in watch.snapshot().followsALine }
            rig.controller.whenNoStrokeFollows = { [watch] in watch.whenNoStrokeFollows($0) }
        }

        /// In small steps: a timer that a timer sets counts from when that one fired.
        func wait(_ seconds: TimeInterval) {
            var left = seconds
            while left > 0.000_1 {
                rig.clock.advance(min(0.01, left))
                left -= 0.01
            }
        }

        /// The finger comes down at `at` (lu of the page), goes `by` (pt) and lifts 0.07 s later; `inkAfter`: its stroke comes so long after the lift
        /// (nil: `stroke` brings it).
        @discardableResult
        func draw(at: CGPoint, by: CGVector = .zero, inkComes: Bool = true) -> InkStroke {
            touches += 1
            let window = CGPoint(x: 200 + (at.x - 400) * zoom, y: 300 + (at.y - 400) * zoom), to = CGPoint(x: window.x + by.dx, y: window.y + by.dy)
            let t = Int(InkPage.itemClock(rig.clock.now)) + 2
            rig.controller.penDown()
            watch.receive(.began(id: touches, kind: .finger, at: window, time: watch.uptime()))
            rig.clock.advance(0.07)
            watch.receive(.ended(id: touches, kind: .finger, at: to, time: watch.uptime(), cancelled: false))
            let cell = page.cells.first { $0.value.contains(at) } ?? page.cells.first!
            let stroke = InkStroke(cell: cell.key, tool: .pen, color: "#111111", t: t, dev: "rig", points: [CGVector.zero, by].enumerated().map { i, far in
                InkPoint(x: at.x - cell.value.minX + far.dx / zoom, y: at.y - cell.value.minY + far.dy / zoom, dtMs: i * 60, sizeW: 2, sizeH: 2, opacity: 1, force: 1, azimuth: 0, altitude: 1)
            })
            if inkComes { bring(stroke) }
            return stroke
        }

        func bring(_ stroke: InkStroke) {
            rig.pages[page.pageId]?.strokes[stroke.id] = stroke
            rig.controller.noteOwnInk()
        }

        var left: Set<String> { Set(rig.pages[page.pageId].map { page in page.strokes.keys.filter(page.isLive) } ?? []) }

        /// 「い」 or 「：」 about `size` pt high beside `at`; its strokes' ids.
        func letter(_ name: String, at: CGPoint, size: CGFloat) -> [String] {
            let z = zoom, dots = name == "："
            let first = draw(at: CGPoint(x: at.x - size / 2 / z, y: at.y - size / 2 / z), by: dots ? .zero : CGVector(dx: size / 8, dy: size))
            wait(0.12)
            let second = draw(at: CGPoint(x: at.x + (dots ? -size / 2 : size / 2) / z, y: at.y + (dots ? size / 2 : -size / 3) / z), by: dots ? .zero : CGVector(dx: size / 6, dy: size * 0.7))
            return [first.id, second.id]
        }
    }

    /// Small and ordinary letters, then a press beside them, on the month, the week, the year and the page of a window: the press's mark goes, here
    /// already or told late, and every stroke of the letter stays.
    func testOnlyThePresssOwnMarkGoes() throws {
        let plan = SpanPlan(kind: .day, weekStart: .monday, deviceClass: .iPad11, orientation: .portrait)
        let window = SpanLayout(pages: (13...15).map { ItemHitTests.dayLayout($0) }, plan: plan, firstIndex: plan.index(containing: DayKey(year: 2028, month: 2, day: 14)) - 1)
        var places = Self.layouts().map { (name: $0.name, layout: $0.layout, page: $0.layout, corner: CGFloat(0)) }
        places.append(("a window's last page", window, window.pages[2], window.origin(ofSlot: 2)))
        for (name, layout, page, corner) in places {
            for (letter, size) in [("い", 7), ("い", 14), ("：", 7), ("：", 14)] as [(String, CGFloat)] {
                for gap in Self.gaps {
                    for late in [0, 0.5] {
                        let hand = Hand(layout, on: page, corner: corner, zoom: 0.5), what = "\(name), \(letter) of \(size) pt, \(gap) s, ink \(late) s late"
                        let at = CGPoint(x: 400, y: 400)
                        let written = hand.letter(letter, at: CGPoint(x: at.x - 14, y: at.y), size: size)
                        hand.wait(gap)
                        let press = hand.draw(at: at, by: CGVector(dx: 2, dy: 1), inkComes: late == 0)
                        hand.wait(0.36)
                        let point = CGPoint(x: at.x + corner, y: at.y), marks = hand.watch.marks(ofTapAt: point, zoom: 0.5)
                        hand.rig.controller.takeTapsDot(at: point, zoom: 0.5, since: 0.6, touches: 1, marks: marks)
                        XCTAssertEqual(hand.left, Set(written), what)
                        if late > 0 {
                            hand.wait(late)
                            hand.bring(press)
                            hand.wait(1.2)
                        }
                        XCTAssertEqual(hand.left, Set(written), what)
                        XCTAssertNotNil(hand.rig.pages[page.pageId]?.deleted[press.id], what)
                        XCTAssertEqual(hand.rig.clock.waiting, 0, what)
                    }
                }
            }
        }
    }

    /// Without the touch nothing goes at all, and a mark that went as far as a short stroke goes as one step of ↶.
    func testAMarkOfAShortStrokesLengthCanComeBack() {
        let layout = Self.layouts()[0].layout, at = CGPoint(x: 400, y: 400)
        let none = Hand(layout, zoom: 0.5)
        let dot = none.draw(at: at)
        none.rig.controller.takeTapsDot(at: at, zoom: 0.5, since: 1, touches: 1, marks: [])
        none.wait(2)
        XCTAssertEqual(none.left, [dot.id])
        for (moved, comesBack) in [(5.9, false), (6, true), (9, true)] as [(CGFloat, Bool)] {
            let hand = Hand(layout, zoom: 0.5), press = hand.draw(at: at, by: CGVector(dx: 0, dy: moved))
            hand.wait(0.7)
            hand.rig.controller.takeTapsDot(at: at, zoom: 0.5, since: 1, touches: 1, marks: hand.watch.marks(ofTapAt: at, zoom: 0.5))
            XCTAssertEqual(hand.rig.effects.contains(.removeStrokes([press.id])), comesBack, "\(moved) pt")
            XCTAssertEqual(hand.left, comesBack ? [press.id] : [], "\(moved) pt: the canvas takes it as one step, or it goes at once")
        }
    }

    /// The card that opens meanwhile reads the pages without the tap's own mark, and with the dots beside it.
    func testTheCardReadsTheDotsBesideTheTap() {
        let layout = Self.layouts()[0].layout, hand = Hand(layout, zoom: 0.5), at = CGPoint(x: 400, y: 400)
        let written = hand.letter("：", at: at, size: 8)
        hand.wait(0.8)
        hand.draw(at: at)
        let read = hand.rig.controller.withoutTapsDot(Array(hand.rig.pages.values), at: at, zoom: 0.5, since: 1, touches: 1, marks: hand.watch.marks(ofTapAt: at, zoom: 0.5))
        XCTAssertEqual(read.map { page in Set(page.strokes.keys.filter(page.isLive)) }, [Set(written)])
        XCTAssertEqual(hand.left.count, 3)
    }

    // MARK: A photo

    /// On a photo: a short stroke opens nothing, however long the next one takes, nor does a dot in the second after the writing; a tap opens it
    /// when no stroke followed, takes its own mark and leaves the letter written before it.
    func testAPhoto() throws {
        let day = ItemHitTests.dayLayout(14)
        let photo = PaperItem(id: ItemHitTests.id(1), kind: .photo, cell: "grid", rect: CGRect(x: 100, y: 200, width: 300, height: 250), t: 1_789_000_000_000,
                              dev: "tests", day: day.day.description, img: String(repeating: "a", count: 64), iw: 400, ih: 300, ib: 1_000)
        func hand() -> Hand { Hand(day, zoom: 1, pages: [PaperItemEdit.add(photo.jsonValue, id: photo.id, to: InkPage(pageId: day.pageId), now: photo.t)]) }
        func told(_ hand: Hand, _ at: CGPoint) {
            hand.wait(0.36)
            hand.rig.controller.tapAfterInk(at: at, zoom: 1, wait: 0)
        }
        for gap in Self.gaps {
            let hand = hand(), rect = try XCTUnwrap(hand.rig.controller.placements().last).rect, at = CGPoint(x: rect.midX, y: rect.midY)
            let first = hand.draw(at: at, by: CGVector(dx: 1, dy: 7))
            if gap > 0.36 { told(hand, at) } // a nearer second stroke is a pair's, which the canvas tells nobody
            hand.wait(max(0, gap - 0.36))
            XCTAssertNil(hand.rig.controller.presentation, "\(gap) s")
            let second = hand.draw(at: CGPoint(x: at.x + 7, y: at.y), by: CGVector(dx: 1, dy: 6))
            hand.wait(3)
            XCTAssertNil(hand.rig.controller.presentation, "\(gap) s")
            XCTAssertEqual(hand.left, [first.id, second.id], "\(gap) s")
            XCTAssertEqual(hand.rig.effects, [], "\(gap) s")
        }
        for gap in Self.gaps {
            let hand = hand(), rect = try XCTUnwrap(hand.rig.controller.placements().last).rect, at = CGPoint(x: rect.midX, y: rect.midY)
            let written = hand.letter("い", at: CGPoint(x: at.x - 8, y: at.y), size: 7)
            hand.wait(gap)
            hand.draw(at: at)
            told(hand, at)
            XCTAssertNil(hand.rig.controller.presentation, "\(gap) s: the next stroke may come")
            hand.wait(0.25)
            let opens = gap >= ReliefNumbers.fingerLineQuiet
            XCTAssertEqual(hand.rig.controller.presentation != nil, opens, "\(gap) s")
            XCTAssertEqual(hand.left.subtracting(written).count, opens ? 0 : 1, "\(gap) s")
            XCTAssertTrue(hand.left.isSuperset(of: written), "\(gap) s")
        }
        // The next dot of 「：」 0.5 s after the first: no photo opens over it.
        let hand = hand(), rect = try XCTUnwrap(hand.rig.controller.placements().last).rect, at = CGPoint(x: rect.midX, y: rect.midY)
        let first = hand.draw(at: at)
        told(hand, at)
        hand.wait(0.1)
        let next = CGPoint(x: at.x, y: at.y + 9), second = hand.draw(at: next)
        told(hand, next)
        hand.wait(3)
        XCTAssertNil(hand.rig.controller.presentation)
        XCTAssertEqual(hand.left, [first.id, second.id])
    }

    /// A photo on the last page of a joined window: the touches are kept by the window's places and the ink by the page's, so the tap's
    /// marks go over to the page. The dot goes, the photo opens and the letter written there stays.
    func testThePhotoOnTheWindowsLastPage() throws {
        let plan = SpanPlan(kind: .day, weekStart: .monday, deviceClass: .iPad11, orientation: .portrait)
        let window = SpanLayout(pages: (13...15).map { ItemHitTests.dayLayout($0) }, plan: plan, firstIndex: plan.index(containing: DayKey(year: 2028, month: 2, day: 14)) - 1)
        let page = window.pages[2], corner = window.origin(ofSlot: 2)
        XCTAssertGreaterThan(corner, 0)
        let photo = PaperItem(id: ItemHitTests.id(1), kind: .photo, cell: "grid", rect: CGRect(x: 100, y: 200, width: 300, height: 250), t: 1_789_000_000_000,
                              dev: "tests", day: "2028-02-15", img: String(repeating: "a", count: 64), iw: 400, ih: 300, ib: 1_000)
        let hand = Hand(window, on: page, corner: corner, zoom: 1, pages: [PaperItemEdit.add(photo.jsonValue, id: photo.id, to: InkPage(pageId: page.pageId), now: photo.t)])
        let rect = try XCTUnwrap(hand.rig.controller.placements().last).rect
        let at = CGPoint(x: rect.midX > corner ? rect.midX - corner : rect.midX, y: rect.midY)
        let written = hand.letter("い", at: CGPoint(x: at.x - 8, y: at.y), size: 7)
        hand.wait(1.5)
        hand.draw(at: at)
        hand.wait(0.36)
        hand.rig.controller.tapAfterInk(at: CGPoint(x: at.x + corner, y: at.y), zoom: 1, wait: 0)
        hand.wait(1.5)
        XCTAssertNotNil(hand.rig.controller.presentation)
        XCTAssertEqual(hand.left, Set(written))
    }

    /// PencilKit tells of two taps on a photo after the second one: the marks of both go, not the last one's alone, and the photo opens once.
    func testThePhotosFirstTapIsNotForgotten() throws {
        let day = ItemHitTests.dayLayout(14)
        let photo = PaperItem(id: ItemHitTests.id(1), kind: .photo, cell: "grid", rect: CGRect(x: 100, y: 200, width: 300, height: 250), t: 1_789_000_000_000,
                              dev: "tests", day: day.day.description, img: String(repeating: "a", count: 64), iw: 400, ih: 300, ib: 1_000)
        let hand = Hand(day, zoom: 1, pages: [PaperItemEdit.add(photo.jsonValue, id: photo.id, to: InkPage(pageId: day.pageId), now: photo.t)])
        let rect = try XCTUnwrap(hand.rig.controller.placements().last).rect
        var late: [InkStroke] = []
        for x in [rect.midX, rect.midX + 60] {
            let at = CGPoint(x: x, y: rect.midY)
            late.append(hand.draw(at: at, inkComes: false))
            hand.wait(0.36)
            hand.rig.controller.tapAfterInk(at: at, zoom: 1, wait: 0)
            hand.wait(0.3)
        }
        XCTAssertNil(hand.rig.controller.presentation, "the ink is on its way")
        late.forEach(hand.bring)
        XCTAssertEqual(hand.left.count, 2)
        hand.wait(1.5)
        XCTAssertEqual(hand.left, [])
        XCTAssertNotNil(hand.rig.controller.presentation)
        XCTAssertEqual(hand.rig.effects.filter { if case .removeStrokes = $0 { return true } else { return false } }, [])
    }

    /// Two taps in one place open a card: the first one's dot is here and goes at once, the second one's goes when it comes.
    func testTheSecondDotOfTwoTapsGoesWhenItComes() {
        let layout = Self.layouts()[0].layout, hand = Hand(layout, zoom: 0.5), at = CGPoint(x: 400, y: 400)
        hand.draw(at: at)
        hand.wait(0.45)
        let second = hand.draw(at: at, inkComes: false)
        hand.wait(0.36)
        let marks = hand.watch.marks(ofTapAt: at, zoom: 0.5)
        XCTAssertEqual(marks.count, 2)
        hand.rig.controller.takeTapsDot(at: at, zoom: 0.5, since: 1.1, touches: 2, marks: marks)
        XCTAssertEqual(hand.left, [])
        hand.wait(0.2)
        hand.bring(second)
        XCTAssertEqual(hand.left, [second.id])
        hand.wait(1.2)
        XCTAssertEqual(hand.left, [])
        XCTAssertEqual(hand.rig.clock.waiting, 0)
    }

    // MARK: The ink on its way

    /// A page is not left before PencilKit has told of the strokes written just before, and is left all the same when it never does.
    func testTheWorkWaitsForTheInk() {
        let layout = Self.layouts()[0].layout
        for (comes, at) in [(0.0, 0.0), (0.2, 0.2), (9.0, PencilRecency.inkWait)] {
            let hand = Hand(layout, zoom: 1)
            hand.draw(at: CGPoint(x: 400, y: 400))
            let start = hand.watch.uptime()
            var done: TimeInterval?
            hand.watch.inkOnItsWay = { [watch = hand.watch] _ in watch.uptime() - start < comes }
            hand.watch.whenInkIsHere { [watch = hand.watch] in done = watch.uptime() - start }
            for _ in 0..<60 { hand.wait(0.05) }
            XCTAssertEqual(done ?? -1, at, accuracy: 0.06, "\(comes) s")
        }
    }

    /// PencilKit tells of the end of a scroll's first touch too, and no stroke follows: only what lifted since the writing began is waited for.
    func testAScrollIsNoInkOnItsWay() {
        let watch = watch(), place = CGPoint(x: 50, y: 60)
        var asked: [TimeInterval] = []
        watch.inkOnItsWay = { asked.append($0); return false }
        func look(_ now: TimeInterval) -> [TimeInterval] {
            asked = []
            watch.uptime = { now }
            watch.whenInkIsHere {}
            return asked
        }
        XCTAssertEqual(look(5), [], "nothing was written")
        touch(watch, 1, at: place, from: 10)
        touch(watch, 2, at: place, from: 10.5)
        XCTAssertEqual(look(11), [10])
        for id in [3, 4] { watch.receive(.began(id: id, kind: .finger, at: place, time: 11)) }
        XCTAssertEqual(look(11.1), [], "two fingers")
        for id in [3, 4] { watch.receive(.ended(id: id, kind: .finger, at: .zero, time: 11.3, cancelled: false)) }
        XCTAssertEqual(look(11.4), [])
        touch(watch, 5, at: place, from: 12)
        XCTAssertEqual(look(12.5), [12], "the tap after the scroll")
        XCTAssertEqual(look(14), [14 - PencilRecency.inkWait], "what is older does not come any more")
    }

    // MARK: The screen

    private func screenCode(_ file: String = "CalendarRootScreen") throws -> String {
        let root = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let text = try String(contentsOf: root.appendingPathComponent("Sources/TegakiCalendar/Views/\(file).swift"), encoding: .utf8)
        return String(WeekMemoSpanTests.codeOnly(text)).split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// Another page came while a tap on a day waited (its next stroke, PencilKit's word of the ink): the day it asked for does not open over that
    /// page, and nothing is looked for there. Held by the screen's text, for the wait is the screen's own.
    func testADayAskedForOnAnotherPageDoesNotOpen() throws {
        let line = "left = (kind, focus) let open = { pencilRecency.whenInkIsHere { guard left == (kind, focus) else { return } itemDrag.takeTapsDot("
        XCTAssertEqual(try screenCode().components(separatedBy: line).count - 1, 1)
    }

    /// A photo's tap waits for a stroke once: the canvas that waits for a double tap has waited already when it tells of the tap (`inkWait`: 0), so
    /// the items are told whether this canvas does. Told "no" always, a photo on a week, a month or a year would open 0.35 s later than need be.
    func testAPhotosTapDoesNotWaitTwice() throws {
        let code = try screenCode("PaperItemCanvas")
        for (line, times) in [("let inkWait = PaperItemRouting.inkWait(tool: tool, allowFinger: allowFinger, readOnly: readOnly, doubleTap: doubleTapEnabled)", 1),
                              ("items: items, inkWait: inkWait)", 1), ("events: wiring.events, inkWait: inkWait)", 1)] {
            XCTAssertEqual(code.components(separatedBy: line).count - 1, times, line)
        }
    }

    func testTheScreenWiresIt() throws {
        let code = try screenCode()
        for (line, times) in [("case .moreChips(let day), .date(let day): showDay(day, tappedAt: point, zoom: zoom)", 2),
                              ("showDay(day, tappedAt: point, zoom: viewport.zoom, taps: 2)", 2),
                              ("itemDrag.takeTapsDot(at: point, zoom: zoom, since: PaperItemDragController.inkTapWindow, touches: taps, marks: marks) show(kind: .day, focus: day)", 1),
                              ("if taps == 1, tapWaitsForAStroke { pencilRecency.whenNoStrokeFollows(open) } else { open() }", 1),
                              ("itemDrag.tapsMarks = { [pencilRecency] in pencilRecency.marks(ofTapAt: $0, zoom: $1) }", 1),
                              ("itemDrag.tapFollowsALine = { [pencilRecency] in pencilRecency.snapshot().followsALine }", 1),
                              ("itemDrag.whenNoStrokeFollows = { tapWaitsForAStroke ? pencilRecency.whenNoStrokeFollows($0) : $0() }", 1),
                              ("case .removeStrokes(let ids): send(.removeStrokes(ids))", 2),
                              ("marks: now.touches > touches ? pencilRecency.marks(ofTapAt: tap.paper, zoom: tap.zoom) : marks)", 1),
                              ("(window.flatMap(ReliefPaperPlace.canvas)?.delegate as? InkCanvasView.Coordinator)?.inkStays.isWaiting(since: since) ?? false", 1)] {
            XCTAssertEqual(code.components(separatedBy: line).count - 1, times, line)
        }
    }
}
