import XCTest
import Foundation
import InkModel
import Layout
import SwiftUI
import UIKit
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §3.7, §5.4; role D): the event card's pure parts — the chips, 「いまここ」, the times of a
/// memo in ja, en and de, the share read, the table of contents from 4 headings, the reading time and the alarms.
final class EventCardModelTests: XCTestCase {
    private let calendar = DayKey.deviceCalendar
    private let ja = Locale(identifier: "ja_JP"), en = Locale(identifier: "en_US"), de = Locale(identifier: "de_DE")

    private func at(_ day: DayKey, _ hour: Int, _ minute: Int = 0) -> Date {
        day.startOfDay(in: calendar).addingTimeInterval(TimeInterval(hour * 3600 + minute * 60))
    }

    private func facts(start: Date, end: Date, notes: String? = nil, repeatShown: RepeatShown = .none, url: URL? = nil,
                       alarms: [CardAlarm] = [], allDay: Bool = false) -> EventCardFacts {
        EventCardFacts(layoutId: "e@1", externalId: "X1", calendarItemIdentifier: "e", occurrenceDate: start, timeZone: nil,
                       title: "会議", allDay: allDay, start: start, end: end, location: nil, coordinate: nil, notes: notes, url: url,
                       alarms: alarms, calendarId: "c", calendarTitle: "仕事", colorHex: "#2563eb", repeats: repeatShown != .none,
                       repeatShown: repeatShown, hasAttendees: false, writable: true, isSaved: true)
    }

    private func minutes(_ text: String, _ locale: Locale) -> [Int] {
        CardTime.find(in: text, locale: locale).map(\.minute)
    }

    // MARK: - Times

    func testTheTimesOfAMemoInJapanese() {
        XCTAssertEqual(minutes("10:30 受付、14時半 移動、午後3時 解散、16時05分 片付け", ja), [630, 870, 900, 965])
        XCTAssertEqual(minutes("午前9時に集合", ja), [540])
        XCTAssertEqual(minutes("１０：３０ 開始", ja), [630], "full-width digits and colon")
        XCTAssertEqual(minutes("縮尺 1:100、版 12:345、25:00", ja), [], "not a time: a scale, five digits, an hour past 24")
        let text = "受付 10:30"
        let found = CardTime.find(in: text, locale: ja)
        XCTAssertEqual((text as NSString).substring(with: found[0].range), "10:30", "the range is the time's own")
    }

    func testTheTimesOfAMemoInEnglishAndGerman() {
        XCTAssertEqual(minutes("Lunch at 12:15 pm, call at 3pm, wrap up 5:30 PM", en), [735, 900, 1050])
        XCTAssertEqual(minutes("Coffee 9:05", en), [545])
        XCTAssertEqual(minutes("Treffen um 10.30 Uhr, Pause 13 Uhr, Ende 17:45", de), [630, 780, 1065])
        XCTAssertEqual(minutes("Treffen um 10.30 Uhr", en), [], "the German form is read in German only")
        XCTAssertEqual(minutes("call at 3pm", de), [], "the English form in English only")
    }

    func testAPressedTimeTravelsAsALinkOfTheApp() {
        let url = CardTime.url(minute: 630)
        XCTAssertEqual(url.flatMap(CardTime.minute(of:)), 630)
        XCTAssertNil(CardTime.minute(of: URL(string: "https://example.com/630")!))
        XCTAssertNil(CardTime.minute(of: URL(string: "tegaki-card-time://1440")!))
    }

    // MARK: - The memo

    func testHeadingsItemsAndTheTableOfContents() {
        let three = CardMemo(text: "■ 準備\n・名札\n■ 本番\n本文\n■ 片付け", locale: ja)
        XCTAssertEqual(three.blocks.map(\.kind), [.heading, .item, .heading, .paragraph, .heading])
        XCTAssertEqual(three.blocks[0].text, "準備", "the heading without its mark")
        XCTAssertEqual(three.blocks[1].text, "・名札", "the item keeps its mark (hanging indent)")
        XCTAssertTrue(three.contents.isEmpty, "3 headings: no table of contents")
        let four = CardMemo(text: "■ 準備\n■ 本番\n\n\n# 休憩\n■ 片付け", locale: ja)
        XCTAssertEqual(four.contents.map(\.title), ["準備", "本番", "休憩", "片付け"], "4 headings: the table")
        XCTAssertEqual(four.blocks.filter { $0.kind == .blank }.count, 1, "blank lines fold into one")
        XCTAssertEqual(four.sections.count, 4)
    }

