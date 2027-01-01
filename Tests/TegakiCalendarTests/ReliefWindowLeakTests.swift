import InkModel
import Layout
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §3.9, §3.12, 0r-136, 0r-137): what is right while the window holds one page and wrong while it holds its
/// neighbours. Three pages of every kind around the turn of a year, each date with other events in every year, on every page and in every
/// month that shows it: a page looks and answers in the joined window as it does alone. Only the seam is the window's (the strong line
/// between two months, 0g-13).
@MainActor
final class ReliefWindowLeakTests: XCTestCase {
    private let calendar = DayKey.deviceCalendar
    private let newYear = DayKey(year: 2027, month: 1, day: 1)
    private var now: Date { newYear.startOfDay(in: calendar).addingTimeInterval(9.6 * 3600) }

    private func event(_ name: String, _ day: DayKey, _ hour: Double, _ hours: Double, allDay: Bool = false, _ color: Int) -> LayoutEvent {
        let start = day.startOfDay(in: calendar).addingTimeInterval(hour * 3600), colors = ["#2563eb", "#dc2626", "#16a34a", "#d97706", "#7c3aed"]
        return LayoutEvent(id: "\(name)@\(Int(start.timeIntervalSince1970))", title: name, allDay: allDay, start: start, end: start.addingTimeInterval(hours * 3600),
                           colorHex: colors[color % colors.count], calendarId: "c")
    }

    /// Yearly events, more of them and in other colours from year to year; every month's end crossed by a bar and by a night; a full winter.
    private var events: [LayoutEvent] {
        var out: [LayoutEvent] = []
        for year in 2026...2028 {
            for (n, day) in [DayKey(year: year, month: 1, day: 1), DayKey(year: year, month: 2, day: 1), DayKey(year: year, month: 6, day: 15), DayKey(year: year, month: 12, day: 31)].enumerated() {
                for k in 0..<((year + n) % 4) { out.append(event("yearly\(n)\(k)", day, 9 + 2 * Double(k), 1, year + n + k)) }
            }
            for month in 1...12 {
                let first = DayKey(year: year, month: month, day: 1)
                if month % 2 == 0 { out.append(event("bar\(month)", first.adding(days: -2), 0, 96, allDay: true, month + year)) }
                out.append(event("night\(month)", first.adding(days: -1), 23, 3, month + year))
            }
        }
        for n in -24...40 where n % 3 != 0 { out.append(event("day\(n)", newYear.adding(days: n), Double(abs(n * 5) % 20), 1.5, abs(n))) }
        return out
    }

    private struct Window {
        var layout: SpanLayout
        var ink: [InkPage]
        /// The style of these slots, as the screen makes it (`ReliefPaperInput`).
        var style: ([Int]) -> ReliefStyle
    }

