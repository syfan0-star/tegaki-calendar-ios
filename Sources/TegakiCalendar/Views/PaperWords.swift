import Layout
import UIKit

/// The words of the paper and of the headings above it, and how they are fitted into their boxes
/// (1.2, docs/M7B_CONTRACT.md §4.1 F-0–F-11, §10.5). Everything takes the language, so the tests can
/// measure all ten (`PaperFitTests`); the renderers and views pass `L.language`.
///
/// **ja takes 1.1's path** (the heading of §4.1): the boxes, `PaperText.drawLine` and the modifiers
/// of 1.1, so the Japanese pictures stay the same pixel for pixel (J-4), including the texts 1.1 cut
/// with 「…」. The new ways of drawing (`drawFittedLine`, the wider boxes, the separate `Text`s, the
/// added modifiers) are for the other languages only.
enum PaperWords {
    /// Below this column width (pt) a week column shows the weekday's sign instead of its short name
    /// (F-9), and the first of a month drops its weekday (M4C-28). 「10/1」 with its weekday is about 75 pt.
    static let narrowWeekColumnPoints: CGFloat = 75

    // MARK: - Weekdays

    /// F-1: the weekday's sign in a year cell (§3.3). `weekday` is `DayKey.weekday` (0 = Sunday).
    static func yearWeekday(_ weekday: Int, _ language: UILanguage) -> String {
        DateText.weekdays(.letter, language)[clamped(weekday)]
    }

    /// F-1: the one scale of the seven signs of a year cell: the scale at which the widest sign fits in
    /// the font of today's heavy weight, not below `yearWeekdayMinScale`. nil for ja (1.1's `drawLine`).
    static func yearWeekdayScale(boxWidth: CGFloat, fontSize: CGFloat, _ language: UILanguage) -> CGFloat? {
        guard language != .ja else { return nil }
        let signs = (0..<7).map { yearWeekday($0, language) }
        return PaperText.fittedScale(of: signs, width: boxWidth, font: UIFont.systemFont(ofSize: fontSize, weight: .heavy), minScale: yearWeekdayMinScale)
    }

    /// F-1's floor. The contract's 0.7 cut pt-BR's 「dom」 to 「d…」: with the font's tracking at that
    /// size it is 24.9 lu in the 23.4 lu box (docs/M7B.md, P).
    static let yearWeekdayMinScale: CGFloat = 0.65

    /// F-8, §10.5: the 7 names of the month page's weekday row, in the order of `weekStart`: the signs
    /// in Chinese, Japanese and Korean (ja 「月火水木金土日」, Sunday first 「日月火水木金土」), the short
    /// names in the other languages (at most 26.5 pt, an iPhone's column is 57.4 pt).
    static func monthHeaderWeekdays(_ language: UILanguage, weekStart: WeekStart) -> [String] {
        let names = DateText.weekdays(language.isCJK ? .letter : .short, language)
        return weekStart.order.map { names[$0] }
    }

    /// One column of the month page's weekday row. `weekday` is `DayKey.weekday`.
    struct MonthHeaderColumn: Equatable {
        var weekday: Int
        var name: String
        /// Spoken instead of `name` (§4.2).
        var fullName: String
        /// The colour goes with the weekday, not with the column (§10.5): Saturday blue, Sunday red.
        var tone: DayTone
    }

    /// The month page's weekday row of `layout`, for the sticky header and the PDF (§10.5): the order
    /// is read from the layout's first row, the layouts have no `weekStart` of their own (§10.1).
    static func monthHeaderColumns(_ layout: MonthPageLayout, _ language: UILanguage) -> [MonthHeaderColumn] {
        let first = layout.rows.first?.days.first
        let weekStart = first.flatMap { WeekStart(weekPageDate: $0) } ?? .monday
        let names = monthHeaderWeekdays(language, weekStart: weekStart)
        let fullNames = DateText.weekdays(.full, language)
        return weekStart.order.enumerated().map { column, weekday in
            MonthHeaderColumn(weekday: weekday, name: names[column], fullName: fullNames[weekday], tone: weekdayTone(weekday))
        }
    }

