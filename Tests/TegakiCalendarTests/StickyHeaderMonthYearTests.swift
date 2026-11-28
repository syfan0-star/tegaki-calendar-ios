import Layout
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.4.3 (docs/R1_4_3_CONTRACT.md §3.8, §4.4, §10, §11.2 row P, §11.5 MP4; 0g-14, 0g-20; role P): the fixed heading of a window
// of joined months (`StickyHeaderView.spanMonthRow`). It is the months' own row — each page's weekday row on its 7 columns,
// never the week's — as tall as the one page's `monthRow`, and each table carries its month's label: the title's month
// (`DateText.monthName(m, .full, …)`), its short name or the number when the column is narrow, none when even that does not fit
// (one form for the whole row, `monthLabelForm`); a table that went out to the left keeps its label at the screen's left edge
// until the next table's label pushes it out (`monthLabelX`); each label is one heading element for VoiceOver, read once.
//
// The rows are drawn the way the frozen PaperSpanTests draws the heading (`ImageRenderer` at 1 px per point). The zooms are the
// month's: the iPhone 17 in portrait opens at 402 / 1,400 (57.4 pt columns), the 11-inch iPad in landscape at 640 / 1,050
// (1,210 × 640 pt), the 13-inch at 830 / 1,050 and its 等倍 1,366 / 1,400.
//
// D1y (§3.8, §5.3, §10, 0g-20, 0g-22, MP4 for the year): the heading of a window of joined years (`spanYearRow`) is the years'
// own row — each page's date column and its twelve month names (`yearRow`'s, the page's own `content.monthNames` in ja) from
// its origin, never the week's — as tall as the one page's `yearRow`, and each page carries its year's label over its date
// column (56 lu × zoom): the year's number 「2027」, its last two digits 「’27」 when the column is narrow, none when even that
// does not fit; a page that went out to the left keeps its label at the screen's left edge until the next page's label pushes
// it out (`yearLabelX`, the month's rule on 1,400 lu pages); each label is one heading element read once. The year's zooms
// (§5.3, §5.4): the 13-inch iPad in portrait opens at 0.6183, the 11-inch at 0.5134, the iPhone 17 in portrait at 0.2871
// (402 / 1,400), the capped iPhone in landscape at 0.1786 (iPhone 17) and 0.1983 (18 Pro Max).
//
// D1y decision 6 (docs/R1_4_3.md, the D1y section): a heading text of a joined row — a year's month name, a month's weekday — that a label (stuck at
// the left edge or pushed out) would cover in part is not drawn at all (`coveredYearNames`, `coveredWeekdays`), so no half
// glyph is left beside the label (the full run's 「’25月」 and 「2’25」); a label at its own place covers nothing, the one page's
// rows never change, and a hidden text keeps its cell, its button and its spoken words.

@MainActor
final class StickyHeaderMonthYearTests: XCTestCase {
    /// 2026-11-11, a Wednesday, 10:00: no month of the window is shown with a label of today.
    private let now = DayKey(year: 2026, month: 11, day: 11).startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(10 * 3600)

    private let iPhonePortrait: CGFloat = 402.0 / 1_400
    private let iPad11Landscape: CGFloat = 640.0 / 1_050
    private let iPad13Landscape: CGFloat = 830.0 / 1_050
    private let iPad13LandscapeFit: CGFloat = 1_366.0 / 1_400

    // MARK: - Helpers

