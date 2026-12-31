import Layout
import SwiftUI
import UIKit

/// The fixed heading above the paper (contract §4.3). It never scrolls vertically, cannot be
/// written on, and its columns match the paper's: since M4b every row is a `PaperRow` placed with
/// the canvas's horizontal offset and zoom (`viewport`, M4B_CONTRACT §1.4), so on an iPhone — and
/// on every device on the year page — the heading follows the paper sideways and what lies outside
/// the viewport is clipped. The gutter columns (the time labels, the year's day numbers) are part of
/// the paper and move with it (D2).
///
/// | page  | content                                                       | tap                  |
/// | ----- | ------------------------------------------------------------- | -------------------- |
/// | month | the weekday row 月…日 (M2)                                      | —                    |
/// | week  | 7 day headers: weekday + date number (+ holiday)               | column → day page    |
/// | day   | the date, "10月", "日曜日", the holiday badge; the memo column | —                    |
/// | year  | "1月"…"12月" over the 12 columns                               | month → month page   |
///
/// 1.4.3 (docs/R1_4_3_CONTRACT.md §4.4, 0g-14): the joined months' weekday row also carries each table's month label
/// (`spanMonthRow`, `monthLabels`); the one page never does. Likewise (§5.3, 0g-22) the joined years' month-name row carries
/// each page's year over its date column (`spanYearRow`, `yearLabels`); the one year page never does.
struct StickyHeaderView: View {
    var paper: PaperContent
    /// The current time (decides the current month of the year header).
    var now: Date
    /// The paper's horizontal offset and zoom (M4B_CONTRACT §1.1). `.zero` (width 0) means the
    /// canvas has not reported one yet: the rows then use `PaperViewport.initial(_:viewportWidth:)`
    /// (fit-to-width since M4c) for the proposed width, the value the screen starts from too (it
    /// passes a width > 0 viewport from its first frame, so this only covers the moment right after
    /// `attach`). Since M4c `offsetX` is negative when the paper is narrower than the viewport and
    /// centred (M4C_CONTRACT §1.4): `x(ofPaper:)` then shifts the columns right by the margin, so the
    /// heading lines up with the paper on its own. Defaulted so the screen builds before and after
    /// it passes one.
    var viewport: PaperViewport = .zero
    /// 1.3 (docs/M7C_CONTRACT.md §3.8, §3.13; the lead's decision 4 of docs/M7C.md, S1 の残り): the window of
    /// joined weeks or days whose columns the row lays out side by side, each page from its slot's x, with
    /// `viewport` the canvas's offset and zoom over the whole window (`spanWeekRow`, `spanDayRow`). Only there
    /// the heading thins out when its columns get too narrow (`weekCellForm`, `dayBlockForm`) and the week's
    /// time column carries the month of the week's first day (`weekGutterTitle`). nil, or a window of one
    /// page (`PaperSpan.isJoined` false): the heading of `paper` alone, 1.2.3's. The title above it, and the
    /// narrow screen's two-row title, stay the focus page's (the screen's `PageHeaderView`, §3.13).
    var span: PaperSpan? = nil
    /// The language of the day page's heading (F-10) and, since 1.3, of the week page's day cells (F-9: the
    /// weekday's sign, its place over or beside the number, the short holiday name). Always `L.language` in
    /// the app; the tests, which run in Japanese (0-25), pass the others to measure them.
    var language: UILanguage = L.language
    /// The region whose order the first of a month has (`DateText.dayAndMonth`): the device's in the app, others in the tests.
    var region: String? = Locale.current.region?.identifier
    var onDayTap: (DayKey) -> Void
    var onMonthTap: (YearMonth) -> Void
    /// 1.8 (docs/R1_8_CONTRACT.md §2 (the P・F row), §3.12, §3.13, §3.14): the heading in relief — the relief colours, and on the
    /// week and the day a date whose day has a level in `relief.dayLevels` (a score above 0) stands on a small slab. nil (the
    /// default): today's heading, pixel for pixel.
    var relief: ReliefStyle? = nil
    /// 1.8 (§2, §3.3): the frames of the week's and the day's dates in the window's coordinates (SwiftUI's `.global`), each time
    /// they change, for the screen's header swipe (`shouldReceive` takes only the touches that start on a date). nil (the
    /// default): nothing is measured.
    var onDateFrames: (([DayKey: CGRect]) -> Void)? = nil

    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §3.8, 0g-20): the joined row goes by the window's kind — the day's, the week's, the
    /// month's (`spanMonthRow`: the weekday row of each page and, since D1b, each table's month label, §4.4) and, since D1y,
    /// the year's (`spanYearRow`: the month-name row of each page and its year's label, §5.3). Never the week's for another kind.
    var body: some View {
        if let span = span, span.isJoined {
            switch span.kind {
            case .day:
                spanDayRow(span)
            case .week:
                spanWeekRow(span)
            case .month:
                spanMonthRow(span)
            case .year:
                spanYearRow(span)
            }
        } else {
            pageRow
        }
    }

    /// The heading of `paper` alone (1.2.3's rows).
    @ViewBuilder
    private var pageRow: some View {
        switch paper {
        case .month(let content):
            monthRow(content.layout)
        case .week(let content):
            weekRow(content.layout)
        case .day(let content):
            dayRow(content.layout)
        case .year(let content):
            yearRow(content)
        }
    }

    // MARK: - Month (M2's weekday row)

    /// 1.2 (§10.5): the order is the layout's first row and the colour goes with the weekday, so a
    /// Sunday-first page has its red Sunday in the first column and its blue Saturday in the last.
    private func monthRow(_ layout: MonthPageLayout) -> some View {
        PaperRow(kind: .month, viewport: viewport, columns: Array(repeating: PaperSpec.monthColumnWidth, count: PaperSpec.monthColumns)) {
            ForEach(toned(PaperWords.monthHeaderColumns(layout, L.language)), id: \.weekday) { column in
                Text(column.name)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Self.toneColor(column.tone) ?? .primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
                    .accessibilityLabel(column.fullName)
            }
        }
        .clipped()
        .background { StripGround(color: weekdayRowGround) }
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color(uiColor: .separator))
                .frame(height: 0.5)
        }
    }

    // MARK: - Week

    private func weekRow(_ layout: WeekPageLayout) -> some View {
        let columns = [PaperSpec.weekGutter] + Array(repeating: PaperSpec.weekColumnWidth, count: PaperSpec.weekColumns)
        let points = viewport.width(ofPaper: PaperSpec.weekColumnWidth), form = weekForm(joined: false, points)
        let anchor = DayKey(now, calendar: DayKey.deviceCalendar).dayNumber
        return PaperRow(kind: .week, viewport: viewport, columns: columns) {
            weekRowStrut(layout.dateLabels)
            ForEach(layout.dateLabels, id: \.day) { label in
                spanWeekDayCell(label, form: form, anchor: anchor, columnPoints: points, holidays: Self.hasHoliday(layout.dateLabels))
            }
        }
        .clipped()
        .paperGround(paperColor, relief: relief, paperWidth: paperWidth, viewport: viewport)
        .overlay(alignment: .bottom) { bottomLine }
        .modifier(ReliefDateFramesReport(report: onDateFrames))
    }

    /// 1.8 (§3.12): with the relief on, columns too narrow for the number's 30 pt box (an iPhone in landscape) keep every number, smaller,
    /// as long as it can be read (`smallNumberPoints`): a slab without its number looks like a missing date. Narrower than that one page
    /// too thins as the joined weeks do. Else, and without the relief, 1.2.3's one page and 1.3's joined weeks; the joined weeks' number
    /// alone (`.number`) gets its weekday with the relief: the all-day row takes height, so an iPhone's joined week with three lines of
    /// all-day events opens with columns of about 43 pt, and seven numbers without a weekday are hard to read.
    func weekForm(joined: Bool, _ points: CGFloat) -> WeekCellForm {
        guard relief != nil, points.isFinite, points > 0, points < Self.joinedWeekNumberPoints else {
            let form = Self.weekCellForm(joined: joined, columnPoints: points)
            guard relief != nil, form == .number else { return form }
            return .weekdayAndNumber(Self.weekdayPlace(columnPoints: points, language))
        }
        if let size = Self.smallNumberPoints(columnPoints: points) { return .small(size) }
        return Self.weekCellForm(joined: true, columnPoints: points)
    }

    /// The size (pt) of a week's numbers in columns of `columnPoints`, one for all of them: two digits and a point beside them inside the
    /// slab, at most the small slab's 17 pt, at least 10. nil: two digits of 10 pt would touch the next column's.
    static func smallNumberPoints(columnPoints: CGFloat) -> CGFloat? {
        guard columnPoints.isFinite, columnPoints >= twoDigits(leastNumberPoints) + 2 else { return nil }
        let room = columnPoints - 2 * ReliefHeaderSlab.margin - 2
        return stride(from: tightNumberPoints, to: leastNumberPoints, by: -0.5).first { twoDigits($0) <= room } ?? leastNumberPoints
    }

    /// Where the weekdays stand in a joined week's columns of `columnPoints`, the same in all seven: beside the numbers while the widest sign
    /// and today's circle stand in the slab side by side, half a point clear of its edges — at the small slab's sizes, or with a circle of
    /// 24 pt and a sign of at least 10 pt (from 41 pt on in Japanese, from 47 with signs of two letters) — else, and in a language that has
    /// them over the number at every width (`PaperWords.weekColumnStacksWeekday`), over them.
    static func weekdayPlace(columnPoints: CGFloat, _ language: UILanguage) -> WeekdayPlace {
        guard columnPoints.isFinite, !PaperWords.weekColumnStacksWeekday(language) else { return .over }
        let signs = DateText.weekdays(.letter, language), room = columnPoints - 2 * (ReliefHeaderSlab.margin + 0.5) - tightTodayGap
        let sizes = [(tightWeekdayPoints, tightCircle(language)), (tightWeekdayPoints, leastCircle), (tightWeekdayPoints - 0.5, leastCircle), (tightWeekdayPoints - 1, leastCircle)]
        let fits = sizes.first { sign, circle in
            signs.allSatisfy { PaperText.keptWidth(of: $0, font: .systemFont(ofSize: sign, weight: .bold)) + circle <= room }
        }
        return fits.map { .beside(sign: $0, circle: $1) } ?? .over
    }

    static let tightWeekdayPoints: CGFloat = 11
    /// Between today's weekday and its circle there (pt).
    static let tightTodayGap: CGFloat = 2
    static let tightNumberPoints: CGFloat = 17
    static let leastNumberPoints: CGFloat = 10

    /// How wide two digits of the heading's font are (pt).
    static func twoDigits(_ size: CGFloat) -> CGFloat {
        PaperText.width(of: "00", font: .monospacedDigitSystemFont(ofSize: size, weight: .semibold))
    }

    /// Below this column width (pt) the first of a month (「10/1」, about 75 pt with its weekday) does
    /// not fit: its weekday letter is dropped and the row may scale its text down to 60 % (M4C-28,
    /// M4C_CONTRACT §1.4). An iPhone's overview has 54.8 pt columns; 「水 7」 (about 50 pt) still fits.
    static let narrowWeekColumnPoints: CGFloat = PaperWords.narrowWeekColumnPoints

    /// 1.8 (0r-119): the relief's week row is as tall in every form as with wide columns (`weekDayCell`'s 30 pt number, the weekday's line where
    /// it stands over the number, a holiday's line): this stands unseen in the time column. The zoom follows the paper's height, so a row that
    /// were lower in narrow columns would give the paper the room that makes the columns wide again, and so on for ever.
    @ViewBuilder
    private func weekRowStrut(_ labels: [DateLabel]) -> some View {
        if relief == nil {
            Color.clear
        } else {
            VStack(spacing: 1) {
                VStack(spacing: 0) {
                    if PaperWords.weekColumnStacksWeekday(language) {
                        Text(verbatim: "0").font(.system(size: 12, weight: .medium))
                    }
                    Color.clear.frame(width: 1, height: 30)
                }
                if Self.hasHoliday(labels) {
                    weekDayHoliday("0")
                }
            }
            .fixedSize()
            .padding(.vertical, 4)
            .hidden()
            .accessibilityHidden(true)
        }
    }

    /// The relief's narrow cells fill the row (`weekRowStrut`), so their tints reach its lower line; what they show stays where it was.
    private var weekCellMaxHeight: CGFloat? { relief != nil && hasSmallSlabs ? .infinity : nil }

    private static func hasHoliday(_ labels: [DateLabel]) -> Bool { labels.contains { !($0.holidayName ?? "").isEmpty } }

    /// How the whole cells (`weekDayCell`) write a week in columns of `columnPoints`, the same in all seven: `tight` at the small slabs' sizes
    /// (`tightWeekdayPoints`), `place` where the weekday stands once today's, as large as the others, has no room beside its circle even so; nil:
    /// beside it as ever (over it in a language that always has it there); `todayGap` between the two. Up to 1.8 today's alone shrank there, or was
    /// cut. With the relief off the wide sizes give way to the tight ones only where they lack more than a point (which shows nowhere: an iPhone's
    /// week keeps them); under `joinedWeekNumberPoints` it is 1.2.3's one page.
    static func wholeWeek(columnPoints: CGFloat, relief: Bool, _ language: UILanguage) -> (tight: Bool, place: WeekdayPlace?, todayGap: CGFloat) {
        let small = relief && columnPoints < ReliefHeading.smallSlab
        guard columnPoints.isFinite, columnPoints >= joinedWeekNumberPoints, columnPoints < narrowWeekColumnPoints,
              !PaperWords.weekColumnStacksWeekday(language) else { return (small, nil, small ? tightTodayGap : wideGap) }
        func fits(_ sign: CGFloat, _ gap: CGFloat, _ circle: CGFloat, lacking: CGFloat = 0) -> Bool {
            DateText.weekdays(.letter, language).allSatisfy {
                PaperText.keptWidth(of: $0, font: .systemFont(ofSize: sign, weight: .bold)) + gap + circle <= columnPoints - 2 * wholeCellPadding + lacking
            }
        }
        if !small, let gap = [wideGap, tightTodayGap].first(where: { fits(wideWeekdayPoints, $0, wideCircle, lacking: $0 == wideGap ? 0 : 1) }) { return (false, nil, gap) }
        guard fits(tightWeekdayPoints, tightTodayGap, tightCircle(language)) else { return (true, weekdayPlace(columnPoints: columnPoints, language), tightTodayGap) }
        return (true, small ? nil : .beside(sign: tightWeekdayPoints, circle: tightCircle(language)), tightTodayGap)
    }

    /// Today's circle under its weekday where a holiday's name comes below it too (two digits make it a capsule).
    static let holidayWeekCircle: CGFloat = 19
    static let wideWeekdayPoints: CGFloat = 12
    static let wideGap: CGFloat = 4
    static let wideCircle: CGFloat = 30
    static let wholeCellPadding: CGFloat = 2

    /// Does the first of a month keep its weekday beside its date (「10/1」) in `room` pt, `pad` of them around the date: while the date is at
    /// least 0.65 of its size there. A narrower column (an iPhone's of a joined week) has the date alone.
    static func firstKeepsWeekday(_ label: DateLabel, sign: CGFloat, gap: CGFloat, number: CGFloat, pad: CGFloat, room: CGFloat, _ language: UILanguage,
                                  region: String? = Locale.current.region?.identifier) -> Bool {
        let word = PaperText.keptWidth(of: DateText.weekdays(.letter, language)[label.day.weekday], font: .systemFont(ofSize: sign, weight: label.isToday ? .bold : .medium))
        let date = PaperText.keptWidth(of: DateText.dayAndMonth(label.day, language, region: region), font: .monospacedDigitSystemFont(ofSize: number, weight: .semibold))
        return room - firstWeekdayPad - word - gap - pad >= date * 0.65
    }

    /// Before the weekday of the first of a month in a narrow column (pt): the date takes all the room, and the word would stand on the slab's edge.
    private static let firstWeekdayPad: CGFloat = 1.5

    /// The first of a month's date (「10/1」, de "1.10."), longer than the other numbers, alone in `room` pt and never cut: the space at its sides
    /// (`pad` as ever) and how small its letters may be. Where 0.6 of `size` is still too wide in its box (`box` pt at least, today's circle) it has the
    /// small slab's 2 pt there and letters as large as fit, down to half. Not even those in the column (one page narrower than about 30 pt with the
    /// relief off, an iPhone in landscape): as 1.2.3 had it.
    static func dateFit(_ date: String, size: CGFloat, pad: CGFloat, box: CGFloat, room: CGFloat) -> (pad: CGFloat, scale: CGFloat) {
        func wide(_ scale: CGFloat) -> CGFloat { PaperText.keptWidth(of: date, font: .monospacedDigitSystemFont(ofSize: size * scale, weight: .semibold)) }
        let inside = max(box, room), least = max(min(pad, 2), (inside - room) / 2)
        return wide(0.6) + 2 * pad <= inside || wide(0.5) + 2 * least > inside ? (pad, 0.6) : (least, 0.5)
    }

    private func weekDayCell(_ label: DateLabel, columnPoints: CGFloat, holidays: Bool) -> some View {
        let number = weekNumber(label)
        // F-9: over the number there is room for the weekday of the first of a month too.
        let stacked = PaperWords.weekColumnStacksWeekday(language), week = Self.wholeWeek(columnPoints: columnPoints, relief: relief != nil, language)
        let gap: CGFloat = label.isToday ? week.todayGap : (week.tight ? 3 : Self.wideGap)
        let isNarrowFirst = label.day.day == 1 && columnPoints < Self.narrowWeekColumnPoints
        let showsWeekday = !isNarrowFirst || Self.firstKeepsWeekday(label, sign: week.tight ? Self.tightWeekdayPoints : Self.wideWeekdayPoints, gap: gap, number: week.tight ? 17 : 18,
                                                                    pad: week.tight ? (label.isToday ? 4 : 0) : 12, room: columnPoints - 2 * Self.wholeCellPadding, language, region: region)
        let tone = toneInk(label.tone)
        // With the relief off the row stays as tall as with the wide sizes (the relief's has its strut).
        let least = relief == nil ? Self.wideCircle : nil
        let inside = columnPoints - 2 * Self.wholeCellPadding, room = stacked || week.place == .over || !showsWeekday ? inside : nil
        return Button {
            onDayTap(label.day)
        } label: {
            VStack(spacing: 1) {
                Group {
                    if stacked {
                        VStack(spacing: 0) {
                            weekDayWeekday(label, tone: tone)
                            weekDayNumber(number, label, tone: tone, room: room)
                        }
                    } else if week.place == .over {
                        // Where a holiday's name is written under them both lines are lower, in all seven: the row keeps its height.
                        VStack(spacing: 0) {
                            weekDayWeekday(label, tone: tone, size: Self.tightWeekdayPoints)
                                .fixedSize()
                                .frame(height: holidays ? 11 : nil)
                            weekDayNumber(number, label, tone: tone, tight: true, circle: holidays ? Self.holidayWeekCircle : nil, room: room)
                        }
                        .frame(minHeight: least)
                    } else if case .beside(let sign, let circle) = week.place {
                        HStack(spacing: gap) {
                            if showsWeekday {
                                weekDayWeekday(label, tone: tone, size: sign)
                                    .fixedSize()
                                    .padding(.leading, isNarrowFirst ? Self.firstWeekdayPad : 0)
                            }
                            weekDayNumber(number, label, tone: tone, tight: true, circle: circle, room: room)
                        }
                        .frame(minHeight: least)
                    } else {
                        HStack(spacing: gap) {
                            if showsWeekday, isNarrowFirst {
                                weekDayWeekday(label, tone: tone)
                                    .fixedSize()
                                    .padding(.leading, Self.firstWeekdayPad)
                            } else if showsWeekday {
                                weekDayWeekday(label, tone: tone)
                            }
                            weekDayNumber(number, label, tone: tone, room: room)
                        }
                    }
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                if let holiday = label.holidayName, !holiday.isEmpty {
                    if let short = PaperWords.weekColumnShortHoliday(label, language) {
                        // F-9: outside ja the short name when the full one does not fit, not an open bracket.
                        ViewThatFits(in: .horizontal) {
                            weekDayHoliday(holiday)
                            weekDayHoliday(short)
                        }
                    } else {
                        weekDayHoliday(holiday)
                    }
                } else if week.place == .over, holidays {
                    weekDayHoliday("0")
                        .hidden()
                }
            }
            .padding(.vertical, 4)
            .padding(.horizontal, Self.wholeCellPadding)
            .frame(maxWidth: .infinity, minHeight: 48)
            .frame(maxHeight: weekCellMaxHeight, alignment: .top)
            .background(label.isToday ? todayTint : (label.tone != .normal ? weekendTint : Color.clear))
            .background { reliefDateSlab(label.day) }
            .overlay(alignment: .leading) { columnLine }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L.format("header.day.spoken", Self.dayLabel(label)))
        .modifier(DaySpokenDate(day: label.day))
        .modifier(ReliefDateFrame(day: label.day, reports: onDateFrames != nil))
    }

    /// The day's number; the first of a month has its month too, in the language's own order (「10/1」, fr "1/10").
    private func weekNumber(_ label: DateLabel) -> String {
        label.day.day == 1 ? DateText.dayAndMonth(label.day, language, region: region) : "\(label.day.day)"
    }

    private func weekDayWeekday(_ label: DateLabel, tone: Color?, size: CGFloat? = nil) -> some View {
        Text(PaperWords.weekColumnWeekday(label.day.weekday, columnWidth: viewport.width(ofPaper: PaperSpec.weekColumnWidth), language))
            .font(.system(size: size ?? (isTightWeek ? Self.tightWeekdayPoints : 12), weight: label.isToday ? .bold : .medium))
            .foregroundStyle(label.isToday ? accentColor : (tone ?? ink2))
    }

    /// `circle`: today's beside its weekday in a narrow column (`WeekdayPlace.beside`). Two digits and the 2 pt at their sides are wider than
    /// the least one: there they get no more than the circle `weekdayPlace` counts, or it would stand on the slab's edge (「10/1」 is wider).
    /// `room`: what the first of a month has for its date alone (`dateFit`); nil beside its weekday, where `firstKeepsWeekday` looked at it.
    private func weekDayNumber(_ number: String, _ label: DateLabel, tone: Color?, tight: Bool? = nil, circle: CGFloat? = nil, room: CGFloat? = nil) -> some View {
        let isTight = tight ?? isTightWeek
        let tightCircle = circle ?? self.tightCircle
        let tightRoom: CGFloat = !label.isToday ? 0 : tightCircle < Self.leastCircle ? 3 : circle == nil || label.day.day == 1 ? 2 : 0
        let size: CGFloat = isTight ? 17 : 18, box: CGFloat? = isTight ? (label.isToday ? tightCircle : nil) : Self.wideCircle
        var fit: (pad: CGFloat, scale: CGFloat) = (isTight ? tightRoom : 6, 0.6)
        if label.day.day == 1, let room { fit = Self.dateFit(number, size: size, pad: fit.pad, box: box ?? 0, room: room) }
        return Text(number)
            .font(.system(size: size, weight: .semibold).monospacedDigit())
            .foregroundStyle(label.isToday ? Color.white : (tone ?? ink1))
            .minimumScaleFactor(fit.scale)
            .padding(.horizontal, fit.pad)
            .frame(minWidth: box, minHeight: isTight ? tightCircle : Self.wideCircle,
                   maxHeight: isTight && tightCircle < Self.leastCircle ? tightCircle : nil)
            .background(label.isToday ? Capsule().fill(accentColor) : nil)
    }

    private func weekDayHoliday(_ name: String) -> some View {
        Text(name)
            .font(.system(size: 10))
            .foregroundStyle(redColor)
            .lineLimit(1)
    }

    // MARK: - Day

    private func dayRow(_ layout: DayPageLayout) -> some View {
        let timeline = PaperSpec.dayTimelineRight - PaperSpec.dayGutter
        let memo = PaperSpec.dayWidth - PaperSpec.dayTimelineRight
        let label = layout.dateLabels.first
        // 1.8: with the relief on, the joined days' forms in a narrow column (an iPhone in landscape), as the week's.
        let form = Self.dayBlockForm(joined: relief != nil, columnPoints: viewport.width(ofPaper: timeline))
        return PaperRow(kind: .day, viewport: viewport, columns: [PaperSpec.dayGutter, timeline, memo]) {
            Color.clear
            if let label = label {
                if form == .full { dayDateBlock(label, oneHeight: relief != nil) } else { thinDayDateBlock(label, showsWeekday: form == .numberAndWeekday) }
            } else {
                Color.clear
            }
            Color.clear
                .overlay(alignment: .leading) { Rectangle().fill(lineStrongColor).frame(width: 1) }
        }
        .clipped()
        .paperGround(paperColor, relief: relief, paperWidth: paperWidth, viewport: viewport)
        .overlay(alignment: .bottom) { bottomLine }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(label.map { Self.dayLabel($0) } ?? "")
        .modifier(DaySpokenDate(day: label?.day))
        .modifier(ReliefDateFramesReport(report: onDateFrames))
    }

    /// The height (pt) of a day's date in every form (`dayDateBlock`, `thinDayDateBlock`).
    static let dayBlockHeight: CGFloat = 52

    /// `oneHeight` (1.8, 0r-119; the joined days and the relief): never taller than `dayBlockHeight`. The zoom follows the paper's height, so a
    /// block that were taller than the thin one of a narrow column would take the room that made its column wide enough, and the two would
    /// follow each other for ever: the page hung (an iPhone, a holiday near, some rows of all-day events). The number keeps to one line, the
    /// month's name and the weekday shrink, and a holiday's name takes the month's line in ja too where the whole row does not fit.
    private func dayDateBlock(_ label: DateLabel, oneHeight: Bool) -> some View {
        dayDateContent(label, oneHeight: oneHeight)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: Self.dayBlockHeight, maxHeight: oneHeight ? Self.dayBlockHeight : nil, alignment: .leading)
            .background(label.isToday ? todayTintSoft : (label.tone != .normal ? weekendTintSoft : Color.clear))
            .background { reliefDateSlab(label.day) }
            .overlay(alignment: .leading) { columnLine }
            .modifier(ReliefDateFrame(day: label.day, reports: onDateFrames != nil))
    }

    /// F-10 (docs/M7B.md, FIX4): outside ja, with a holiday, the capsule when the whole row fits the column,
    /// else the name in the line of the month's name (the month is in the page's title), and a name too long
    /// for that line in two lines of 9 pt (`PaperWords.dayHeadingLongHolidayPoints`), the size the 11 pt line
    /// could shrink to anyway. All three are as high as a day with no holiday: the number's 36 pt decides, the
    /// lines stay within 40 pt (the last form by its frame), so a pinch that switches between them does not
    /// move the paper area (K-6, F-10). The column follows the zoom, so a pinch can bring the capsule back.
    /// ja and a day with no holiday have the one row.
    @ViewBuilder
    private func dayDateContent(_ label: DateLabel, oneHeight: Bool) -> some View {
        if let line = PaperWords.dayHeadingHolidayLine(label, language, oneHeight: oneHeight) {
            ViewThatFits(in: .horizontal) {
                dayDateRow(label, oneHeight: oneHeight)
                dayDateRow(label, oneHeight: oneHeight, holidayLine: line)
                dayDateRow(label, oneHeight: oneHeight, holidayLine: line, wraps: true)
                    .frame(maxHeight: PaperWords.dayHeadingLinesMaxHeight)
            }
        } else {
            dayDateRow(label, oneHeight: oneHeight)
        }
    }

    /// The number, the two lines and, unless the name is in the first line (`holidayLine`), the capsule.
    /// With the name on top the gap to the number is 4 pt less, for the sake of the name.
    private func dayDateRow(_ label: DateLabel, oneHeight: Bool, holidayLine: String? = nil, wraps: Bool = false) -> some View {
        let tone = toneInk(label.tone)
        let fit = PaperWords.dayHeadingFit(language, oneHeight: oneHeight) // F-10
        return HStack(spacing: holidayLine == nil ? 10 : 6) {
            Text("\(label.day.day)")
                .font(.system(size: 21, weight: .semibold).monospacedDigit())
                .foregroundStyle(label.isToday ? Color.white : (tone ?? ink1))
                .fixedSize(horizontal: oneHeight, vertical: false)
                .padding(.horizontal, 6)
                .frame(minWidth: 36, minHeight: 36)
                .background(label.isToday ? Capsule().fill(accentColor) : nil)
            VStack(alignment: .leading, spacing: 0) {
                Text(holidayLine ?? DateText.monthName(label.day.month, .full, language))
                    .font(.system(size: wraps ? PaperWords.dayHeadingLongHolidayPoints : 11))
                    .foregroundStyle(holidayLine == nil ? ink3 : redColor)
                    .lineLimit(wraps ? 2 : fit.lineLimit)
                    .minimumScaleFactor(wraps ? 1 : fit.minScale)
                Text(DateText.weekdays(.full, language)[label.day.weekday])
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(label.isToday ? accentColor : (tone ?? ink1))
                    .lineLimit(fit.lineLimit)
                    .minimumScaleFactor(fit.minScale)
            }
            if holidayLine == nil, let holiday = label.holidayName, !holiday.isEmpty {
                Text(holiday)
                    .font(.system(size: 12))
                    .foregroundStyle(redColor)
                    .lineLimit(1)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(redColor.opacity(0.08)))
                    .layoutPriority(fit.holidayPriority)
            }
        }
    }

    // MARK: - Year

    private func yearRow(_ content: YearPaperContent) -> some View {
        let columns = [PaperSpec.yearGutter] + Array(repeating: PaperSpec.yearColumnWidth, count: PaperSpec.yearColumns)
        let year = content.layout.year
        let current = YearMonth.current(calendar: DayKey.deviceCalendar, now: now)
        // F-8: ja is 1.1's (the content's names, each down to 0.7); the others fit this zoom's column
        // at one scale for the twelve, or show numbers. The first frame has no viewport yet: the paper's width.
        let columnWidth = viewport.width > 0 ? viewport.width(ofPaper: PaperSpec.yearColumnWidth) : PaperSpec.yearColumnWidth
        let fitted = PaperWords.yearColumnTitles(columnWidth: columnWidth, fontSize: Self.yearMonthFontSize, L.language)
        return PaperRow(kind: .year, viewport: viewport, columns: columns) {
            Color.clear
            ForEach(1...PaperSpec.yearColumns, id: \.self) { month in
                let yearMonth = YearMonth(year: year, month: month)
                let name = fitted.scale == nil && month - 1 < content.monthNames.count ? content.monthNames[month - 1] : fitted.titles[month - 1]
                Button {
                    onMonthTap(yearMonth)
                } label: {
                    Text(name)
                        .font(.system(size: Self.yearMonthFontSize * (fitted.scale ?? 1), weight: .semibold))
                        .foregroundStyle(yearMonth == current ? accentColor : ink1)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.vertical, 4)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .overlay(alignment: .leading) { Rectangle().fill(lineStrongColor).frame(width: 1) }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L.format("header.month.spoken", yearMonth.title(language: L.language)))
            }
        }
        .clipped()
        .paperGround(paperColor, relief: relief, paperWidth: paperWidth, viewport: viewport)
        .overlay(alignment: .bottom) { bottomLine }
    }

    // MARK: - 1.3: the joined window (§3.8, §3.13; the lead's decision 4)

    /// How a day column of the joined weeks' heading is shown (decision 4: on an iPhone in landscape at the
    /// overview, 20 pt columns, 1.2.3's cells run into each other).
    enum WeekCellForm: Equatable {
        /// 1.2.3's cell (`weekDayCell`): the weekday, the number, the holiday name.
        case full
        /// The number alone, on every day. The holiday name gives way (its line stays, empty, and in a language
        /// that has the weekday over the number, F-9's pt-BR, so does the weekday's line: the row is as tall as
        /// `.full`'s in every language, and the paper area does not change during a pinch that crosses
        /// `joinedWeekFullPoints`, K-6, F-9); the number keeps the holiday's red.
        case number
        /// The number on every `every`-th day only, counted from today (`sparseShows`), so the labelled days
        /// keep their places across the weeks' boundaries and while the window shifts; the other columns keep
        /// their tint and line. No holiday names.
        case sparse(every: Int)
        /// 1.8, the relief only, in `.number`'s columns: every number with its weekday. No holiday names, and every number on one line.
        case weekdayAndNumber(WeekdayPlace)
        /// 1.8, the relief only: every number, alone in its column, at this size (pt); the first of a month is 「1」 (the month stands over
        /// the paper), today's circle is as wide as the slab.
        case small(CGFloat)
    }

    /// Where a narrow column's weekday stands (`.weekdayAndNumber`, `weekdayPlace`): beside its number, at this size (pt) and with today's
    /// circle this wide, or in a line over it.
    enum WeekdayPlace: Equatable {
        case beside(sign: CGFloat, circle: CGFloat), over
    }

    /// At and above this column width (pt) the joined weeks keep 1.2.3's day cell: its weekday sign, 4 pt and
    /// the number's 30 pt box fit with the cell's 2 pt on each side (an iPad mini in landscape at the overview
    /// has 52 pt, an iPhone in portrait 54 pt).
    static let joinedWeekFullPoints: CGFloat = 50
    /// At and above this column width (pt) every day keeps its number (the 30 pt box and 2 pt on each side).
    static let joinedWeekNumberPoints: CGFloat = 34

    /// The form of the week's day columns at `columnPoints` (190.857 lu × zoom). Only the joined path thins
    /// (`joined`); the heading of one page is always 1.2.3's (`.full`), as is a column width that is not
    /// usable (the first frame). Below `joinedWeekNumberPoints` one day in ⌈34 ÷ width⌉ (at least 2) keeps its
    /// number: every other day at the iPhone's 20 pt.
    static func weekCellForm(joined: Bool, columnPoints: CGFloat) -> WeekCellForm {
        guard joined, columnPoints.isFinite, columnPoints > 0 else { return .full }
        if columnPoints >= joinedWeekFullPoints { return .full }
        if columnPoints >= joinedWeekNumberPoints { return .number }
        return .sparse(every: max(2, Int((joinedWeekNumberPoints / columnPoints).rounded(.up))))
    }

    /// Does `day` keep its number in `.sparse(every:)`: (its day number − `anchor`) is a multiple of `every`.
    /// The screen's anchor is today's day number, so today is always one of them.
    static func sparseShows(_ day: DayKey, every: Int, anchor: Int) -> Bool {
        guard every > 1 else { return true }
        return (day.dayNumber - anchor) % every == 0
    }

    /// How the date of a joined day page is shown over its time line column.
    enum DayBlockForm: Equatable {
        /// 1.2.3's date block (`dayDateBlock`): the number, the month's name, the weekday, the holiday.
        case full
        /// The number and the weekday's short name.
        case numberAndWeekday
        /// The number alone.
        case number
    }

    /// At and above this width of the time line column (pt) the joined days keep 1.2.3's date block (an
    /// iPhone in portrait at the overview has 131 pt, an iPad mini in landscape 128 pt).
    static let joinedDayFullPoints: CGFloat = 100
    /// At and above it the weekday stays beside the number (an iPhone in landscape has 50 pt: the number alone).
    static let joinedDayWeekdayPoints: CGFloat = 64

    /// The form of a joined day's date at `columnPoints` (588 lu × zoom). The day page alone is always
    /// 1.2.3's (`joined` false), as is a width that is not usable.
    static func dayBlockForm(joined: Bool, columnPoints: CGFloat) -> DayBlockForm {
        guard joined, columnPoints.isFinite, columnPoints > 0 else { return .full }
        if columnPoints >= joinedDayFullPoints { return .full }
        return columnPoints >= joinedDayWeekdayPoints ? .numberAndWeekday : .number
    }

    /// The size (pt, semibold) of the month over a joined week's time column.
    static let joinedGutterFontSize: CGFloat = 11

    /// The heading of a joined week's time column (§3.8, §3.9 3, B_DESIGN.md §3.2): the month of the week's
    /// first day (`days.first`, a Monday or a Sunday by the week start) — its name, `.full` then `.short` — or,
    /// for the week that holds January 1, that year (`DateText.yearTitle`, then the plain number). The first
    /// that fits `gutterPoints` (64 lu × zoom) with 2 pt on each side at 11 pt semibold; nil when none fits
    /// (an iPhone in landscape) or there is no day.
    static func weekGutterTitle(days: [DayKey], gutterPoints: CGFloat, language: UILanguage) -> String? {
        guard let first = days.first, gutterPoints.isFinite else { return nil }
        let candidates: [String]
        if let newYear = days.first(where: { $0.month == 1 && $0.day == 1 }) {
            candidates = [DateText.yearTitle(newYear.year, language), String(newYear.year)]
        } else {
            candidates = [DateText.monthName(first.month, .full, language), DateText.monthName(first.month, .short, language)]
        }
        let font = UIFont.systemFont(ofSize: joinedGutterFontSize, weight: .semibold)
        let room = gutterPoints - 4
        return candidates.first { !$0.isEmpty && PaperText.naturalWidth(of: $0, font: font) <= room }
    }

    /// The columns of the joined pages side by side: per page the week's [64] + [190.857…] × 7 or the day's
    /// [72, 588, 340] (the columns of `weekRow` / `dayRow`), so page k's first column starts at k × the page
    /// width, `PaperSpan.origin(ofSlot:)`. 1.4.3 (§3.8): the month's [200] × 7 (`monthRow`'s) and, since D1y, the year's
    /// [56] + [112] × 12 (`yearRow`'s: the date column and the twelve months).
    static func spanColumns(_ span: PaperSpan) -> [CGFloat] {
        let page: [CGFloat]
        switch span.kind {
        case .day:
            page = [PaperSpec.dayGutter, PaperSpec.dayTimelineRight - PaperSpec.dayGutter, PaperSpec.dayWidth - PaperSpec.dayTimelineRight]
        case .month:
            page = Array(repeating: PaperSpec.monthColumnWidth, count: PaperSpec.monthColumns)
        case .week:
            page = [PaperSpec.weekGutter] + Array(repeating: PaperSpec.weekColumnWidth, count: PaperSpec.weekColumns)
        case .year:
            page = [PaperSpec.yearGutter] + Array(repeating: PaperSpec.yearColumnWidth, count: PaperSpec.yearColumns)
        }
        return Array(Array(repeating: page, count: span.pages.count).joined())
    }

    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §3.8, 0g-20; D1b-0): the joined months: per page `monthRow`'s weekday row (its order
    /// and colours from that page's first row, `PaperWords.monthHeaderColumns`), on the page's 7 columns of 200 lu, so each
    /// weekday stands over its column of the paper. The same cells, font and padding as `monthRow`, so the row is as tall as
    /// the one page's (the paper area and the opening zoom are the one page's, §3.8).
    /// D1b (§4.4, 0g-14, §10): each table's month label lies over the row (`spanMonthLabels`, an overlay: the row keeps the
    /// weekday cells' height, the one page's).
    /// D1y decision 6 (docs/R1_4_3.md, the D1y section; §4.4, §10): a weekday's name that a label would cover in part is not
    /// drawn at all (`coveredWeekdays`, from the very labels the overlay draws); its cell, its place and what VoiceOver reads
    /// stay. The first frame (no viewport yet) hides nothing.
    private func spanMonthRow(_ span: PaperSpan) -> some View {
        let labels = viewport.width > 0
            ? Self.monthLabels(span, viewport: viewport, language: language, weekdayPoints: Self.spanWeekdayPoints(span)) : nil
        let hidden = Self.coveredWeekdays(span, viewport: viewport, labels: labels ?? [], language: L.language)
        return PaperRow(kind: .month, viewport: viewport, columns: Self.spanColumns(span)) {
            ForEach(span.pages.indices, id: \.self) { slot in
                ForEach(toned(Self.monthColumns(span, slot: slot)), id: \.weekday) { column in
                    Text(column.name)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(hidden.contains(SpanHeadingText(slot: slot, item: column.weekday))
                                         ? Color.clear : (Self.toneColor(column.tone) ?? .primary))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                        .accessibilityLabel(column.fullName)
                }
            }
        }
        .overlay(alignment: .topLeading) { spanMonthLabels(span, labels: labels).environment(\.reliefHeading, relief != nil) }
        .clipped()
        .background { StripGround(color: weekdayRowGround) }
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color(uiColor: .separator))
                .frame(height: 0.5)
        }
    }

    /// The weekday columns of a joined month's page `slot` (`monthRow`'s, in `language`: the row's is `L.language`), none for a
    /// page that is not a month.
    private static func monthColumns(_ span: PaperSpan, slot: Int, language: UILanguage = L.language) -> [PaperWords.MonthHeaderColumn] {
        guard slot >= 0, slot < span.pages.count, case .month(let content) = span.pages[slot] else { return [] }
        return PaperWords.monthHeaderColumns(content.layout, language)
    }

    /// The widest weekday of the row the labels make room for (`monthWeekdayPoints` of the focus page's names).
    private static func spanWeekdayPoints(_ span: PaperSpan) -> CGFloat {
        monthWeekdayPoints(monthColumns(span, slot: span.focus).map(\.name))
    }

    // MARK: - 1.4.3: the month's label over the joined months (§4.4, 0g-14, §10)

    /// The labels of the joined months laid over the weekday row: each where `monthLabels` puts it, centred on the row's
    /// height. The viewport is the row's own (`PaperRow`'s: the canvas's, or the first frame's for the row's width), so a
    /// label moves with its table's columns. `labels` are the row's, from the canvas's viewport (the ones `spanMonthRow` hides
    /// the covered weekdays by); nil on the first frame, which lays them out here for the row's width.
    private func spanMonthLabels(_ span: PaperSpan, labels: [MonthLabel]?) -> some View {
        GeometryReader { geometry in
            let shown = labels ?? Self.monthLabels(span, viewport: PaperViewport.initial(.month, viewportWidth: geometry.size.width),
                                                   language: language, weekdayPoints: Self.spanWeekdayPoints(span))
            ForEach(shown, id: \.slot) { label in
                SpanMonthLabelView(label: label)
                    .position(x: label.x + label.width / 2, y: geometry.size.height / 2)
            }
        }
    }

    /// The size (pt, semibold) of a joined month's label: the week's month over its time column's (`joinedGutterFontSize`).
    static let monthLabelFontSize: CGFloat = joinedGutterFontSize
    /// The label's distance (pt) from its table's left edge, from the screen's left edge while it sticks there, and from its
    /// table's right edge when the next table pushes it out.
    static let monthLabelInset: CGFloat = 2
    /// The room (pt) on each side of the label's text inside its backing (the row's colour, so the label hides what passes
    /// under it while it sticks).
    static let monthLabelPadding: CGFloat = 2
    /// The least room (pt) between the label and the weekday centred in the column it starts in.
    static let monthLabelGap: CGFloat = 2

    /// What a month's label shows (§4.4): the month's name as the title says it, then its short name, then the number alone.
    enum MonthLabelForm: CaseIterable, Equatable {
        /// `DateText.monthName(month, .full, language)`: the title's month (ja 「11月」 of 「2026年11月」, en "November").
        case full
        /// `DateText.monthName(month, .short, language)`: en "Nov", de "Nov." (ja 「11月」 again).
        case short
        /// The number alone: 「11」.
        case number
    }

    /// The text of `month`'s label in `form`. No new string: the names are `DateText`'s (the title's), the number is the digits.
    static func monthLabelText(month: Int, form: MonthLabelForm, language: UILanguage) -> String {
        switch form {
        case .full: return DateText.monthName(month, .full, language)
        case .short: return DateText.monthName(month, .short, language)
        case .number: return String(month)
        }
    }

    /// The label's width (pt): its text at `monthLabelFontSize` semibold, rounded up, with `monthLabelPadding` on each side.
    static func monthLabelWidth(_ text: String) -> CGFloat {
        let font = UIFont.systemFont(ofSize: monthLabelFontSize, weight: .semibold)
        return PaperText.width(of: text, font: font) + 2 * monthLabelPadding
    }

    /// The weekday row's font as `UIFont`: the row's `.caption` semibold.
    static var monthWeekdayFont: UIFont {
        UIFont.systemFont(ofSize: UIFont.preferredFont(forTextStyle: .caption1).pointSize, weight: .semibold)
    }

    /// The widest of the weekday row's names (pt) in its font (`.caption`, semibold): the room the weekday centred in a column
    /// takes, whichever column a label starts in or passes over.
    static func monthWeekdayPoints(_ names: [String]) -> CGFloat {
        let font = monthWeekdayFont
        return names.reduce(CGFloat(0)) { max($0, PaperText.naturalWidth(of: $1, font: font)) }
    }

    /// The form of every label of the row at a column `columnPoints` wide (200 lu × zoom) whose weekday is at most
    /// `weekdayPoints` wide (§4.4: when the label and the weekday do not both fit, the number alone; when that does not fit
    /// either, no label): the first form in which the widest of the twelve months fits `monthLabelInset` from the column's
    /// left edge and `monthLabelGap` short of the weekday, `inset + width ≤ (column − weekday) / 2 − gap`. One form for the
    /// whole row, so neighbouring tables never say "Nov" beside "December" and a label does not change its form as the window
    /// shifts. nil (no label) when none fits or a width is not usable (the title says the month).
    static func monthLabelForm(columnPoints: CGFloat, weekdayPoints: CGFloat, language: UILanguage) -> MonthLabelForm? {
        guard columnPoints.isFinite, columnPoints > 0, weekdayPoints.isFinite, weekdayPoints >= 0 else { return nil }
        let room = (columnPoints - weekdayPoints) / 2 - monthLabelGap
        return MonthLabelForm.allCases.first { form in
            let widest = (1...12).reduce(CGFloat(0)) { max($0, monthLabelWidth(monthLabelText(month: $1, form: form, language: language))) }
            return monthLabelInset + widest <= room
        }
    }

    /// Where the label of window page `slot` stands (pt from the row's left edge) in `viewport` (a resolved one, width > 0):
    /// `monthLabelInset` right of its table's left edge (the top-left of the table's first weekday cell), or, once that edge
    /// has gone out to the left, stuck at `monthLabelInset` from the screen's left edge — but never past its own table's right
    /// edge less `monthLabelInset`, so the next table's label, coming in at that edge, pushes it out (the usual sticky
    /// heading). nil when it is off the screen (its table has gone, or has not come in yet) or the table is too narrow for it.
    static func monthLabelX(slot: Int, labelWidth: CGFloat, viewport: PaperViewport, pageWidth: CGFloat = PaperSpec.monthWidth) -> CGFloat? {
        let left = viewport.x(ofPaper: CGFloat(slot) * pageWidth)
        let right = viewport.x(ofPaper: CGFloat(slot + 1) * pageWidth)
        guard left.isFinite, right.isFinite, labelWidth.isFinite, labelWidth > 0, viewport.width > 0,
              right - left >= labelWidth + 2 * monthLabelInset else { return nil }
        let stuck = max(left + monthLabelInset, monthLabelInset)
        let x = min(stuck, right - monthLabelInset - labelWidth)
        guard x + labelWidth > 0, x < viewport.width else { return nil }
        return x
    }

    /// One month label of the joined row.
    struct MonthLabel: Equatable {
        /// The window page (its table) the label belongs to: one label per page, wherever it stands.
        var slot: Int
        var month: YearMonth
        /// What it shows (`monthLabelForm`).
        var text: String
        /// What VoiceOver reads: the month's name as the title says it (`.full`), whatever the form shows.
        var spoken: String
        /// pt (`monthLabelWidth`).
        var width: CGFloat
        /// pt from the row's left edge (`monthLabelX`).
        var x: CGFloat
    }

    /// The labels of the joined months on screen in `viewport` (resolved, width > 0), left to right: one per page whose label
    /// is on the screen, in the row's one form (`monthLabelForm` at this zoom's 200 lu column), each at `monthLabelX` — a
    /// label stuck at the left edge is its own page's, the same element moved, so it is read once. Empty for a window that is
    /// not of months or not joined (the one page's heading has no label: its title says the month, §4.4) and when no form fits.
    static func monthLabels(_ span: PaperSpan, viewport: PaperViewport, language: UILanguage, weekdayPoints: CGFloat) -> [MonthLabel] {
        guard span.kind == .month, span.isJoined,
              let form = monthLabelForm(columnPoints: viewport.width(ofPaper: PaperSpec.monthColumnWidth), weekdayPoints: weekdayPoints,
                                        language: language) else { return [] }
        var labels: [MonthLabel] = []
        for (slot, page) in span.pages.enumerated() {
            guard case .month(let content) = page else { continue }
            let month = content.layout.month
            let text = monthLabelText(month: month.month, form: form, language: language)
            let width = monthLabelWidth(text)
            guard let x = monthLabelX(slot: slot, labelWidth: width, viewport: viewport, pageWidth: span.pageWidth) else { continue }
            labels.append(MonthLabel(slot: slot, month: month, text: text, spoken: monthLabelText(month: month.month, form: .full, language: language),
                                     width: width, x: x))
        }
        return labels
    }

    // MARK: - 1.4.3: the joined years (§3.8, §5.3, 0g-20, 0g-22, §10; D1y)

    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §3.8, 0g-20; D1y): the joined years: per page `yearRow`'s row — its date column and the
    /// twelve month names, each a button to that page's month (`onMonthTap` with the page's `YearMonth`) — on the page's
    /// [56] + [112] × 12 columns, so each name stands over its column of the paper. The names, the font (13 pt semibold at the
    /// common scale of `PaperWords.yearColumnTitles`), the shrinking to 0.7, the padding, the 44 pt, the strong line on the
    /// left, the accent of the current month and the spoken words are `yearRow`'s line for line (ja: the page's own
    /// `content.monthNames`, §3.8: the one page's words and shrinking), so the row is as tall as the one page's (the paper area
    /// and the opening zoom are the one page's, §3.8, §12.3). Each page's year label lies over its date column
    /// (`spanYearLabels`, an overlay: the row keeps the buttons' height). `yearRow` itself is not touched (§8.6).
    /// D1y decision 6 (docs/R1_4_3.md, the D1y section; §5.3, §10): a month's name that a label would cover in part is not
    /// drawn at all (`coveredYearNames`, from the very labels the overlay draws); its button, its line, its place and what
    /// VoiceOver reads stay. The first frame (no viewport yet) hides nothing.
    private func spanYearRow(_ span: PaperSpan) -> some View {
        let current = YearMonth.current(calendar: DayKey.deviceCalendar, now: now)
        // F-8 as in `yearRow`: the first frame has no viewport yet: the paper's width.
        let columnWidth = viewport.width > 0 ? viewport.width(ofPaper: PaperSpec.yearColumnWidth) : PaperSpec.yearColumnWidth
        let fitted = PaperWords.yearColumnTitles(columnWidth: columnWidth, fontSize: Self.yearMonthFontSize, L.language)
        let labels = viewport.width > 0 ? Self.yearLabels(span, viewport: viewport, language: language) : nil
        let hidden = Self.coveredYearNames(span, viewport: viewport, labels: labels ?? [], language: L.language)
        return PaperRow(kind: .year, viewport: viewport, columns: Self.spanColumns(span)) {
            ForEach(span.pages.indices, id: \.self) { slot in
                Color.clear
                ForEach(1...PaperSpec.yearColumns, id: \.self) { month in
                    spanYearMonthCell(Self.yearContent(span, slot: slot), month: month, fitted: fitted, current: current,
                                      hidden: hidden.contains(SpanHeadingText(slot: slot, item: month)))
                }
            }
        }
        .overlay(alignment: .topLeading) { spanYearLabels(span, labels: labels).environment(\.reliefHeading, relief != nil) }
        .clipped()
        .paperGround(paperColor, relief: relief, paperWidth: paperWidth, viewport: viewport)
        .overlay(alignment: .bottom) { bottomLine }
    }

    /// One month of a joined year's row: `yearRow`'s button for `month` of `content`'s year (an empty column for a page that is
    /// not a year, which a window of years never has: `PaperSpan` holds one kind). `hidden` (D1y decision 6, §10): the name is
    /// drawn in `Color.clear` — the button, its size, its line and its spoken words are the same.
    @ViewBuilder
    private func spanYearMonthCell(_ content: YearPaperContent?, month: Int, fitted: (titles: [String], scale: CGFloat?), current: YearMonth,
                                   hidden: Bool) -> some View {
        if let content = content {
            let yearMonth = YearMonth(year: content.layout.year, month: month)
            Button {
                onMonthTap(yearMonth)
            } label: {
                Text(Self.yearMonthName(content, month: month, fitted: fitted))
                    .font(.system(size: Self.yearMonthPoints(fitted), weight: .semibold))
                    .foregroundStyle(hidden ? Color.clear : (yearMonth == current ? accentColor : ink1))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.vertical, 4)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .overlay(alignment: .leading) { Rectangle().fill(lineStrongColor).frame(width: 1) }
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L.format("header.month.spoken", yearMonth.title(language: L.language)))
        } else {
            Color.clear
        }
    }

    /// The year paper of a joined year's page `slot`, nil for a page that is not a year.
    private static func yearContent(_ span: PaperSpan, slot: Int) -> YearPaperContent? {
        guard slot >= 0, slot < span.pages.count, case .year(let content) = span.pages[slot] else { return nil }
        return content
    }

    /// The name a joined year's cell shows for `month` (`yearRow`'s F-8): ja the page's own `content.monthNames` (`fitted.scale`
    /// nil), the others `fitted.titles`.
    static func yearMonthName(_ content: YearPaperContent, month: Int, fitted: (titles: [String], scale: CGFloat?)) -> String {
        fitted.scale == nil && month - 1 < content.monthNames.count ? content.monthNames[month - 1] : fitted.titles[month - 1]
    }

    /// The size (pt, semibold) of a joined year's month names: `yearMonthFontSize` at the row's common scale (F-8).
    static func yearMonthPoints(_ fitted: (titles: [String], scale: CGFloat?)) -> CGFloat {
        yearMonthFontSize * (fitted.scale ?? 1)
    }

    /// The labels of the joined years laid over the month-name row: each where `yearLabels` puts it, centred on the row's
    /// height, with the row's own viewport (`PaperRow`'s: the canvas's, or the first frame's for the row's width), so a label
    /// moves with its page's date column. `labels` are the row's, from the canvas's viewport (the ones `spanYearRow` hides the
    /// covered names by); nil on the first frame, which lays them out here for the row's width.
    private func spanYearLabels(_ span: PaperSpan, labels: [YearLabel]?) -> some View {
        GeometryReader { geometry in
            let shown = labels ?? Self.yearLabels(span, viewport: PaperViewport.initial(.year, viewportWidth: geometry.size.width), language: language)
            ForEach(shown, id: \.slot) { label in
                SpanYearLabelView(label: label)
                    .position(x: label.x + label.width / 2, y: geometry.size.height / 2)
            }
        }
    }

    /// The size (pt, semibold) of a joined year's label: the month's label's (`monthLabelFontSize`, the week's month over its
    /// time column, `joinedGutterFontSize`), with tabular digits, so every year of four digits is as wide.
    static let yearLabelFontSize: CGFloat = joinedGutterFontSize

    /// What a year's label shows (§5.3, 0g-22): the year's number, then its last two digits, then (nil) nothing — the title
    /// says the year.
    enum YearLabelForm: CaseIterable, Equatable {
        /// The number of the year's title: 「2027」 (the title is ja 「2027年」, the others "2027", `DateText.yearTitle`).
        case full
        /// The last two digits after an apostrophe (U+2019): 「’27」.
        case short
    }

    /// The text of `year`'s label in `form`. No new string: the digits of the title's year (`DateText.yearTitle` is the plain
    /// number outside ja), and for `.short` the apostrophe before the last two.
    static func yearLabelText(year: Int, form: YearLabelForm) -> String {
        switch form {
        case .full: return String(year)
        case .short: return "\u{2019}" + String(format: "%02d", ((year % 100) + 100) % 100)
        }
    }

    /// The font of a year's label: `yearLabelFontSize` semibold with tabular digits (the label's `Text` uses the same).
    static var yearLabelFont: UIFont {
        UIFont.monospacedDigitSystemFont(ofSize: yearLabelFontSize, weight: .semibold)
    }

    /// The label's width (pt): its text in `yearLabelFont`, rounded up, with `monthLabelPadding` on each side (the month's).
    static func yearLabelWidth(_ text: String) -> CGFloat {
        PaperText.width(of: text, font: yearLabelFont) + 2 * monthLabelPadding
    }

    /// The form of every label of the row at a date column `gutterPoints` wide (56 lu × zoom, §5.3): the first form whose label
    /// stands `monthLabelInset` from the column's left edge and `monthLabelGap` short of January's line,
    /// `inset + width ≤ gutter − gap` (the month's constants). With tabular digits every year of four digits is as wide as 2000,
    /// which stands for them all: one form for the whole row, so neighbouring pages never say ’26 beside 2027 and a label does
    /// not change its form as the window shifts. nil (no label) when neither fits (an iPhone at the overview, about 16 pt, and
    /// the capped landscape year, about 10 to 11 pt) or the width is not usable.
    static func yearLabelForm(gutterPoints: CGFloat) -> YearLabelForm? {
        guard gutterPoints.isFinite, gutterPoints > 0 else { return nil }
        return YearLabelForm.allCases.first { form in
            monthLabelInset + yearLabelWidth(yearLabelText(year: 2000, form: form)) <= gutterPoints - monthLabelGap
        }
    }

    /// Where the label of window page `slot` stands (pt from the row's left edge) in `viewport` (a resolved one, width > 0):
    /// the month's rule (`monthLabelX`) on pages of `pageWidth` (the year's 1,400 lu) — `monthLabelInset` right of the page's
    /// left edge (over its date column), or stuck at `monthLabelInset` from the screen's left edge once that edge has gone out
    /// to the left, never past its own page's right edge less the inset, so the next page's label pushes it out. nil when it
    /// is off the screen.
    static func yearLabelX(slot: Int, labelWidth: CGFloat, viewport: PaperViewport, pageWidth: CGFloat = PaperSpec.yearWidth) -> CGFloat? {
        monthLabelX(slot: slot, labelWidth: labelWidth, viewport: viewport, pageWidth: pageWidth)
    }

    /// One year label of the joined row.
    struct YearLabel: Equatable {
        /// The window page the label belongs to: one label per page, wherever it stands.
        var slot: Int
        var year: Int
        /// What it shows (`yearLabelForm`).
        var text: String
        /// What VoiceOver reads: the year's title (`DateText.yearTitle`: ja 「2027年」, the others "2027"), whatever the form shows.
        var spoken: String
        /// pt (`yearLabelWidth`).
        var width: CGFloat
        /// pt from the row's left edge (`yearLabelX`).
        var x: CGFloat
    }

    /// The labels of the joined years on screen in `viewport` (resolved, width > 0), left to right: one per page whose label is
    /// on the screen, in the row's one form (`yearLabelForm` at this zoom's 56 lu date column), each at `yearLabelX` — a label
    /// stuck at the left edge is its own page's, the same element moved, so it is read once. Empty for a window that is not of
    /// years or not joined (the one page's heading has no label: its title says the year, §5.3) and when no form fits.
    static func yearLabels(_ span: PaperSpan, viewport: PaperViewport, language: UILanguage) -> [YearLabel] {
        guard span.kind == .year, span.isJoined,
              let form = yearLabelForm(gutterPoints: viewport.width(ofPaper: PaperSpec.yearGutter)) else { return [] }
        var labels: [YearLabel] = []
        for (slot, page) in span.pages.enumerated() {
            guard case .year(let content) = page else { continue }
            let year = content.layout.year
            let text = yearLabelText(year: year, form: form)
            let width = yearLabelWidth(text)
            guard let x = yearLabelX(slot: slot, labelWidth: width, viewport: viewport, pageWidth: span.pageWidth) else { continue }
            labels.append(YearLabel(slot: slot, year: year, text: text, spoken: DateText.yearTitle(year, language), width: width, x: x))
        }
        return labels
    }

    // MARK: - 1.4.3: the heading texts a label would cover in part (D1y decision 6)

    // D1y decision 6 is the one in docs/R1_4_3.md's D1y section (not the contract's third edition's 「リードの決め 6」, the
    // unreachable month of §4.1 4); the labels are docs/R1_4_3_CONTRACT.md §4.4 (month) and §5.3 (year), their spoken words §10.

    // A label's backing (the row's colour) hides only what lies under the label itself. A label stuck at the screen's left edge,
    // or pushed out by the next one, passes over the heading texts of its own page, and a text it covers in part would leave the
    // rest of its glyphs beside it (「’25月」, 「2’25」). Such a text is not drawn at all; a text clear of every label is drawn as
    // before. A label stuck or pushed out also covers the strip between the screen's left edge and itself (`labelBacking`): a
    // text cut by the edge that ends in that strip would leave its last glyphs beside the label just the same. A label at its
    // own place covers nothing, by the forms' rules (`yearLabelForm`: inset + width ≤ gutter − gap; `monthLabelForm`: inset +
    // width ≤ (column − weekday) / 2 − gap). Only the joined rows; the one page's rows have no label.

    /// One heading text of a joined row: window page `slot`'s month name on the joined years (`item`: the month, 1…12) or its
    /// weekday name on the joined months (`item`: the column's `PaperWords.MonthHeaderColumn.weekday`).
    struct SpanHeadingText: Hashable {
        var slot: Int
        var item: Int
    }

    /// Does a heading text spanning `left`…`right` (pt from the row's left edge) lie under any of the label backings `x`…`x + width`,
    /// in part or whole: their open intervals overlap (a text that only touches a backing is clear of it). Under one entirely is
    /// covered too: hidden whole is the same answer.
    static func labelsCover(left: CGFloat, right: CGFloat, backings: [(x: CGFloat, width: CGFloat)]) -> Bool {
        backings.contains { left < $0.x + $0.width && right > $0.x }
    }

    /// What a label at `x`, `width` wide (pt from the row's left edge), covers: its backing, and for a label at or left of
    /// `monthLabelInset` (stuck at the screen's left edge or pushed out, `monthLabelX`) also the strip from the screen's left edge
    /// to it, where the end of a text cut by the edge would show beside the label (the 「2’25」 sliver). A label at its own place
    /// stands `monthLabelInset` right of its page's left edge; when that edge is the screen's, the strip holds only the page
    /// before's last text, which ends left of the edge (centred in its column), so that label still covers nothing.
    static func labelBacking(x: CGFloat, width: CGFloat) -> (x: CGFloat, width: CGFloat) {
        guard x <= monthLabelInset else { return (x, width) }
        let left = min(x, 0)
        return (left, x + width - left)
    }

    /// The box (pt from the row's left edge, in `viewport`) of a heading text `textWidth` wide centred in the paper column that
    /// starts at `columnLu` and is `columnWidthLu` wide (the row's `PaperRow` puts the column at `viewport.x(ofPaper:)`,
    /// `viewport.width(ofPaper:)` wide). Never wider than the column: the cells fit their text into it (the year's shrinks to 0.7
    /// on one line, the weekday's wraps), so the box is never narrower than what is drawn.
    static func headingTextBox(columnLu: CGFloat, columnWidthLu: CGFloat, textWidth: CGFloat, viewport: PaperViewport) -> (left: CGFloat, right: CGFloat) {
        let column = viewport.width(ofPaper: columnWidthLu)
        let width = max(0, min(textWidth, column))
        let centre = viewport.x(ofPaper: columnLu) + column / 2
        return (centre - width / 2, centre + width / 2)
    }

    /// The month names of the joined years that `labels` (the row's `yearLabels` in `viewport`) cover in part (`labelBacking`: a
    /// label stuck or pushed out covers the strip left of it too), hidden whole:
    /// month m of window page s stands in the column at s × `pageWidth` + `yearGutter` + (m − 1) × `yearColumnWidth` lu, centred,
    /// the name the cell draws (`yearMonthName` in `language`, the row's `L.language`, at `yearMonthPoints`) rounded up to the
    /// point (`PaperText.width`). None for a window that is not of joined years, with no label, or with no viewport yet (width 0).
    static func coveredYearNames(_ span: PaperSpan, viewport: PaperViewport, labels: [YearLabel], language: UILanguage) -> Set<SpanHeadingText> {
        guard span.kind == .year, span.isJoined, viewport.width > 0, !labels.isEmpty else { return [] }
        let backings = labels.map { labelBacking(x: $0.x, width: $0.width) }
        let fitted = PaperWords.yearColumnTitles(columnWidth: viewport.width(ofPaper: PaperSpec.yearColumnWidth), fontSize: yearMonthFontSize, language)
        let font = UIFont.systemFont(ofSize: yearMonthPoints(fitted), weight: .semibold)
        var covered: Set<SpanHeadingText> = []
        for slot in span.pages.indices {
            guard let content = yearContent(span, slot: slot) else { continue }
            for month in 1...PaperSpec.yearColumns {
                let lu = span.origin(ofSlot: slot) + PaperSpec.yearGutter + CGFloat(month - 1) * PaperSpec.yearColumnWidth
                let box = headingTextBox(columnLu: lu, columnWidthLu: PaperSpec.yearColumnWidth,
                                         textWidth: PaperText.width(of: yearMonthName(content, month: month, fitted: fitted), font: font), viewport: viewport)
                if labelsCover(left: box.left, right: box.right, backings: backings) {
                    covered.insert(SpanHeadingText(slot: slot, item: month))
                }
            }
        }
        return covered
    }

    /// The weekday names of the joined months that `labels` (the row's `monthLabels` in `viewport`) cover in part (`labelBacking`:
    /// a label stuck or pushed out covers the strip left of it too), hidden whole:
    /// column i of window page s stands at s × `pageWidth` + i × `monthColumnWidth` lu, its own name (`monthHeaderColumns` in
    /// `language`, the row's `L.language`) centred, in the row's font (`monthWeekdayFont`) rounded up to the point. None for a
    /// window that is not of joined months, with no label, or with no viewport yet (width 0).
    static func coveredWeekdays(_ span: PaperSpan, viewport: PaperViewport, labels: [MonthLabel], language: UILanguage) -> Set<SpanHeadingText> {
        guard span.kind == .month, span.isJoined, viewport.width > 0, !labels.isEmpty else { return [] }
        let backings = labels.map { labelBacking(x: $0.x, width: $0.width) }
        let font = monthWeekdayFont
        var covered: Set<SpanHeadingText> = []
        for slot in span.pages.indices {
            for (index, column) in monthColumns(span, slot: slot, language: language).enumerated() {
                let lu = span.origin(ofSlot: slot) + CGFloat(index) * PaperSpec.monthColumnWidth
                let box = headingTextBox(columnLu: lu, columnWidthLu: PaperSpec.monthColumnWidth,
                                         textWidth: PaperText.width(of: column.name, font: font), viewport: viewport)
                if labelsCover(left: box.left, right: box.right, backings: backings) {
                    covered.insert(SpanHeadingText(slot: slot, item: column.weekday))
                }
            }
        }
        return covered
    }

    /// The joined weeks: per page the month over its time column and its 7 day columns, in the form the
    /// column width allows.
    private func spanWeekRow(_ span: PaperSpan) -> some View {
        let columnPoints = viewport.width(ofPaper: PaperSpec.weekColumnWidth)
        let gutterPoints = viewport.width(ofPaper: PaperSpec.weekGutter)
        let form = weekForm(joined: true, columnPoints)
        let anchor = DayKey(now, calendar: DayKey.deviceCalendar).dayNumber
        return PaperRow(kind: .week, viewport: viewport, columns: Self.spanColumns(span)) {
            ForEach(span.pages.indices, id: \.self) { slot in
                if relief == nil { // 1.7's row to the pixel (0r-121)
                    weekGutterCell(span.dateLabels(ofSlot: slot).map(\.day), gutterPoints: gutterPoints)
                } else {
                    ZStack {
                        weekRowStrut(span.dateLabels(ofSlot: slot))
                        weekGutterCell(span.dateLabels(ofSlot: slot).map(\.day), gutterPoints: gutterPoints)
                    }
                }
                ForEach(span.dateLabels(ofSlot: slot), id: \.day) { label in
                    spanWeekDayCell(label, form: form, anchor: anchor, columnPoints: columnPoints, holidays: Self.hasHoliday(span.dateLabels(ofSlot: slot)))
                }
            }
        }
        .clipped()
        .paperGround(paperColor, relief: relief, paperWidth: paperWidth, viewport: viewport)
        .overlay(alignment: .bottom) { bottomLine }
        .modifier(ReliefDateFramesReport(report: onDateFrames))
    }

    /// The month (or the year) over a joined week's time column; empty when it does not fit. The day columns
    /// say the whole date to VoiceOver, so this one is not read.
    private func weekGutterCell(_ days: [DayKey], gutterPoints: CGFloat) -> some View {
        Text(Self.weekGutterTitle(days: days, gutterPoints: gutterPoints, language: L.language) ?? "")
            .font(.system(size: Self.joinedGutterFontSize, weight: .semibold))
            .foregroundStyle(ink2)
            .lineLimit(1)
            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 48)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private func spanWeekDayCell(_ label: DateLabel, form: WeekCellForm, anchor: Int, columnPoints: CGFloat, holidays: Bool) -> some View {
        switch form {
        case .full:
            weekDayCell(label, columnPoints: columnPoints, holidays: holidays)
        case .number:
            thinWeekDayCell(label, shows: true, labelWidth: nil)
        case .weekdayAndNumber(let place):
            thinWeekDayCell(label, shows: true, labelWidth: columnPoints - 2 * ReliefHeaderSlab.margin, weekday: place)
        case .sparse(let every):
            let shows = Self.sparseShows(label.day, every: every, anchor: anchor)
            thinWeekDayCell(label, shows: shows, labelWidth: max(30, CGFloat(every) * columnPoints - 4))
                .zIndex(relief != nil && shows ? 1 : 0)
        case .small(let size):
            thinWeekDayCell(label, shows: true, labelWidth: nil, small: (size, columnPoints))
        }
    }

    /// A day column of the thinned joined weeks: the number alone (1.2.3's number, today's capsule, the tone's
    /// colour) centred over the column, the holiday line kept empty; `shows` false leaves the column's tint
    /// and line only. `labelWidth` is the room a sparse number gets over its empty neighbours. The column is
    /// exactly as wide as proposed, so what reaches past it is shared evenly on both sides. In a language that
    /// has the weekday over the number (`PaperWords.weekColumnStacksWeekday`, F-9) the weekday's line is kept
    /// over it, empty, as `weekDayCell` stacks them, so the cell is as tall as `weekDayCell` (its weekday at
    /// one line of 12 pt, never shrunk: at `joinedWeekFullPoints` the sign fits whole).
    /// 1.8, the relief only: the column's line lies under its number, and a number that reaches over its neighbours over theirs (the
    /// cell's `zIndex`); a column without its number has no slab. `small`: `.small`'s number and the width of its column. `weekday`:
    /// the weekday is written too, beside the number or in a line over it, both within `labelWidth`, the slab's.
    private func thinWeekDayCell(_ label: DateLabel, shows: Bool, labelWidth: CGFloat?, small: (size: CGFloat, column: CGFloat)? = nil,
                                 weekday: WeekdayPlace? = nil) -> some View {
        let number = weekNumber(label)
        let tone = toneInk(label.tone)
        let stacked = PaperWords.weekColumnStacksWeekday(language), room = labelWidth ?? viewport.width(ofPaper: PaperSpec.weekColumnWidth)
        return Button {
            onDayTap(label.day)
        } label: {
            VStack(spacing: 1) {
                VStack(spacing: 0) {
                    if weekday == .over {
                        weekDayWeekday(label, tone: tone)
                            .fixedSize()
                    } else if stacked {
                        weekDayWeekday(label, tone: tone)
                            .lineLimit(1)
                            .hidden()
                    }
                    if case .beside(let sign, let circle) = weekday {
                        HStack(spacing: label.isToday ? Self.tightTodayGap : 3) {
                            // 「10/1」 has no room for it, as in the wide cells.
                            if label.day.day != 1 {
                                weekDayWeekday(label, tone: tone, size: sign)
                                    .fixedSize()
                            }
                            weekDayNumber(number, label, tone: tone, circle: circle, room: room)
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                        }
                        .frame(width: labelWidth)
                    } else if let small {
                        smallWeekDayNumber(label, tone: tone, size: small.size, column: small.column)
                    } else {
                        weekDayNumber(number, label, tone: tone, room: room)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .frame(width: labelWidth)
                            .opacity(shows ? 1 : 0)
                    }
                }
                // `.small` and the cells with a weekday have every number in one line: the room of a name that is not written would lift the
                // holiday's out of it (`.small` under a weekday's line: it does not, and makes the cell as tall as the other forms').
                if let holiday = label.holidayName, !holiday.isEmpty, weekday == nil, small == nil || stacked {
                    weekDayHoliday(holiday)
                        .hidden()
                }
            }
            .padding(.vertical, 4)
            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 48)
            .frame(maxHeight: weekCellMaxHeight, alignment: .top)
            .background(alignment: .leading) { if relief != nil { columnLine } }
            .background(label.isToday ? todayTint : (label.tone != .normal ? weekendTint : Color.clear))
            .background { if shows { reliefDateSlab(label.day) } }
            .overlay(alignment: .leading) { if relief == nil { columnLine } }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L.format("header.day.spoken", Self.dayLabel(label)))
        .modifier(DaySpokenDate(day: label.day))
        .modifier(ReliefDateFrame(day: label.day, reports: onDateFrames != nil))
    }

    /// `.small`'s number: no wider than its column, as tall as the other forms' (the row keeps its height). Today's circle is as wide as the
    /// slab and a little taller, so the digits' corners stay in it; where the slab is wider than the other forms' circle, it is that circle.
    private func smallWeekDayNumber(_ label: DateLabel, tone: Color?, size: CGFloat, column: CGFloat) -> some View {
        let circle = max(column - 2 * ReliefHeaderSlab.margin, Self.twoDigits(size) + 1)
        return Text("\(label.day.day)")
            .font(.system(size: size, weight: .semibold).monospacedDigit())
            .foregroundStyle(label.isToday ? Color.white : (tone ?? ink1))
            .lineLimit(1)
            .fixedSize()
            .frame(width: circle, height: tightCircle)
            .background(label.isToday ? Capsule().fill(accentColor).frame(width: min(tightCircle, circle), height: min(tightCircle, circle + 5)) : nil)
    }

    /// The joined days: per page 1.2.3's three columns, the date over the time line column in the form its
    /// width allows.
    private func spanDayRow(_ span: PaperSpan) -> some View {
        let timeline = PaperSpec.dayTimelineRight - PaperSpec.dayGutter
        let form = Self.dayBlockForm(joined: true, columnPoints: viewport.width(ofPaper: timeline))
        return PaperRow(kind: .day, viewport: viewport, columns: Self.spanColumns(span)) {
            ForEach(span.pages.indices, id: \.self) { slot in
                Color.clear
                if let label = span.dateLabels(ofSlot: slot).first {
                    spanDayBlock(label, form: form)
                } else {
                    Color.clear
                }
                Color.clear
                    .overlay(alignment: .leading) { Rectangle().fill(lineStrongColor).frame(width: 1) }
            }
        }
        .clipped()
        .paperGround(paperColor, relief: relief, paperWidth: paperWidth, viewport: viewport)
        .overlay(alignment: .bottom) { bottomLine }
        .modifier(ReliefDateFramesReport(report: onDateFrames))
    }

    @ViewBuilder
    private func spanDayBlock(_ label: DateLabel, form: DayBlockForm) -> some View {
        switch form {
        case .full:
            dayDateBlock(label, oneHeight: true)
                .accessibilityElement(children: .combine)
                .accessibilityLabel(Self.dayLabel(label, language: language))
                .modifier(DaySpokenDate(day: label.day))
        case .numberAndWeekday, .number:
            thinDayDateBlock(label, showsWeekday: form == .numberAndWeekday)
        }
    }

    /// A joined day's date in a narrow column: 1.2.3's number (today's capsule, the tone's colour) and, when
    /// there is room, the weekday's short name; as tall as 1.2.3's block (52 pt).
    private func thinDayDateBlock(_ label: DateLabel, showsWeekday: Bool) -> some View {
        let tone = toneInk(label.tone)
        return HStack(spacing: 4) {
            Text("\(label.day.day)")
                .font(.system(size: 21, weight: .semibold).monospacedDigit())
                .foregroundStyle(label.isToday ? Color.white : (tone ?? ink1))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.horizontal, 6)
                .frame(minWidth: 36, minHeight: 36)
                .background(label.isToday ? Capsule().fill(accentColor) : nil)
            if showsWeekday {
                Text(DateText.weekdays(.short, language)[label.day.weekday])
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(label.isToday ? accentColor : (tone ?? ink1))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 6)
        // 1.8: with the relief on, a circle wider than the column stands over its middle, and the lines of the paper lie under it.
        .frame(minWidth: 0, maxWidth: .infinity, minHeight: Self.dayBlockHeight, alignment: relief != nil && slabColumn < 44 ? .center : .leading)
        .background(alignment: .leading) { if relief != nil { columnLine } }
        .background(label.isToday ? todayTintSoft : (label.tone != .normal ? weekendTintSoft : Color.clear))
        .background { reliefDateSlab(label.day) }
        .overlay(alignment: .leading) { if relief == nil { columnLine } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Self.dayLabel(label, language: language))
        .modifier(DaySpokenDate(day: label.day))
        .modifier(ReliefDateFrame(day: label.day, reports: onDateFrames != nil))
        .zIndex(relief == nil ? 0 : 1)
    }

    // MARK: - Helpers

    /// The year page's month row (pt).
    static let yearMonthFontSize: CGFloat = 13

    /// The spoken day (§4.2): "2026年10月4日(日) 体育の日", the holiday name only when there is one. The
    /// other languages: "Sunday, October 4, 2026, Thanksgiving Day".
    static func dayLabel(_ label: DateLabel, language: UILanguage = L.language) -> String {
        var text = DateText.spokenDay(label.day, language)
        if let holiday = label.holidayName, !holiday.isEmpty {
            text += (language == .ja ? " " : ", ") + holiday
        }
        return text
    }

    private static func toneColor(_ tone: DayTone) -> Color? {
        switch tone {
        case .saturday: return Color(uiColor: PaperPalette.blue)
        case .sundayOrHoliday: return Color(uiColor: PaperPalette.red)
        case .normal: return nil
        }
    }

    /// A weekday column of the month's row with its colour: `toneColor` of its tone, or the relief's (`ReliefHeading`), which the
    /// dark row needs lighter.
    private struct TonedColumn {
        var weekday: Int
        var name: String
        var fullName: String
        var tone: Tone

        struct Tone {
            var day: DayTone
            var relief: Bool
        }
    }

    private func toned(_ columns: [PaperWords.MonthHeaderColumn]) -> [TonedColumn] {
        columns.map { TonedColumn(weekday: $0.weekday, name: $0.name, fullName: $0.fullName, tone: .init(day: $0.tone, relief: relief != nil)) }
    }

    private static func toneColor(_ tone: TonedColumn.Tone) -> Color? {
        guard tone.relief else { return toneColor(tone.day) }
        switch tone.day {
        case .saturday: return Color(uiColor: ReliefHeading.saturday)
        case .sundayOrHoliday: return Color(uiColor: ReliefHeading.sunday)
        case .normal: return Color(uiColor: ReliefHeading.weekday)
        }
    }

    // 1.8 (§3.13, §3.14): the relief colours when `relief` is set, today's otherwise.
    /// A date's colour on the paper, nil for a plain weekday.
    private func toneInk(_ tone: DayTone) -> Color? {
        guard relief != nil, tone != .normal else { return Self.toneColor(tone) }
        return Color(uiColor: ReliefInk.toneColor(tone))
    }

    private var weekdayRowGround: Color { Color(uiColor: relief == nil ? .secondarySystemBackground : ReliefHeading.rowGround) }

    /// The width (lu) of the paper under the heading: the joined window's, or one page's.
    private var paperWidth: CGFloat {
        if let span, span.isJoined { return span.size.width }
        return ZoomPolicy.paperWidth(paper.kind)
    }

    private var paperColor: Color { Color(uiColor: relief == nil ? PaperPalette.paper : ReliefInk.paper) }
    private var ink1: Color { Color(uiColor: relief == nil ? PaperPalette.ink1 : ReliefInk.ink1) }
    private var ink2: Color { Color(uiColor: relief == nil ? PaperPalette.ink2 : ReliefInk.ink2) }
    private var ink3: Color { Color(uiColor: relief == nil ? PaperPalette.ink3 : ReliefInk.ink3) }
    private var accentColor: Color { Color(uiColor: relief == nil ? PaperPalette.accent : ReliefInk.accent) }
    private var redColor: Color { Color(uiColor: relief == nil ? PaperPalette.red : ReliefInk.red) }
    private var lineColor: Color { Color(uiColor: relief == nil ? PaperPalette.line : ReliefInk.line) }
    private var lineStrongColor: Color { Color(uiColor: relief == nil ? PaperPalette.lineStrong : ReliefInk.lineStrong) }

    /// 1.8 (§3.12): the slab behind a week's or a day's date whose day has a level (a score above 0); nothing otherwise.
    @ViewBuilder
    private func reliefDateSlab(_ day: DayKey) -> some View {
        if let level = relief?.dayLevels[day], level != .flat, slabColumn >= ReliefHeading.leastSlab {
            ReliefHeaderSlab(level: level, small: hasSmallSlabs, increasedContrast: relief?.increasedContrast == true)
        }
    }

    /// 1.8: the weekday and the number stand closer on a small slab, so neither touches its edge (an iPhone's columns are about 50 pt).
    private var isTightWeek: Bool { relief != nil && paper.kind == .week && hasSmallSlabs }

    /// Today's circle there: smaller beside a sign of two letters (en, de, fr).
    private var tightCircle: CGFloat { Self.tightCircle(language) }
    static func tightCircle(_ language: UILanguage) -> CGFloat { DateText.weekdays(.letter, language).contains { $0.count > 1 } ? leastCircle : 26 }
    static let leastCircle: CGFloat = 24

    /// The dates' columns are narrow at this zoom: small slabs.
    private var hasSmallSlabs: Bool { slabColumn < ReliefHeading.smallSlab }

    /// How wide the dates' columns are (pt); no viewport yet: as wide as need be.
    private var slabColumn: CGFloat {
        guard viewport.width > 0 else { return .infinity }
        return viewport.width(ofPaper: paper.kind == .day ? PaperSpec.dayTimelineRight - PaperSpec.dayGutter : PaperSpec.weekColumnWidth)
    }

    private var todayTint: Color { Color(uiColor: PaperPalette.todayTint) }
    private var todayTintSoft: Color { Color(uiColor: PaperPalette.todayTintSoft) }
    private var weekendTint: Color { Color(uiColor: PaperPalette.weekendTint) }
    private var weekendTintSoft: Color { Color(uiColor: PaperPalette.weekendTintSoft) }

    private var columnLine: some View {
        Rectangle().fill(lineColor).frame(width: 1)
    }

    @ViewBuilder
    private var bottomLine: some View {
        if relief == nil {
            Rectangle().fill(lineColor).frame(height: 1)
        } else {
            ReliefStrip(color: ReliefInk.line, beside: .clear, paperWidth: paperWidth, viewport: viewport).frame(height: 1)
        }
    }
}

