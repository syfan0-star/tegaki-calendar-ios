import InkModel
import Layout
import SwiftUI
import UIKit

/// 1.8 (docs/R1_8_CONTRACT.md §3.7, 0r-14; role D): the event card — everything of one event: the time large, the title,
/// the chips (calendar, repeat, done or now, 「メモ n 字・約 n 分」), the date, the place and the calendar with a small map,
/// the memo as a text to read, 「そばに書いたこと」, the items on the box, the details (URL, alarms, repeat), the margin
/// (role M's canvas, given by the host) and 「編集」「複製」, with a thin bar of the share read on the left.
///
/// `EventCardModel` is the pure part (the tests read it). The view takes plain values and closures (`EventCardActions`),
/// so the screen's card host (role F) shows it as it is.
struct EventCardModel: Equatable {
    var facts: EventCardFacts
    var memo: CardMemo?
    /// The time, large (monospaced digits): "10:30 – 11:45", or 「終日」.
    var timeText: String
    /// The date of the event's start in the screen's language (「12月19日（土）」).
    var dateText: String
    var chips: [Chip]
    var isToday: Bool
    var state: State
    /// The memo's block of now (「いまここ」): today's event only.
    var nowBlock: Int?
    var details: [Detail]
    /// 「2 / 7」 when the card is one of the day's events swiped through.
    var position: String?

    enum State: Equatable {
        case upcoming, now, done
    }

    enum Chip: Equatable {
        case calendar(title: String, colorHex: String)
        case repeats(String)
        case now
        case done
        case memo(String)

        var text: String {
            switch self {
            case .calendar(let title, _): return title
            case .repeats(let text): return text
            case .now: return L.text("card.chip.now")
            case .done: return L.text("card.chip.done")
            case .memo(let text): return text
            }
        }
    }

    enum Detail: Equatable {
        case url(URL)
        case alarms([String])
        case repeats(String)
    }

    /// The model of `facts` at `now`. `index` and `count`: its place among the day's events when the card can be swiped.
    static func make(_ facts: EventCardFacts, now: Date, calendar: Calendar = DayKey.deviceCalendar,
                     locale: Locale = L.locale, language: UILanguage = L.language,
                     index: Int? = nil, count: Int? = nil) -> EventCardModel {
        let memo = facts.notes.map { CardMemo(text: $0, locale: locale) }.flatMap { $0.text.isEmpty ? nil : $0 }
        let state: State
        if facts.end <= now, facts.start < now {
            state = .done
        } else if facts.start <= now, now < facts.end {
            state = .now
        } else {
            state = .upcoming
        }
        let today = DayKey(now, calendar: calendar)
        let firstDay = DayKey(facts.start, calendar: calendar)
        let lastDay = DayKey(max(facts.start, facts.end.addingTimeInterval(facts.allDay ? -1 : 0)), calendar: calendar)
        let isToday = firstDay <= today && today <= lastDay

        var chips: [Chip] = []
        if !facts.calendarTitle.isEmpty { chips.append(.calendar(title: facts.calendarTitle, colorHex: facts.colorHex)) }
        let repeatText = Self.repeatText(facts.repeatShown)
        if let repeatText { chips.append(.repeats(repeatText)) }
        switch state {
        case .now: chips.append(.now)
        case .done: chips.append(.done)
        case .upcoming: break
        }
        if let memo { chips.append(.memo(Self.memoChip(memo, language: language))) }

        var details: [Detail] = []
        if let url = facts.url { details.append(.url(url)) }
        let alarms = facts.alarms.map { alarmText($0, language: language) }
        if !alarms.isEmpty { details.append(.alarms(alarms)) }
        if let repeatText { details.append(.repeats(repeatText)) }

        var position: String?
        if let index, let count, count > 1, (0..<count).contains(index) {
            position = L.format("card.position", L.count(index + 1, in: language), L.count(count, in: language))
        }
        let nowMinute = calendar.component(.hour, from: now) * 60 + calendar.component(.minute, from: now)
        return EventCardModel(facts: facts, memo: memo, timeText: timeText(facts, calendar: calendar),
                              dateText: DateText.dayTitle(firstDay, language), chips: chips, isToday: isToday, state: state,
                              nowBlock: isToday ? memo?.nowBlock(nowMinute: nowMinute) : nil, details: details,
                              position: position)
    }

