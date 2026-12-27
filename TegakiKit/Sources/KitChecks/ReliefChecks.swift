// KitChecks: the relief's pure tables of 1.8 (docs/R1_8_CONTRACT.md §2.1, §3.3, §3.5, §3.9, §3.11〜§3.13, §5.4; role K),
// section "relief (1.8)", over whole grids where the unit tests take rows: the colours (every 4-bit colour, past or not,
// with and without 「コントラストを上げる」: the text reaches 4.5:1 and 7:1 on its face, the face is 12 % / 6 %), the levels (one
// formula, monotone, the thickness tables), the hand (every combination of a grid of moves for hold-then-up, the header and
// the card, against the contract's rules written out here once more), the card's size, the band's writable row, the gather
// rules against 1.7's `DayContents` and `PaperItems` (pages of 1.0〜1.7's forms), the day table's saved form and launch plan,
// and the motion table's two columns. main.swift calls `runReliefChecks()` after `runCardPageChecks()`.
import Foundation
import CoreGraphics
import Layout
import InkModel

func runReliefChecks() {
    section("relief (1.8)")
    let before = passed + failures.count
    reliefPaletteChecks()
    reliefLevelChecks()
    reliefHandChecks()
    reliefCardSizeChecks()
    reliefBandChecks()
    reliefGatherChecks()
    reliefDayTableChecks()
    reliefMotionChecks()
    print("   \(passed + failures.count - before) checks in this section")
}

// MARK: - Colours

private func reliefPaletteChecks() {
    let digits = Array("0123456789abcdef")
    var faces = Set<String>()
    for r in digits {
        for g in digits {
            for b in digits {
                let hex = "#\(r)\(g)\(b)"
                for past in [false, true] {
                    let plain = ReliefPalette.tint(eventHex: hex, past: past, increasedContrast: false)
                    let strong = ReliefPalette.tint(eventHex: hex, past: past, increasedContrast: true)
                    check(ReliefPalette.contrastRatio(plain.text, plain.face) >= 4.5 && ReliefPalette.contrastRatio(strong.text, strong.face) >= 7,
                          "relief colours: \(hex) past \(past): the text reaches 4.5:1 and 7:1")
                    check(strong.face == plain.face && strong.edge == strong.text, "relief colours: \(hex) past \(past): the face stays, the edge is the text")
                    if !past { faces.insert(plain.face) }
                }
                // The face is the colour over #fffefc at 12 %, each channel rounded (written out here once more).
                let full = ReliefPalette.normalized(hex)!
                let want = reliefMix(full, "#fffefc", share: 0.12)
                checkEqual(ReliefPalette.tint(eventHex: hex, past: false, increasedContrast: false).face, want, "relief colours: the face of \(hex)")
            }
        }
    }
    check(faces.count > 1000, "relief colours: the faces keep the colours apart (\(faces.count) of 4096)")
    checkClose(CGFloat(ReliefPalette.contrastRatio(ReliefPalette.paper, ReliefPalette.deskDark)), 16.06, "relief colours: paper on the dark desk", tolerance: 0.01)
    checkClose(CGFloat(ReliefPalette.contrastRatio(ReliefPalette.deskLight, ReliefPalette.deskDark)), 14.29, "relief colours: the two desks", tolerance: 0.01)
}

/// `a` over `b` at `share`, each channel rounded (#rrggbb).
private func reliefMix(_ a: String, _ b: String, share: Double) -> String {
    func channels(_ hex: String) -> [Double] {
        let v = Int(hex.dropFirst(), radix: 16)!
        return [Double((v >> 16) & 0xff), Double((v >> 8) & 0xff), Double(v & 0xff)]
    }
    let x = channels(a), y = channels(b)
    let mixed = (0..<3).map { Int((x[$0] * share + y[$0] * (1 - share)).rounded()) }
    return String(format: "#%02x%02x%02x", mixed[0], mixed[1], mixed[2])
}

// MARK: - Levels

