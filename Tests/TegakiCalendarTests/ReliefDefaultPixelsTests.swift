import Layout
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.14, §5.2 14・15, §5.4 `ReliefDefaultPixelsTests`, RF-15, RF-16; role P): the default arguments
// draw today's picture. `PaperView` (every page kind, the joined window), `AllDayBandView` and `StickyHeaderView` with their
// default arguments are byte for byte the pictures with `relief: nil` (and `layer: .all`, `onDateFrames: nil`) written out, and
// a relief set and taken back draws today's paper again, each change one redraw. The desk's row is Z's class
// (`ReliefDefaultPixelsDeskTests`).

@MainActor
final class ReliefDefaultPixelsTests: XCTestCase {
    private let wednesday = DayKey(year: 2026, month: 10, day: 7)
    private var now: Date { wednesday.startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(11 * 3600) }

    // MARK: - Helpers

    private func bytes(_ cg: CGImage) -> [UInt8] {
        let width = cg.width
        let height = cg.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            guard let ctx = CGContext(
                data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return }
            ctx.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        return bytes
    }

    /// The pixels of two pictures that differ (a different size counts every pixel), so a failure does not print the bytes.
    private func differences(_ a: [UInt8], _ b: [UInt8]) -> Int {
        guard a.count == b.count else { return max(a.count, b.count) / 4 }
        var count = 0
        for i in stride(from: 0, to: a.count, by: 4) where a[i] != b[i] || a[i + 1] != b[i + 1] || a[i + 2] != b[i + 2] || a[i + 3] != b[i + 3] {
            count += 1
        }
        return count
    }

    private var hasScene: Bool {
        UIApplication.shared.connectedScenes.contains { $0 is UIWindowScene }
    }

    private func render(_ view: PaperView) throws -> [UInt8] {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        format.preferredRange = .standard
        let image = UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { _ in
            view.draw(view.bounds)
        }
        return bytes(try XCTUnwrap(image.cgImage))
    }

    private func render<V: View>(_ view: V, width: CGFloat) throws -> [UInt8] {
        let renderer = ImageRenderer(content: view.frame(width: width))
        renderer.scale = 1
        return bytes(try XCTUnwrap(renderer.cgImage, "ImageRenderer gave no picture"))
    }

    /// Hides the scroll edge effects UIKit gives a scroll view since iOS 26 (style `automatic`): in this test window the band's
    /// `ScrollView` carries one over its top ~24 pt, which `drawHierarchy` draws over the bars (`PaperSpanTests.renderOnScreen`).
    private func hideAutomaticScrollEdgeEffects(_ root: UIView) {
        guard #available(iOS 26.0, *) else { return }
        UIView.performWithoutAnimation {
            var views: [UIView] = [root]
            while let view = views.popLast() {
                views.append(contentsOf: view.subviews)
                guard let scroll = view as? UIScrollView else { continue }
                for effect in [scroll.topEdgeEffect, scroll.leftEdgeEffect, scroll.bottomEdgeEffect, scroll.rightEdgeEffect]
                where effect.style === UIScrollEdgeEffect.Style.automatic {
                    effect.isHidden = true
                }
                scroll.setNeedsLayout()
            }
            root.layoutIfNeeded()
        }
    }