/// 1.4.3 (docs/R1_4_3_CONTRACT.md §4.4, §10): one month label of the joined months' weekday row: its text at
/// `StickyHeaderView.monthLabelFontSize` semibold in `PaperPalette.ink2`, `width` wide on the row's colour. One VoiceOver
/// element, a heading, that reads the month's name as the title says it (`MonthLabel.spoken`) — the same element wherever the
/// label stands, stuck at the left edge too.
private struct SpanMonthLabelView: View {
    var label: StickyHeaderView.MonthLabel
    @Environment(\.reliefHeading) private var relief

    var body: some View {
        Text(label.text)
            .font(.system(size: StickyHeaderView.monthLabelFontSize, weight: .semibold))
            .foregroundStyle(Color(uiColor: relief ? ReliefHeading.label : PaperPalette.ink2))
            .lineLimit(1)
            .fixedSize()
            .frame(width: label.width)
            .background(Color(uiColor: relief ? ReliefHeading.rowGround : .secondarySystemBackground))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(label.spoken)
            .accessibilityAddTraits(.isHeader)
    }
}

extension YearMonth {
    /// The month containing `now` in `calendar`.
    static func current(calendar: Calendar, now: Date) -> YearMonth {
        let day = DayKey(now, calendar: calendar)
        return YearMonth(year: day.year, month: day.month)
    }
}

