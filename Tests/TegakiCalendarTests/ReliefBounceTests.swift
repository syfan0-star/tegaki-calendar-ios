import InkModel
import Layout
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §3.12 「書くと弾む」, §3.16 2; int3): which slabs bounce after writing, and when.
@MainActor
final class ReliefBounceTests: XCTestCase {
    private let day = DayKey(year: 2026, month: 10, day: 7)

    private func style(days: [DayKey: ReliefLevel] = [:], events: [String: ReliefLevel] = [:]) -> ReliefStyle {
        var style = ReliefStyle()
        style.dayLevels = days
        style.eventRelief = events.mapValues { EventRelief(level: $0) }
        return style
    }

    func testTheSlabsThatRose() {
        let next = day.adding(days: 1)
        XCTAssertEqual(ReliefRise.rises(from: style(days: [day: .one]), to: style(days: [day: .two, next: .one]), kind: .month),
                       [.day(day, pressed: nil), .day(next, pressed: nil)], "thicker, and a new one")
        XCTAssertEqual(ReliefRise.rises(from: style(days: [day: .two]), to: style(days: [day: .one]), kind: .month), [], "rubbed out")
        XCTAssertEqual(ReliefRise.rises(from: style(days: [day: .one], events: ["a": .one, "b": .two]),
                                        to: style(days: [day: .three], events: ["a": .two, "b": .two, "c": .three]), kind: .week),
                       [.event("a")], "the week's heading is no slab of the paper; an event that came is not one that grew")
    }

    func testTheyWaitForTheHand() {
        let slab = ReliefCardSubject.event("a")
        var book = ReliefRise()
        XCTAssertFalse(book.rose([slab], at: 10), "nobody touched: iCloud's")
        book.touched(at: 10)
        XCTAssertFalse(book.rose([slab], at: 14), "too long ago")
        XCTAssertTrue(book.rose([slab], at: 10.1))
        XCTAssertEqual(book.due(at: 10.2, touching: false).again ?? 0, 10.6, accuracy: 1e-9)
        book.touched(at: 10.5)
        XCTAssertNil(book.due(at: 10.7, touching: true).slabs.first, "the pen is down")
        XCTAssertEqual(book.due(at: 10.8, touching: false).again ?? 0, 11.1, accuracy: 1e-9, "another stroke: from its end")
        XCTAssertTrue(book.rose([slab], at: 10.9), "once in the row")
        XCTAssertEqual(book.due(at: 11.1, touching: false).slabs, [slab])
        XCTAssertEqual(book.due(at: 11.2, touching: false).slabs, [], "given once")
        XCTAssertNil(book.due(at: 11.2, touching: false).again)
        XCTAssertTrue(book.rose((0..<4).map { .event("\($0)") }, at: 11.3))
        XCTAssertEqual(book.due(at: 20, touching: false).slabs, [], "a change of the whole page")
    }

    func testTheBouncerLooksWhenTheHandRests() {
        let bouncer = ReliefBouncer()
        var now: TimeInterval = 100
        var later: [(at: TimeInterval, run: @MainActor () -> Void)] = []
        var popped: [CGRect] = []
        bouncer.now = { now }
        bouncer.after = { seconds, block in later.append((now + seconds, block)) }
        bouncer.place = { $0 == .event("a") ? CGRect(x: 1, y: 2, width: 30, height: 40) : nil }
        bouncer.pop = { popped.append($0) }
        func go(to time: TimeInterval) {
            while let next = later.enumerated().filter({ $0.element.at <= time }).min(by: { $0.element.at < $1.element.at }) {
                later.remove(at: next.offset)
                now = max(now, next.element.at)
                next.element.run()
            }
            now = time
        }
        bouncer.receive(.began(id: 1, kind: .pencil, at: .zero, time: now))
        bouncer.receive(.ended(id: 1, kind: .pencil, at: .zero, time: now, cancelled: false))
        bouncer.rose([.event("a"), .event("gone")])
        go(to: 100.3)
        bouncer.receive(.began(id: 2, kind: .pencil, at: .zero, time: now))
        go(to: 102)
        XCTAssertTrue(popped.isEmpty, "a long stroke")
        bouncer.receive(.ended(id: 2, kind: .pencil, at: .zero, time: now, cancelled: false))
        go(to: 102.5)
        XCTAssertTrue(popped.isEmpty)
        go(to: 103.5)
        XCTAssertEqual(popped, [CGRect(x: 1, y: 2, width: 30, height: 40)], "the one on the screen, once")
        bouncer.receive(.moved(id: 3, to: .zero))
        bouncer.rose([.event("a")])
        bouncer.stop()
        go(to: 110)
        XCTAssertEqual(popped.count, 1, "another page")
        XCTAssertTrue(later.isEmpty)
    }