    /// In a window of the test host's scene, drawn by `drawHierarchy` (the band holds a `ScrollView`); `ImageRenderer` outside
    /// the app (the Catalyst runner has no scene).
    private func renderBand<V: View>(_ view: V, size: CGSize) throws -> [UInt8] {
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else {
            return try render(view.frame(height: size.height), width: size.width)
        }
        let window = UIWindow(windowScene: scene)
        window.frame = CGRect(origin: .zero, size: size)
        let host = UIHostingController(rootView: view.frame(width: size.width, height: size.height, alignment: .topLeading).ignoresSafeArea())
        host.safeAreaRegions = []
        host.view.backgroundColor = .white
        window.rootViewController = host
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        host.view.frame = window.bounds
        host.view.setNeedsLayout()
        host.view.layoutIfNeeded()
        hideAutomaticScrollEdgeEffects(host.view)
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
        host.view.layoutIfNeeded()
        hideAutomaticScrollEdgeEffects(host.view)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        format.preferredRange = .standard
        let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            _ = host.view.drawHierarchy(in: CGRect(origin: .zero, size: size), afterScreenUpdates: true)
        }
        return bytes(try XCTUnwrap(image.cgImage))
    }

    private func timed(_ id: String, day: DayKey, from start: Int, to end: Int) -> LayoutEvent {
        let midnight = day.startOfDay(in: DayKey.deviceCalendar)
        return LayoutEvent(id: id, title: id, allDay: false, start: midnight.addingTimeInterval(TimeInterval(start * 60)),
                           end: midnight.addingTimeInterval(TimeInterval(end * 60)), colorHex: "#2563eb", calendarId: "c")
    }

    private func allDay(_ id: String, from first: DayKey, days: Int) -> LayoutEvent {
        LayoutEvent(id: id, title: id, allDay: true, start: first.startOfDay(in: DayKey.deviceCalendar),
                    end: first.adding(days: days).startOfDay(in: DayKey.deviceCalendar), colorHex: "#e67c73", calendarId: "c")
    }

    /// The four page kinds with events (timed, all day, one in progress at `now`) and a joined window of weeks.
    private func pages() throws -> [(name: String, content: PaperContent, span: PaperSpan?)] {
        let events = [timed("a", day: wednesday, from: 10 * 60, to: 12 * 60), timed("b", day: wednesday.adding(days: 1), from: 9 * 60, to: 9 * 60 + 20),
                      allDay("c", from: wednesday.adding(days: -1), days: 3)]
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: events, inkBottoms: [:], now: now))
        let week = WeekLayoutEngine.layout(WeekLayoutInput(focus: wednesday, events: events, inkBottoms: [:], now: now))
        let nextWeek = WeekLayoutEngine.layout(WeekLayoutInput(focus: wednesday.adding(days: 7), events: events, inkBottoms: [:], now: now))
        let day = DayLayoutEngine.layout(DayLayoutInput(day: wednesday, events: events, inkBottoms: [:], now: now))
        let year = YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: events, inkBottoms: [:], now: now))
        let weeks = try [week, nextWeek].map { try XCTUnwrap(PaperSpan.paperContent(of: $0)) }
        var lanes = AllDayBandLanes()
        let bands = lanes.bands(.week, days: weeks.flatMap { PaperSpan.days(of: $0) }, events: events, now: now, holidays: .japan)
        let joined = try XCTUnwrap(PaperSpan(pages: weeks, bands: bands, focus: 0))
        return [("month", try XCTUnwrap(PaperSpan.paperContent(of: month)), nil),
                ("week", .week(WeekPaperContent(layout: week)), nil),
                ("day", .day(DayPaperContent(layout: day)), nil),
                ("year", try XCTUnwrap(PaperSpan.paperContent(of: year)), nil),
                ("joined weeks", weeks[0], joined)]
    }

    private func shown(_ content: PaperContent, span: PaperSpan?, zoom: CGFloat) -> PaperView {
        let view = PaperView(content: content)
        view.span = span
        view.contentScaleFactor = 1
        let size = span?.size ?? content.size
        view.show(visible: CGRect(x: 0, y: 600 * zoom, width: 900, height: 700), zoom: zoom,
                  contentSize: CGSize(width: size.width * zoom, height: size.height * zoom))
        return view
    }

    // MARK: - The paper

    /// RF-15: `PaperView`'s default draws today's paper — byte for byte the view with `relief = nil` written out and the view
    /// whose relief was set and taken back; each change of `relief` is one redraw, the same value none. With the relief the
    /// picture is another (the relief is drawn at all).
    func testThePaperViewsDefaultIsTodaysPaper() throws {
        for page in try pages() {
            for zoom: CGFloat in [0.5, 1] {
                let what = "\(page.name) at \(zoom)"
                let plain = shown(page.content, span: page.span, zoom: zoom)
                XCTAssertNil(plain.relief, what)
                let written = shown(page.content, span: page.span, zoom: zoom)
                let requests = written.displayRequestCount
                written.relief = nil
                XCTAssertEqual(written.displayRequestCount, requests, "\(what): nil to nil draws nothing")
                let back = shown(page.content, span: page.span, zoom: zoom)
                let before = back.displayRequestCount
                back.relief = ReliefStyle(dayLevels: [wednesday: .three])
                XCTAssertEqual(back.displayRequestCount, before + 1, "\(what): set, one redraw")
                back.relief = ReliefStyle(dayLevels: [wednesday: .three])
                XCTAssertEqual(back.displayRequestCount, before + 1, "\(what): the same value, none")
                let raised = try render(back)
                back.relief = nil
                XCTAssertEqual(back.displayRequestCount, before + 2, "\(what): back to nil, one redraw")

                let a = try render(plain)
                XCTAssertFalse(a.isEmpty)
                XCTAssertEqual(differences(a, try render(written)), 0, "\(what): relief nil written out")
                XCTAssertEqual(differences(a, try render(back)), 0, "\(what): set and taken back")
                XCTAssertGreaterThan(differences(a, raised), 0, "\(what): the relief is drawn")
            }
        }
    }

    /// The PDF stays flat: `PDFPageRenderer` makes its own `PaperView`, whose relief is nil.
    func testANewPaperViewHasNoRelief() {
        let layout = DayLayoutEngine.layout(DayLayoutInput(day: wednesday, events: [], inkBottoms: [:], now: now))
        XCTAssertNil(PaperView(content: .day(DayPaperContent(layout: layout))).relief)
    }

    // MARK: - The band

    /// RF-16: `AllDayBandView`'s default (`relief` nil, `layer` `.all`) is byte for byte the band with both written out; the
    /// two layers are other pictures (`.columns` without the bars, `.bars` without the columns).
    func testTheBandsDefaultIsTodaysBand() throws {
        let days = (5...11).map { DayKey(year: 2026, month: 10, day: $0) }
        let bars = [AllDayBandBar(eventId: "e", title: "Trip", colorHex: "#2563eb", lane: 0, startCol: 0, endCol: 1, continuesLeft: false,
                                  continuesRight: false, minX: 64, maxX: 400),
                    AllDayBandBar(eventId: "f", title: "Away", colorHex: "#e67c73", lane: 1, startCol: 2, endCol: 6, continuesLeft: false,
                                  continuesRight: true, minX: 444, maxX: 1_400)]
        let band = AllDayBandLayout(kind: .week, days: days, tones: [.normal, .normal, .normal, .normal, .normal, .saturday, .sundayOrHoliday],
                                    paperWidth: 1_400, gutter: 64, columnMinX: (0..<7).map { 64 + CGFloat($0) * 190 }, columnWidth: 190,
                                    laneCount: 2, bars: bars, todayColumn: 2)
        for (zoom, width) in [(CGFloat(0.5), CGFloat(700)), (1, 1_000)] {
            let viewport = PaperViewport(offsetX: 0, zoom: zoom, width: width)
            let size = CGSize(width: width, height: 90)
            let plain = try renderBand(AllDayBandView(band: band, viewport: viewport, pageHeight: 400, onBarTap: { _ in }, onColumnTap: { _ in }),
                                       size: size)
            let written = try renderBand(AllDayBandView(band: band, viewport: viewport, pageHeight: 400, onBarTap: { _ in }, onColumnTap: { _ in },
                                                        relief: nil, layer: .all), size: size)
            XCTAssertEqual(differences(plain, written), 0, "at \(zoom): relief nil and layer .all written out")
            // `ImageRenderer` (no scene) does not draw the band's scroll view: the layers are told apart in the app's window only.
            guard hasScene else { continue }
            let columns = try renderBand(AllDayBandView(band: band, viewport: viewport, pageHeight: 400, onBarTap: { _ in }, onColumnTap: { _ in },
                                                        layer: .columns), size: size)
            XCTAssertGreaterThan(differences(plain, columns), 0, "at \(zoom): the columns' layer has no bars")
        }
    }

    // MARK: - The heading

    /// `StickyHeaderView`'s default (`relief` nil, `onDateFrames` nil) is byte for byte the heading with both written out, for
    /// the four kinds and the joined weeks; the relief is another picture.
    func testTheHeadingsDefaultIsTodaysHeading() throws {
        for page in try pages() {
            for width: CGFloat in [700, 1_000] {
                let what = "\(page.name) at \(width)"
                let viewport = PaperViewport(offsetX: 0, zoom: width / page.content.size.width, width: width)
                // `ImageRenderer` can draw a heading's first pictures a few pixels apart (the same arguments; seen on the month at
                // 700 pt in the Catalyst runner): three pictures first, then the ones compared.
                for _ in 0..<3 {
                    _ = try render(StickyHeaderView(paper: page.content, now: now, viewport: viewport, span: page.span,
                                                    onDayTap: { _ in }, onMonthTap: { _ in }), width: width)
                }
                let plain = try render(StickyHeaderView(paper: page.content, now: now, viewport: viewport, span: page.span,
                                                        onDayTap: { _ in }, onMonthTap: { _ in }), width: width)
                let written = try render(StickyHeaderView(paper: page.content, now: now, viewport: viewport, span: page.span,
                                                          onDayTap: { _ in }, onMonthTap: { _ in }, relief: nil, onDateFrames: nil), width: width)
                XCTAssertEqual(differences(plain, written), 0, "\(what): relief nil and onDateFrames nil written out")
                let raised = try render(StickyHeaderView(paper: page.content, now: now, viewport: viewport, span: page.span,
                                                         onDayTap: { _ in }, onMonthTap: { _ in }, relief: ReliefStyle()), width: width)
                // The month's weekday row keeps the system's grey (its row is not the paper's), so it is the same picture.
                if page.name != "month" {
                    XCTAssertGreaterThan(differences(plain, raised), 0, "\(what): the relief's colours")
                }
            }
        }
    }
}