/// 1.4.3 (docs/R1_4_3_CONTRACT.md §5.3, §10, 0g-22; D1y): one year label of the joined years' month-name row: its text at
/// `StickyHeaderView.yearLabelFontSize` semibold with tabular digits in `PaperPalette.ink2`, `width` wide on the row's colour
/// (the paper's, as `yearRow`'s), so a label stuck at the left edge hides what passes under it (and the row does not draw a name
/// the label would cover in part, `coveredYearNames`, D1y decision 6 in docs/R1_4_3.md). One VoiceOver
/// element, a heading, that reads the year's title (`YearLabel.spoken`) — the same element wherever the label stands, stuck
/// at the left edge too.
private struct SpanYearLabelView: View {
    var label: StickyHeaderView.YearLabel
    @Environment(\.reliefHeading) private var relief

    var body: some View {
        Text(label.text)
            .font(.system(size: StickyHeaderView.yearLabelFontSize, weight: .semibold).monospacedDigit())
            .foregroundStyle(Color(uiColor: relief ? ReliefInk.ink2 : PaperPalette.ink2))
            .lineLimit(1)
            .fixedSize()
            .frame(width: label.width)
            .background(Color(uiColor: relief ? ReliefInk.paper : PaperPalette.paper))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(label.spoken)
            .accessibilityAddTraits(.isHeader)
    }
}