    private func month(_ year: Int, _ month: Int, weekStart: WeekStart = .monday) throws -> PaperContent {
        let layout = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: year, month: month), events: [], inkBottoms: [:], now: now,
                                                               weekStart: weekStart))
        return try XCTUnwrap(PaperSpan.paperContent(of: layout))
    }

    /// October, November and December 2026 joined, the focus on November.
    private func window(weekStart: WeekStart = .monday) throws -> PaperSpan {
        let pages = [try month(2026, 10, weekStart: weekStart), try month(2026, 11, weekStart: weekStart), try month(2026, 12, weekStart: weekStart)]
        return try XCTUnwrap(PaperSpan(pages: pages, bands: [], focus: 1))
    }

    private struct Bitmap {
        var bytes: [UInt8]
        var width: Int
        var height: Int

        func pixel(_ x: Int, _ y: Int) -> (r: Int, g: Int, b: Int) {
            let i = (y * width + x) * 4
            guard x >= 0, y >= 0, x < width, y < height, i + 2 < bytes.count else { return (-1, -1, -1) }
            return (Int(bytes[i]), Int(bytes[i + 1]), Int(bytes[i + 2]))
        }

        /// The pixels of x × all rows darker than 170 in every channel: the label's `ink2` (#4b5563) and the weekdays'
        /// primary, not the row's background (#f2f2f7) or its separator (#c6c6c8, half a point).
        func darkPixels(x: Range<Int>) -> Int {
            var count = 0
            for yy in 0..<height {
                for xx in x {
                    let p = pixel(xx, yy)
                    if p.r >= 0, p.r < 170, p.g < 170, p.b < 170 { count += 1 }
                }
            }
            return count
        }

        /// The pixels of the two bitmaps' column ranges (same width, every row of the shorter) that differ by more than
        /// `tolerance` in a channel.
        static func differences(_ a: Bitmap, x0: Int, _ b: Bitmap, x1: Int, width: Int, tolerance: Int = 0) -> Int {
            var count = 0
            for y in 0..<min(a.height, b.height) {
                for x in 0..<width {
                    let p = a.pixel(x0 + x, y)
                    let q = b.pixel(x1 + x, y)
                    if abs(p.r - q.r) > tolerance || abs(p.g - q.g) > tolerance || abs(p.b - q.b) > tolerance { count += 1 }
                }
            }
            return count
        }
    }

    /// A SwiftUI view laid out at `width` (its own height) and drawn at `scale` px per point (1: PaperSpanTests' `render`).
    private func render<V: View>(_ view: V, width: CGFloat, scale: CGFloat = 1) throws -> Bitmap {
        let renderer = ImageRenderer(content: view.frame(width: width))
        renderer.scale = scale
        let cg = try XCTUnwrap(renderer.cgImage, "ImageRenderer gave no picture")
        var bytes = [UInt8](repeating: 0, count: cg.width * cg.height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            guard let ctx = CGContext(
                data: buffer.baseAddress, width: cg.width, height: cg.height, bitsPerComponent: 8, bytesPerRow: cg.width * 4,
                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return }
            // No flip: the image's top row lands in the first row of the buffer (PaperViewTests).
            ctx.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
        }
        return Bitmap(bytes: bytes, width: cg.width, height: cg.height)
    }

    private func heading(_ paper: PaperContent, _ viewport: PaperViewport, span: PaperSpan? = nil, language: UILanguage = L.language) -> StickyHeaderView {
        StickyHeaderView(paper: paper, now: now, viewport: viewport, span: span, language: language, onDayTap: { _ in }, onMonthTap: { _ in })
    }

    /// The widest weekday of the month's row in `language` (Monday first), as the row measures it.
    private func weekdayPoints(_ language: UILanguage, weekStart: WeekStart = .monday) -> CGFloat {
        StickyHeaderView.monthWeekdayPoints(PaperWords.monthHeaderWeekdays(language, weekStart: weekStart))
    }

    private func form(_ zoom: CGFloat, _ language: UILanguage) -> StickyHeaderView.MonthLabelForm? {
        StickyHeaderView.monthLabelForm(columnPoints: PaperSpec.monthColumnWidth * zoom, weekdayPoints: weekdayPoints(language), language: language)
    }

    /// The widest label of the twelve months in `form` (pt).
    private func widest(_ form: StickyHeaderView.MonthLabelForm, _ language: UILanguage) -> CGFloat {
        (1...12).map { StickyHeaderView.monthLabelWidth(StickyHeaderView.monthLabelText(month: $0, form: form, language: language)) }.max() ?? 0
    }

    // MARK: - The row (MP4)

    /// MP4, §3.8, 0g-20: the joined months draw their own row: at zoom 0.5 (100 pt columns) every page's weekday columns 2–7
    /// are, pixel for pixel, the one page's `monthRow` of that month, each page from its origin (x = k × 700 pt), and the row is
    /// as tall as the one page's — the week's row (`spanWeekRow`, 48 pt cells) would be taller and would draw dates. The first
    /// column of each page carries the label, which the one page's row does not have.
    func testTheJoinedMonthsDrawTheMonthsRowFromEachOrigin() throws {
        let joined = try window()
        let zoom: CGFloat = 0.5
        let page = PaperSpec.monthWidth * zoom
        let row = try render(heading(joined.pages[1], PaperViewport(offsetX: 0, zoom: zoom, width: 3 * page), span: joined), width: 3 * page)
        let column = Int(PaperSpec.monthColumnWidth * zoom)
        XCTAssertEqual(column, 100)
        for slot in 0..<3 {
            let alone = try render(heading(joined.pages[slot], PaperViewport(offsetX: 0, zoom: zoom, width: page)), width: page)
            XCTAssertGreaterThan(alone.height, 15, "slot \(slot)")
            XCTAssertLessThan(alone.height, 48, "the month's weekday row, not the week's 48 pt cells")
            XCTAssertEqual(row.height, alone.height, "slot \(slot): the joined row is as tall as the one page's")
            let origin = slot * Int(page)
            XCTAssertEqual(Bitmap.differences(row, x0: origin + column, alone, x1: column, width: Int(page) - column, tolerance: 8), 0,
                           "slot \(slot): the weekday columns 2–7 at the page's origin are the one page's")
            // The label 「10月」…「12月」 in the first column, left of its weekday 「月」 (centred at 50 pt, about 12 pt wide).
            XCTAssertGreaterThan(row.darkPixels(x: (origin + 2)..<(origin + 38)), 0, "slot \(slot): the month's label")
            XCTAssertEqual(alone.darkPixels(x: 2..<38), 0, "slot \(slot): the one page's row has no label")
        }
    }

    /// §3.8 (the paper area and the opening zoom are the one page's): the joined row is exactly as tall as the one page's
    /// `monthRow` at every month zoom — the iPhone's opening (labels as numbers or none), the iPads' in landscape (short or full
    /// names), 1 and a narrow 0.1 (no label) — with the label's language ja, en or de, scrolled or not: the labels lie over the
    /// row and never make it taller.
    func testTheJoinedRowIsAsTallAsTheOnePagesRow() throws {
        let joined = try window()
        var compared = 0
        for zoom in [iPhonePortrait, iPad11Landscape, iPad13Landscape, iPad13LandscapeFit, 1, 0.1] {
            let width = (PaperSpec.monthWidth * zoom).rounded(.up)
            let alone = try render(heading(joined.pages[1], PaperViewport(offsetX: 0, zoom: zoom, width: width)), width: width)
            XCTAssertGreaterThan(alone.height, 15)
            for language in [UILanguage.ja, .en, .de] {
                for offset in [CGFloat(0), (PaperSpec.monthWidth * zoom * 0.6).rounded()] {
                    let viewport = PaperViewport(offsetX: offset, zoom: zoom, width: width)
                    let row = try render(heading(joined.pages[1], viewport, span: joined, language: language), width: width)
                    XCTAssertEqual(row.height, alone.height, "zoom \(zoom), \(language.rawValue), offset \(offset)")
                    compared += 1
                }
            }
        }
        XCTAssertEqual(compared, 6 * 3 * 2)
    }

    // MARK: - The label's words (§4.4)

    /// §4.4, 0g-14: the label is the title's month — `DateText.monthName(m, .full, language)`, which the month page's title
    /// (`PageNavigation.title(.month, …)`) holds: ja 「11月」 of 「2026年11月」, en and de "November" of "November 2026" — then the
    /// short name and the number alone, no new string. VoiceOver reads the full name whatever the form.
    func testTheLabelIsTheTitlesMonth() throws {
        for language in [UILanguage.ja, .en, .de] {
            for m in 1...12 {
                let full = StickyHeaderView.monthLabelText(month: m, form: .full, language: language)
                XCTAssertEqual(full, DateText.monthName(m, .full, language))
                XCTAssertFalse(full.isEmpty)
                let title = PageNavigation.title(.month, focus: DayKey(year: 2026, month: m, day: 15), language: language)
                XCTAssertTrue(title.contains(full), "\(language.rawValue) \(m): \(full) in the title \(title)")
                XCTAssertEqual(StickyHeaderView.monthLabelText(month: m, form: .short, language: language), DateText.monthName(m, .short, language))
                XCTAssertEqual(StickyHeaderView.monthLabelText(month: m, form: .number, language: language), String(m))
            }
        }
        XCTAssertEqual(StickyHeaderView.monthLabelText(month: 11, form: .full, language: .ja), "11月")
        XCTAssertEqual(StickyHeaderView.monthLabelText(month: 11, form: .number, language: .ja), "11")

        let joined = try window()
        for language in [UILanguage.ja, .en, .de] {
            for zoom in [iPhonePortrait, iPad11Landscape, iPad13LandscapeFit] {
                let viewport = PaperViewport(offsetX: 0, zoom: zoom, width: 3 * PaperSpec.monthWidth * zoom)
                let labels = StickyHeaderView.monthLabels(joined, viewport: viewport, language: language, weekdayPoints: weekdayPoints(language))
                for label in labels {
                    XCTAssertEqual(label.spoken, DateText.monthName(label.month.month, .full, language), "\(language.rawValue) at \(zoom)")
                    let form = try XCTUnwrap(self.form(zoom, language))
                    XCTAssertEqual(label.text, StickyHeaderView.monthLabelText(month: label.month.month, form: form, language: language))
                }
            }
        }
    }

    /// §4.4 (the narrow screen), §11.2: one form for the whole row, the first whose widest month fits beside the weekday — the
    /// full name, then the short one, then the number, then none — measured in ja, en and de:
    /// - the 13-inch iPad in landscape at 等倍 (195 pt columns): the full name in all three; at its opening (158 pt) the full
    ///   name in ja, the full or the short one in en and de;
    /// - the 11-inch iPad in landscape at its opening (122 pt): ja 「11月」, en "Nov" and de "Nov." (or whatever its short name
    ///   is): "September" does not fit;
    /// - the iPhone in portrait at its opening (57.4 pt): the number in ja (「11」 beside 「月」), none in en ("Wed" leaves 14 pt),
    ///   the number or none in de;
    /// - 20 pt columns: none.
    /// The form changes exactly where the widest month of a form fits, and never goes back to a longer one on a narrower column.
    func testTheLabelShrinksToTheNumberThenGoes() throws {
        for language in [UILanguage.ja, .en, .de] {
            XCTAssertEqual(form(iPad13LandscapeFit, language), .full, "\(language.rawValue): the 13-inch iPad's 等倍")
            XCTAssertNil(form(20 / PaperSpec.monthColumnWidth, language), "\(language.rawValue): 20 pt columns")
        }
        XCTAssertEqual(form(iPad13Landscape, .ja), .full)
        XCTAssertTrue([.full, .short].contains(form(iPad13Landscape, .en)), "\(String(describing: form(iPad13Landscape, .en)))")
        XCTAssertTrue([.full, .short].contains(form(iPad13Landscape, .de)), "\(String(describing: form(iPad13Landscape, .de)))")
        XCTAssertEqual(form(iPad11Landscape, .ja), .full)
        XCTAssertEqual(form(iPad11Landscape, .en), .short)
        XCTAssertEqual(form(iPad11Landscape, .de), .short)
        XCTAssertEqual(PaperSpec.monthColumnWidth * iPhonePortrait, 57.43, accuracy: 0.01)
        XCTAssertEqual(form(iPhonePortrait, .ja), .number)
        XCTAssertNil(form(iPhonePortrait, .en))
        XCTAssertTrue([nil, .number].contains(form(iPhonePortrait, .de)), "\(String(describing: form(iPhonePortrait, .de)))")

        let order: [StickyHeaderView.MonthLabelForm?] = [nil, .number, .short, .full]
        for language in [UILanguage.ja, .en, .de] {
            let weekday = weekdayPoints(language)
            // Where each form starts to fit: inset + widest ≤ (column − weekday) / 2 − gap.
            for candidate in StickyHeaderView.MonthLabelForm.allCases {
                let threshold = 2 * (StickyHeaderView.monthLabelInset + widest(candidate, language) + StickyHeaderView.monthLabelGap) + weekday
                let at = StickyHeaderView.monthLabelForm(columnPoints: threshold + 0.001, weekdayPoints: weekday, language: language)
                let below = StickyHeaderView.monthLabelForm(columnPoints: threshold - 0.001, weekdayPoints: weekday, language: language)
                XCTAssertNotNil(at, "\(language.rawValue) \(candidate)")
                XCTAssertGreaterThanOrEqual(order.firstIndex(of: at) ?? -1, order.firstIndex(of: candidate) ?? 99,
                                            "\(language.rawValue): \(candidate) or a longer form fits at \(threshold) pt")
                if at == candidate {
                    XCTAssertNotEqual(below, candidate, "\(language.rawValue): \(candidate) does not fit below \(threshold) pt")
                }
            }
            var last = -1
            for tenth in stride(from: 100, through: 2_600, by: 5) {
                let found = StickyHeaderView.monthLabelForm(columnPoints: CGFloat(tenth) / 10, weekdayPoints: weekday, language: language)
                let rank = try XCTUnwrap(order.firstIndex(of: found))
                XCTAssertGreaterThanOrEqual(rank, last, "\(language.rawValue) at \(CGFloat(tenth) / 10) pt: never back to a shorter form")
                last = rank
            }
            XCTAssertEqual(last, 3, "\(language.rawValue): the full name at 260 pt")
        }
        // Unusable widths: no label.
        XCTAssertNil(StickyHeaderView.monthLabelForm(columnPoints: .nan, weekdayPoints: 12, language: .ja))
        XCTAssertNil(StickyHeaderView.monthLabelForm(columnPoints: 0, weekdayPoints: 12, language: .ja))
        XCTAssertNil(StickyHeaderView.monthLabelForm(columnPoints: 200, weekdayPoints: .infinity, language: .ja))
    }

    // MARK: - Sticking (§4.4)

    /// §4.4: a label stands 2 pt right of its table's left edge; once that edge has gone out to the left it stays 2 pt from the
    /// screen's left edge while its table is on screen, until the next table's label, coming in at the boundary, pushes it out
    /// (it never passes its own table's right edge less 2 pt); a table off the screen has none. On screen (the 11-inch iPad's
    /// landscape opening, 853 pt pages) the stuck label is drawn at the left edge.
    func testALabelSticksToTheLeftEdgeUntilTheNextPushesItOut() throws {
        let zoom = iPad11Landscape
        let page = PaperSpec.monthWidth * zoom
        let width: CGFloat = 1_210
        let w: CGFloat = 30
        let inset = StickyHeaderView.monthLabelInset
        func x(_ slot: Int, _ offset: CGFloat, width: CGFloat = 1_210) -> CGFloat? {
            StickyHeaderView.monthLabelX(slot: slot, labelWidth: w, viewport: PaperViewport(offsetX: offset, zoom: zoom, width: width))
        }
        // At rest: each label at its table's left edge.
        XCTAssertEqual(try XCTUnwrap(x(0, 0)), inset, accuracy: 1e-9)
        XCTAssertEqual(try XCTUnwrap(x(1, 0)), page + inset, accuracy: 1e-9)
        XCTAssertNil(x(2, 0), "the third table has not come in (it starts at \(2 * page) pt)")
        // The first table 300 pt out to the left: its label sticks, the second follows its table.
        XCTAssertEqual(try XCTUnwrap(x(0, 300)), inset, accuracy: 1e-9)
        XCTAssertEqual(try XCTUnwrap(x(1, 300)), page - 300 + inset, accuracy: 1e-9)
        // The first table's right edge at 20 pt: its label is pushed (its right edge 2 pt short of the boundary).
        let pushed = page - 20
        XCTAssertEqual(try XCTUnwrap(x(0, pushed)), 20 - inset - w, accuracy: 1e-9)
        XCTAssertEqual(try XCTUnwrap(x(1, pushed)), 20 + inset, accuracy: 1e-9)
        XCTAssertLessThanOrEqual(try XCTUnwrap(x(0, pushed)) + w, try XCTUnwrap(x(1, pushed)) - 2 * inset + 1e-9, "no overlap")
        // Its table gone (its right edge at 0, then left of it): no label; the next one sticks.
        XCTAssertNil(x(0, page))
        XCTAssertNil(x(0, page + 50))
        XCTAssertEqual(try XCTUnwrap(x(1, page + 50)), inset, accuracy: 1e-9)
        // The last table of the window keeps its label inside it too; one wider than the screen sticks.
        XCTAssertEqual(try XCTUnwrap(x(2, 2 * page + 100)), inset, accuracy: 1e-9)
        XCTAssertEqual(try XCTUnwrap(x(2, 3 * page - 20)), 20 - inset - w, accuracy: 1e-9)
        // A paper narrower than the screen, centred (negative offset): at its table's edge.
        XCTAssertEqual(try XCTUnwrap(x(0, -100, width: 4_000)), 100 + inset, accuracy: 1e-9)
        // Off the right edge, a table too narrow for its label, unusable values: none.
        XCTAssertNil(x(1, -width))
        XCTAssertNil(StickyHeaderView.monthLabelX(slot: 0, labelWidth: w, viewport: PaperViewport(offsetX: 0, zoom: 0.02, width: width)))
        XCTAssertNil(StickyHeaderView.monthLabelX(slot: 0, labelWidth: w, viewport: PaperViewport(offsetX: .nan, zoom: zoom, width: width)))
        XCTAssertNil(StickyHeaderView.monthLabelX(slot: 0, labelWidth: 0, viewport: PaperViewport(offsetX: 0, zoom: zoom, width: width)))

        // The labels of the window move with it.
        let joined = try window()
        let weekday = weekdayPoints(.ja)
        let rest = StickyHeaderView.monthLabels(joined, viewport: PaperViewport(offsetX: 0, zoom: zoom, width: width), language: .ja, weekdayPoints: weekday)
        XCTAssertEqual(rest.map(\.slot), [0, 1])
        XCTAssertEqual(rest.map(\.text), ["10月", "11月"])
        // Scrolled by 250 pt (October's third weekday centred at 55 pt, clear of the label): October's label sticks.
        let scrolled = StickyHeaderView.monthLabels(joined, viewport: PaperViewport(offsetX: 250, zoom: zoom, width: width), language: .ja, weekdayPoints: weekday)
        XCTAssertEqual(scrolled.map(\.slot), [0, 1], "December's table starts at \(2 * page - 250) pt")
        XCTAssertEqual(scrolled.first?.x ?? -1, inset, accuracy: 1e-9, "October's label sticks")
        XCTAssertEqual(scrolled.last?.x ?? -1, page - 250 + inset, accuracy: 1e-9)

        // On screen: October's label is drawn at the left edge, where October's first weekday cells have gone.
        let row = try render(heading(joined.pages[1], PaperViewport(offsetX: 250, zoom: zoom, width: width), span: joined, language: .ja), width: width)
        let label = try XCTUnwrap(scrolled.first)
        let under = Int(inset.rounded(.up))..<Int((inset + label.width).rounded(.down))
        XCTAssertGreaterThan(row.darkPixels(x: under), 0, "the stuck label")
        let still = try render(heading(joined.pages[1], PaperViewport(offsetX: 250, zoom: zoom, width: width)), width: width)
        XCTAssertEqual(still.darkPixels(x: under), 0, "November's one page scrolled by 250 pt has nothing there")
    }

    // MARK: - VoiceOver (§10)

    /// §10: each label is one heading element that reads the title's month; a label stuck at the left edge is its own table's
    /// label moved (one per page, never a copy), so VoiceOver reads it once. A window of one page, a window of weeks and the one
    /// page's heading have no label.
    func testEachLabelIsOneHeadingReadOnce() throws {
        let joined = try window()
        let zoom = iPad11Landscape
        let page = PaperSpec.monthWidth * zoom
        for language in [UILanguage.ja, .en, .de] {
            let weekday = weekdayPoints(language)
            for step in 0...40 {
                let offset = CGFloat(step) * page / 16 - page / 4
                let viewport = PaperViewport(offsetX: offset, zoom: zoom, width: 1_210)
                let labels = StickyHeaderView.monthLabels(joined, viewport: viewport, language: language, weekdayPoints: weekday)
                XCTAssertEqual(Set(labels.map(\.slot)).count, labels.count, "\(language.rawValue) at \(offset): one label per page")
                XCTAssertEqual(labels.map(\.slot), labels.map(\.slot).sorted())
                for label in labels {
                    guard case .month(let content) = joined.pages[label.slot] else { return XCTFail("a month") }
                    XCTAssertEqual(label.month, content.layout.month, "the label is its own page's")
                    XCTAssertEqual(label.spoken, DateText.monthName(content.layout.month.month, .full, language))
                    XCTAssertGreaterThan(label.x + label.width, 0)
                    XCTAssertLessThan(label.x, viewport.width)
                }
                for (a, b) in zip(labels, labels.dropFirst()) {
                    XCTAssertLessThanOrEqual(a.x + a.width, b.x + 1e-9, "\(language.rawValue) at \(offset): labels never overlap")
                }
            }
        }
        let viewport = PaperViewport(offsetX: 0, zoom: zoom, width: 1_210)
        let one = try XCTUnwrap(PaperSpan(pages: [try month(2026, 11)], bands: [], focus: 0))
        XCTAssertEqual(StickyHeaderView.monthLabels(one, viewport: viewport, language: .ja, weekdayPoints: 12), [], "a window of one page")

        // The label's view: one element, a heading, that reads `spoken` (the source of StickyHeaderView.swift, as the screen's
        // guarded lines are read by the frozen tests).
        let repository = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let source = try String(contentsOf: repository.appendingPathComponent("Sources/TegakiCalendar/Views/StickyHeaderView.swift"), encoding: .utf8)
        let flat = source.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }.joined(separator: " ")
        func count(_ text: String, in text2: String) -> Int { text2.components(separatedBy: text).count - 1 }
        let view = try XCTUnwrap(flat.components(separatedBy: "private struct SpanMonthLabelView: View {").dropFirst().first?
            .components(separatedBy: "extension YearMonth").first, "the label's view")
        XCTAssertEqual(count(".accessibilityElement(children: .ignore) .accessibilityLabel(label.spoken) .accessibilityAddTraits(.isHeader)", in: view), 1,
                       "the label is one heading element reading the title's month")
        XCTAssertEqual(count("SpanMonthLabelView(label: label)", in: flat), 1, "one view per label, placed where `monthLabels` says")
    }

    // MARK: - The joined years (D1y: §3.8, §5.3, §10; MP4 for the year)

    /// The year zooms of §5.3 and §5.4 (the opening of the 13-inch and the 11-inch iPad in portrait, the iPhone 17 in portrait,
    /// the capped landscape iPhone 17 and 18 Pro Max).
    private let yearZooms: [CGFloat] = [0.6183, 0.5134, 0.2871, 0.1786, 0.1983]

    private func year(_ number: Int) throws -> PaperContent {
        try XCTUnwrap(PaperSpan.paperContent(of: YearLayoutEngine.layout(YearLayoutInput(year: number, events: [], inkBottoms: [:], now: now))))
    }

    /// 2025, 2026 and 2027 joined, the focus on 2026 (the year of `now`).
    private func years() throws -> PaperSpan {
        try XCTUnwrap(PaperSpan(pages: [try year(2025), try year(2026), try year(2027)], bands: [], focus: 1))
    }

    /// The year label's form as the code measures it (`yearLabelWidth`: `PaperText.width` in the label's font with the padding),
    /// for the rule of §5.3: inset + width ≤ the date column − gap.
    private func expectedYearForm(gutterPoints: CGFloat) -> StickyHeaderView.YearLabelForm? {
        StickyHeaderView.YearLabelForm.allCases.first { form in
            let text = StickyHeaderView.yearLabelText(year: 2027, form: form)
            let width = PaperText.width(of: text, font: StickyHeaderView.yearLabelFont) + 2 * StickyHeaderView.monthLabelPadding
            return StickyHeaderView.monthLabelInset + width + StickyHeaderView.monthLabelGap <= gutterPoints
        }
    }

    /// MP4 (the year), §3.8, 0g-20: the joined years draw their own row: per page the year's [56] + [112] × 12 columns from
    /// k × 1,400 lu (never the week's [64] + [190.857…] × 7), and at zoom 0.5 (700 pt pages, 56 pt month columns) every page's
    /// twelve month names are, pixel for pixel, the one page's `yearRow` of that year, each from its origin (x = k × 700 pt; the
    /// accent of November 2026 on the focus page only); the row is as tall as the one page's — the week's row (48 pt cells)
    /// would be taller. Each page's date column (28 pt) carries its year's label, which the one page's row does not have.
    func testTheJoinedYearsDrawTheYearsRowFromEachOrigin() throws {
        let joined = try years()
        let columns = StickyHeaderView.spanColumns(joined)
        XCTAssertEqual(columns.count, 3 * (1 + PaperSpec.yearColumns))
        guard columns.count == 3 * (1 + PaperSpec.yearColumns) else { return XCTFail("the year's 13 columns per page: \(columns)") }
        for slot in 0..<3 {
            let first = slot * (1 + PaperSpec.yearColumns)
            XCTAssertEqual(columns[first], PaperSpec.yearGutter, "slot \(slot): its date column first")
            XCTAssertEqual(Array(columns[(first + 1)...(first + PaperSpec.yearColumns)]), Array(repeating: PaperSpec.yearColumnWidth, count: 12))
            XCTAssertEqual(columns.prefix(first).reduce(0, +), joined.origin(ofSlot: slot), accuracy: 1e-9, "slot \(slot) starts at its origin")
        }
        XCTAssertEqual(columns.reduce(0, +), joined.size.width, accuracy: 1e-9)
        XCTAssertNotEqual(columns[0], PaperSpec.weekGutter, "not the week's time column")

        let zoom: CGFloat = 0.5
        let page = PaperSpec.yearWidth * zoom
        let gutter = Int(PaperSpec.yearGutter * zoom)
        XCTAssertEqual(gutter, 28)
        let form = try XCTUnwrap(StickyHeaderView.yearLabelForm(gutterPoints: PaperSpec.yearGutter * zoom), "a label in a 28 pt date column")
        XCTAssertEqual(form, expectedYearForm(gutterPoints: 28))
        let row = try render(heading(joined.pages[1], PaperViewport(offsetX: 0, zoom: zoom, width: 3 * page), span: joined), width: 3 * page)
        for slot in 0..<3 {
            let alone = try render(heading(joined.pages[slot], PaperViewport(offsetX: 0, zoom: zoom, width: page)), width: page)
            XCTAssertGreaterThan(alone.height, 30, "slot \(slot)")
            XCTAssertLessThan(alone.height, 48, "the year's month-name row, not the week's 48 pt cells")
            XCTAssertEqual(row.height, alone.height, "slot \(slot): the joined row is as tall as the one page's")
            let origin = slot * Int(page)
            XCTAssertEqual(Bitmap.differences(row, x0: origin + gutter, alone, x1: gutter, width: Int(page) - gutter, tolerance: 8), 0,
                           "slot \(slot): the twelve month names at the page's origin are the one page's")
            // The label 「’25」…「’27」 inside the date column (2 pt from its left edge, 2 pt short of January's line).
            XCTAssertGreaterThan(row.darkPixels(x: (origin + 2)..<(origin + gutter - 2)), 0, "slot \(slot): the year's label")
            XCTAssertEqual(alone.darkPixels(x: 0..<gutter), 0, "slot \(slot): the one page's date column has no label")
        }
        // The other pages' names are not the focus page's: November 2026's accent is on the focus page alone.
        let focusAlone = try render(heading(joined.pages[1], PaperViewport(offsetX: 0, zoom: zoom, width: page)), width: page)
        let before = try render(heading(joined.pages[0], PaperViewport(offsetX: 0, zoom: zoom, width: page)), width: page)
        XCTAssertGreaterThan(Bitmap.differences(focusAlone, x0: gutter, before, x1: gutter, width: Int(page) - gutter, tolerance: 8), 0,
                             "2026's row (November in the accent) is not 2025's")
    }

    /// §3.8 (the one page's words and shrinking, the paper area and the opening zoom), §12.3: at every year zoom — the five of
    /// §5.3/§5.4, 1 and narrow 0.15 and 0.1 — each page of the joined row, scrolled to its origin, is the one page's `yearRow`
    /// of that year: as tall (with the label in ja, en or de, scrolled or not) and the same twelve names pixel for pixel, so the
    /// names shrink as the one page's do. The names are the page's own `content.monthNames` in ja (`yearRow`'s F-8 branch):
    /// a window of years whose contents carry other names draws those, as their one pages do. Each zoom is taken to the
    /// nearest 1/1,024 (within 0.0005 of the device's), so k × 1,400 lu × zoom and every column's x are exact in binary and the
    /// scrolled page's names stand on exactly the one page's points (a 10⁻¹⁴ pt difference may move a glyph by a pixel).
    func testTheJoinedYearsRowIsTheOnePagesRowAtEveryZoom() throws {
        let joined = try years()
        // Pages whose names are not DateText's: in ja both rows read `content.monthNames`.
        let named: [PaperContent] = [2025, 2026, 2027].map { number in
            .year(YearPaperContent(layout: YearLayoutEngine.layout(YearLayoutInput(year: number, events: [], inkBottoms: [:], now: now)),
                                   monthNames: (1...12).map { "M\($0)" }))
        }
        let renamed = try XCTUnwrap(PaperSpan(pages: named, bands: [], focus: 1))
        var compared = 0
        for device in yearZooms + [1, 0.15, 0.1] {
            let zoom = (device * 1_024).rounded() / 1_024
            XCTAssertEqual(zoom, device, accuracy: 0.0005)
            let page = PaperSpec.yearWidth * zoom
            let width = page.rounded(.up)
            let gutter = Int((PaperSpec.yearGutter * zoom).rounded(.up))
            for (window, what) in [(joined, "DateText's names"), (renamed, "the content's names")] {
                for slot in 0..<3 {
                    let alone = try render(heading(window.pages[slot], PaperViewport(offsetX: 0, zoom: zoom, width: width)), width: width)
                    XCTAssertGreaterThan(alone.height, 30, "zoom \(zoom)")
                    let viewport = PaperViewport(offsetX: window.origin(ofSlot: slot) * zoom, zoom: zoom, width: width)
                    let row = try render(heading(window.pages[1], viewport, span: window), width: width)
                    XCTAssertEqual(row.height, alone.height, "zoom \(zoom), slot \(slot), \(what)")
                    XCTAssertEqual(Bitmap.differences(row, x0: gutter, alone, x1: gutter, width: Int(width) - gutter, tolerance: 8), 0,
                                   "zoom \(zoom), slot \(slot), \(what): the one page's names and shrinking")
                    compared += 1
                }
            }
            if L.language == .ja {
                let plain = try render(heading(joined.pages[1], PaperViewport(offsetX: 0, zoom: zoom, width: width)), width: width)
                let own = try render(heading(renamed.pages[1], PaperViewport(offsetX: 0, zoom: zoom, width: width)), width: width)
                XCTAssertGreaterThan(Bitmap.differences(plain, x0: gutter, own, x1: gutter, width: Int(width) - gutter, tolerance: 8), 0,
                                     "zoom \(zoom): ja shows the content's names")
            }
            // The label never makes the row taller, whatever its language and where the row is scrolled to.
            let alone = try render(heading(joined.pages[1], PaperViewport(offsetX: 0, zoom: zoom, width: width)), width: width)
            for language in [UILanguage.ja, .en, .de] {
                for offset in [CGFloat(0), (page * 0.6).rounded(), (page * 1.3).rounded()] {
                    let row = try render(heading(joined.pages[1], PaperViewport(offsetX: offset, zoom: zoom, width: width), span: joined, language: language),
                                         width: width)
                    XCTAssertEqual(row.height, alone.height, "zoom \(zoom), \(language.rawValue), offset \(offset)")
                }
            }
        }
        XCTAssertEqual(compared, 8 * 2 * 3)
    }

    /// §5.3, 0g-22: the label is the year's number as the title has it (「2027」: `DateText.yearTitle` is 「2027年」 in ja and the
    /// number itself in en and de), then its last two digits after an apostrophe (「’27」), then none — no new string, the same
    /// text in every language, read as the title. Tabular digits: every year is as wide, so one form serves the whole row. The
    /// form at the year zooms, from the code's own measure (`PaperText.width` in the label's font): about 35 and 29 pt at the
    /// iPads' portrait openings show a label (「’27」 at 0.5134), the iPhone in portrait (about 16 pt) and the capped landscape
    /// iPhones (about 10 and 11 pt) none; 56 pt (zoom 1) the number. The form changes exactly where the label of a form fits and
    /// never goes back to a longer one on a narrower column.
    func testTheYearLabelIsTheYearsDigitsThenTheLastTwoThenNone() throws {
        XCTAssertEqual(StickyHeaderView.yearLabelText(year: 2027, form: .full), "2027")
        XCTAssertEqual(StickyHeaderView.yearLabelText(year: 2027, form: .short), "\u{2019}27")
        XCTAssertEqual(StickyHeaderView.yearLabelText(year: 2005, form: .short), "\u{2019}05")
        XCTAssertEqual(StickyHeaderView.yearLabelFontSize, StickyHeaderView.monthLabelFontSize, "the month's label's 11 pt")
        for language in [UILanguage.ja, .en, .de] {
            XCTAssertTrue(DateText.yearTitle(2027, language).hasPrefix(StickyHeaderView.yearLabelText(year: 2027, form: .full)),
                          "\(language.rawValue): the title's number")
        }
        let full = StickyHeaderView.yearLabelWidth(StickyHeaderView.yearLabelText(year: 2000, form: .full))
        let short = StickyHeaderView.yearLabelWidth(StickyHeaderView.yearLabelText(year: 2000, form: .short))
        XCTAssertLessThan(short, full)
        for number in 1990...2040 {
            XCTAssertEqual(StickyHeaderView.yearLabelWidth(StickyHeaderView.yearLabelText(year: number, form: .full)), full, "\(number): tabular digits")
            XCTAssertEqual(StickyHeaderView.yearLabelWidth(StickyHeaderView.yearLabelText(year: number, form: .short)), short, "\(number)")
        }

        for zoom in yearZooms {
            let gutter = PaperSpec.yearGutter * zoom
            XCTAssertEqual(StickyHeaderView.yearLabelForm(gutterPoints: gutter), expectedYearForm(gutterPoints: gutter), "zoom \(zoom), \(gutter) pt")
        }
        XCTAssertNotNil(StickyHeaderView.yearLabelForm(gutterPoints: PaperSpec.yearGutter * 0.6183), "the 13-inch iPad in portrait")
        XCTAssertEqual(StickyHeaderView.yearLabelForm(gutterPoints: PaperSpec.yearGutter * 0.5134), .short, "the 11-inch iPad in portrait: ’27")
        XCTAssertNil(StickyHeaderView.yearLabelForm(gutterPoints: PaperSpec.yearGutter * 0.2871), "the iPhone in portrait")
        XCTAssertNil(StickyHeaderView.yearLabelForm(gutterPoints: PaperSpec.yearGutter * 0.1786), "the capped iPhone 17 in landscape")
        XCTAssertNil(StickyHeaderView.yearLabelForm(gutterPoints: PaperSpec.yearGutter * 0.1983), "the capped 18 Pro Max in landscape")
        XCTAssertEqual(StickyHeaderView.yearLabelForm(gutterPoints: PaperSpec.yearGutter), .full, "zoom 1")

        // Where each form starts to fit: inset + width + gap.
        let order: [StickyHeaderView.YearLabelForm?] = [nil, .short, .full]
        for form in StickyHeaderView.YearLabelForm.allCases {
            let width = StickyHeaderView.yearLabelWidth(StickyHeaderView.yearLabelText(year: 2027, form: form))
            let threshold = StickyHeaderView.monthLabelInset + width + StickyHeaderView.monthLabelGap
            XCTAssertEqual(StickyHeaderView.yearLabelForm(gutterPoints: threshold + 0.001), form, "\(form) fits at \(threshold) pt")
            XCTAssertNotEqual(StickyHeaderView.yearLabelForm(gutterPoints: threshold - 0.001), form, "\(form) does not fit below \(threshold) pt")
        }
        var last = -1
        for tenth in stride(from: 50, through: 800, by: 5) {
            let found = StickyHeaderView.yearLabelForm(gutterPoints: CGFloat(tenth) / 10)
            let rank = try XCTUnwrap(order.firstIndex(of: found))
            XCTAssertGreaterThanOrEqual(rank, last, "\(CGFloat(tenth) / 10) pt: never back to a shorter form")
            last = rank
        }
        XCTAssertEqual(last, 2)
        XCTAssertNil(StickyHeaderView.yearLabelForm(gutterPoints: .nan))
        XCTAssertNil(StickyHeaderView.yearLabelForm(gutterPoints: 0))

        // The labels of a window: the same text in ja, en and de, read as the title.
        let joined = try years()
        for language in [UILanguage.ja, .en, .de] {
            for zoom in [CGFloat(1), 0.5134] {
                let viewport = PaperViewport(offsetX: 0, zoom: zoom, width: 3 * PaperSpec.yearWidth * zoom)
                let labels = StickyHeaderView.yearLabels(joined, viewport: viewport, language: language)
                XCTAssertEqual(labels.map(\.year), [2025, 2026, 2027], "\(language.rawValue) at \(zoom)")
                let form = try XCTUnwrap(StickyHeaderView.yearLabelForm(gutterPoints: PaperSpec.yearGutter * zoom))
                for label in labels {
                    XCTAssertEqual(label.text, StickyHeaderView.yearLabelText(year: label.year, form: form))
                    XCTAssertEqual(label.spoken, DateText.yearTitle(label.year, language))
                    XCTAssertEqual(label.width, StickyHeaderView.yearLabelWidth(label.text))
                }
            }
            let narrow = PaperViewport(offsetX: 0, zoom: 0.2871, width: 402)
            XCTAssertEqual(StickyHeaderView.yearLabels(joined, viewport: narrow, language: language), [], "\(language.rawValue): the iPhone in portrait")
        }
        XCTAssertEqual(StickyHeaderView.yearLabels(joined, viewport: PaperViewport(offsetX: 0, zoom: 1, width: 4_200), language: .ja).map(\.spoken),
                       ["2025年", "2026年", "2027年"])
    }

    /// §5.3: a label stands 2 pt right of its page's left edge, over the date column; once that edge has gone out to the left it
    /// stays 2 pt from the screen's left edge while its page is on screen, until the next page's label, coming in at the
    /// boundary, pushes it out (the month's rule, `monthLabelX`, on 1,400 lu pages); a page off the screen has none. On screen
    /// (zoom 1, scrolled 356 pt: the screen's left edge just right of March's name) the stuck 「2025」 is drawn at the left edge,
    /// where the one page has only the paper and April's light line.
    func testAYearLabelSticksToTheLeftEdgeUntilTheNextPushesItOut() throws {
        let zoom: CGFloat = 0.5134
        let page = PaperSpec.yearWidth * zoom
        let width: CGFloat = 834
        let w = StickyHeaderView.yearLabelWidth(StickyHeaderView.yearLabelText(year: 2026, form: .short))
        let inset = StickyHeaderView.monthLabelInset
        func x(_ slot: Int, _ offset: CGFloat, width: CGFloat = 834) -> CGFloat? {
            StickyHeaderView.yearLabelX(slot: slot, labelWidth: w, viewport: PaperViewport(offsetX: offset, zoom: zoom, width: width))
        }
        for slot in 0..<3 {
            for offset in [CGFloat(-100), 0, 300, page - 20, page + 50, 2 * page - 5] {
                let viewport = PaperViewport(offsetX: offset, zoom: zoom, width: width)
                XCTAssertEqual(x(slot, offset), StickyHeaderView.monthLabelX(slot: slot, labelWidth: w, viewport: viewport, pageWidth: 1_400),
                               "slot \(slot), offset \(offset): the month's rule on 1,400 lu pages")
            }
        }
        // At rest: each label at its page's left edge.
        XCTAssertEqual(try XCTUnwrap(x(0, 0)), inset, accuracy: 1e-9)
        XCTAssertEqual(try XCTUnwrap(x(1, 0)), page + inset, accuracy: 1e-9)
        XCTAssertNil(x(2, 0), "the third page has not come in (it starts at \(2 * page) pt)")
        // The first page 300 pt out to the left: its label sticks, the second follows its page.
        XCTAssertEqual(try XCTUnwrap(x(0, 300)), inset, accuracy: 1e-9)
        XCTAssertEqual(try XCTUnwrap(x(1, 300)), page - 300 + inset, accuracy: 1e-9)
        // The first page's right edge at 20 pt: its label is pushed (its right edge 2 pt short of the boundary).
        XCTAssertEqual(try XCTUnwrap(x(0, page - 20)), 20 - inset - w, accuracy: 1e-9)
        XCTAssertEqual(try XCTUnwrap(x(1, page - 20)), 20 + inset, accuracy: 1e-9)
        XCTAssertLessThanOrEqual(try XCTUnwrap(x(0, page - 20)) + w, try XCTUnwrap(x(1, page - 20)) - 2 * inset + 1e-9, "no overlap")
        // Its page gone: no label; the next one sticks.
        XCTAssertNil(x(0, page))
        XCTAssertNil(x(0, page + 50))
        XCTAssertEqual(try XCTUnwrap(x(1, page + 50)), inset, accuracy: 1e-9)
        // A paper narrower than the screen, centred (negative offset): at its page's edge.
        XCTAssertEqual(try XCTUnwrap(x(0, -100, width: 4_000)), 100 + inset, accuracy: 1e-9)
        XCTAssertNil(x(1, -width), "off the right edge")
        XCTAssertNil(StickyHeaderView.yearLabelX(slot: 0, labelWidth: w, viewport: PaperViewport(offsetX: .nan, zoom: zoom, width: width)))

        // The labels of the window move with it.
        let joined = try years()
        let rest = StickyHeaderView.yearLabels(joined, viewport: PaperViewport(offsetX: 0, zoom: zoom, width: width), language: .ja)
        XCTAssertEqual(rest.map(\.slot), [0, 1])
        XCTAssertEqual(rest.map(\.text), ["\u{2019}25", "\u{2019}26"])
        let scrolled = StickyHeaderView.yearLabels(joined, viewport: PaperViewport(offsetX: 300, zoom: zoom, width: width), language: .ja)
        XCTAssertEqual(scrolled.map(\.slot), [0, 1], "2027 starts at \(2 * page - 300) pt")
        XCTAssertEqual(scrolled.first?.x ?? -1, inset, accuracy: 1e-9, "2025's label sticks")
        XCTAssertEqual(scrolled.last?.x ?? -1, page - 300 + inset, accuracy: 1e-9)

        // On screen at zoom 1: March's name (centred at 336 lu, about 21 pt wide) ends left of the screen, April's starts about
        // 81 pt in; between them only the paper and April's line at 36 pt (#d7dade, not dark).
        let offset: CGFloat = 356
        let one = PaperViewport(offsetX: offset, zoom: 1, width: 1_000)
        let stuck = try XCTUnwrap(StickyHeaderView.yearLabels(joined, viewport: one, language: .ja).first)
        XCTAssertEqual(stuck.year, 2025)
        XCTAssertEqual(stuck.text, "2025")
        XCTAssertEqual(stuck.x, inset, accuracy: 1e-9)
        let under = Int(inset.rounded(.up))..<Int((inset + stuck.width).rounded(.down))
        let row = try render(heading(joined.pages[1], one, span: joined, language: .ja), width: 1_000)
        XCTAssertGreaterThan(row.darkPixels(x: under), 0, "the stuck label")
        let alone = try render(heading(joined.pages[0], one), width: 1_000)
        XCTAssertEqual(alone.darkPixels(x: under), 0, "2025's one page scrolled by 356 pt has nothing dark there")
    }

    /// §10: each year label is one heading element that reads the year's title; a label stuck at the left edge is its own page's
    /// label moved (one per page, never a copy), so VoiceOver reads it once. A window of one year, a window of months (for the
    /// year's labels) and a window of years (for the month's labels) have none.
    func testEachYearLabelIsOneHeadingReadOnce() throws {
        let joined = try years()
        for zoom in [CGFloat(0.7314), 0.5134] {
            let page = PaperSpec.yearWidth * zoom
            for language in [UILanguage.ja, .en, .de] {
                for step in 0...40 {
                    let offset = CGFloat(step) * page / 16 - page / 4
                    let viewport = PaperViewport(offsetX: offset, zoom: zoom, width: 834)
                    let labels = StickyHeaderView.yearLabels(joined, viewport: viewport, language: language)
                    XCTAssertFalse(labels.isEmpty, "\(language.rawValue) at \(zoom), \(offset)")
                    XCTAssertEqual(Set(labels.map(\.slot)).count, labels.count, "\(language.rawValue) at \(offset): one label per page")
                    XCTAssertEqual(labels.map(\.slot), labels.map(\.slot).sorted())
                    for label in labels {
                        guard case .year(let content) = joined.pages[label.slot] else { return XCTFail("a year") }
                        XCTAssertEqual(label.year, content.layout.year, "the label is its own page's")
                        XCTAssertEqual(label.spoken, DateText.yearTitle(content.layout.year, language))
                        XCTAssertGreaterThan(label.x + label.width, 0)
                        XCTAssertLessThan(label.x, viewport.width)
                    }
                    for (a, b) in zip(labels, labels.dropFirst()) {
                        XCTAssertLessThanOrEqual(a.x + a.width, b.x + 1e-9, "\(language.rawValue) at \(offset): labels never overlap")
                    }
                }
            }
        }
        let viewport = PaperViewport(offsetX: 0, zoom: 1, width: 1_366)
        let one = try XCTUnwrap(PaperSpan(pages: [try year(2026)], bands: [], focus: 0))
        XCTAssertEqual(StickyHeaderView.yearLabels(one, viewport: viewport, language: .ja), [], "a window of one year")
        XCTAssertEqual(StickyHeaderView.yearLabels(try window(), viewport: viewport, language: .ja), [], "a window of months")
        XCTAssertEqual(StickyHeaderView.monthLabels(joined, viewport: viewport, language: .ja, weekdayPoints: 12), [], "a window of years")

        // The label's view: one element, a heading, that reads `spoken`; one view per label (the source of StickyHeaderView.swift,
        // spaces joined, as the month's check above). It stands after `extension YearMonth`, so the month's view keeps its count.
        let repository = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let source = try String(contentsOf: repository.appendingPathComponent("Sources/TegakiCalendar/Views/StickyHeaderView.swift"), encoding: .utf8)
        let flat = source.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }.joined(separator: " ")
        func count(_ text: String, in text2: String) -> Int { text2.components(separatedBy: text).count - 1 }
        let view = try XCTUnwrap(flat.components(separatedBy: "private struct SpanYearLabelView: View {").dropFirst().first?
            .components(separatedBy: "struct PaperRow: Layout").first, "the year label's view")
        XCTAssertEqual(count(".accessibilityElement(children: .ignore) .accessibilityLabel(label.spoken) .accessibilityAddTraits(.isHeader)", in: view), 1,
                       "the label is one heading element reading the year's title")
        XCTAssertEqual(count("SpanYearLabelView(label: label)", in: flat), 1, "one view per label, placed where `yearLabels` says")
        XCTAssertEqual(count("private struct SpanYearLabelView: View {", in: flat), 1)
        let monthView = try XCTUnwrap(flat.components(separatedBy: "private struct SpanMonthLabelView: View {").dropFirst().first?
            .components(separatedBy: "extension YearMonth").first)
        XCTAssertFalse(monthView.contains("SpanYearLabelView"), "the year's view is outside the month's")
    }

    // MARK: - A heading text a label would cover in part is hidden whole (D1y decision 6, docs/R1_4_3.md)

    /// The year's overview in portrait in the full run's photos (span-shots-my): the 11-inch iPad, 820 pt at 0.51290, and the
    /// iPad mini, 744 pt at 0.48763.
    private let iPad11PortraitYear: (width: CGFloat, zoom: CGFloat) = (820, 0.51290)
    private let iPadMiniPortraitYear: (width: CGFloat, zoom: CGFloat) = (744, 0.48763)

    private typealias Box = (left: CGFloat, right: CGFloat)

    /// Does `box` lie under the backing of `x`…`x + width` in part or whole (open intervals overlap)?
    private func under(_ box: Box, _ x: CGFloat, _ width: CGFloat) -> Bool {
        box.left < x + width && box.right > x
    }

    /// Does the label of window page `slot` at `x`, `width` wide, cover `box` (decision 6)? Its backing; and when the label is
    /// not at its own place (its page's left edge plus the inset; stuck at the screen's left edge or pushed out, it stands right
    /// of that place, which has gone out to the left), also the strip from the screen's left edge to it, where the end of a text
    /// cut by the edge would show beside it.
    private func covers(_ box: Box, slot: Int, x: CGFloat, width: CGFloat, span: PaperSpan, viewport: PaperViewport) -> Bool {
        let own = viewport.x(ofPaper: span.origin(ofSlot: slot)) + StickyHeaderView.monthLabelInset
        let left = x > own + 1e-9 ? min(x, 0) : x
        return under(box, left, x + width - left)
    }

    /// The box (pt from the row's left edge) of month `month`'s name on window page `slot` of the joined years in `viewport`,
    /// measured here from the paper's numbers: the column at slot × 1,400 + 56 + (month − 1) × 112 lu, 112 lu wide; the name the
    /// cell draws (`yearRow`'s F-8: the page's `monthNames` when the titles keep their size one by one, ja, else the fitted
    /// titles) at 13 pt semibold times the common scale, rounded up to the point; centred, never wider than the column.
    private func yearNameBox(_ span: PaperSpan, slot: Int, month: Int, viewport: PaperViewport, language: UILanguage) throws -> Box {
        let content = try XCTUnwrap({ () -> YearPaperContent? in
            if case .year(let content) = span.pages[slot] { return content }
            return nil
        }(), "slot \(slot) is a year")
        let column = PaperSpec.yearColumnWidth * viewport.zoom
        let fitted = PaperWords.yearColumnTitles(columnWidth: column, fontSize: StickyHeaderView.yearMonthFontSize, language)
        let name = fitted.scale == nil ? content.monthNames[month - 1] : fitted.titles[month - 1]
        let font = UIFont.systemFont(ofSize: StickyHeaderView.yearMonthFontSize * (fitted.scale ?? 1), weight: .semibold)
        let width = min(PaperText.width(of: name, font: font), column)
        let centre = (CGFloat(slot) * PaperSpec.yearWidth + PaperSpec.yearGutter + (CGFloat(month) - 0.5) * PaperSpec.yearColumnWidth) * viewport.zoom
            - viewport.offsetX
        return (centre - width / 2, centre + width / 2)
    }

    /// The weekday names of the joined months' page `slot` in `language`, in their columns' order.
    private func weekdayColumns(_ span: PaperSpan, slot: Int, language: UILanguage) throws -> [PaperWords.MonthHeaderColumn] {
        let content = try XCTUnwrap({ () -> MonthPaperContent? in
            if case .month(let content) = span.pages[slot] { return content }
            return nil
        }(), "slot \(slot) is a month")
        return PaperWords.monthHeaderColumns(content.layout, language)
    }

    /// The box (pt) of the weekday name `name` in column `index` of window page `slot` of the joined months in `viewport`: the
    /// column at slot × 1,400 + index × 200 lu, 200 lu wide; the name at `.caption` semibold rounded up to the point, centred,
    /// never wider than the column.
    private func weekdayBox(slot: Int, index: Int, name: String, viewport: PaperViewport) -> Box {
        let column = PaperSpec.monthColumnWidth * viewport.zoom
        let font = UIFont.systemFont(ofSize: UIFont.preferredFont(forTextStyle: .caption1).pointSize, weight: .semibold)
        let width = min(PaperText.width(of: name, font: font), column)
        let centre = (CGFloat(slot) * PaperSpec.monthWidth + (CGFloat(index) + 0.5) * PaperSpec.monthColumnWidth) * viewport.zoom - viewport.offsetX
        return (centre - width / 2, centre + width / 2)
    }

    /// The full run's photo: 2026's page `edge` pt right of the screen's left edge, so 2025's label 「’25」 sticks at the left edge
    /// over December 2025's 「12月」 and covers it in part (the row read 「’25月」 on the 11-inch iPad, 「2’25」 on the iPad mini).
    /// December 2025's name is hidden whole and nothing else is: January 2026 and every other name stay. On screen nothing of
    /// it is left beside the label — no dark pixel left of the label nor between the label and 2026's page, where the one page
    /// 2025 at the same offset draws it — and the labels (’25 stuck, ’26 and ’27 at their own places) and January 2026's name
    /// are drawn.
    private func checkTheStuckYearLabelHidesDecember(width: CGFloat, zoom: CGFloat, edge: CGFloat, _ device: String) throws {
        let joined = try years()
        let inset = StickyHeaderView.monthLabelInset
        let viewport = PaperViewport(offsetX: PaperSpec.yearWidth * zoom - edge, zoom: zoom, width: width)
        XCTAssertEqual(viewport.x(ofPaper: joined.origin(ofSlot: 1)), edge, accuracy: 1e-9, device)
        let labels = StickyHeaderView.yearLabels(joined, viewport: viewport, language: .ja)
        XCTAssertEqual(labels.map(\.text), ["\u{2019}25", "\u{2019}26", "\u{2019}27"], "\(device): the short form; 2027 has come in at the right")
        guard labels.count == 3 else { return }
        let stuck = labels[0]
        XCTAssertEqual(stuck.x, inset, accuracy: 1e-9, "\(device): 2025's label sticks at the left edge")
        XCTAssertEqual(labels[1].x, edge + inset, accuracy: 1e-9, "\(device): 2026's at its own place")
        XCTAssertEqual(labels[2].x, viewport.x(ofPaper: joined.origin(ofSlot: 2)) + inset, accuracy: 1e-9, "\(device): 2027's at its own place")
        let december = try yearNameBox(joined, slot: 0, month: 12, viewport: viewport, language: L.language)
        XCTAssertTrue(under(december, stuck.x, stuck.width), "\(device): December 2025's name \(december) is under the label")
        XCTAssertTrue(december.left < stuck.x || december.right > stuck.x + stuck.width, "\(device): in part: the rest would be beside it")
        let hidden = StickyHeaderView.coveredYearNames(joined, viewport: viewport, labels: labels, language: L.language)
        XCTAssertEqual(hidden, [StickyHeaderView.SpanHeadingText(slot: 0, item: 12)], "\(device): December 2025 alone")

        let row = try render(heading(joined.pages[1], viewport, span: joined, language: .ja), width: width)
        let labelLeft = Int(stuck.x.rounded(.down))
        let labelRight = Int((stuck.x + stuck.width).rounded(.up))
        XCTAssertEqual(row.darkPixels(x: 0..<labelLeft), 0, "\(device): nothing left of the label")
        XCTAssertEqual(row.darkPixels(x: labelRight..<Int(edge.rounded(.down))), 0, "\(device): nothing between the label and 2026")
        XCTAssertGreaterThan(row.darkPixels(x: labelLeft..<labelRight), 0, "\(device): the stuck label")
        XCTAssertGreaterThan(row.darkPixels(x: Int((labels[1].x).rounded(.down))..<Int((labels[1].x + labels[1].width).rounded(.up))), 0,
                             "\(device): 2026's label")
        let january = try yearNameBox(joined, slot: 1, month: 1, viewport: viewport, language: L.language)
        XCTAssertGreaterThan(row.darkPixels(x: Int(january.left.rounded(.down))..<Int(january.right.rounded(.up))), 0, "\(device): January 2026")
        let alone = try render(heading(joined.pages[0], viewport), width: width)
        XCTAssertGreaterThan(alone.darkPixels(x: 0..<Int(edge.rounded(.down))), 0, "\(device): the one page 2025 draws December's name there")
    }

    /// Decision 6 on the 11-inch iPad's photo (ipad11-portrait-year-overview): 2026's page 52 pt in, 「’25」 stuck at the left edge
    /// over the left part of 「12月」 (its 「月」 showed right of the label). December 2025's name is hidden whole.
    func testTheStuckYearLabelHidesDecembersNameOnThe11InchIPad() throws {
        try checkTheStuckYearLabelHidesDecember(width: iPad11PortraitYear.width, zoom: iPad11PortraitYear.zoom, edge: 52, "ipad11")
    }

    /// Decision 6 on the iPad mini's photo (ipadmini-portrait-year-overview): 2026's page 31.4 pt in, December 2025 mostly gone,
    /// 「’25」 stuck over the right part of 「12月」 (a sliver of it showed left of the label). Hidden whole.
    func testTheStuckYearLabelHidesDecembersNameOnTheIPadMini() throws {
        try checkTheStuckYearLabelHidesDecember(width: iPadMiniPortraitYear.width, zoom: iPadMiniPortraitYear.zoom, edge: 31.4, "ipadmini")
    }

    /// Decision 6: a label at its own place covers nothing (`yearLabelForm`: inset + width ≤ gutter − gap; `monthLabelForm`:
    /// inset + width ≤ (column − weekday) / 2 − gap), so there nothing is hidden. Every zoom from 0.2 (no form fits, for the year
    /// nor in ja, en or de for the month) to 1 by 0.005, in ja, en and de, each page's left edge exactly at the screen's left
    /// (a screen one page wide and one and a half, so the next page's label stands at its own place too), and the whole window
    /// centred in a wider screen (every label at its own place).
    func testALabelAtItsOwnPlaceHidesNothing() throws {
        let joinedYears = try years()
        let joinedMonths = try window()
        let inset = StickyHeaderView.monthLabelInset
        XCTAssertNil(StickyHeaderView.yearLabelForm(gutterPoints: PaperSpec.yearGutter * 0.2), "no year label at 0.2")
        var yearLabelsSeen = 0
        var monthLabelsSeen = 0
        for language in [UILanguage.ja, .en, .de] {
            XCTAssertNil(form(0.2, language), "\(language.rawValue): no month label at 0.2")
            let weekday = weekdayPoints(language)
            for step in 0...160 {
                let zoom = 0.2 + CGFloat(step) * 0.005
                let page = PaperSpec.yearWidth * zoom
                var viewports = [PaperViewport(offsetX: -page / 2, zoom: zoom, width: 4 * page)]
                for slot in 0..<3 {
                    for width in [page.rounded(.up), (1.5 * page).rounded()] {
                        viewports.append(PaperViewport(offsetX: CGFloat(slot) * page, zoom: zoom, width: width))
                    }
                }
                for viewport in viewports {
                    let years = StickyHeaderView.yearLabels(joinedYears, viewport: viewport, language: language)
                    for label in years {
                        XCTAssertEqual(label.x, viewport.x(ofPaper: joinedYears.origin(ofSlot: label.slot)) + inset, accuracy: 1e-9, "at its own place")
                    }
                    XCTAssertEqual(StickyHeaderView.coveredYearNames(joinedYears, viewport: viewport, labels: years, language: language), [],
                                   "\(language.rawValue) at \(zoom), offset \(viewport.offsetX), width \(viewport.width)")
                    yearLabelsSeen += years.count
                    let months = StickyHeaderView.monthLabels(joinedMonths, viewport: viewport, language: language, weekdayPoints: weekday)
                    for label in months {
                        XCTAssertEqual(label.x, viewport.x(ofPaper: joinedMonths.origin(ofSlot: label.slot)) + inset, accuracy: 1e-9, "at its own place")
                    }
                    XCTAssertEqual(StickyHeaderView.coveredWeekdays(joinedMonths, viewport: viewport, labels: months, language: language), [],
                                   "\(language.rawValue) at \(zoom), offset \(viewport.offsetX), width \(viewport.width)")
                    monthLabelsSeen += months.count
                }
            }
        }
        XCTAssertGreaterThan(yearLabelsSeen, 1_000, "labels were measured")
        XCTAssertGreaterThan(monthLabelsSeen, 1_000, "labels were measured")
    }

    /// Decision 6 across a page boundary: the window scrolled in 200 steps from 300 pt before to 100 pt after the boundary
    /// 2025 | 2026 (the 11-inch iPad's year overview) and October | November (the 11-inch iPad's month opening in landscape),
    /// in ja, en and de: the label of the page going out sticks at the left edge, then is pushed out. At every step every text
    /// that is drawn is clear of every label (no partial cover anywhere) and every hidden text lies under one, or in the strip
    /// between the screen's left edge and a label stuck or pushed out (`covers`) — the boxes measured here from the paper's
    /// numbers. Some texts are hidden on the way. The rule itself first: a text that only
    /// touches a backing, on either side, is clear of it; the least overlap, a text inside one and a text over one are covered.
    func testEveryDrawnTextIsClearOfEveryLabelAcrossABoundary() throws {
        let backing: [(x: CGFloat, width: CGFloat)] = [(x: 2, width: 23)]
        XCTAssertFalse(StickyHeaderView.labelsCover(left: -10, right: 2, backings: backing), "touching the label's left edge")
        XCTAssertFalse(StickyHeaderView.labelsCover(left: 25, right: 40, backings: backing), "touching the label's right edge")
        XCTAssertTrue(StickyHeaderView.labelsCover(left: -10, right: 2.01, backings: backing), "0.01 pt under its left edge")
        XCTAssertTrue(StickyHeaderView.labelsCover(left: 24.99, right: 40, backings: backing), "0.01 pt under its right edge")
        XCTAssertTrue(StickyHeaderView.labelsCover(left: 5, right: 20, backings: backing), "inside the label")
        XCTAssertTrue(StickyHeaderView.labelsCover(left: -10, right: 40, backings: backing), "over the whole label")
        XCTAssertFalse(StickyHeaderView.labelsCover(left: 30, right: 50, backings: backing + [(x: -40, width: 30)]), "clear of both")
        XCTAssertTrue(StickyHeaderView.labelsCover(left: -20, right: -5, backings: backing + [(x: -40, width: 30)]), "under the second")
        XCTAssertFalse(StickyHeaderView.labelsCover(left: 5, right: 20, backings: []), "no label")

        let joinedYears = try years()
        let joinedMonths = try window()
        var hiddenYears = 0
        var hiddenWeekdays = 0
        for language in [UILanguage.ja, .en, .de] {
            let zoom = iPad11PortraitYear.zoom
            let page = PaperSpec.yearWidth * zoom
            for step in 0..<200 {
                let viewport = PaperViewport(offsetX: page - 300 + CGFloat(step) * 2, zoom: zoom, width: iPad11PortraitYear.width)
                let labels = StickyHeaderView.yearLabels(joinedYears, viewport: viewport, language: language)
                XCTAssertFalse(labels.isEmpty)
                let hidden = StickyHeaderView.coveredYearNames(joinedYears, viewport: viewport, labels: labels, language: language)
                for slot in 0..<3 {
                    for month in 1...12 {
                        let box = try yearNameBox(joinedYears, slot: slot, month: month, viewport: viewport, language: language)
                        let covered = labels.contains { covers(box, slot: $0.slot, x: $0.x, width: $0.width, span: joinedYears, viewport: viewport) }
                        let key = StickyHeaderView.SpanHeadingText(slot: slot, item: month)
                        XCTAssertEqual(hidden.contains(key), covered, "\(language.rawValue) offset \(viewport.offsetX): \(slot)/\(month) at \(box)")
                    }
                }
                hiddenYears += hidden.count
            }

            let monthZoom = iPad11Landscape
            let monthPage = PaperSpec.monthWidth * monthZoom
            let weekday = weekdayPoints(language)
            for step in 0..<200 {
                let viewport = PaperViewport(offsetX: monthPage - 300 + CGFloat(step) * 2, zoom: monthZoom, width: 1_210)
                let labels = StickyHeaderView.monthLabels(joinedMonths, viewport: viewport, language: language, weekdayPoints: weekday)
                XCTAssertFalse(labels.isEmpty)
                let hidden = StickyHeaderView.coveredWeekdays(joinedMonths, viewport: viewport, labels: labels, language: language)
                for slot in 0..<3 {
                    for (index, column) in try weekdayColumns(joinedMonths, slot: slot, language: language).enumerated() {
                        let box = weekdayBox(slot: slot, index: index, name: column.name, viewport: viewport)
                        let covered = labels.contains { covers(box, slot: $0.slot, x: $0.x, width: $0.width, span: joinedMonths, viewport: viewport) }
                        let key = StickyHeaderView.SpanHeadingText(slot: slot, item: column.weekday)
                        XCTAssertEqual(hidden.contains(key), covered, "\(language.rawValue) offset \(viewport.offsetX): \(slot)/\(column.name) at \(box)")
                    }
                }
                hiddenWeekdays += hidden.count
            }
        }
        XCTAssertGreaterThan(hiddenYears, 0, "the stuck and the pushed label hide names on the way")
        XCTAssertGreaterThan(hiddenWeekdays, 0, "the stuck label hides weekdays on the way")
    }

    /// Decision 6 on the joined months: October's label stuck at the left edge (the 11-inch iPad's landscape opening), the window
    /// scrolled so October's third weekday is centred on the label's right edge — under it in part. That weekday is hidden whole,
    /// the next one (122 pt to the right) and every other stay; in ja, en and de. On screen (ja) nothing of 「水」 is left right
    /// of the label, where the one page October at the same offset draws it, and 「木」 is drawn.
    func testAStuckMonthLabelHidesTheWeekdayItCoversInPart() throws {
        let joined = try window()
        let zoom = iPad11Landscape
        let width: CGFloat = 1_210
        let column = PaperSpec.monthColumnWidth * zoom
        for language in [UILanguage.ja, .en, .de] {
            let weekday = weekdayPoints(language)
            let atRest = StickyHeaderView.monthLabels(joined, viewport: PaperViewport(offsetX: 0, zoom: zoom, width: width), language: language,
                                                      weekdayPoints: weekday)
            let october = try XCTUnwrap(atRest.first, language.rawValue)
            let edge = StickyHeaderView.monthLabelInset + october.width
            let viewport = PaperViewport(offsetX: 2.5 * PaperSpec.monthColumnWidth * zoom - edge, zoom: zoom, width: width)
            let labels = StickyHeaderView.monthLabels(joined, viewport: viewport, language: language, weekdayPoints: weekday)
            let stuck = try XCTUnwrap(labels.first)
            XCTAssertEqual(stuck.slot, 0)
            XCTAssertEqual(stuck.x, StickyHeaderView.monthLabelInset, accuracy: 1e-9, "\(language.rawValue): October's label sticks")
            let columns = try weekdayColumns(joined, slot: 0, language: language)
            let third = weekdayBox(slot: 0, index: 2, name: columns[2].name, viewport: viewport)
            XCTAssertEqual((third.left + third.right) / 2, edge, accuracy: 1e-9)
            XCTAssertTrue(third.left < stuck.x + stuck.width && third.right > stuck.x + stuck.width, "\(language.rawValue): in part")
            let fourth = weekdayBox(slot: 0, index: 3, name: columns[3].name, viewport: viewport)
            XCTAssertFalse(labels.contains { under(fourth, $0.x, $0.width) }, "\(language.rawValue): the next weekday is clear")
            let hidden = StickyHeaderView.coveredWeekdays(joined, viewport: viewport, labels: labels, language: language)
            XCTAssertEqual(hidden, [StickyHeaderView.SpanHeadingText(slot: 0, item: columns[2].weekday)], "\(language.rawValue): the third alone")
        }

        // On screen, in the row's language (the tests' ja).
        let atRest = StickyHeaderView.monthLabels(joined, viewport: PaperViewport(offsetX: 0, zoom: zoom, width: width), language: L.language,
                                                  weekdayPoints: weekdayPoints(L.language))
        let edge = StickyHeaderView.monthLabelInset + (atRest.first?.width ?? 0)
        let viewport = PaperViewport(offsetX: 2.5 * PaperSpec.monthColumnWidth * zoom - edge, zoom: zoom, width: width)
        let row = try render(heading(joined.pages[1], viewport, span: joined, language: L.language), width: width)
        let alone = try render(heading(joined.pages[0], viewport), width: width)
        let right = Int(edge.rounded(.up))..<Int((edge + column / 2).rounded(.down))
        XCTAssertGreaterThan(alone.darkPixels(x: right), 0, "the one page October draws its third weekday there")
        XCTAssertEqual(row.darkPixels(x: right), 0, "nothing of it is left right of the label")
        XCTAssertGreaterThan(row.darkPixels(x: Int(StickyHeaderView.monthLabelInset)..<Int(edge.rounded(.down))), 0, "the stuck label")
        XCTAssertGreaterThan(row.darkPixels(x: Int((edge + column / 2).rounded(.up))..<Int((edge + 3 * column / 2).rounded(.down))), 0,
                             "the next weekday is drawn")
    }

    /// Decision 6 changes only the joined rows: a window of one page (a year, a month), a window of the other kind and the first
    /// frame (no viewport yet) hide nothing, whatever labels are passed; the one page's heading at the 11-inch iPad's offset of
    /// the photo is the same picture with or without a window of one page and draws December 2025's name. A hidden name keeps its
    /// cell: the button with its spoken words (`header.month.spoken`), the weekday's spoken full name; only its colour is clear
    /// (`Color.clear`, never `.hidden()` or `accessibilityHidden`, which would take the element from VoiceOver).
    func testTheOnePagePathHidesNothingAndAHiddenTextKeepsItsCell() throws {
        let joined = try years()
        let zoom = iPad11PortraitYear.zoom
        let viewport = PaperViewport(offsetX: PaperSpec.yearWidth * zoom - 52, zoom: zoom, width: iPad11PortraitYear.width)
        let labels = StickyHeaderView.yearLabels(joined, viewport: viewport, language: .ja)
        XCTAssertFalse(StickyHeaderView.coveredYearNames(joined, viewport: viewport, labels: labels, language: .ja).isEmpty, "the joined years hide one")
        let oneYear = try XCTUnwrap(PaperSpan(pages: [try year(2025)], bands: [], focus: 0))
        XCTAssertEqual(StickyHeaderView.coveredYearNames(oneYear, viewport: viewport, labels: labels, language: .ja), [], "a window of one year")
        XCTAssertEqual(StickyHeaderView.coveredYearNames(try window(), viewport: viewport, labels: labels, language: .ja), [], "a window of months")
        XCTAssertEqual(StickyHeaderView.coveredYearNames(joined, viewport: .zero, labels: labels, language: .ja), [], "the first frame")
        XCTAssertEqual(StickyHeaderView.coveredYearNames(joined, viewport: viewport, labels: [], language: .ja), [], "no label")

        let months = try window()
        let monthViewport = PaperViewport(offsetX: 300, zoom: iPad11Landscape, width: 1_210)
        let monthLabels = StickyHeaderView.monthLabels(months, viewport: monthViewport, language: .ja, weekdayPoints: weekdayPoints(.ja))
        XCTAssertFalse(monthLabels.isEmpty)
        let wide = [StickyHeaderView.MonthLabel(slot: 0, month: YearMonth(year: 2026, month: 10), text: "", spoken: "", width: 4_000, x: -1_000)]
        XCTAssertEqual(StickyHeaderView.coveredWeekdays(months, viewport: monthViewport, labels: wide, language: .ja).count, 21, "a label over the whole row")
        let oneMonth = try XCTUnwrap(PaperSpan(pages: [try month(2026, 10)], bands: [], focus: 0))
        XCTAssertEqual(StickyHeaderView.coveredWeekdays(oneMonth, viewport: monthViewport, labels: wide, language: .ja), [], "a window of one month")
        XCTAssertEqual(StickyHeaderView.coveredWeekdays(joined, viewport: monthViewport, labels: wide, language: .ja), [], "a window of years")
        XCTAssertEqual(StickyHeaderView.coveredWeekdays(months, viewport: .zero, labels: wide, language: .ja), [], "the first frame")

        // The one page's heading is the page's alone, December 2025's name drawn where the joined row hides it.
        let plain = try render(heading(joined.pages[0], viewport), width: iPad11PortraitYear.width)
        let windowed = try render(heading(joined.pages[0], viewport, span: oneYear), width: iPad11PortraitYear.width)
        XCTAssertEqual(Bitmap.differences(plain, x0: 0, windowed, x1: 0, width: Int(iPad11PortraitYear.width)), 0)
        let december = try yearNameBox(joined, slot: 0, month: 12, viewport: viewport, language: L.language)
        XCTAssertGreaterThan(plain.darkPixels(x: Int(december.left.rounded(.up))..<Int(december.right.rounded(.down))), 0)

        // The cells (the source of StickyHeaderView.swift, spaces joined): the colour alone goes clear; the button and the spoken
        // words stay, and nothing takes the cell from VoiceOver.
        let repository = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let source = try String(contentsOf: repository.appendingPathComponent("Sources/TegakiCalendar/Views/StickyHeaderView.swift"), encoding: .utf8)
        let flat = source.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }.joined(separator: " ")
        func count(_ text: String, in text2: String) -> Int { text2.components(separatedBy: text).count - 1 }
        let yearCell = try XCTUnwrap(flat.components(separatedBy: "private func spanYearMonthCell(").dropFirst().first?
            .components(separatedBy: "private static func yearContent(").first, "the year's cell")
        XCTAssertEqual(count(".foregroundStyle(hidden ? Color.clear : (yearMonth == current ? accentColor : ink1))", in: yearCell), 1)
        XCTAssertEqual(count("Button { onMonthTap(yearMonth) }", in: yearCell), 1)
        XCTAssertEqual(count(".accessibilityLabel(L.format(\"header.month.spoken\", yearMonth.title(language: L.language)))", in: yearCell), 1)
        let monthRow = try XCTUnwrap(flat.components(separatedBy: "private func spanMonthRow(").dropFirst().first?
            .components(separatedBy: "private static func monthColumns(").first, "the month's row")
        XCTAssertEqual(count("? Color.clear : (Self.toneColor(column.tone) ?? .primary))", in: monthRow), 1)
        XCTAssertEqual(count(".accessibilityLabel(column.fullName)", in: monthRow), 1)
        for cell in [yearCell, monthRow] {
            XCTAssertFalse(cell.contains(".hidden()"))
            XCTAssertFalse(cell.contains("accessibilityHidden"))
            XCTAssertFalse(cell.contains(".opacity("))
        }
    }

    /// Decision 6, the strip left of a stuck label: a label stuck at the screen's left edge stands `monthLabelInset` (2 pt) in,
    /// and a text cut by the edge that ends in that strip, clear of the label itself, would show its last glyphs beside the label
    /// as 「2’25」 did. The label covers the strip too, so such a text is hidden whole. For each name of the page going out, the
    /// window is scrolled so its box ends 1.9 pt from the edge (0.1 pt short of the label): the year's month names on the 11-inch
    /// iPad and the iPad mini (portrait overview; December is under its label, pushed out by then) and the weekdays on the
    /// 11-inch iPad's landscape month, in ja, en and de; and the review's case (en, 11-inch, offset 125.5 pt: 「Feb」 ends about
    /// 1.4 pt in). On screen (the weekdays in the row's language, at 3 px per point, where the strip is 6 px): nothing is left in
    /// the strip, where the one page October at the same offsets draws the ends of some of the names.
    func testATextThatEndsLeftOfAStuckLabelIsHiddenToo() throws {
        let inset = StickyHeaderView.monthLabelInset
        let end: CGFloat = 1.9
        let joinedYears = try years()
        let joinedMonths = try window()
        for language in [UILanguage.ja, .en, .de] {
            for (device, width, zoom) in [("ipad11", iPad11PortraitYear.width, iPad11PortraitYear.zoom),
                                          ("ipadmini", iPadMiniPortraitYear.width, iPadMiniPortraitYear.zoom)] {
                var strips = 0
                for month in 1...12 {
                    let atRest = try yearNameBox(joinedYears, slot: 0, month: month, viewport: PaperViewport(offsetX: 0, zoom: zoom, width: width),
                                                 language: language)
                    let viewport = PaperViewport(offsetX: atRest.right - end, zoom: zoom, width: width)
                    let box = try yearNameBox(joinedYears, slot: 0, month: month, viewport: viewport, language: language)
                    XCTAssertEqual(box.right, end, accuracy: 1e-9)
                    let labels = StickyHeaderView.yearLabels(joinedYears, viewport: viewport, language: language)
                    let first = try XCTUnwrap(labels.first, "\(language.rawValue) \(device) month \(month)")
                    XCTAssertEqual(first.slot, 0, "\(language.rawValue) \(device) month \(month): 2025's label")
                    if first.x >= end {
                        XCTAssertEqual(first.x, inset, accuracy: 1e-9, "\(language.rawValue) \(device) month \(month): stuck at the left edge")
                        XCTAssertFalse(labels.contains { under(box, $0.x, $0.width) }, "\(language.rawValue) \(device) month \(month): clear of every backing")
                        strips += 1
                    }
                    XCTAssertEqual(StickyHeaderView.coveredYearNames(joinedYears, viewport: viewport, labels: labels, language: language),
                                   [StickyHeaderView.SpanHeadingText(slot: 0, item: month)], "\(language.rawValue) \(device): month \(month) alone")
                }
                XCTAssertEqual(strips, 11, "\(language.rawValue) \(device): every month but December ends in the strip, clear of the label")
            }

            let weekday = weekdayPoints(language)
            let columns = try weekdayColumns(joinedMonths, slot: 0, language: language)
            for (index, column) in columns.enumerated() {
                let atRest = weekdayBox(slot: 0, index: index, name: column.name, viewport: PaperViewport(offsetX: 0, zoom: iPad11Landscape, width: 1_210))
                let viewport = PaperViewport(offsetX: atRest.right - end, zoom: iPad11Landscape, width: 1_210)
                let box = weekdayBox(slot: 0, index: index, name: column.name, viewport: viewport)
                let labels = StickyHeaderView.monthLabels(joinedMonths, viewport: viewport, language: language, weekdayPoints: weekday)
                let first = try XCTUnwrap(labels.first, "\(language.rawValue) \(column.name)")
                XCTAssertEqual(first.slot, 0)
                XCTAssertEqual(first.x, inset, accuracy: 1e-9, "\(language.rawValue) \(column.name): October's label stuck at the left edge")
                XCTAssertFalse(labels.contains { under(box, $0.x, $0.width) }, "\(language.rawValue) \(column.name): clear of every backing")
                XCTAssertEqual(StickyHeaderView.coveredWeekdays(joinedMonths, viewport: viewport, labels: labels, language: language),
                               [StickyHeaderView.SpanHeadingText(slot: 0, item: column.weekday)], "\(language.rawValue): \(column.name) alone")
            }
        }

        // The review's case: en, the 11-inch iPad's year overview scrolled 125.5 pt: 「’25」 stuck, 「Feb」 2025 ends in the strip.
        let viewport = PaperViewport(offsetX: 125.5, zoom: iPad11PortraitYear.zoom, width: iPad11PortraitYear.width)
        let labels = StickyHeaderView.yearLabels(joinedYears, viewport: viewport, language: .en)
        let february = try yearNameBox(joinedYears, slot: 0, month: 2, viewport: viewport, language: .en)
        XCTAssertEqual(labels.first?.x ?? -1, inset, accuracy: 1e-9)
        XCTAssertTrue(february.left < 0 && february.right > 0 && february.right < inset, "Feb ends in the strip: \(february)")
        XCTAssertEqual(StickyHeaderView.coveredYearNames(joinedYears, viewport: viewport, labels: labels, language: .en),
                       [StickyHeaderView.SpanHeadingText(slot: 0, item: 2)])

        // On screen, the weekdays in the row's language (the tests' ja), at 3 px per point.
        let strip = 0..<Int(3 * inset)
        var aloneInk = 0
        let weekday = weekdayPoints(L.language)
        for (index, column) in try weekdayColumns(joinedMonths, slot: 0, language: L.language).enumerated() {
            let atRest = weekdayBox(slot: 0, index: index, name: column.name, viewport: PaperViewport(offsetX: 0, zoom: iPad11Landscape, width: 1_210))
            let viewport = PaperViewport(offsetX: atRest.right - end, zoom: iPad11Landscape, width: 1_210)
            let row = try render(heading(joinedMonths.pages[1], viewport, span: joinedMonths, language: L.language), width: 1_210, scale: 3)
            let alone = try render(heading(joinedMonths.pages[0], viewport), width: 1_210, scale: 3)
            XCTAssertEqual(row.darkPixels(x: strip), 0, "\(column.name): nothing of it is left left of the label")
            let label = try XCTUnwrap(StickyHeaderView.monthLabels(joinedMonths, viewport: viewport, language: L.language, weekdayPoints: weekday).first)
            XCTAssertGreaterThan(row.darkPixels(x: Int(3 * label.x)..<Int(3 * (label.x + label.width))), 0, "\(column.name): the stuck label")
            aloneInk += alone.darkPixels(x: strip)
        }
        XCTAssertGreaterThan(aloneInk, 0, "the one page October draws the ends of names in the strip at those offsets")
    }
}