    /// Saturday and Sunday by the weekday alone (a holiday does not colour the weekday row).
    static func weekdayTone(_ weekday: Int) -> DayTone {
        switch weekday {
        case 6: return .saturday
        case 0: return .sundayOrHoliday
        default: return .normal
        }
    }

    /// F-9: the weekday over a week column: the sign below `narrowWeekColumnPoints`, else the short
    /// name (ja: the same one character).
    static func weekColumnWeekday(_ weekday: Int, columnWidth: CGFloat, _ language: UILanguage) -> String {
        DateText.weekdays(columnWidth < narrowWeekColumnPoints ? .letter : .short, language)[clamped(weekday)]
    }

    /// F-9 (docs/M7B.md, FIX3): a language whose signs have three letters (pt-BR's 「dom」, 26–27 pt at
    /// 12 pt) has the weekday over the number instead of beside it, at every zoom and on every device.
    /// Beside a number of 30 pt there are 16 pt on an iPhone 17 and less on a smaller one, where 「dom」 ended
    /// in 「…」 even at 0.6 and the seven columns shrank each to its own size. Over the number the seven are
    /// the same 12 pt. Not by the column's width: the heading's height would change during a pinch, and with
    /// it the paper area the zoom is computed from. ja and the others stay beside the number (J-4).
    static func weekColumnStacksWeekday(_ language: UILanguage) -> Bool {
        guard language != .ja else { return false }
        return DateText.weekdays(.letter, language).contains { $0.count >= 3 }
    }

    /// F-9: the name to fall back on when the holiday's full name does not fit a week column; nil where
    /// there is nothing to fall back on (ja keeps 1.1's one `Text`, which ends in 「…」).
    static func weekColumnShortHoliday(_ label: DateLabel, _ language: UILanguage) -> String? {
        guard language != .ja, let short = label.holidayShortName, !short.isEmpty, short != label.holidayName else { return nil }
        return short
    }

    // MARK: - Months

    /// F-8: the 12 titles of the year page's month row and their common scale. ja: 「1月」…「12月」 and
    /// nil (1.1: each title shrinks on its own, to 0.7). The others: the short names at
    /// `min(1, (columnWidth − 4) ÷ the widest)`, and below 0.7 the numbers 「1」…「12」 at full size.
    static func yearColumnTitles(columnWidth: CGFloat, fontSize: CGFloat, _ language: UILanguage) -> (titles: [String], scale: CGFloat?) {
        let names = (1...12).map { DateText.monthName($0, .short, language) }
        guard language != .ja else { return (names, nil) }
        let font = UIFont.systemFont(ofSize: fontSize, weight: .semibold)
        let widest = names.map { PaperText.naturalWidth(of: $0, font: font) }.max() ?? 0
        let scale = widest > 0 ? min(1, (columnWidth - 4) / widest) : 1
        if scale >= yearMonthMinScale {
            return (names, scale)
        }
        return ((1...12).map { String($0) }, 1)
    }

    /// F-8: below this the year's month row shows numbers.
    static let yearMonthMinScale: CGFloat = 0.7

    // MARK: - 「終日」

    /// F-7: the word in the gutter of the all-day band: the full form when it fits `widthPoints − 6`
    /// at `fontSize`, else the short form when that fits, else nil (nothing is shown; VoiceOver does
    /// not read it anyway). ja: always 「終日」, also where it is cut as in 1.1 (an iPhone at full width).
    static func allDayLabel(widthPoints: CGFloat, fontSize: CGFloat, _ language: UILanguage) -> String? {
        let full = language == L.language ? L.text("allday.label") : L.text("allday.label", in: language)
        guard language != .ja else { return full }
        let font = UIFont.systemFont(ofSize: fontSize)
        let room = widthPoints - allDayLabelPad
        if PaperText.naturalWidth(of: full, font: font) <= room {
            return full
        }
        let short = language == L.language ? L.text("allday.label.short") : L.text("allday.label.short", in: language)
        return PaperText.naturalWidth(of: short, font: font) <= room ? short : nil
    }