    /// Only handwriting on the same paper tells: the same pages, events and boxes.
    func testOnlyWritingTells() {
        func page(_ lines: Int, id: String = "m1-2026-10") -> InkPage {
            var page = InkPage(pageId: id)
            for n in 0..<lines {
                page.add(InkStroke(id: "s\(n)", cell: .day(day), tool: .pen, color: "#000000", t: n, points: (0..<5).map { i in
                    InkPoint(x: 5 + CGFloat(i) * 6, y: 8, dtMs: i * 8, sizeW: 3, sizeH: 3, opacity: 1, force: 0.5, azimuth: 0, altitude: .pi / 2)
                }), at: n)
            }
            return page
        }
        let book = ReliefPaperBook(isOn: { true }, display: { ReliefDisplaySettings() }, center: NotificationCenter())
        var rose: [[ReliefCardSubject]] = []
        book.onRise = { rose.append($0) }
        var input = ReliefPaperInput(kind: .month, layouts: [MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [], inkBottoms: [:], now: day.startOfDay()))],
                                     ink: [page(0)], events: ["": []], table: nil, weekStart: .monday)
        XCTAssertNotNil(book.style(now: day.startOfDay()) { input })
        input.ink = [page(1)]
        _ = book.style(now: day.startOfDay()) { input }
        XCTAssertEqual(rose, [[.day(day, pressed: nil)]], "the first line")
        _ = book.style(now: day.startOfDay()) { input }
        XCTAssertEqual(rose.count, 1)
        input.ink = [page(0)]
        _ = book.style(now: day.startOfDay()) { input }
        XCTAssertEqual(rose.count, 1, "rubbed out")
        input.events = ["": [LayoutEvent(id: "e", title: "e", allDay: true, start: day.startOfDay(), end: day.adding(days: 1).startOfDay(), colorHex: "#2563eb", calendarId: "c")]]
        _ = book.style(now: day.startOfDay()) { input }
        XCTAssertEqual(rose.count, 1, "an event came: nobody wrote")
    }

    func testTheScreenWiresIt() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let raw = try String(contentsOf: root.appendingPathComponent("Sources/TegakiCalendar/Views/CalendarRootScreen.swift"), encoding: .utf8)
        let code = raw.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        for line in ["reliefPaper.onRise = { [bouncer = card.bouncer] slabs in if !ScreenshotMode.isActive { bouncer.rose(slabs) } }",
                     "card.bouncer.place = { [weak window] slab in window.flatMap { reliefPlace(of: slab, in: $0) } }",
                     "card.sink.receive(change, pencil: pencilRecency.pencil()) card.bouncer.receive(change)",
                     "card.level = { subject in reliefStyle(joined: paths.path != .onePage)?.level(of: subject) ?? .flat }",
                     "at: reliefStyle(joined: joined) == nil ? nil : reliefWindowRect(of: slab.paperRect))"] {
            XCTAssertEqual(code.components(separatedBy: line).count - 1, 1, line)
        }
    }
}
