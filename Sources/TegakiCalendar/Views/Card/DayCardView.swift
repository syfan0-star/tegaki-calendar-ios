import InkModel
import Layout
import SwiftUI
import UIKit

/// 1.8 (docs/R1_8_CONTRACT.md §3.6, 0r-13; role D): the day card — everything of one day: the header (the grip, the big
/// date, ‹ ›, 「この日のページへ」, ×) and its chips (holiday, events, handwriting, photos, documents, labels; the counts from
/// `DayContents`, rolling in 45 ms apart), then the events (colour band, time, title, 「開く ›」, the place / repeat / alarm
/// line, a small map, the whole memo with 「約 n 分で読めます」; the pressed event shines once), 「このページ」 (opened from
/// a year or month cell) and 「ほかのページに書いたこと」, the photos, documents and labels, the handwriting with no event
/// left (「結び先の無い手書き」), the margin (role M's canvas, given by the host) and 「この日のページへ」. More than 10 events
/// collapse to one short row each until pressed.
///
/// `DayCardModel` is the pure part (the tests read it). The view takes plain values and closures (`DayCardActions`), so the
/// screen's card host (role F) shows it as it is.
struct DayCardModel: Equatable {
    var day: DayKey
    /// 「12月19日（土）」 in the screen's language.
    var title: String
    var chips: [DayCardChip]
    var events: [DayCardEvent]
    /// The event the card was opened for (the month's event pressed): scrolled to and shone once.
    var highlightId: String?

    /// Above this many events the events' section starts collapsed (§3.6).
    static let collapseAbove = 10
    /// The chips roll in this far apart (s).
    static let chipStagger = MotionPlan.full.countRollStep

    var startsCollapsed: Bool { events.count > Self.collapseAbove }

    /// The model of `day`: its events of `events` (those that touch the day: all-day first, then by start, then by title),
    /// their facts when read (`facts`, by layout id), the day's counts (`contents`, `DayContents`) and its holiday's name.
    static func make(day: DayKey, events: [LayoutEvent], facts: [String: EventCardFacts] = [:], contents: DayContents,
                     holidayName: String? = nil, highlightId: String? = nil, now: Date = Date(),
                     calendar: Calendar = DayKey.deviceCalendar, locale: Locale = L.locale,
                     language: UILanguage = L.language) -> DayCardModel {
        let start = day.startOfDay(in: calendar), end = day.adding(days: 1).startOfDay(in: calendar)
        let shown = events.filter { $0.overlaps(start, end) }.sorted { a, b in
            if a.allDay != b.allDay { return a.allDay }
            if a.start != b.start { return a.start < b.start }
            return a.title < b.title
        }
        let rows = shown.map { DayCardEvent.make($0, facts: facts[$0.id], now: now, calendar: calendar, locale: locale) }
        return DayCardModel(day: day, title: DateText.dayTitle(day, language),
                            chips: chips(contents: contents, holidayName: holidayName, language: language),
                            events: rows, highlightId: rows.contains { $0.id == highlightId } ? highlightId : nil)
    }

    /// The chips in order, only those with something to say: the holiday's name, 「予定 n」, 「手書き」, 「写真 n」,
    /// 「書類 n」, 「札 n」 (the counts of `DayContents`, the one way of counting, §3.8).
    static func chips(contents: DayContents, holidayName: String?, language: UILanguage = L.language) -> [DayCardChip] {
        var out: [(DayCardChip.Kind, String)] = []
        if let holidayName, !holidayName.isEmpty { out.append((.holiday, holidayName)) }
        let events = contents.timedEvents + contents.allDayEvents
        if events > 0 { out.append((.events, L.plural("card.chip.events", count: events, L.count(events, in: language)))) }
        if !contents.inkPageIds.isEmpty { out.append((.ink, L.text("card.chip.ink"))) }
        if contents.photos > 0 { out.append((.photos, L.plural("card.chip.photos", count: contents.photos, L.count(contents.photos, in: language)))) }
        if contents.pdfs > 0 { out.append((.documents, L.plural("card.chip.documents", count: contents.pdfs, L.count(contents.pdfs, in: language)))) }
        if contents.labels > 0 { out.append((.labels, L.plural("card.chip.labels", count: contents.labels, L.count(contents.labels, in: language)))) }
        return out.enumerated().map { i, chip in DayCardChip(kind: chip.0, text: chip.1, delay: Double(i) * chipStagger) }
    }