    /// The relief's word for the gutter of the all-day row, one rule for every language: the full form in `room` pt, at `fontSize` or a little
    /// smaller (`allDayFullLeast`), else the short form, no smaller than can be read (`allDayLeast`; the hours under it are smaller there), else nil: never a part of a word.
    static func allDayWord(room: CGFloat, fontSize: CGFloat, _ language: UILanguage) -> (word: String, size: CGFloat)? {
        for (key, least) in [("allday.label", allDayFullLeast), ("allday.label.short", allDayLeast)] {
            // l10n-dynamic: allday.label
            let word = language == L.language ? L.text(key) : L.text(key, in: language)
            let size = stride(from: fontSize, through: least, by: -0.5).first { PaperText.keptWidth(of: word, font: .systemFont(ofSize: $0)) <= room }
            if let size { return (word, size) }
        }
        return nil
    }

    static let allDayFullLeast: CGFloat = 8
    static let allDayLeast: CGFloat = 6

    /// `AllDayBandView.textPad` and `PDFPageRenderer.barTextPad`.
    static let allDayLabelPad: CGFloat = 6

    // MARK: - Which way a line is drawn

    /// F-2b (docs/M7B.md FIX5): how far a year cell's holiday name sits below 1.1's place (the header + 1).
    /// The weekday letter's line (15 lu from y 3, 17.9 high) already reaches into the name's (from y 17): with
    /// ja's font the glyphs keep apart, but the Chinese and Korean ones of a letter (四・五・토) and of a name
    /// (国庆节・개천절) met on the App Store's photos (run 42077397646, zh-Hans worst). 3 lu clears them; the
    /// name still ends near y 33 of the 60. ja stays where 1.1 draws it, and Latin names have room already.
    static func yearHolidayNameDrop(_ language: UILanguage) -> CGFloat {
        switch language {
        case .zhHans, .zhHant, .ko: return 3
        default: return 0
        }
    }

    /// F-2: a holiday name in a year cell: ja 1.1's `drawLine`, the others down to 0.8.
    static func yearHolidayFit(_ language: UILanguage) -> PaperText.LineFit {
        language == .ja ? .oneOne : .fitted(minScale: 0.8)
    }

    /// F-3: a holiday name in a month cell: ja 1.1's `drawLine`, the others down to 0.9.
    static func monthHolidayFit(_ language: UILanguage) -> PaperText.LineFit {
        language == .ja ? .oneOne : .fitted(minScale: 0.9)
    }

    /// F-10: the modifiers of the day heading's month and weekday, and the priority of the holiday's
    /// capsule. ja: the values SwiftUI has without them (1.1 has no modifier there).
    /// `oneHeight` (1.8, 0r-119): one line in every language, down to 0.6 (the thin block's): 100 pt of column hold 「水曜日」 beside 「28」.
    static func dayHeadingFit(_ language: UILanguage, oneHeight: Bool = false) -> (lineLimit: Int?, minScale: CGFloat, holidayPriority: Double) {
        if oneHeight { return (1, 0.6, -1) }
        return language == .ja ? (nil, 1, 0) : (1, 0.8, -1)
    }

    /// F-10 (docs/M7B.md, FIX4): the holiday's name for the line of the month's name, for a column where
    /// the capsule does not fit whole (an iPhone's 131–151 pt, where the capsule of priority −1 came down
    /// to 「…」 and this was the only place on the page to read the name). nil where there is nothing to do:
    /// no holiday, and ja, which keeps 1.1's one row with its modifiers (J-4) — but not where the heading has one height (`oneHeight`, 0r-119).
    static func dayHeadingHolidayLine(_ label: DateLabel, _ language: UILanguage, oneHeight: Bool = false) -> String? {
        guard oneHeight || language != .ja, let name = label.holidayName, !name.isEmpty else { return nil }
        return name
    }

    /// F-10: a name too long for that line, in two lines (with 16.7 pt of the weekday, 38 pt: the heading's
    /// height does not change). About the 8.8 pt the 11 pt line could shrink to with 0.8.
    static let dayHeadingLongHolidayPoints: CGFloat = 9

    /// F-10: the height of the heading's lines that does not change its height: `minHeight` 52 less the padding 12.
    static let dayHeadingLinesMaxHeight: CGFloat = 40

    private static func clamped(_ weekday: Int) -> Int {
        max(0, min(6, weekday))
    }
}
