import InkModel
import Layout
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// The all-day row in narrow columns: every bar says something of its title, and the word in the time column is a whole one or none.
@MainActor
final class NarrowBandTests: XCTestCase {
    private let titles = ["運動会", "締切", "キャンプ", "家族旅行と温泉", "Sports", "Camp", "Due", "Zahnarzttermin", "W", "Übung", "1歳の誕生日", "🎂 Birthday"]

    private func wide(_ text: String, _ size: CGFloat) -> CGFloat { PaperText.width(of: text, font: .systemFont(ofSize: size, weight: .semibold)) }

    /// At every width of a bar its first letters are there: with 「…」 after them where that leaves enough of them, else without, whole letters
    /// inside the bar; a title that fits as ever is as ever.
    func testEveryBarSaysSomethingOfItsTitle() {
        for title in titles {
            for (stripe, least) in [(3, 1.5), (0, 1.5), (0, 0)] as [(CGFloat, CGFloat)] {
                for size in [11, 13] as [CGFloat] {
                    for width in stride(from: 9, through: 160, by: 0.5) as StrideThrough<CGFloat> {
                        let said = AllDayBandView.barTitle(title, width: width, size: size, stripe: stripe, least: least)
                        let what = "\(title) in \(width) pt at \(size), stripe \(stripe), least \(least): \(said)"
                        let room = width - 12 - stripe
                        XCTAssertFalse(said.text.isEmpty, what)
                        XCTAssertTrue(title.hasPrefix(said.text), what)
                        if wide(title, size) <= room {
                            XCTAssertEqual(said, AllDayBandView.BarTitle(text: title, size: size, leading: 6 + stripe), what)
                        } else if said.isShort {
                            XCTAssertGreaterThanOrEqual(said.size, said.text.count > 1 ? 9 : 6, what)
                            if width >= 16 { XCTAssertLessThanOrEqual(said.leading + wide(said.text, said.size), width, what) }
                            if width >= 28 { XCTAssertGreaterThanOrEqual(wide(said.text, said.size), min(size, wide(title, 9)) * 0.9, "a letter or two: \(what)") }
                        } else {
                            // 「…」 as ever: a letter stands before it.
                            XCTAssertLessThanOrEqual(wide(String(title.prefix(1)) + "…", size), room, what)
                            if least > 0 { XCTAssertGreaterThan(room, size * least, what) }
                        }
                    }
                }
            }
        }
    }

    /// The unfolded phone's week: 35.7 pt columns, bars of about 34 pt.
    func testTheBarsOfANarrowWeek() {
        func said(_ title: String) -> String { AllDayBandView.barTitle(title, width: 34, size: 11, stripe: 3, least: 1.5).text }
        XCTAssertEqual(said("締切"), "締切")
        XCTAssertEqual(said("運動会"), "運動会")
        XCTAssertEqual(said("Due"), "Due")
        XCTAssertEqual(said("Camp"), "Camp")
        XCTAssertTrue(["Spo", "Spor", "Sports"].contains(said("Sports")), said("Sports"))
        XCTAssertTrue(["家族", "家族旅"].contains(said("家族旅行と温泉")), said("家族旅行と温泉"))
        XCTAssertEqual(AllDayBandView.barTitle("", width: 34, size: 11).text, "")
        XCTAssertEqual(AllDayBandView.barTitle("Camp", width: 0, size: 11).text, "Camp")
        // 1.2.3's bars: 「…」 stays as long as one letter stands before it.
        XCTAssertFalse(AllDayBandView.barTitle("from-before", width: 40, size: 11).isShort)
        XCTAssertTrue(AllDayBandView.barTitle("運動会", width: 30, size: 11).isShort)
    }