    /// "10:30 – 11:45" (the paper's time form, `DateText.time`), 「終日」 for an all-day event.
    static func timeText(_ facts: EventCardFacts, calendar: Calendar = DayKey.deviceCalendar) -> String {
        guard !facts.allDay else { return L.text("event.allDay") }
        func hm(_ date: Date) -> String {
            DateText.time(hour: calendar.component(.hour, from: date), minute: calendar.component(.minute, from: date))
        }
        return facts.end > facts.start ? hm(facts.start) + " \u{2013} " + hm(facts.end) : hm(facts.start)
    }

    /// The words of the repeat (the sheet's own, `EventRepeatSection.pickName`); nil when the event does not repeat.
    static func repeatText(_ shown: RepeatShown) -> String? {
        switch shown {
        case .none: return nil
        case .simple(let choice): return choice.frequency.map { EventRepeatSection.pickName(RepeatPick($0)) }
        case .custom: return EventRepeatSection.pickName(.custom)
        }
    }

    /// 「メモ 1,398 字・約 3 分」.
    static func memoChip(_ memo: CardMemo, language: UILanguage = L.language) -> String {
        let characters = memo.characterCount, minutes = memo.readingMinutes
        return L.format("card.memo.chip",
                        L.plural("card.memo.characters", count: characters, DateText.number(characters, language)),
                        L.plural("card.memo.minutes", count: minutes, L.count(minutes, in: language)))
    }

    /// 「15分前」, 「開始時刻」, or the date and time of a fixed alarm.
    static func alarmText(_ alarm: CardAlarm, language: UILanguage = L.language) -> String {
        switch alarm {
        case .absolute(let date):
            return DateText.numericDateTime(date, language)
        case .relative(let offset):
            if abs(offset) < 1 { return L.text("card.alarm.atStart") }
            let formatter = DateComponentsFormatter()
            var calendar = Calendar(identifier: .gregorian)
            calendar.locale = language.locale()
            formatter.calendar = calendar
            formatter.unitsStyle = .full
            formatter.allowedUnits = [.day, .hour, .minute]
            formatter.maximumUnitCount = 2
            let span = formatter.string(from: abs(offset)) ?? ""
            return offset < 0 ? L.format("card.alarm.before", span) : L.format("card.alarm.after", span)
        }
    }

    /// The alarms in one line, between middle dots in every language (the lead's decision 5 of int3): an alarm may hold a comma
    /// itself (「1 hour, 30 minutes before」), and a comma between them would make its parts look like alarms of their own.
    static func alarmLine(_ texts: [String]) -> String { texts.joined(separator: " \u{00B7} ") }

    /// The chip texts in order (the tests).
    var chipTexts: [String] { chips.map(\.text) }
}

/// What the event card asks its host to do.
struct EventCardActions {
    var close: () -> Void = {}
    /// 「‹ 12月19日」: back to the day card it was opened from (nil: it was not).
    var back: (() -> Void)?
    var edit: () -> Void = {}
    var duplicate: () -> Void = {}
    /// A time of the memo was pressed: close the card and go to that minute of the day page (the blue line shines once).
    var goToTime: (DayKey, Int) -> Void = { _, _ in }
    /// 「元のページで見る」 of a group of handwriting.
    var showSource: (String) -> Void = { _ in }
    var items = CardItemActions()
}