/// A row whose children sit on the paper's columns (M4B_CONTRACT §1.4; it replaces M3a's
/// `FractionRow`): child i is placed at x = (Σ_{j<i} columns[j]) × zoom − offsetX with the width
/// columns[i] × zoom (pt), so the heading follows the paper's horizontal scroll and zoom exactly.
/// `columns` are the paper's column widths in lu: month [200] × 7, week [64] + [190.857…] × 7, day
/// [72, 588, 340], year [56] + [112] × 12. The row is as wide as proposed (the viewport) and as tall
/// as its tallest child; what lies outside is clipped by the caller. At the fit-to-width zoom this is
/// the same geometry as before (every column a fixed fraction of the width).
///
/// A viewport of width 0 (the first frame, before the canvas has reported one) is replaced by
/// `PaperViewport.initial(kind, viewportWidth:)` (fit-to-width since M4c) for the proposed width —
/// the value the screen starts from too, so the canvas's first report changes nothing visible. A
/// negative `offsetX` (the paper centred in a wider viewport, M4c D1) moves every column right.
struct PaperRow: Layout {
    var kind: PageKind
    var viewport: PaperViewport
    var columns: [CGFloat]

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let v = resolved(width: proposal.width)
        let width = proposal.width ?? v.width
        var height: CGFloat = 0
        for (index, subview) in subviews.enumerated() {
            let w = v.width(ofPaper: column(at: index))
            let size = subview.sizeThatFits(ProposedViewSize(width: w, height: nil))
            height = max(height, size.height)
        }
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let v = resolved(width: bounds.width)
        var x: CGFloat = 0
        for (index, subview) in subviews.enumerated() {
            let lu = column(at: index)
            subview.place(
                at: CGPoint(x: bounds.minX + v.x(ofPaper: x), y: bounds.minY),
                anchor: .topLeading,
                proposal: ProposedViewSize(width: v.width(ofPaper: lu), height: bounds.height)
            )
            x += lu
        }
    }

    /// The viewport to lay out with: the canvas's, or the first-frame one for `width`.
    private func resolved(width: CGFloat?) -> PaperViewport {
        if viewport.width > 0 { return viewport }
        return PaperViewport.initial(kind, viewportWidth: width ?? 0)
    }

    private func column(at index: Int) -> CGFloat {
        guard index < columns.count else { return 0 }
        return max(0, columns[index])
    }
}