    private func window(_ kind: PageKind) -> Window {
        let plan = SpanPlan(kind: kind, weekStart: .monday, deviceClass: .iPad11, orientation: .portrait), at = plan.index(containing: newYear), now = now
        let days = (at - 1...at + 1).map { PageNavigation.dayRange(kind, focus: plan.firstDay(at: $0), weekStart: .monday) }
        // As EventKit is asked: page by page, the year's pages for their all-day events only.
        let held = days.map { range in events.filter { $0.overlaps(range.start.startOfDay(in: calendar), range.end.startOfDay(in: calendar)) } }
        let pages: [any PageLayout] = (0..<3).map { slot in
            let first = plan.firstDay(at: at - 1 + slot), events = held[slot]
            switch kind {
            case .year: return YearLayoutEngine.layout(YearLayoutInput(year: first.year, events: events.filter(\.allDay), inkBottoms: [:], now: now))
            case .month: return MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: first.year, month: first.month), events: events, inkBottoms: [:], now: now))
            case .week: return WeekLayoutEngine.layout(WeekLayoutInput(focus: first, events: events, inkBottoms: [:], now: now))
            case .day: return DayLayoutEngine.layout(DayLayoutInput(day: first, events: events, inkBottoms: [:], now: now))
            }
        }
        // A line on every fifth day of a page (a faded day of a month too), counted for its neighbours' same day as well.
        let ink = pages.map { page in
            var ink = InkPage.empty(pageId: page.pageId)
            for (n, day) in ReliefPaperInput.days(of: page).enumerated() where n % 5 == 2 && (kind == .month || kind == .year) {
                let points = (0..<3).map { InkPoint(x: CGFloat(5 + $0), y: 5, dtMs: $0, sizeW: 3, sizeH: 3, opacity: 1, force: 1, azimuth: 0, altitude: 1) }
                ink.add(InkStroke(id: "line-\(n)", cell: kind == .month ? .day(day) : .yearDay(month: day.month, day: day.day), tool: .pen, color: "#1f2937", t: n + 1, points: points))
            }
            return ink
        }
        let table = ReliefDayTable(reading: ink)
        return Window(layout: SpanLayout(pages: pages, plan: plan, firstIndex: at - 1), ink: ink) { slots in
            var notes = ReliefEventNotes()
            for event in slots.flatMap({ held[$0] }) where kind == .year && !event.allDay { notes.addTimed(id: event.id, start: event.start, end: event.end, colorHex: event.colorHex) }
            let input = ReliefPaperInput(kind: kind, layouts: slots.map { pages[$0] }, ink: slots.map { ink[$0] },
                                         events: Dictionary(uniqueKeysWithValues: slots.map { (pages[$0].pageId, held[$0]) }), table: table, weekStart: .monday, notes: notes)
            return ReliefStyleMaker.style(ReliefStyleMaker.levels(input), kind: kind, days: input.days, now: now, display: ReliefDisplaySettings())
        }
    }

    /// The pixels of a page (2 px a point at zoom 0.25: half a pixel a unit), as the canvas's paper draws them.
    private func pixels(_ content: PaperContent, _ span: PaperSpan?, _ style: ReliefStyle, page: CGRect) throws -> [UInt8] {
        let view = PaperView(content: content), zoom: CGFloat = 0.25, whole = span?.size ?? content.size
        view.contentScaleFactor = 2
        view.relief = style
        view.span = span
        view.show(visible: page.applying(CGAffineTransform(scaleX: zoom, y: zoom)), zoom: zoom, contentSize: CGSize(width: whole.width * zoom, height: whole.height * zoom))
        let width = Int(page.width * zoom * 2), height = Int(page.height * zoom * 2)
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let ctx = try XCTUnwrap(CGContext(data: &bytes, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                          space: try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB)), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue))
        ctx.translateBy(x: 0, y: CGFloat(height))
        ctx.scaleBy(x: 2, y: -2)
        ctx.translateBy(x: view.contentWindow.minX - page.minX * zoom, y: view.contentWindow.minY)
        UIGraphicsPushContext(ctx)
        defer { UIGraphicsPopContext() }
        view.draw(view.bounds)
        return bytes
    }

    /// The pixels that are not the same. The strong line between two months lies on both of them (3 px), and a page further from 0 may round
    /// a colour another way (by 1 on iOS 27).
    private static func differences(_ a: [UInt8], _ b: [UInt8], width: Int) -> [Int] {
        a.withUnsafeBufferPointer { a in
            b.withUnsafeBufferPointer { b in
                var out: [Int] = []
                for row in stride(from: 0, to: min(a.count, b.count), by: width * 4)
                where memcmp(a.baseAddress! + row + 12, b.baseAddress! + row + 12, (width - 6) * 4) != 0 {
                    for at in stride(from: row + 12, to: row + (width - 3) * 4, by: 4)
                    where (at..<at + 4).contains(where: { abs(Int(a[$0]) - Int(b[$0])) > 8 }) { out.append(at / 4) }
                }
                return out
            }
        }
    }

    func testAPageLooksInTheWindowAsItDoesAlone() throws {
        for kind in [PageKind.year, .month, .week, .day] {
            let window = window(kind), span = try XCTUnwrap(PaperSpan.window(for: window.layout, focus: 1)), all = window.style([0, 1, 2])
            for (slot, page) in window.layout.pages.enumerated() {
                let rect = CGRect(origin: .zero, size: page.size), x = window.layout.origin(ofSlot: slot), what = "\(kind), \(page.pageId)"
                let alone = try pixels(XCTUnwrap(PaperSpan.paperContent(of: page)), nil, window.style([slot]), page: rect)
                let joined = try pixels(span.pages[1], span, all, page: rect.offsetBy(dx: x, dy: 0))
                let width = Int(page.size.width / 2), other = Self.differences(alone, joined, width: width)
                XCTAssertEqual(other.count, 0, "\(what): the first at \(other.first.map { "\($0 % width * 2), \($0 / width * 2) lu" } ?? "-")")
            }
        }
    }

    func testADayAnswersInTheWindowAsOnItsPageAlone() throws {
        for kind in [PageKind.year, .month, .week, .day] {
            let window = window(kind), all = ReliefDayMap(drawn: window.style([0, 1, 2]))
            for (slot, page) in window.layout.pages.enumerated() {
                let own = ReliefDayMap(drawn: window.style([slot])), x = window.layout.origin(ofSlot: slot)
                for i in 0..<900 {
                    let point = CGPoint(x: page.size.width * (CGFloat(i % 30) + 0.4) / 30, y: page.size.height * (CGFloat(i / 30) + 0.3) / 30)
                    func slab(_ layout: any PageLayout, _ point: CGPoint, _ days: ReliefDayMap) -> ReliefSlab? {
                        ReliefTap.slab(layout: layout, point: point, zoom: 0.5, smallScreen: false, allowFinger: false, currentMonth: 1, days: days)
                    }
                    let alone = slab(page, point, own), joined = slab(window.layout, CGPoint(x: point.x + x, y: point.y), all)
                    XCTAssertEqual(joined?.kind, alone?.kind, "\(kind), \(page.pageId), \(point)")
                    XCTAssertEqual(joined?.paperRect, alone?.paperRect.offsetBy(dx: x, dy: 0), "\(kind), \(page.pageId), \(point)")
                }
            }
        }
    }

    /// The card of a day tapped on any page of the window has that page's lines first (「このページ」), not the ones of the page in the
    /// middle, and never lists them among the other pages' (§3.9, RF-14).
    func testTheCardKnowsThePageItWasOpenedOn() {
        for kind in [PageKind.year, .month] {
            let window = window(kind), screen = (kind: kind, pageId: window.layout.pages[1].pageId)
            for (slot, page) in window.layout.pages.enumerated() {
                let x = window.layout.origin(ofSlot: slot) + page.size.width / 2
                for day in ReliefPaperInput.days(of: page) {
                    let opener = CalendarRootScreen.reliefOpener(.day(day, pressed: nil), on: window.layout, tapped: CGPoint(x: x, y: 100), screen: screen, weekStart: .monday)
                    XCTAssertEqual(opener, .cell(pageId: page.pageId), "\(day)")
                    let card = CardInk.dayCard(day, pages: window.ink, opener: opener, weekStart: .monday)
                    XCTAssertEqual(card.thisPage != nil, InkGather.inkDays(pageId: page.pageId, strokes: CardInk.gatherPage(window.ink[slot]).strokes).contains(day), "\(page.pageId) \(day)")
                    XCTAssertFalse(card.otherPages.contains { $0.pageId == page.pageId }, "\(page.pageId) \(day)")
                    // VoiceOver, the item's menu, ‹ ›: the finger was elsewhere, the day's own page of the window.
                    let own = PageNavigation.pageId(kind, focus: day, weekStart: .monday), elsewhere = CalendarRootScreen.reliefOpener(.day(day, pressed: nil), on: window.layout, tapped: nil, screen: screen, weekStart: .monday)
                    XCTAssertEqual(elsewhere, .cell(pageId: window.layout.pages.contains { $0.pageId == own } ? own : page.pageId), "\(day)")
                }
            }
        }
        XCTAssertEqual(CalendarRootScreen.reliefOpener(.day(DayKey(year: 2028, month: 6, day: 15), pressed: nil), on: window(.year).layout, tapped: CGPoint(x: 100, y: 100),
                                                       screen: (.year, "y-2027"), weekStart: .monday),
                       .cell(pageId: "y-2028"), "› went on to a year the finger was not on")
        let week = window(.week).layout, day = ReliefPaperInput.days(of: week.pages[2])[3]
        XCTAssertEqual(CalendarRootScreen.reliefOpener(.day(day, pressed: nil), on: week, tapped: nil, screen: (.week, week.pages[1].pageId), weekStart: .monday),
                       .paper(pageId: week.pages[2].pageId), "a date of the heading: its page lies behind the card")
        XCTAssertEqual(CalendarRootScreen.reliefOpener(.day(day, pressed: nil), on: nil, tapped: nil, screen: (.month, "m1-2027-01"), weekStart: .monday),
                       .cell(pageId: "m1-2027-01"), "one page")
    }
}