    /// An empty line before a heading and at the end is the heading's own space (int3's design review); the one between two paragraphs
    /// stays.
    func testAnEmptyLineBeforeAHeadingIsItsSpace() {
        let memo = CardMemo(text: "はじめ\n\n続き\n\n■ 準備\n・名札\n\n", locale: ja)
        XCTAssertEqual(CardMemoText.shown(memo.blocks).map(\.kind), [.paragraph, .blank, .paragraph, .heading, .item])
        XCTAssertEqual(CardMemoText.attributed(memo.blocks).string, "はじめ\n\n続き\n準備\n・名札")
        XCTAssertEqual(CardMemoText.shown(memo.blocks.filter { $0.kind == .blank }), [])
    }

    /// The lines of the memo lie 1.85 of the text's size apart, in every script, with 0.35 of it after a paragraph and an item (§3.7);
    /// the words of a line lie as far under its top as the jump and 「いまここ」 count on.
    func testTheMemosLines() throws {
        let body = UIFont.preferredFont(forTextStyle: .body), size = body.pointSize
        func lines(_ text: String, width: CGFloat = 300) throws -> [CGFloat] {
            // As the card sets it (`makeUIView`).
            let view = UITextView(frame: CGRect(x: 0, y: 0, width: width, height: 1_000))
            view.isScrollEnabled = false
            view.textContainerInset = .zero
            view.textContainer.lineFragmentPadding = 0
            view.attributedText = CardMemoText.attributed(CardMemo(text: text, locale: ja).blocks)
            view.layoutIfNeeded()
            var tops: [CGFloat] = []
            let layout = try XCTUnwrap(view.textLayoutManager)
            layout.enumerateTextLayoutFragments(from: nil, options: .ensuresLayout) { fragment in
                tops += fragment.textLineFragments.map { fragment.layoutFragmentFrame.minY + $0.typographicBounds.minY }
                return true
            }
            return tops
        }
        for text in ["会議の前に名札と名簿を確かめて、受付の机を入口の右へ動かす。飲み物は十時に届く。",
                     "Put the name cards and the list on the table by the door before the meeting begins, then move the desk.",
                     "\u{4F1A}\u{8BAE}\u{524D}\u{8BF7}\u{786E}\u{8BA4}\u{540D}\u{724C}\u{548C}\u{540D}\u{5355}\u{FF0C}\u{628A}\u{63A5}\u{5F85}\u{684C}\u{79FB}\u{5230}\u{5165}\u{53E3}\u{7684}\u{53F3}\u{8FB9}\u{3002}\u{996E}\u{6599}\u{5341}\u{70B9}\u{5230}"] {
            let tops = try lines(text)
            XCTAssertGreaterThanOrEqual(tops.count, 2, text)
            for (a, b) in zip(tops, tops.dropFirst()) { XCTAssertEqual(b - a, size * 1.85, accuracy: 0.5, text) }
        }
        let list = try lines("はじめ\n・名札\n・名簿")
        XCTAssertEqual(list.count, 3)
        for (a, b) in zip(list, list.dropFirst()) { XCTAssertEqual(b - a, size * (1.85 + 0.35), accuracy: 1) }
        // An empty line stays as high as its letters.
        let empty = try lines("はじめ\n\n続き")
        XCTAssertEqual(empty.count, 3)
        XCTAssertEqual(empty[2] - empty[1], body.lineHeight, accuracy: 4)
        // The words' own height at the foot of the line: the room above them is what a jump leaves out.
        let memo = CardMemo(text: "■ 準備\nHello", locale: ja)
        XCTAssertEqual(CardMemoText.down(blocksAt: 1, of: memo), size * 1.85 - body.leading - body.lineHeight, accuracy: 0.01)
        let headline = UIFont.preferredFont(forTextStyle: .headline)
        XCTAssertEqual(CardMemoText.down(blocksAt: 0, of: memo), headline.pointSize * 1.85 - headline.leading - headline.lineHeight, accuracy: 0.01)
    }