private func reliefLevelChecks() {
    var last = ReliefLevel.flat
    var score = -1.0
    while score <= 4 {
        let level = ReliefLevel.of(score: score)
        let want: ReliefLevel = score <= 0 ? .flat : score < 1 ? .one : score < 2.5 ? .two : .three
        checkEqual(level, want, "relief levels: of(\(score))")
        check(level >= last, "relief levels: of(\(score)) does not go down")
        checkEqual(ReliefLevel.ofEvent(score: score), max(.one, want), "relief levels: ofEvent(\(score))")
        last = level
        score += 0.125
    }
    // The day's score over a grid of counts, against 0.5 / 1 / 0.5.
    for events in 0...6 {
        for places in 0...4 {
            for items in 0...4 {
                let s = DayScore(events: events, inkPlaces: places, items: items)
                checkEqual(s.score, 0.5 * Double(events) + Double(places) + 0.5 * Double(items), "relief levels: day score \(events)/\(places)/\(items)")
            }
        }
    }
    for kind in PageKind.allCases {
        let t = ReliefLevel.thicknessTable(kind)
        check(t.count == 3 && t == t.sorted() && t[0] > 0, "relief levels: the \(kind) thickness table rises")
    }
    checkEqual(ReliefLevel.thicknessTable(.month), [3, 4.5, 6], "relief levels: month 3 / 4.5 / 6 lu (0r-59)")
}

// MARK: - The hand

