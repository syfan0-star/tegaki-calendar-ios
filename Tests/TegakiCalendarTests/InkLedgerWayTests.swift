@_spi(SpanLedger) import InkModel
import Layout
import PencilKit
import XCTest
@testable import TegakiCalendar

/// 1.7 (the wide erase): the ledger's guard against removals nobody asked for (docs/M7C_CONTRACT.md §3.4 (b), §3.16) when it is
/// told where the eraser went (`applyCanvasChange(_:allowRemovals:ways:)`). PencilKit hands over what one touch erased in ONE
/// change after the lift (measured: up to 208 lines), so a wide sweep was refused by its number alone and every line came back
/// 0.3 s later. Now a line the eraser came to goes, however many. A line it did not come to goes only when the old rule would
/// have let the whole change go; else it is refused, and stays refused until the drawing is built.
/// The window, the ids and the times are those of `InkLedgerSpanTests` (its helpers are private there); nothing waits.
@MainActor
final class InkLedgerWayTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_790_000_000)
    private let weekA = "w-2026-11-02"
    private let weekB = "w-2026-11-09"
    private let weekC = "w-2026-11-16"
    /// The reach of the week as it opens on the 13-inch iPad (zoom 0.58).
    private let reach = EraserWay.reach(zoom: 0.58)

    // MARK: Helpers

    private final class Seed {
        private var ids = 0
        private var ms = 0

        func nextId() -> String {
            ids += 1
            return "17e00000-0000-4000-8000-" + String(format: "%012d", ids)
        }

        func nextMs() -> Int {
            ms += 1
            return Self.first + ms - 1
        }

        /// The time of a ledger's first change.
        nonisolated static let first = 1_792_000_000_000
    }

    /// The weeks of 11/2, 11/9 and 11/16 with `pages` as the stored pages, the ledger on the joined path, its drawing built.
    private func joinedLedger(_ pages: [InkPage]) -> InkLedger {
        let plan = SpanPlan(kind: .week, weekStart: .monday, deviceClass: .iPad11, orientation: .portrait)
        let first = plan.index(containing: DayKey(year: 2026, month: 11, day: 2))
        let layouts: [any PageLayout] = (first..<first + 3).map { index in
            WeekLayoutEngine.layout(WeekLayoutInput(focus: plan.firstDay(at: index), events: [], inkBottoms: [:], now: now, weekStart: .monday))
        }
        XCTAssertEqual(layouts.map { $0.pageId }, [weekA, weekB, weekC])
        let real = layouts.map { week in pages.first { $0.pageId == week.pageId } ?? InkPage.empty(pageId: week.pageId) }
        let ledger = InkLedger(page: SpanComposer.compose(real, plan: plan, session: 1).ledgerPage,
                               layout: SpanLayout(pages: layouts, plan: plan, firstIndex: first, session: 1), deviceId: "span-test")
        let seed = Seed()
        ledger.nowMs = { seed.nextMs() }
        ledger.ownerId = { cell in
            let fresh = seed.nextId()
            return SpanName.split(cell.raw).map { SpanName.prefixed(id: fresh, page: $0.page) } ?? fresh
        }
        _ = ledger.drawing()
        return ledger
    }

    /// A stored page of `count` short pen strokes "s-<n>", 20 to a row, 60 lu apart, the rows 80 lu apart.
    private func crowdedPage(_ pageId: String, count: Int) -> InkPage {
        var page = InkPage.empty(pageId: pageId)
        for n in 0..<count {
            let x = 100 + CGFloat(n % 20) * 60, y = 100 + CGFloat(n / 20) * 80
            page.add(InkStroke(id: "s-\(n)", cell: .grid, tool: InkModel.InkTool.pen, color: "#000000", t: 1_780_000_000_000 + n * 1000, dev: "other-device",
                               points: (0..<5).map { i in
                                   InkPoint(x: x + CGFloat(i) * 3, y: y + CGFloat(i), dtMs: i * 16, sizeW: 3.5, sizeH: 3.5, opacity: 1, force: 0.5,
                                            azimuth: 0, altitude: 1.571)
                               }))
        }
        return page
    }

    private func ids(_ range: Range<Int>, on page: String) -> [String] { range.map { SpanName.prefixed(id: "s-\($0)", page: page) } }

    /// What the canvas holds when the shown drawing loses the strokes of `ids`.
    private func erasing(_ ids: [String], from ledger: InkLedger) -> PKDrawing {
        let lost = Set(ids)
        return PKDrawing(strokes: ledger.drawing().strokes.filter { pk in !(ledger.id(of: pk).map { lost.contains($0) } ?? false) })
    }

    /// One touch over the strokes of `ids`, from middle to middle.
    private func way(over ids: [String], in ledger: InkLedger) -> EraserWay {
        var way = EraserWay()
        for id in ids {
            guard let stroke = ledger.page.strokes[id], let cell = ledger.layout.cells[stroke.cell] else {
                XCTFail("no \(id)")
                continue
            }
            way.add(stroke.paperPoints(cellOrigin: cell.origin)[2], reach: reach)
        }
        return way
    }

    /// Those of `ids` the way came to, as `EraserWay` tells it.
    private func reached(_ ids: [String], by way: EraserWay, in ledger: InkLedger) -> [String] {
        ids.filter { id in
            guard let stroke = ledger.page.strokes[id], let cell = ledger.layout.cells[stroke.cell] else { return false }
            return way.passes(stroke.paperPoints(cellOrigin: cell.origin), half: 1.75)
        }
    }

    private func pen(at origin: CGPoint) -> PKStroke {
        let points = (0..<5).map { i in
            PKStrokePoint(location: CGPoint(x: origin.x + CGFloat(i) * 3, y: origin.y + CGFloat(i)), timeOffset: TimeInterval(i) * 0.016,
                          size: CGSize(width: 3.5, height: 3.5), opacity: 1, force: 0.5, azimuth: 0, altitude: .pi / 2)
        }
        return PKStroke(ink: PKInk(.pen, color: .black),
                        path: PKStrokePath(controlPoints: points, creationDate: Date(timeIntervalSince1970: 1_790_000_100)), transform: .identity, mask: nil)
    }

    /// Nothing changed and everything lost was refused.
    private func assertRefused(_ change: InkChange, _ ledger: InkLedger, lost: [String], live: Int, _ name: String, line: UInt = #line) {
        XCTAssertTrue(change.needsRebuild, name, line: line)
        XCTAssertEqual(Set(change.refusedRemovals), Set(lost), name, line: line)
        XCTAssertEqual(change.removedIds, [], name, line: line)
        XCTAssertEqual(ledger.page.liveStrokeCount, live, name, line: line)
        XCTAssertTrue(ledger.page.deleted.isEmpty, name, line: line)
        XCTAssertTrue(ledger.journal.isEmpty, name, line: line)
        XCTAssertFalse(ledger.canUndo, name, line: line)
    }

    // MARK: How many

    /// 20, 25, 51, 100 and 200 lines in one change, all of what the page holds and a part of it: with the way over them they go in
    /// that one change, each with one tombstone at the change's time, one journal entry and one step of ↶; ↶ brings all of them
    /// back (under new ids, as every ↶) and ↷ takes them again. The same change with no way is refused by the present rule: all of
    /// what the page holds from 20 lines on, a part of it above 50.
    /// Fails if the number of the swept lines were still asked, or if the rule without a way had moved.
    func testASweepGoesHoweverManyLinesItHas() {
        for (count, others) in [(20, 0), (25, 0), (51, 0), (51, 300), (100, 0), (200, 0), (200, 400)] {
            let name = "\(count) lines beside \(others)"
            let start = crowdedPage(weekB, count: count + others)
            let lost = ids(0..<count, on: weekB)

            let without = joinedLedger([start])
            assertRefused(without.applyCanvasChange(erasing(lost, from: without)), without, lost: lost, live: count + others, name)

            let ledger = joinedLedger([start])
            let change = ledger.applyCanvasChange(erasing(lost, from: ledger), ways: [way(over: lost, in: ledger)])
            XCTAssertFalse(change.needsRebuild, name)
            XCTAssertEqual(Set(change.removedIds), Set(lost), name)
            XCTAssertEqual(ledger.page.liveStrokeCount, others, name)
            XCTAssertEqual(ledger.page.deleted, Dictionary(uniqueKeysWithValues: lost.map { ($0, Seed.first) }), name)
            XCTAssertEqual(ledger.journal.count, 1, name)
            XCTAssertEqual(ledger.journal.first.map { Set($0.removed) }, Set(lost), name)
            XCTAssertEqual(ledger.journal.first?.at, Seed.first, name)
            XCTAssertEqual(ledger.journal.first?.added.count, 0, name)

            XCTAssertEqual(ledger.undo()?.strokes.count, count + others, name)
            XCTAssertFalse(ledger.canUndo, "\(name): one sweep, one ↶")
            XCTAssertEqual(ledger.page.liveStrokeCount, count + others, name)
            XCTAssertEqual(ledger.redo()?.strokes.count, others, name)
            XCTAssertEqual(ledger.page.liveStrokeCount, others, name)
        }
    }

    /// The boundary cases of `testTooManyRemovalsAtOnceRebuild` with no way known, or with a way somewhere else on the page: as
    /// before 1.7 (51 of 120, 20 of 40, 30 + 25 on two pages refused; 50 of 120, 19 of 38, 20 of 41 taken).
    /// Fails if a way anywhere switched the guard off.
    func testLinesOffTheWayGoByTheOldRule() {
        let cases: [(a: Int, ofA: Int, b: Int, ofB: Int, refused: Bool)] = [
            (51, 120, 0, 0, true), (20, 40, 0, 0, true), (30, 100, 25, 100, true), (20, 40, 0, 100, true),
            (50, 120, 0, 0, false), (19, 38, 0, 0, false), (20, 41, 0, 0, false), (20, 50, 10, 100, false),
        ]
        for one in cases {
            for elsewhere in [false, true] {
                let name = "\(one) \(elsewhere)"
                let ledger = joinedLedger([crowdedPage(weekA, count: one.ofA), crowdedPage(weekB, count: one.ofB)])
                let live = ledger.page.liveStrokeCount
                let lost = ids(0..<one.a, on: weekA) + ids(0..<one.b, on: weekB)
                var away = EraserWay()
                away.add(CGPoint(x: 1400 * 2 + 300, y: 900), reach: reach)
                away.add(CGPoint(x: 1400 * 2 + 1300, y: 950), reach: reach)
                let change = ledger.applyCanvasChange(erasing(lost, from: ledger), ways: elsewhere ? [away] : [])
                if one.refused {
                    assertRefused(change, ledger, lost: lost, live: live, name)
                } else {
                    XCTAssertEqual(Set(change.removedIds), Set(lost), name)
                    XCTAssertFalse(change.needsRebuild, name)
                }
            }
        }
    }

    // MARK: Some on the way, some not

    /// All 100 lines of a page are lost, the eraser came to the first two rows (40): those 40 go (tombstones, journal, one ↶), the
    /// other 60 are refused, stay live and come back with the rebuilt drawing. 19 off the way beside the 40 are refused too: the
    /// limits count the 59. 10 beside 39 (49 of 100, what the old rule lets go) go with them.
    /// Fails if a way let the whole change through, if the lines off it held the swept ones back, or if the limits counted only the
    /// lines off the way.
    func testOnlyTheLinesOffTheWayAreRefused() {
        let ledger = joinedLedger([crowdedPage(weekA, count: 100)])
        let lost = ids(0..<100, on: weekA), swept = Array(lost[0..<40])
        let change = ledger.applyCanvasChange(erasing(lost, from: ledger), ways: [way(over: swept, in: ledger)])
        XCTAssertTrue(change.needsRebuild)
        XCTAssertEqual(Set(change.removedIds), Set(swept))
        XCTAssertEqual(Set(change.refusedRemovals), Set(lost[40...]))
        XCTAssertEqual(Set(ledger.page.deleted.keys), Set(swept))
        XCTAssertEqual(ledger.journal.map { Set($0.removed) }, [Set(swept)])
        XCTAssertEqual(ledger.drawing().strokes.count, 60, "the drawing built from the ledger: the refused lines and no swept one")
        XCTAssertEqual(ledger.undo()?.strokes.count, 100)
        XCTAssertFalse(ledger.canUndo)

        let some = joinedLedger([crowdedPage(weekA, count: 100)])
        let part = some.applyCanvasChange(erasing(Array(lost[0..<59]), from: some), ways: [way(over: swept, in: some)])
        XCTAssertEqual(Set(part.removedIds), Set(swept), "19 off the way")
        XCTAssertEqual(Set(part.refusedRemovals), Set(lost[40..<59]), "19 off the way")

        let few = joinedLedger([crowdedPage(weekA, count: 100)])
        let taken = few.applyCanvasChange(erasing(Array(lost[0..<39] + lost[60..<70]), from: few), ways: [way(over: Array(lost[0..<39]), in: few)])
        XCTAssertFalse(taken.needsRebuild, "10 off the way, 49 in all")
        XCTAssertEqual(taken.removedIds.count, 49)
    }

    /// The canvas comes back empty (a mix-up) while the eraser went over the first 5, 10 … 95 lines of a page of 100: no line the
    /// eraser did not come to goes, however few are left of them.
    /// Fails if the limits counted only the lines off the way (48 of them and fewer would go).
    func testTheRestOfAnEmptiedPageStays() {
        for count in stride(from: 5, through: 95, by: 5) {
            let ledger = joinedLedger([crowdedPage(weekA, count: 100)])
            let all = ids(0..<100, on: weekA), went = way(over: Array(all[0..<count]), in: ledger)
            let on = Set(reached(all, by: went, in: ledger))
            XCTAssertTrue(on.isSuperset(of: all[0..<count]), "\(count)")
            let change = ledger.applyCanvasChange(erasing(all, from: ledger), ways: [went])
            XCTAssertEqual(Set(change.removedIds), on, "\(count)")
            XCTAssertEqual(Set(change.refusedRemovals), Set(all).subtracting(on), "\(count)")
        }
    }

    /// 150 changes made at random (three pages of 10 to 129, 0 to 39 and 0 to 29 lines, all or two thirds of them lost, a way of any
    /// length on the first page) beside a ledger that knows no way, the rule before 1.7: what that one lets go goes; of what it
    /// refuses exactly the lines the eraser came to.
    /// Fails if any line the old rule kept went without the eraser at it.
    func testNeverWeakerThanTheOldRule() {
        var seed = UInt64(17)
        func random(_ n: Int) -> Int {
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Int((seed >> 33) % UInt64(n))
        }
        var refused = 0
        for round in 0..<150 {
            let a = 10 + random(120), b = random(40), c = random(30)
            let pages = [crowdedPage(weekA, count: a), crowdedPage(weekB, count: b), crowdedPage(weekC, count: c)]
            let new = joinedLedger(pages), old = joinedLedger(pages)
            let all = ids(0..<a, on: weekA) + ids(0..<b, on: weekB) + ids(0..<c, on: weekC)
            let lost = random(2) == 0 ? all : all.filter { _ in random(3) > 0 }
            guard !lost.isEmpty else { continue }
            let went = way(over: Array(all[0..<(1 + random(a))]), in: new)
            let on = Set(reached(lost, by: went, in: new))
            let before = old.applyCanvasChange(erasing(lost, from: old))
            let after = new.applyCanvasChange(erasing(lost, from: new), ways: [went])
            let expected = before.needsRebuild ? on : Set(lost)
            if before.needsRebuild { refused += 1 }
            let name = "round \(round): \(a) \(b) \(c), \(lost.count) lost, \(expected.count) to go"
            XCTAssertEqual(Set(after.removedIds), expected, name)
            XCTAssertEqual(Set(after.refusedRemovals), Set(lost).subtracting(expected), name)
        }
        XCTAssertGreaterThan(refused, 50, "changes the old rule refuses are among them")
    }

    /// 60 swept lines of one page go, 15 of the next (which nobody touched) are refused. The canvas still lacks the 15 when it is
    /// asked again before the drawing is built: with the ways, with none, with a touch over their place meanwhile, with a new pen
    /// line. They are refused each time. Once the drawing is built they are lines like all others.
    /// Fails if the second asking counted the 15 alone (they are fewer than the limits), or if a touch where they are not shown
    /// counted as having erased them.
    func testWhatWasRefusedStaysRefusedUntilTheDrawingIsBuilt() {
        let ledger = joinedLedger([crowdedPage(weekA, count: 60), crowdedPage(weekB, count: 15)])
        let swept = ids(0..<60, on: weekA), beside = ids(0..<15, on: weekB)
        let canvas = erasing(swept + beside, from: ledger), ways = [way(over: swept, in: ledger)], over = way(over: beside, in: ledger)
        XCTAssertEqual(Set(ledger.applyCanvasChange(canvas, ways: ways).removedIds), Set(swept))
        for (name, known) in [("the same ways", ways), ("no way", []), ("a touch over them", ways + [over])] {
            let again = ledger.applyCanvasChange(canvas, ways: known)
            XCTAssertTrue(again.isEmpty, name)
            XCTAssertEqual(Set(again.refusedRemovals), Set(beside), name)
        }
        let written = ledger.applyCanvasChange(PKDrawing(strokes: canvas.strokes + [pen(at: CGPoint(x: 1400 + 500, y: 800))]), ways: [over])
        XCTAssertEqual(written.added.count, 1)
        XCTAssertEqual(written.removedIds, [])
        XCTAssertEqual(Set(written.refusedRemovals), Set(beside))
        XCTAssertEqual(ledger.page.liveStrokeCount, 16)

        let shown = erasing(beside, from: ledger) // builds the drawing: the 15 are on the canvas again
        XCTAssertEqual(ledger.applyCanvasChange(shown, ways: [over]).removedIds.count, 15)
    }

    /// A mix-up (the case the guard is for): the canvas lost all of the next page although the eraser was only on this one. The
    /// lines of this page the eraser came to go, the next page's are refused whole, from 20 on.
    /// Fails if a way on one page let another page's lines go.
    func testAPageThatVanishedIsRefusedWhole() {
        for count in [20, 120] {
            let ledger = joinedLedger([crowdedPage(weekA, count: 80), crowdedPage(weekB, count: count)])
            let swept = ids(0..<45, on: weekA), vanished = ids(0..<count, on: weekB)
            let change = ledger.applyCanvasChange(erasing(swept + vanished, from: ledger), ways: [way(over: swept, in: ledger)])
            XCTAssertTrue(change.needsRebuild, "\(count)")
            XCTAssertEqual(Set(change.removedIds), Set(swept), "\(count)")
            XCTAssertEqual(Set(change.refusedRemovals), Set(vanished), "\(count)")
            XCTAssertEqual(ledger.page.strokes.values.filter { $0.id.hasPrefix(weekB) && ledger.page.isLive($0.id) }.count, count, "\(count)")
        }
    }

    /// One sweep over the edge of two weeks (all of both pages): both pages' lines go in one change and one step.
    func testASweepOverTwoPages() {
        let ledger = joinedLedger([crowdedPage(weekA, count: 40), crowdedPage(weekB, count: 45)])
        let lost = ids(0..<40, on: weekA) + ids(0..<45, on: weekB)
        let change = ledger.applyCanvasChange(erasing(lost, from: ledger), ways: [way(over: lost, in: ledger)])
        XCTAssertFalse(change.needsRebuild)
        XCTAssertEqual(change.removedIds.count, 85)
        XCTAssertEqual(ledger.journal.count, 1)
        XCTAssertEqual(ledger.page.liveStrokeCount, 0)
        XCTAssertEqual(ledger.undo()?.strokes.count, 85)
        XCTAssertFalse(ledger.canUndo)
    }

    /// Two touches one after the other whose lines arrive in one change: each line needs one of the ways, not all.
    func testEachLineNeedsOneOfTheWays() {
        let ledger = joinedLedger([crowdedPage(weekA, count: 60)])
        let lost = ids(0..<60, on: weekA)
        let ways = [way(over: Array(lost[0..<20]), in: ledger), way(over: Array(lost[20..<60]), in: ledger)]
        XCTAssertEqual(ledger.applyCanvasChange(erasing(lost, from: ledger), ways: ways).removedIds.count, 60)
    }

    // MARK: Whether the tool is the eraser by now

    /// `allowRemovals` false (the tool is a pen again, no touch began with the eraser): what the eraser came to still goes — PencilKit
    /// kept the eraser for that touch — and a single line off the way is refused as before. A change with a new pen stroke and
    /// swept lines is one step.
    /// Fails if the swept lines were asked for the tool of now, or if a way opened the door to lines beside it.
    func testSweptLinesGoWhateverTheToolIsByNow() {
        let ledger = joinedLedger([crowdedPage(weekA, count: 60)])
        let swept = ids(0..<25, on: weekA), beside = ids(44..<45, on: weekA)
        let canvas = PKDrawing(strokes: erasing(swept + beside, from: ledger).strokes + [pen(at: CGPoint(x: 1400 + 500, y: 800))])
        let change = ledger.applyCanvasChange(canvas, allowRemovals: false, ways: [way(over: swept, in: ledger)])
        XCTAssertEqual(Set(change.removedIds), Set(swept))
        XCTAssertEqual(change.refusedRemovals, beside)
        XCTAssertEqual(change.added.count, 1)
        XCTAssertEqual(ledger.journal.count, 1)
        XCTAssertEqual(ledger.undo()?.strokes.count, 60, "↶ takes the new stroke away and puts the swept ones back")
        XCTAssertFalse(ledger.canUndo)

        let none = joinedLedger([crowdedPage(weekA, count: 60)])
        assertRefused(none.applyCanvasChange(erasing(swept, from: none), allowRemovals: false), none, lost: swept, live: 60, "no way")
    }

    // MARK: What is not live, and the other path

    /// A line another device erased meanwhile (the canvas still shows it) lies on the way with 30 live ones: the live ones go, the
    /// other keeps its own tombstone and is reported as already erased, not journalled, not put back by ↶. A line the page no
    /// longer knows gets no tombstone.
    func testALineErasedElsewhereOnTheWay() {
        let ledger = joinedLedger([crowdedPage(weekA, count: 32)])
        let lost = ids(0..<32, on: weekA)
        let canvas = erasing(lost, from: ledger), ways = [way(over: lost, in: ledger)]
        var remote = ledger.page
        remote.remove(ids: [lost[3]], at: 1_785_000_000_000)
        remote.strokes[lost[4]] = nil
        ledger.reload(page: remote, keepHistory: true)
        let change = ledger.applyCanvasChange(canvas, ways: ways)
        XCTAssertEqual(change.removedIds.count, 30)
        XCTAssertEqual(change.alreadyErased, [lost[3]])
        XCTAssertEqual(change.unknownRemovals, [lost[4]])
        XCTAssertEqual(change.refusedRemovals, [])
        XCTAssertEqual(ledger.page.deleted[lost[3]], 1_785_000_000_000)
        XCTAssertNil(ledger.page.deleted[lost[4]])
        XCTAssertEqual(ledger.journal.first?.removed.count, 30)
        // The canvas reports the same drawing once more: nothing is lost again.
        let again = ledger.applyCanvasChange(canvas, ways: ways)
        XCTAssertTrue(again.isEmpty)
        XCTAssertEqual(again.alreadyErased + again.unknownRemovals + again.refusedRemovals, [])
        XCTAssertEqual(ledger.undo()?.strokes.count, 30)
    }

    /// Only lines that are not live on the way and a refused rest: the change is empty, and it still says what was refused.
    func testDeadLinesOnTheWayDoNotHideARefusal() {
        let ledger = joinedLedger([crowdedPage(weekA, count: 60)])
        let lost = ids(0..<60, on: weekA)
        let canvas = erasing(lost, from: ledger), ways = [way(over: Array(lost[0..<5]), in: ledger)]
        var remote = ledger.page
        remote.remove(ids: Array(lost[0..<5]), at: 1_785_000_000_000)
        ledger.reload(page: remote, keepHistory: true)
        let change = ledger.applyCanvasChange(canvas, ways: ways)
        XCTAssertTrue(change.isEmpty)
        XCTAssertTrue(change.needsRebuild)
        XCTAssertEqual(ledger.page.liveStrokeCount, 55)
        XCTAssertTrue(ledger.journal.isEmpty)
        XCTAssertFalse(ledger.canUndo)
    }

    /// The one-page path (`ownerId` nil) takes any erasure with or without a way, as in 1.2.3, and journals nothing.
    func testTheOnePagePathAsksNothing() {
        let week = WeekLayoutEngine.layout(WeekLayoutInput(focus: DayKey(year: 2026, month: 11, day: 2), events: [], inkBottoms: [:], now: now, weekStart: .monday))
        for known in [false, true] {
            let single = InkLedger(page: crowdedPage(weekA, count: 120), layout: week, deviceId: "span-test")
            _ = single.drawing()
            let lost = (0..<60).map { "s-\($0)" }
            var away = EraserWay()
            away.add(CGPoint(x: 5, y: 5), reach: reach)
            let change = single.applyCanvasChange(erasing(lost, from: single), allowRemovals: false, ways: known ? [away] : [])
            XCTAssertEqual(change.removedIds.count, 60)
            XCTAssertFalse(change.needsRebuild)
            XCTAssertTrue(single.journal.isEmpty)
        }
    }

    // MARK: What is saved

    /// The sweep leaves the page byte for byte as the lasso leaves it (選択 › 削除, which never had a limit) for the same lines at
    /// the same time, and the same journal: nothing new reaches the store or iCloud.
    func testTheSavedPageIsTheLassos() throws {
        let start = [crowdedPage(weekA, count: 90), crowdedPage(weekB, count: 20)]
        let lost = ids(0..<70, on: weekA) + ids(5..<20, on: weekB)
        let eraser = joinedLedger(start), lasso = joinedLedger(start)
        XCTAssertEqual(eraser.applyCanvasChange(erasing(lost, from: eraser), ways: [way(over: lost, in: eraser)]).removedIds.count, 85)
        XCTAssertEqual(lasso.removeStrokes(ids: lost).removedIds.count, 85)
        XCTAssertEqual(try InkPageCodec.encode(eraser.page), try InkPageCodec.encode(lasso.page))
        XCTAssertEqual(eraser.journal.map { [$0.at] + $0.removed.map(\.hashValue).sorted() }, lasso.journal.map { [$0.at] + $0.removed.map(\.hashValue).sorted() })
        XCTAssertEqual(eraser.journal.map(\.added.count), lasso.journal.map(\.added.count))
        XCTAssertEqual(eraser.drawing().strokes.count, lasso.drawing().strokes.count)
    }
}