    /// The card margins' page ids of the day's events (to tell their margins from the unlinked ones, `CardMarginOrphans`).
    var cardPageIds: Set<String> {
        Set(events.compactMap(\.cardPageId))
    }
}

/// One chip of the day card's header.
struct DayCardChip: Equatable, Identifiable {
    enum Kind: Equatable {
        case holiday, events, ink, photos, documents, labels
    }

    var kind: Kind
    var text: String
    /// When it rolls in after the card opened (s).
    var delay: Double

    var id: String { text }

    /// What the chip shows before it rolls: its number with every digit at zero (as wide as the number, in the language's own digits).
    /// A holiday's name does not roll.
    var beforeRoll: String {
        guard kind != .holiday else { return text }
        return String(String.UnicodeScalarView(text.unicodeScalars.map { scalar in
            guard scalar.properties.numericType == .decimal, let value = scalar.properties.numericValue else { return scalar }
            return Unicode.Scalar(scalar.value - UInt32(value)) ?? scalar
        }))
    }
}

/// One event of the day card.
struct DayCardEvent: Equatable, Identifiable {
    var id: String
    var title: String
    /// "10:30 – 11:45" or 「終日」; the short row shows `startText`.
    var timeText: String
    var startText: String
    var colorHex: String
    var allDay: Bool
    /// The place, the repeat and the first alarm in one line (nil when none).
    var line: String?
    var location: String?
    var coordinate: CardCoordinate?
    var memo: CardMemo?
    var cardPageId: String?
    var isPast: Bool
    /// It can be edited (VoiceOver's action on its title).
    var writable = false

    /// VoiceOver's name of the event: its time and its title.
    var spoken: String { timeText + ", " + title }

    static func make(_ event: LayoutEvent, facts: EventCardFacts?, now: Date, calendar: Calendar = DayKey.deviceCalendar,
                     locale: Locale = L.locale) -> DayCardEvent {
        let start = DateText.time(hour: calendar.component(.hour, from: event.start), minute: calendar.component(.minute, from: event.start))
        var time = L.text("event.allDay")
        if !event.allDay, let facts {
            time = EventCardModel.timeText(facts, calendar: calendar)
        } else if !event.allDay {
            let end = DateText.time(hour: calendar.component(.hour, from: event.end), minute: calendar.component(.minute, from: event.end))
            time = event.end > event.start ? start + " \u{2013} " + end : start
        }
        var parts: [String] = []
        if let location = facts?.location { parts.append(location) }
        if let repeatText = facts.flatMap({ EventCardModel.repeatText($0.repeatShown) }) { parts.append(repeatText) }
        if let alarm = facts?.alarms.first { parts.append(EventCardModel.alarmText(alarm)) }
        let memo = facts?.notes.map { CardMemo(text: $0, locale: locale) }.flatMap { $0.text.isEmpty ? nil : $0 }
        return DayCardEvent(id: event.id, title: event.title, timeText: time, startText: event.allDay ? time : start,
                            colorHex: event.colorHex, allDay: event.allDay, line: parts.isEmpty ? nil : parts.joined(separator: " \u{00B7} "),
                            location: facts?.location, coordinate: facts?.coordinate, memo: memo,
                            cardPageId: facts?.cardPageId(), isPast: event.end <= now && event.start < now,
                            writable: facts?.writable ?? false)
    }
}