/// The event card. `margin` is the card's margin (role M's `CardMarginCanvas`), placed after the details.
struct EventCardView<Margin: View>: View {
    var model: EventCardModel
    /// 「そばに書いたこと」: the lines near the event's box on the week and day pages (`CardInk.nearEvent`).
    var nearby: [CardInkGroup]
    /// The items on the event's box (`CardItems.forEvent`).
    var items: [CardItem]
    var imageSource: (any PaperItemImageSource)?
    /// The title of the back button (「12月19日」) when opened from a day card.
    var backTitle: String?
    /// Screenshot mode: the drawn sample map.
    var sampleMap = false
    var actions: EventCardActions
    /// `.hosted` in the host's frame: no scroll and no header row of its own (the frame's header holds 「‹ 12月19日」, 「n / m」
    /// and ×); the read bar follows the frame's scroll (`progress`).
    var chrome: CardChromeForm = .own
    /// The frame's scroll (`.hosted`), for the read bar.
    var progress: CardReadProgress? = nil
    /// ↶ ↷ of the margin, at the right of its title (§3.10); nil: none.
    var marginTools: AnyView? = nil
    @ViewBuilder var margin: () -> Margin

    @State private var readRatio: CGFloat = 0
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.dynamicTypeSize) private var typeSize

    private static var scrollSpace: String { "event-card-scroll" }

    var body: some View {
        if chrome == .hosted {
            // The frame's scroll moves the card (§3.5): the sections in a plain stack, the read bar at the frame's visible top.
            VStack(alignment: .leading, spacing: 18) {
                sections
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .environment(\.cardHeadingsStay, true)
            .cardInk()
            .overlay(alignment: .topLeading) {
                if let progress {
                    CardHostedReadBar(progress: progress, colorHex: model.facts.colorHex)
                }
            }
        } else {
            ownBody.cardInk()
        }
    }

    @ViewBuilder
    private var sections: some View {
        header
        facts
        if let memo = model.memo {
            Section {
                CardMemoReader(memo: memo, nowBlock: model.nowBlock) { minute in
                    actions.goToTime(DayKey(model.facts.start), minute)
                }
            } header: {
                stickyTitle(L.text("event.notes"))
            }
        }
        if !nearby.isEmpty {
            Section {
                CardInkSection(title: nil, groups: nearby, onShowSource: actions.showSource)
            } header: {
                stickyTitle(L.text("card.nearby"))
            }
        }
        if !items.isEmpty {
            CardItemsSection(items: items, imageSource: imageSource, actions: actions.items)
                .cardMark(CardMark.items)
        }
        if !model.details.isEmpty {
            Section {
                details.cardMark(CardMark.details)
            } header: {
                stickyTitle(L.text("card.section.details"))
            }
        }
        if ReliefFeatures.cardInk {
            Section {
                margin().cardMark(CardMark.margin)
            } header: {
                sticky(CardMarginTitle(tools: marginTools))
            }
        }
        buttons.cardMark(CardMark.end)
    }

    private var ownBody: some View {
        GeometryReader { outer in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 18, pinnedViews: [.sectionHeaders]) {
                    sections
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(GeometryReader { inner in
                    Color.clear.preference(key: CardScrollOffsetKey.self,
                                           value: CardScrollOffset(offset: -inner.frame(in: .named(Self.scrollSpace)).minY,
                                                                   content: inner.size.height))
                })
            }
            .coordinateSpace(name: Self.scrollSpace)
            .onPreferenceChange(CardScrollOffsetKey.self) { value in
                readRatio = CardMemo.readRatio(offset: value.offset, contentHeight: value.content, viewportHeight: outer.size.height)
            }
            .overlay(alignment: .leading) {
                CardReadBar(ratio: readRatio, colorHex: model.facts.colorHex)
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            if chrome == .own {
                HStack {
                    if let back = actions.back, let backTitle {
                        Button(action: back) {
                            Label(backTitle, systemImage: "chevron.backward")
                        }
                        .buttonStyle(.borderless)
                    }
                    Spacer()
                    if let position = model.position {
                        Text(position).font(.footnote.monospacedDigit()).foregroundStyle(CardLook.ink2)
                    }
                    Button(action: actions.close) {
                        Image(systemName: "xmark.circle.fill").font(.title2).foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(L.text("event.close"))
                }
            }
            Text(model.timeText)
                .font(.system(.largeTitle, design: .rounded).monospacedDigit().weight(.semibold))
            Text(model.facts.title.isEmpty ? L.text("event.untitled") : model.facts.title)
                .font(.title2.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            CardChipRow(chips: model.chips.map(EventChipView.init))
        }
    }

    private var facts: some View {
        CardPair(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Label(model.dateText, systemImage: "calendar")
                if let location = model.facts.location {
                    Label(location, systemImage: "mappin.and.ellipse")
                }
                if !model.facts.calendarTitle.isEmpty {
                    Label {
                        Text(model.facts.calendarTitle)
                    } icon: {
                        CardColorDot(colorHex: model.facts.colorHex, size: 10)
                    }
                }
            }
            .labelStyle(CardFactLabel())
            .font(.subheadline)
            .frame(maxWidth: .infinity, alignment: .leading)
            if CardMapView.shows(coordinate: model.facts.coordinate, locationText: model.facts.location) {
                CardMapView(coordinate: model.facts.coordinate, locationText: model.facts.location, sample: sampleMap, height: 96)
                    .frame(width: typeSize.isAccessibilitySize ? nil : sizeClass == .regular ? 220 : 150)
            }
        }
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(model.details.enumerated()), id: \.offset) { _, detail in
                switch detail {
                case .url(let url):
                    Link(destination: url) {
                        Label(url.absoluteString, systemImage: "link").lineLimit(2)
                    }
                    .cardLink()
                case .alarms(let texts):
                    Label(EventCardModel.alarmLine(texts), systemImage: "bell")
                case .repeats(let text):
                    Label(text, systemImage: "repeat")
                }
            }
        }
        .labelStyle(CardFactLabel())
        .font(.subheadline)
    }

    private var buttons: some View {
        CardPair(spacing: 12) {
            if model.facts.writable {
                Button(L.text("event.title.edit"), action: actions.edit)
                    .buttonStyle(.borderedProminent)
                    .foregroundStyle(.white)
                Button(L.text("event.menu.duplicate"), action: actions.duplicate)
                    .cardButton()
            }
        }
        .padding(.top, 4)
    }

    /// Alone, the pinned header lies on a material over what scrolls under it. In the frame the title is only a title: the frame
    /// keeps the one being read under its head (`CardHeadingStrip`).
    private func stickyTitle(_ text: String) -> some View { sticky(CardSectionTitle(text: text)) }

    @ViewBuilder
    private func sticky(_ words: some View) -> some View {
        let title = words
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 4)
        if chrome == .hosted {
            title
        } else {
            title.background(.regularMaterial)
        }
    }
}