    /// Where nothing proposes a width the memo's text takes its own, never wider than its window, and the window's while it has none (never
    /// the screen's: the window may be narrow); in no window it leaves the size to the view.
    func testTheMemosWidthWhereNoneIsProposed() throws {
        XCTAssertNil(CardMemoText.ownWidth(of: UITextView()))
        XCTAssertEqual(CardMemoText.ownWidth(of: UITextView(frame: CGRect(x: 0, y: 0, width: 200, height: 40))), 200)
        let blocks = CardMemo(text: String(repeating: "会議の前に名札と名簿を確かめて、受付の机を入口の右へ動かす。", count: 6), locale: ja).blocks
        var heights: [CGFloat] = []
        for width in [240, 600] as [CGFloat] {
            let window = UIWindow(frame: CGRect(x: 0, y: 0, width: width, height: 900))
            window.rootViewController = UIHostingController(rootView: CardMemoText(blocks: blocks, onTime: { _ in }).fixedSize())
            window.isHidden = false
            window.layoutIfNeeded()
            defer { window.isHidden = true }
            func texts(_ view: UIView) -> [UITextView] { view.subviews.flatMap { ($0 as? UITextView).map { [$0] } ?? texts($0) } }
            let view = try XCTUnwrap(texts(window).first)
            // Its size is asked for once more when it has come into the window.
            let limit = Date().addingTimeInterval(3)
            while abs(view.bounds.width - width) > 1, Date() < limit {
                RunLoop.main.run(until: Date().addingTimeInterval(0.02))
                window.rootViewController?.view.setNeedsLayout()
                window.layoutIfNeeded()
            }
            XCTAssertEqual(view.bounds.width, width, accuracy: 1)
            XCTAssertEqual(view.bounds.height, ceil(view.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude)).height), accuracy: 1)
            heights.append(view.bounds.height)
            // Wider than its window, it is as wide as the window.
            XCTAssertEqual(CardMemoText.ownWidth(of: view) ?? 0, width, accuracy: 1)
            view.frame.size.width = width + 100
            XCTAssertEqual(CardMemoText.ownWidth(of: view) ?? 0, width, accuracy: 1)
        }
        XCTAssertGreaterThan(heights[0], heights[1] * 1.8, "narrower, more lines")
    }

    func testTheReadingTime() {
        let japanese = CardMemo(text: String(repeating: "あ", count: 1398), locale: ja)
        XCTAssertEqual(japanese.characterCount, 1398)
        XCTAssertEqual(japanese.readingMinutes, 3, "1,398 characters at 500 a minute: about 3 minutes")
        XCTAssertEqual(CardMemo(text: "短い", locale: ja).readingMinutes, 1, "at least 1 minute")
        let english = CardMemo(text: Array(repeating: "word", count: 450).joined(separator: " "), locale: en)
        XCTAssertEqual(english.readingMinutes, 3, "450 words at 220 a minute")
        XCTAssertEqual(CardMemo(text: "  ", locale: ja).readingMinutes, 0)
    }

    func testNowHereOnTodaysEventOnly() {
        let memo = "■ 9:00 受付\n名簿\n■ 10:30 本番\n挨拶\n■ 12:00 片付け"
        let today = DayKey(Date(), calendar: calendar)
        let reading = CardMemo(text: memo, locale: ja)
        XCTAssertEqual(reading.nowBlock(nowMinute: 11 * 60), 2, "the section begun at 10:30")
        XCTAssertNil(reading.nowBlock(nowMinute: 8 * 60), "none has begun")
        XCTAssertEqual(CardMemo(text: "9:00 受付\n10:00 開会\n昼食", locale: ja).nowBlock(nowMinute: 10 * 60 + 5), 1,
                       "without timed headings: the line of now")

        let now = at(today, 11)
        let model = EventCardModel.make(facts(start: at(today, 9), end: at(today, 13), notes: memo), now: now, calendar: calendar, locale: ja)
        XCTAssertTrue(model.isToday)
        XCTAssertEqual(model.nowBlock, 2)
        XCTAssertEqual(model.state, .now)
        let tomorrow = today.adding(days: 1)
        let later = EventCardModel.make(facts(start: at(tomorrow, 9), end: at(tomorrow, 13), notes: memo), now: now, calendar: calendar, locale: ja)
        XCTAssertFalse(later.isToday)
        XCTAssertNil(later.nowBlock, "「いまここ」 on today's event only")
        XCTAssertEqual(later.state, .upcoming)
    }

    func testTheShareRead() {
        XCTAssertEqual(CardMemo.readRatio(offset: 0, contentHeight: 2000, viewportHeight: 800), 0)
        XCTAssertEqual(CardMemo.readRatio(offset: 600, contentHeight: 2000, viewportHeight: 800), 0.5)
        XCTAssertEqual(CardMemo.readRatio(offset: 5000, contentHeight: 2000, viewportHeight: 800), 1)
        XCTAssertEqual(CardMemo.readRatio(offset: -40, contentHeight: 2000, viewportHeight: 800), 0, "the bounce at the top")
        XCTAssertEqual(CardMemo.readRatio(offset: 0, contentHeight: 300, viewportHeight: 800), 1, "all in view: read")
    }

    // MARK: - The model

    func testTheChipsInOrder() {
        let day = DayKey(year: 2027, month: 3, day: 3)
        let memo = String(repeating: "あ", count: 1398)
        let weekly = RepeatShown.simple(RepeatChoice(frequency: .weekly, end: .never))
        let model = EventCardModel.make(facts(start: at(day, 10), end: at(day, 11), notes: memo, repeatShown: weekly),
                                        now: at(day, 12), calendar: calendar, locale: ja)
        XCTAssertEqual(model.state, .done)
        let memoChip = L.format("card.memo.chip", L.plural("card.memo.characters", count: 1398, DateText.number(1398, L.language)),
                                L.plural("card.memo.minutes", count: 3, L.count(3)))
        XCTAssertEqual(model.facts.calendarTitle, "仕事", "the calendar has its own line, no chip")
        XCTAssertEqual(model.chipTexts, [EventRepeatSection.pickName(.weekly), L.text("card.chip.done"), memoChip])
        XCTAssertEqual(model.details, [.repeats(EventRepeatSection.pickName(.weekly))])
        XCTAssertEqual(model.timeText, "10:00 \u{2013} 11:00")
        XCTAssertEqual(model.dateText, DateText.dayTitle(day, L.language))
        XCTAssertNil(model.position)
        XCTAssertEqual(EventCardModel.make(facts(start: at(day, 10), end: at(day, 11)), now: at(day, 9), index: 1, count: 7).position,
                       L.format("card.position", L.count(2), L.count(7)))
        let allDay = EventCardModel.make(facts(start: day.startOfDay(in: calendar), end: day.adding(days: 1).startOfDay(in: calendar), allDay: true),
                                         now: at(day, 9))
        XCTAssertEqual(allDay.timeText, L.text("event.allDay"))
        XCTAssertEqual(allDay.state, .now)
        XCTAssertNil(allDay.memo)
    }

    /// An event over several days names its first and its last day (a card of 10/9–10/13 said 10/9 only until 2026-12-28).
    func testAnEventOverSeveralDaysNamesBothEnds() {
        let first = DayKey(year: 2026, month: 10, day: 9)
        func text(_ start: Date, _ end: Date, allDay: Bool = false) -> String {
            EventCardModel.make(facts(start: start, end: end, allDay: allDay), now: at(first, 9), calendar: calendar).dateText
        }
        func midnight(_ days: Int) -> Date { first.adding(days: days).startOfDay(in: calendar) }
        func span(_ days: Int) -> String { DateText.daySpanTitle(first: first, last: first.adding(days: days), L.language) }
        XCTAssertEqual(text(midnight(0), midnight(5), allDay: true), span(4), "all day, the 9th to the 13th")
        XCTAssertEqual(text(midnight(0), midnight(1), allDay: true), DateText.dayTitle(first, L.language), "one day")
        XCTAssertEqual(text(at(first, 22), at(first.adding(days: 1), 6)), span(1), "over midnight")
        XCTAssertEqual(text(at(first, 22), midnight(1)), DateText.dayTitle(first, L.language), "till midnight: one day")
        XCTAssertEqual(text(at(first, 22), at(first, 22)), DateText.dayTitle(first, L.language), "no length")
        XCTAssertFalse(EventCardModel.make(facts(start: at(first, 22), end: midnight(1)), now: at(first.adding(days: 1), 9), calendar: calendar).isToday,
                       "an end at 0:00 is not the next day's")

        XCTAssertEqual(DateText.daySpanTitle(first: first, last: first.adding(days: 4), .ja), "2026年10月9日(金)〜10月13日(火)")
        XCTAssertEqual(DateText.daySpanTitle(first: DayKey(year: 2026, month: 12, day: 31), last: DayKey(year: 2027, month: 1, day: 2), .ja),
                       "2026年12月31日(木)〜2027年1月2日(土)")
        let english = DateText.daySpanTitle(first: first, last: first.adding(days: 4), .en, region: "US")
        for part in ["Fri, Oct 9", "Tue, Oct 13", "2026"] { XCTAssertTrue(english.contains(part), english) }
    }

    func testTheDetailsAndTheAlarms() {
        let day = DayKey(year: 2027, month: 3, day: 3)
        let url = URL(string: "https://example.com/a")!
        let model = EventCardModel.make(facts(start: at(day, 10), end: at(day, 11), url: url, alarms: [.relative(-900), .relative(0)]),
                                        now: at(day, 9))
        XCTAssertEqual(model.details.first, .url(url))
        guard case .alarms(let texts)? = model.details.dropFirst().first else { return XCTFail("the alarms row") }
        XCTAssertEqual(texts.count, 2)
        XCTAssertEqual(texts[1], L.text("card.alarm.atStart"))
        XCTAssertNotEqual(EventCardModel.alarmText(.relative(-900)), EventCardModel.alarmText(.relative(900)), "before and after differ")
    }
}