// MARK: - 1.8: the heading in relief (docs/R1_8_CONTRACT.md §2, §3.3, §3.12)

/// 1.8 (§3.12, D78 §8.1): the small slab of a date in the week's or the day's heading: the face (#fffefc) with the light at its
/// top over a side band of 1, 2 or 3 points by the level, continuous corners, a small warm shadow, 2 points inside the cell. In a
/// narrow column (`ReliefHeading.smallSlab`) it is `small`: a thinner side band, tighter corners. The shadow begins at the side
/// band and is gone where the cell ends, at the heading's lower line. With 「コントラストを上げる」 its edge is the day slabs' dark line.
struct ReliefHeaderSlab: View {
    var level: ReliefLevel
    var small: Bool
    var increasedContrast = false

    /// It stands this far inside its cell, and its corners (pt): the date that is swiped up turns as this slab.
    static let margin: CGFloat = 2
    static func corner(small: Bool) -> CGFloat { small ? 7 : 10 }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Self.corner(small: small), style: .continuous)
        let thickness = small ? 0.25 + 0.5 * CGFloat(level.rawValue) : CGFloat(level.rawValue)
        ZStack(alignment: .top) {
            shape.fill(Color(uiColor: ReliefInk.slabSide))
            shape.fill(Color(uiColor: ReliefInk.slabFace))
                .overlay { shape.stroke(Color(uiColor: increasedContrast ? ReliefInk.darkEdge : ReliefInk.edge), lineWidth: increasedContrast ? ReliefPalette.increasedEdgeWidth : 0.5) }
                .overlay(alignment: .top) {
                    // The dark edge stays whole: no light on it.
                    if !increasedContrast { Rectangle().fill(Color(uiColor: ReliefInk.light)).frame(height: 1).padding(.horizontal, Self.corner(small: small)) }
                }
                .padding(.bottom, thickness)
        }
        .background(ReliefSheets(shape: shape, shade: ReliefPaper.headingShade(level)))
        .padding(Self.margin)
        .accessibilityHidden(true)
    }
}