/// The scroll position of a card (for the read bar).
struct CardScrollOffset: Equatable {
    var offset: CGFloat = 0
    var content: CGFloat = 0
}

struct CardScrollOffsetKey: PreferenceKey {
    static let defaultValue = CardScrollOffset()
    static func reduce(value: inout CardScrollOffset, nextValue: () -> CardScrollOffset) {
        value = nextValue()
    }
}

/// The frame's scroll as the read bar needs it (`.hosted`): its offset from the content's top, the visible height and the
/// content's height (pt). The host's scroll view tells it (the integration's glue).
@MainActor
final class CardReadProgress: ObservableObject {
    @Published private(set) var offset: CGFloat = 0
    @Published private(set) var viewport: CGFloat = 0
    @Published private(set) var content: CGFloat = 0

    func update(offset: CGFloat, viewport: CGFloat, content: CGFloat) {
        if self.offset != offset { self.offset = offset }
        if self.viewport != viewport { self.viewport = viewport }
        if self.content != content { self.content = content }
    }

    /// The share read (`CardMemo.readRatio`).
    var ratio: CGFloat {
        CardMemo.readRatio(offset: offset, contentHeight: content, viewportHeight: viewport)
    }
}

/// The read bar in the host's frame: beside what the frame shows, a little shorter than it (its ends stay clear of the card's round
/// corners), filled to the share read.
struct CardHostedReadBar: View {
    @ObservedObject var progress: CardReadProgress
    var colorHex: String