private func reliefHandChecks() {
    // Hold, then up: every move of a grid at every time of a grid, against the rules of §3.3 written out once more.
    let offsets: [CGFloat] = [-60, -44, -30, -22, -12, -10, -9, -6, -5.9, -3, 0, 3, 5.9, 6, 9, 10, 12, 30]
    let times: [TimeInterval] = [0.05, 0.2, 0.249, 0.25, 0.3, 0.6]
    let origin = CGPoint(x: 300, y: 500)
    for t in times {
        for dx in offsets {
            for dy in offsets {
                var tracker = StopUpTracker()
                tracker.down(at: origin, time: 0, pencilDown: false, sincePencilUp: nil)
                let phase = tracker.move(to: CGPoint(x: origin.x + dx, y: origin.y + dy), time: t)
                let up = -dy, dist = hypot(dx, dy)
                let want: StopUpPhase
                if t < 0.25 {
                    want = dist >= 6 ? .failed : .waiting
                } else if up >= 10 && up >= abs(dx) * 1.5 {
                    want = .tilting(progress: min(1, up / 44))
                } else {
                    want = dist >= 10 ? .failed : .armed
                }
                checkEqual(phase, want, "relief hand: a move of (\(dx), \(dy)) at \(t) s")
                // The release from there.
                for speed: CGFloat in [0, 499, 500, 1200] {
                    var copy = tracker
                    let end = copy.up(at: CGPoint(x: origin.x + dx, y: origin.y + dy), velocity: CGVector(dx: 0, dy: -speed), time: t + 0.01)
                    let wantEnd: StopUpPhase
                    switch want {
                    case .tilting: wantEnd = up >= 44 || (up >= 22 && speed >= 500) ? .flipped : .settled
                    case .armed: wantEnd = .settled
                    case .waiting: wantEnd = t + 0.01 >= 0.25 ? .settled : .failed
                    default: wantEnd = .failed
                    }
                    checkEqual(end, wantEnd, "relief hand: released at (\(dx), \(dy)) after \(t) s at \(speed) pt/s")
                }
            }
        }
    }
    // The header's swipe and the card's dismiss over a grid of translations.
    let steps: [CGFloat] = [-120, -90, -70, -60, -40, -22, -21, 0, 21, 22, 40, 59, 60, 70, 89, 90, 120]
    for dx in steps {
        for dy in steps {
            let v = CGVector(dx: dx, dy: dy)
            checkEqual(HeaderSwipe.recognized(translation: v), -dy >= 22 && -dy >= abs(dx), "relief hand: the header at (\(dx), \(dy))")
            checkEqual(HeaderSwipe.fails(translation: v), dy >= 10 || (abs(dx) >= 10 && abs(dx) > -dy), "relief hand: the header fails at (\(dx), \(dy))")
            checkEqual(CardGesture.dismiss(fromHeader: v, velocity: .zero), dy > 0 && dy >= abs(dx) && dy >= 60, "relief hand: the header pulled (\(dx), \(dy))")
            checkEqual(CardGesture.dismiss(fromHeader: v, velocity: CGVector(dx: 0, dy: 500)), dy > 0 && dy >= abs(dx), "relief hand: the header flicked (\(dx), \(dy))")
            checkEqual(CardGesture.dismiss(fromContentAtTop: v), dy > 0 && dy >= abs(dx) && dy >= 90, "relief hand: the content pulled (\(dx), \(dy))")
            for vx: CGFloat in [-500, -400, 0, 400] {
                for startX: CGFloat in [10, 16, 500, 984, 990] {
                    for after: TimeInterval in [0.1, 0.4, 0.5] {
                        let got = CardGesture.swipe(translation: v, velocity: CGVector(dx: vx, dy: 0), startedAfter: after, startX: startX, screenWidth: 1000)
                        var want: CardStep?
                        let inside = startX >= 16 && startX <= 984 && after <= 0.4 && abs(dx) > abs(dy) * 2
                        let sameWay = (dx < 0 && vx < 0) || (dx > 0 && vx > 0)
                        if inside && (abs(dx) >= 70 || (abs(dx) >= 40 && sameWay && abs(vx) >= 400)) { want = dx < 0 ? .next : .previous }
                        checkEqual(got, want, "relief hand: the card swiped (\(dx), \(dy)) at \(vx) from \(startX) after \(after)")
                    }
                }
            }
        }
    }
    // The header's fail rule on a finer grid near its edges (10 pt down, 10 pt sideways with sideways > up).
    let near: [CGFloat] = [-14, -12, -10.5, -10, -9.9, -6, 0, 6, 9.9, 10, 10.5, 12, 14]
    for dx in near {
        for dy in near {
            let v = CGVector(dx: dx, dy: dy)
            checkEqual(HeaderSwipe.fails(translation: v), dy >= 10 || (abs(dx) >= 10 && abs(dx) > -dy), "relief hand: the header fails at (\(dx), \(dy))")
            check(!(HeaderSwipe.recognized(translation: v) && HeaderSwipe.fails(translation: v)), "relief hand: (\(dx), \(dy)) is not both recognised and failed")
        }
    }
    // The swallowed tap is tied to the touch (L289): every sequence of up to five steps against the rule written out here.
    enum Step: CaseIterable { case touch, swipe, tap }
    var sequences: [[Step]] = [[]]
    var longest: [[Step]] = [[]]
    for _ in 0..<5 {
        longest = longest.flatMap { s in Step.allCases.map { s + [$0] } }
        sequences += longest
    }
    checkEqual(sequences.count, 364, "relief hand: the swallow's sequences of up to five steps")
    for sequence in sequences {
        var swallow = HeaderSwallow()
        var mark = false
        for step in sequence {
            switch step {
            case .touch:
                swallow.touchBegan(); mark = false
            case .swipe:
                swallow.recognized(); mark = true
            case .tap:
                let want = mark
                mark = false
                checkEqual(swallow.tapArrived(), want, "relief hand: the swallow after \(sequence)")
            }
        }
        checkEqual(swallow.marked, mark, "relief hand: the mark after \(sequence)")
    }
    checkEqual(ReliefNumbers.headerFailDistance, 10, "relief hand: headerFailDistance 10 pt (RP-5)")
    checkEqual(ReliefNumbers.secondTapWithin, 0.3, "relief hand: secondTapWithin 0.3 s (L289)")
}

// MARK: - The card's size

private func reliefCardSizeChecks() {
    var w: CGFloat = 320
    while w <= 1420 {
        var h: CGFloat = 400
        while h <= 1420 {
            for content: CGFloat? in [nil, 100, 600, 3000] {
                let f = CardSize.frame(in: CGSize(width: w, height: h), contentHeight: content)
                let compact = w < 600
                let width = (compact ? w - 20 : min(720, w - 64)).rounded(.down)
                let maxH = (compact ? min(h - 24, 1000) : min(h * 0.86, 940)).rounded(.down)
                let height = content.map { min(maxH, max(470, $0.rounded(.up))) } ?? maxH
                checkEqual(f, CGRect(x: ((w - width) / 2).rounded(.down), y: ((h - height) / 2).rounded(.down), width: width, height: height),
                           "relief card: \(w)×\(h) content \(String(describing: content))")
            }
            h += 64
        }
        w += 44
    }
}