/// 1.8 (§3.12): the shadow of the relief paper's slabs (`ReliefShade`) for a slab that is a view: a few sheets under it, each a
/// little bigger than the one above, fainter and fainter outwards. Behind a view of the slab's size.
struct ReliefSheets<Slab: Shape>: View {
    var shape: Slab
    /// In points.
    var shade: ReliefShade
    private static var count: Int { 4 }

    var body: some View {
        ZStack {
            ForEach(0..<Self.count, id: \.self) { i in
                let out = CGFloat(i + 1) / CGFloat(Self.count)
                shape.fill(Color(uiColor: ReliefInk.shadowBrown).opacity(shade.strength * (ReliefShade.fade(CGFloat(i) / CGFloat(Self.count)) - ReliefShade.fade(out))))
                    .padding(.top, shade.reach * (1 - out))
                    .padding(.horizontal, shade.inset - shade.reach * out)
                    .padding(.bottom, -shade.reach * out)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// 1.8 (§3.3): the dates' frames (window coordinates) gathered up the heading.
private struct ReliefDateFrameKey: PreferenceKey {
    static let defaultValue: [DayKey: CGRect] = [:]

    static func reduce(value: inout [DayKey: CGRect], nextValue: () -> [DayKey: CGRect]) {
        value.merge(nextValue()) { $1 }
    }
}

/// 1.8 (§3.3): measures a date's frame in the window when the screen asks for the frames (`onDateFrames`); otherwise the view
/// is left as it is.
private struct ReliefDateFrame: ViewModifier {
    var day: DayKey
    var reports: Bool

    func body(content: Content) -> some View {
        if reports {
            content.background {
                GeometryReader { proxy in
                    Color.clear.preference(key: ReliefDateFrameKey.self, value: [day: proxy.frame(in: .global)])
                }
            }
        } else {
            content
        }
    }
}

/// 1.8 (§3.3): hands the row's date frames to `onDateFrames` each time they change; nothing without it.
private struct ReliefDateFramesReport: ViewModifier {
    var report: (([DayKey: CGRect]) -> Void)?

    func body(content: Content) -> some View {
        if let report {
            content.onPreferenceChange(ReliefDateFrameKey.self) { frames in report(frames) }
        } else {
            content
        }
    }
}