    private func week(_ title: String, points: CGFloat, relief: Bool) throws -> Data {
        let day = DayKey(year: 2026, month: 10, day: 7), start = day.startOfDay(in: DayKey.deviceCalendar)
        let events = [LayoutEvent(id: "a", title: title, allDay: true, start: start, end: day.adding(days: 1).startOfDay(in: DayKey.deviceCalendar), colorHex: "#ef4444", calendarId: "c")]
        let layout = WeekLayoutEngine.layout(WeekLayoutInput(focus: day, events: events, inkBottoms: [:], now: start))
        let zoom = points / PaperSpec.weekColumnWidth, width = (PaperSpec.weekWidth * zoom).rounded(.up)
        var view = AllDayBandView(band: layout.allDayBand, viewport: PaperViewport(offsetX: 0, zoom: zoom, width: width), pageHeight: 600, onBarTap: { _ in }, onColumnTap: { _ in },
                                  relief: relief ? ReliefStyle() : nil)
        view.ink = view.inkFrame(inkBottom: nil)
        let renderer = ImageRenderer(content: view.frame(width: width))
        renderer.scale = 3
        return try XCTUnwrap(renderer.uiImage?.pngData())
    }

    /// The view writes it: 「運動会」 and 「締切」 are two pictures (both were 「…」), with the relief on and off.
    func testTheRowShowsTheLetters() throws {
        for relief in [true, false] {
            for points in [28.9, 35.7] as [CGFloat] {
                XCTAssertNotEqual(try week("運動会", points: points, relief: relief), try week("締切日", points: points, relief: relief), "\(points) pt, relief \(relief)")
            }
        }
    }

    // MARK: - The word in the time column

    /// One rule for every language: the full word, a little smaller at most, else the short one, whole and readable, else nothing.
    func testTheTimeColumnHasAWholeWordOrNone() throws {
        for language in UILanguage.allCases {
            let full = L.text("allday.label", in: language), short = L.text("allday.label.short", in: language)
            var last: CGFloat = 0
            for room in stride(from: 4, through: 80, by: 0.5) as StrideThrough<CGFloat> {
                let what = "\(language.rawValue) in \(room) pt"
                guard let said = PaperWords.allDayWord(room: room, fontSize: 10, language) else {
                    XCTAssertEqual(last, 0, "\(what): a wider column does not lose its word")
                    XCTAssertGreaterThan(PaperText.width(of: short, font: .systemFont(ofSize: 6)), room, what)
                    continue
                }
                last = room
                XCTAssertTrue(said.word == full || said.word == short, what)
                XCTAssertGreaterThanOrEqual(said.size, said.word == full && full != short ? 8 : 6, what)
                XCTAssertLessThanOrEqual(said.size, 10, what)
                XCTAssertLessThanOrEqual(PaperText.width(of: said.word, font: .systemFont(ofSize: said.size)), room, what)
            }
            // A phone's week and a tablet's, and the unfolded phone's, whose time column is too narrow for a word of any language.
            func word(_ zoom: CGFloat) -> String? {
                let gutter = PaperSpec.weekGutter * zoom
                return PaperWords.allDayWord(room: gutter - min(6, gutter * 0.12), fontSize: 10, language)?.word
            }
            XCTAssertNotNil(word(402 / 1400), language.rawValue)
            XCTAssertNotNil(word(0.57), language.rawValue)
        }
        // A phone's day page has the narrowest column that kept its word before (14.8 pt).
        for language in [UILanguage.ja, .zhHans, .zhHant, .ko] { XCTAssertNotNil(PaperWords.allDayWord(room: 14.8 * 0.88, fontSize: 10, language), language.rawValue) }
        XCTAssertNil(PaperWords.allDayWord(room: 64 * 0.187 * 0.88, fontSize: 10, .ja))
        XCTAssertEqual(PaperWords.allDayWord(room: 64 * 0.57 * 0.85, fontSize: 10, .en)?.word, L.text("allday.label", in: .en))
    }

    /// English had "All" there, which reads like a cut word on its own.
    func testTheEnglishShortWordIsAWord() {
        XCTAssertEqual(L.text("allday.label.short", in: .en), "Day")
    }
}