// MARK: - The band

private func reliefBandChecks() {
    var bottom: CGFloat = 0
    while bottom <= 260 {
        let h = BandInkLayout.writableHeight(inkBottom: bottom)
        let want = bottom + 12 <= 48 || bottom == 0 ? 48 : min(192, 48 + ((bottom + 12 - 48) / 24).rounded(.up) * 24)
        checkEqual(h, want, "relief band: the writable row for ink down to \(bottom) pt")
        bottom += 0.5
    }
    var day = DayKey(year: 2027, month: 1, day: 4)
    for _ in 0..<60 {
        let week = AllDayBandLayout.empty(kind: .week, days: (0..<7).map { day.adding(days: $0) })
        let cells = BandInkLayout.cells(of: week)
        checkEqual(BandInkLayout.pageId(of: week), CardPageKey.bandWeek(firstDay: day), "relief band: the page of the week of \(day)")
        checkEqual(cells.map(\.key), week.days.map(CardPageKey.bandCell), "relief band: the cells of the week of \(day)")
        var x: CGFloat = 64
        while x <= 1400 {
            checkEqual(BandInkLayout.inkCell(forCenterX: x, band: week)?.day, week.day(atPaperX: x), "relief band: x \(x) in the week of \(day)")
            x += 31.7
        }
        day = day.adding(days: 7)
    }
    for lanes in 0...8 {
        for zoom: CGFloat in [0.5, 1, 1.7, 3] {
            let m = BandInkLayout.metrics(kind: .week, laneCount: lanes, zoom: zoom, pageHeight: 900, inkBottomLu: 80)
            let bars = AllDayBandMetrics.metrics(kind: .week, laneCount: lanes, zoom: zoom, pageHeight: 900)
            check(m.bars == bars && m.contentHeight == bars.contentHeight + m.writable && m.visibleHeight == min(m.contentHeight, floor(0.35 * 900)),
                  "relief band: \(lanes) lanes at \(zoom): today's lanes, the row below, today's cap")
        }
    }
}

// MARK: - The gather rules against 1.7

private func reliefGatherChecks() {
    // Random pages of 1.0〜1.7's forms: InkGather's days of a page give the same pages as DayContents for every day.
    var rng = Rng(seed: 0x18_2026_1222)
    let colW = PaperSpec.weekColumnWidth
    let first = DayKey(year: 2027, month: 3, day: 1)
    for round in 0..<120 {
        var pages: [InkPage] = []
        let ids = ["y-2027", "m1-2027-03", "m1-2027-02", "w-2027-03-01", "w-2027-03-08", "d-2027-03-03", "d-2027-03-09"]
        for (n, id) in ids.enumerated() where rng.int(3) != 0 {
            var page = InkPage(pageId: id)
            for k in 0..<rng.int(4) {
                let cell: CellKey
                var x = CGFloat(rng.int(400))
                switch id.prefix(2) {
                case "y-": cell = [CellKey.yearDay(month: 3, day: 1 + rng.int(14)), .yearDay(month: 2, day: 29), .memo][rng.int(3)]
                case "m1": cell = [CellKey.day(first.adding(days: rng.int(14))), .memo][rng.int(2)]
                case "w-": cell = rng.int(4) == 0 ? .extra : .grid; x = CGFloat(rng.int(1500)) - 50
                default: cell = rng.int(2) == 0 ? .grid : .extra
                }
                page.add(InkStroke(id: String(format: "0f0e0d0c-0b0a-4000-9%03x-%012x", n, round * 10 + k), cell: cell, tool: .pen, color: "#1f2937",
                                   t: 1_800_000_000_000, dev: "kitchecks",
                                   points: [InkPoint(x: x, y: 100, dtMs: 0, sizeW: 2, sizeH: 2, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.5)]))
            }
            pages.append(page)
        }
        let gathered = pages.map { p in
            InkGather.Page(pageId: p.pageId, strokes: p.liveStrokes.map { InkGather.Stroke(id: $0.id, cell: $0.cell, bounds: $0.paperBounds(cellOrigin: .zero)) })
        }
        let table = ReliefDayTable(reading: pages)
        for d in 0..<14 {
            let key = first.adding(days: d)
            let contents = DayContents.make(day: key.description, events: [], pages: pages).inkPageIds
            checkEqual(InkGather.dayCard(key, pages: gathered, opener: .none, weekStart: .monday).inkPageIds, contents, "relief gather: round \(round), \(key)")
            checkEqual(table.day(key, weekStart: .monday).inkPageIds, contents, "relief gather: the table, round \(round), \(key)")
        }
    }
    // The week column is 1.7's item column at every x.
    var x: CGFloat = -100
    while x <= 1500 {
        checkEqual(first.adding(days: InkGather.weekColumn(atX: x)).description,
                   PaperItems.day(pageId: "w-2027-03-01", cell: "grid", rect: CGRect(x: x - 1, y: 0, width: 2, height: 2)), "relief gather: the week column at \(x)")
        x += colW / 9
    }
}