    var body: some View {
        CardReadBar(ratio: progress.ratio, colorHex: colorHex)
            .frame(height: max(0, progress.viewport - 2 * Self.inset))
            .offset(y: max(0, progress.offset) + Self.inset)
    }

    /// At each end (pt)【仮】.
    static let inset: CGFloat = 20
}

/// The thin bar on the left: the share of the card read.
struct CardReadBar: View {
    var ratio: CGFloat
    var colorHex: String

    /// Its place and its width (pt)【仮】: inside the card's round corner, left of the title that stays (`CardHeadingStrip.left`).
    static let left: CGFloat = 8
    static let width: CGFloat = 2

    var body: some View {
        GeometryReader { proxy in
            Capsule()
                .fill(Color(PaperPalette.color(hex: colorHex)).opacity(0.45))
                .frame(width: Self.width, height: max(0, proxy.size.height * ratio))
        }
        .frame(width: Self.width)
        .padding(.leading, Self.left)
        .accessibilityHidden(true)
    }
}

/// A calendar's colour beside its name, as large as the words ask.
struct CardColorDot: View {
    var colorHex: String
    var size: CGFloat
    @ScaledMetric(relativeTo: .subheadline) private var scale = 1.0

    var body: some View {
        Circle().fill(Color(PaperPalette.color(hex: colorHex))).frame(width: size * scale, height: size * scale)
    }
}

/// One chip of the event card.
private struct EventChipView: View {
    var chip: EventCardModel.Chip

    var body: some View {
        HStack(spacing: 4) {
            if case .calendar(_, let hex) = chip {
                CardColorDot(colorHex: hex, size: 8)
            }
            Text(chip.text).fixedSize(horizontal: false, vertical: true)
        }
        .font(.caption.weight(chip == .now ? .bold : .medium))
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .modifier(EventChipGround(now: chip == .now))
    }
}

/// A chip's ground; 「今」 is the solid red of 「いまここ」 (a thin red over the paper looks like a stain).
private struct EventChipGround: ViewModifier {
    var now: Bool

    func body(content: Content) -> some View {
        if now {
            content.foregroundStyle(.white).background(CardChipShape().fill(CardLook.red))
        } else {
            content.cardChip(CardChipShape())
        }
    }
}

/// A row of chips that wraps.
struct CardChipRow<Chip: View>: View {
    var chips: [Chip]

    var body: some View {
        CardFlowLayout(spacing: 6) {
            ForEach(Array(chips.enumerated()), id: \.offset) { _, chip in chip }
        }
    }
}

/// A chip's ground: a capsule on one line; words on several lines keep the corner of one.
struct CardChipShape: InsettableShape {
    var inset: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let rect = rect.insetBy(dx: inset, dy: inset)
        return Path(roundedRect: rect, cornerRadius: min(rect.height / 2, 14 - inset), style: .continuous)
    }

    func inset(by amount: CGFloat) -> CardChipShape { CardChipShape(inset: inset + amount) }
}

/// Lays its views out in rows, wrapping at the proposed width; a view wider than a row has the whole row (its words wrap).
struct CardFlowLayout: Layout {
    var spacing: CGFloat = 6

    private func size(of view: LayoutSubview, in width: CGFloat) -> CGSize {
        let own = view.sizeThatFits(.unspecified)
        guard own.width > width else { return own }
        let wrapped = view.sizeThatFits(ProposedViewSize(width: width, height: nil))
        return CGSize(width: min(wrapped.width, width), height: wrapped.height)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, row: CGFloat = 0, widest: CGFloat = 0
        for view in subviews {
            let size = size(of: view, in: width)
            if x > 0, x + size.width > width {
                y += row + spacing
                x = 0
                row = 0
            }
            x += size.width + spacing
            row = max(row, size.height)
            widest = max(widest, x - spacing)
        }
        return CGSize(width: proposal.width ?? widest, height: y + row)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, row: CGFloat = 0
        for view in subviews {
            let size = size(of: view, in: bounds.width)
            if x > bounds.minX, x + size.width > bounds.maxX {
                y += row + spacing
                x = bounds.minX
                row = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            row = max(row, size.height)
        }
    }
}