/// What the day card asks its host to do.
struct DayCardActions {
    var close: () -> Void = {}
    var previousDay: () -> Void = {}
    var nextDay: () -> Void = {}
    /// 「この日のページへ」.
    var openDayPage: () -> Void = {}
    /// 「開く ›」: the event card of the event.
    var openEvent: (String) -> Void = { _ in }
    /// VoiceOver's 「予定を編集」 on an event's title (§3.15).
    var edit: (String) -> Void = { _ in }
    /// A time of a memo was pressed: close the card and go to that minute of the day page.
    var goToTime: (DayKey, Int) -> Void = { _, _ in }
    /// 「元のページで見る」.
    var showSource: (String) -> Void = { _ in }
    var items = CardItemActions()
    /// In the host's frame (`CardChromeForm.hosted`): the pressed event's row, in the card's coordinates (`DayCardView.space`),
    /// for the frame's scroll to bring it to the middle.
    var reveal: (CGRect) -> Void = { _ in }
}

/// How a card shows its frame (§3.5: the frame is role F's `FlipCardHost`).
enum CardChromeForm: Equatable {
    /// The card's own scroll and header row (the grip, ‹ ›, ×; the event card's 「‹ 12月19日」 and 「n / m」): the card alone.
    case own
    /// In the host's frame: the frame's `CardScrollView` scrolls, and its header holds the grip, ×, ‹ ›, 「‹ 12月19日」 and
    /// 「n / m」. The card shows its content only (the big date or time, the title, the chips and 「この日のページへ」 stay).
    case hosted
}

/// The day card. `margin` is the card's margin (role M's `CardMarginCanvas`), placed after the unlinked handwriting.
struct DayCardView<Margin: View>: View {
    var model: DayCardModel
    var ink: CardInk
    /// The events' margins of `ink` that are not shown here (`CardDayRead.moved`).
    var moved: Set<String> = []
    var items: [CardItem]
    var imageSource: (any PaperItemImageSource)?
    /// Screenshot mode: the drawn sample maps.
    var sampleMap = false
    var actions: DayCardActions
    /// `.hosted` in the host's frame (no scroll and no header row of its own).
    var chrome: CardChromeForm = .own
    /// ↶ ↷ of the margin, at the right of its title (§3.10); nil: none.
    var marginTools: AnyView? = nil
    @ViewBuilder var margin: () -> Margin

    /// The card's coordinate space (the frame of the pressed row for `DayCardActions.reveal`).
    static var space: String { "day-card" }
    /// Taller than this (pt; about what an iPhone's card shows at once) 「この日のページへ」 stands at the end too: the one of the head is out
    /// of sight there. In a shorter card the two would be seen together.
    static var linkAgainFrom: CGFloat { 700 }