// MARK: - The day table

private func reliefDayTableChecks() {
    var pages: [InkPage] = []
    var day = DayKey(year: 2027, month: 1, day: 1)
    for n in 0..<300 {
        var page = InkPage(pageId: n % 3 == 0 ? CardPageKey.dayCard(day) : n % 3 == 1 ? "d-" + day.description : CardPageKey.bandDay(day))
        if n % 5 != 0 {
            page.add(InkStroke(id: String(format: "0f0e0d0c-0b0a-4000-9000-%012x", n), cell: n % 3 == 0 ? CardPageKey.dayNoteCell : n % 3 == 1 ? .grid : CardPageKey.bandDayCell,
                               tool: .pen, color: "#1f2937", t: 1_800_000_000_000, dev: "kitchecks",
                               points: [InkPoint(x: 10, y: 10, dtMs: 0, sizeW: 2, sizeH: 2, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.5)]))
        }
        pages.append(page)
        day = day.adding(days: 1)
    }
    let table = ReliefDayTable(reading: pages)
    checkEqual(table.pages.count, 300, "relief table: every read page has an entry")
    checkEqual(ReliefDayTable.decoded(table.encoded()), table, "relief table: the saved form reads back")
    let ids = pages.map(\.pageId)
    if case let .refresh(loaded, read, dropped) = ReliefDayTable.launchPlan(saved: table.encoded(), pageIds: ids + ["d-2028-01-01"]) {
        check(loaded == table && read == ["d-2028-01-01"] && dropped.isEmpty, "relief table: the launch reads only the new page (L288 2)")
    } else {
        check(false, "relief table: a saved table is read at launch")
    }
    checkEqual(ReliefDayTable.launchPlan(saved: Data("{\"v\":9,\"pages\":{}}".utf8), pageIds: ids), .rebuild(read: ids.sorted()), "relief table: another form is built again")
    let all = table.days(weekStart: .monday)
    checkEqual(all.count, 240, "relief table: 240 of the 300 days hold a line")
    for (key, value) in all {
        checkEqual(value.inkPageIds.count, 1, "relief table: \(key) holds one page")
    }
}

// MARK: - The motion

private func reliefMotionChecks() {
    let full = MotionPlan.make(reduceMotion: false), reduced = MotionPlan.make(reduceMotion: true)
    check(full.moves && !reduced.moves, "relief motion: the full form moves, the reduced one does not")
    checkEqual([full.open, full.close, full.turnEnd], [0.6, 0.47, 0.42], "relief motion: open 600 ms, close 470 ms, the turn ends at 420 ms")
    checkEqual([reduced.open, reduced.close, reduced.step], [0.18, 0.18, 0.18], "relief motion: the reduced form is the 0.18 s cross-fade")
    checkEqual(reduced.glow, full.glow, "relief motion: the glow stays when reduced")
    checkEqual(ReliefLevel.allCases.map(full.side), [0, 3, 5, 7], "relief motion: the side 3 / 5 / 7 px")
}