    @State private var expanded = false
    @State private var chipsShown = false
    @State private var isLong = false
    @State private var shining: String?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if chrome == .hosted {
            // The frame's scroll moves the card: no scroll here; the pressed row tells its place (`reveal`).
            column
                .coordinateSpace(name: Self.space)
                .onAppear {
                    appeared()
                    guard let id = model.highlightId else { return }
                    DispatchQueue.main.async { shine(id) }
                }
        } else {
            ScrollViewReader { proxy in
                ScrollView {
                    column
                }
                .onAppear {
                    appeared()
                    guard let id = model.highlightId else { return }
                    DispatchQueue.main.async {
                        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) { proxy.scrollTo(id, anchor: .center) }
                        shine(id)
                    }
                }
            }
        }
    }

    private var column: some View {
        VStack(alignment: .leading, spacing: 20) {
            parts.onGeometryChange(for: Bool.self, of: { $0.size.height > Self.linkAgainFrom }, action: { isLong = MUT("RF-103.2") || (!MUT("RF-103.3") && $0) })
            if isLong {
                Button(L.text("card.toDayPage"), action: actions.openDayPage)
                    .cardButton()
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .cardInk()
    }

    private var parts: some View {
        VStack(alignment: .leading, spacing: 20) {
            header
            if !model.events.isEmpty {
                eventsSection
            }
            CardInkSection(title: L.text("card.thisPage"), groups: ink.thisPage.map { [$0] } ?? [], large: true,
                           onShowSource: actions.showSource)
            CardInkSection(title: L.text("card.otherPages"), groups: ReliefFeatures.gatherOtherPages ? ink.otherPages : [], onShowSource: actions.showSource)
            if !items.isEmpty {
                CardItemsSection(items: items, imageSource: imageSource, actions: actions.items)
                    .cardMark(CardMark.items)
            }
            CardInkSection(title: L.text("card.unlinked"),
                           groups: CardMarginOrphans.unlinked(ink.eventMargins, liveKeys: model.cardPageIds, moved: moved),
                           onShowSource: actions.showSource)
            if ReliefFeatures.cardInk {
                VStack(alignment: .leading, spacing: 10) {
                    CardMarginTitle(tools: marginTools)
                    margin()
                }
                .cardMark(CardMark.margin)
            }
        }
    }

    private func appeared() {
        withAnimation(reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.8)) { chipsShown = true }
        if model.highlightId != nil { expanded = true }
    }

    /// The pressed row's place in the card, told once to the frame (`.hosted`).
    @ViewBuilder
    private func revealMark(_ id: String) -> some View {
        if chrome == .hosted, id == model.highlightId {
            GeometryReader { proxy in
                Color.clear.onAppear {
                    let frame = proxy.frame(in: .named(Self.space))
                    DispatchQueue.main.async { actions.reveal(frame) }
                }
            }
        }
    }

    private func shine(_ id: String) {
        withAnimation(.easeIn(duration: 0.2)) { shining = id }
        DispatchQueue.main.asyncAfter(deadline: .now() + MotionPlan.full.glow) {
            withAnimation(.easeOut(duration: 0.4)) { shining = nil }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            if chrome == .own {
                Capsule().fill(Color.secondary.opacity(0.4)).frame(width: 36, height: 5).frame(maxWidth: .infinity)
                    .accessibilityHidden(true)
                HStack(spacing: 10) {
                    Button(action: actions.previousDay) { Image(systemName: "chevron.backward") }
                        .accessibilityLabel(L.text("header.previous.day"))
                    title
                    Button(action: actions.nextDay) { Image(systemName: "chevron.forward") }
                        .accessibilityLabel(L.text("header.next.day"))
                    Spacer()
                    Button(action: actions.close) {
                        Image(systemName: "xmark.circle.fill").font(.title2).foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(L.text("event.close"))
                }
                .buttonStyle(.borderless)
            } else {
                // The frame's header holds the grip, ‹ › and × (§3.5).
                title
            }
            // The link at the right of the chips where all of them stand in one row with it, else in a row of its own under them.
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    chips
                    dayPageLink
                }
                VStack(alignment: .leading, spacing: 10) {
                    if !model.chips.isEmpty { chips }
                    dayPageLink
                }
            }
        }
    }

    private var chips: some View {
        CardFlowLayout(spacing: 6) {
            ForEach(model.chips) { chip in
                Text(chipsShown || reduceMotion ? chip.text : chip.beforeRoll)
                    .font(.caption.weight(.medium).monospacedDigit())
                    .contentTransition(.numericText())
                    .accessibilityLabel(chip.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(chip.kind == .holiday ? CardLook.red : CardLook.ink1)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .cardChip(CardChipShape())
                    .opacity(chipsShown ? 1 : 0)
                    .offset(y: chipsShown || reduceMotion ? 0 : 6)
                    .animation(reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.8).delay(chip.delay), value: chipsShown)
            }
        }
    }

    /// 「この日のページへ」 of the head: one line (two at the accessibility sizes).
    private var dayPageLink: some View {
        Button(action: actions.openDayPage) {
            Text(L.text("card.toDayPage"))
                .multilineTextAlignment(.leading)
                .lineLimit(typeSize.isAccessibilitySize ? 2 : 1)
                .minimumScaleFactor(0.8)
        }
        .font(.subheadline)
        .buttonStyle(.borderless)
        .cardLink()
    }

    private var title: some View {
        Text(model.title)
            .font(.title.weight(.semibold))
            .accessibilityAddTraits(.isHeader)
    }

    private var eventsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            CardSectionTitle(text: L.text("card.section.events"))
            if model.startsCollapsed && !expanded {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(model.events) { event in
                        Button {
                            withAnimation(reduceMotion ? nil : .default) { expanded = true }
                        } label: {
                            HStack(spacing: 10) {
                                RoundedRectangle(cornerRadius: 2).fill(Color(PaperPalette.color(hex: event.colorHex))).frame(width: 4, height: 18)
                                CardPair(spacing: typeSize.isAccessibilitySize ? 2 : 10) {
                                    Text(event.startText).font(.subheadline.monospacedDigit()).frame(minWidth: 52, alignment: .leading)
                                    Text(event.title).font(.subheadline).lineLimit(typeSize.isAccessibilitySize ? 3 : 1)
                                }
                                Spacer(minLength: 0)
                            }
                            .padding(.vertical, 6)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .id(event.id)
                    }
                }
                .accessibilityHint(L.text("card.showAllEvents"))
            } else {
                ForEach(model.events) { event in
                    eventRow(event)
                        .background(revealMark(event.id))
                        .id(event.id)
                }
            }
        }
    }

    private func eventRow(_ event: DayCardEvent) -> some View {
        HStack(alignment: .top, spacing: 12) {
            RoundedRectangle(cornerRadius: 2)
                .fill(Color(PaperPalette.color(hex: event.colorHex)).opacity(CardLook.bandStrength(past: event.isPast)))
                .frame(width: 4)
            VStack(alignment: .leading, spacing: 6) {
                CardPair(alignment: .firstTextBaseline) {
                    Text(event.timeText).font(.subheadline.monospacedDigit()).foregroundStyle(CardLook.ink2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityHidden(true)
                    if !typeSize.isAccessibilitySize { openButton(event) }
                }
                // VoiceOver (§3.15): the event is one element, its time and title, a button that opens its card; its editing is an action of it.
                Text(event.title).font(.headline)
                    .accessibilityLabel(event.spoken)
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction { actions.openEvent(event.id) }
                    .accessibilityAction(named: Text(L.text("allday.bar.action.content"))) { actions.openEvent(event.id) }
                    .accessibilityActions {
                        if event.writable { Button(L.text("event.title.edit")) { actions.edit(event.id) } }
                    }
                if typeSize.isAccessibilitySize { openButton(event) }
                if let line = event.line {
                    Text(line).font(.footnote).foregroundStyle(CardLook.ink2)
                }
                if CardMapView.shows(coordinate: event.coordinate, locationText: event.location) {
                    CardMapView(coordinate: event.coordinate, locationText: event.location, sample: sampleMap, height: 90)
                }
                if let memo = event.memo {
                    CardMemoReader(memo: memo, nowBlock: nil) { minute in actions.goToTime(model.day, minute) }
                        // The table of contents is a box of its own: it does not press on 「マップで開く」.
                        .padding(.top, memo.contents.isEmpty ? 0 : 6)
                    Text(L.plural("card.readingTime", count: memo.readingMinutes, L.count(memo.readingMinutes)))
                        .font(.caption)
                        .foregroundStyle(CardLook.ink2)
                }
            }
        }
        .padding(12)
        // As a slab of the paper: the event's colour at a past event's share over the face (over: the bare face); the light of the pressed one.
        .cardFace(tint: shining == event.id ? CardLook.accent.opacity(0.18)
            : Color(PaperPalette.color(hex: event.colorHex)).opacity(CardLook.rowShare(past: event.isPast)))
    }

    /// 「開く ›」: at the right of the time; at the largest sizes under the title, where the thumb meets it after the words.
    private func openButton(_ event: DayCardEvent) -> some View {
        Button(L.text("card.open")) { actions.openEvent(event.id) }
            .font(.subheadline)
            .buttonStyle(.borderless)
            .cardLink()
            .accessibilityHidden(true) // the title is the button
    }
}
