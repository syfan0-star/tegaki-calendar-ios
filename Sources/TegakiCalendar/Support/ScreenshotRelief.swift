import CoreGraphics
import Foundation
import InkModel
import Layout

/// 1.8 (docs/R1_8_CONTRACT.md §3.14, §5.2 row 11, §5.5, §6.5, 0r-23, 0r-38; role S): the relief in the screenshot procedure: the
/// values of `--screenshot-relief` and `--screenshot-card`, and the samples the photos of the step "Relief shots (1.8)" show.
///
/// The samples are pure functions of the arguments: nothing is written, nothing of the device is read, and none of them puts
/// anything on 2026-03-16 (§5.2 row 11: a frozen UI test presses that day on the year page and needs it empty). The demo pages,
/// events and handwriting of 1.7 do not change.
extension ScreenshotMode {
    /// `--screenshot-relief on|off`: `on` draws the relief; `off`, and no argument (nil), is 1.7's picture: no relief, 1.7's
    /// colours, no writable all-day row (the band has no height on a day without events). Not a person's "off", whose all-day row
    /// is still written on.
    enum ReliefShot: String, Equatable, Sendable, CaseIterable {
        case on, off
    }

    /// `--screenshot-card day:YYYY-MM-DD|event:<sample id>[:scroll]`: the screen opens this card, in its open form (no picture of
    /// a card on its way); with `:scroll` its contents stand at their end (the margin). Not a `Sheet` (F-4).
    struct CardShot: Equatable, Sendable {
        enum Subject: Equatable, Sendable {
            case day(DayKey)
            case event(String)
        }

        var subject: Subject
        var scrolled = false

        init(_ subject: Subject, scrolled: Bool = false) {
            self.subject = subject
            self.scrolled = scrolled
        }

        /// nil for a value that is none of the forms (a day that does not exist, an empty id, another word at the end).
        init?(argument: String) {
            let parts = argument.split(separator: ":", omittingEmptySubsequences: false).map(String.init)
            guard parts.count == 2 || (parts.count == 3 && parts[2] == "scroll") else { return nil }
            switch parts[0] {
            case "day":
                guard let day = DayKey(ymd: parts[1]), day.description == parts[1] else { return nil }
                subject = .day(day)
            case "event":
                guard !parts[1].isEmpty else { return nil }
                subject = .event(parts[1])
            default:
                return nil
            }
            scrolled = parts.count == 3
        }

        /// The card's subject (no event of the day is lit).
        var cardSubject: ReliefCardSubject {
            switch subject {
            case .day(let day): return .day(day, pressed: nil)
            case .event(let id): return .event(id)
            }
        }
    }

    /// Whether the all-day band shows its writable row (role B's band asks): always for a person, whatever 「立体のマス」 is;
    /// in the screenshot procedure only with `--screenshot-relief on` (without it the photos are 1.7's, §3.14).
    static func showsBandInk(_ config: Config? = ScreenshotMode.current) -> Bool {
        guard let config else { return true }
        return config.relief == .on
    }

    // MARK: - The pages the cards and the day index read

    /// The demo's pages of all four kinds around the photos' day, and with `--screenshot-band-ink` the all-day row's: what the day
    /// index counts and a day's card gathers in the screenshot procedure, in place of this device's pages (a photo never depends
    /// on what a simulator kept). Empty without `--screenshot-relief on` and `--screenshot-card`.
    static func reliefPages(_ config: Config, items: ItemShot? = ScreenshotMode.items) -> [InkPage] {
        guard config.relief == .on || config.card != nil else { return [] }
        var pages = PageKind.allCases.map { kind in
            demoPage(kind: kind, focus: config.focus, grown: config.grown, empty: config.empty, tallYear: config.tallYear,
                     weekStart: config.weekStart, storeInk: config.storeInk, weekMemo: config.weekMemo, overflow: config.overflow,
                     items: items, storeMemo: config.storeMemo)
        }
        if config.bandInk {
            pages += [PageKind.week, .day].compactMap { bandInkPage(kind: $0, focus: config.focus, weekStart: config.weekStart) }
        }
        return pages
    }

    // MARK: - The handwriting of the all-day row (`--screenshot-band-ink`)

    /// The sample page of the all-day row of the week or the day around `focus` (`wa-…`, `da-…`); nil for the month and the year.
    /// The week's stands in a column without an all-day event of the demo, so its lines cover no bar; the day's stands below
    /// the one bar of the photos' day, on an iPhone's small day over it, beside its title. y is lu from the band's top (K-4).
    static func bandInkPage(kind: PageKind, focus: DayKey, weekStart: WeekStart) -> InkPage? {
        switch kind {
        case .week:
            let first = weekStart.firstDay(of: focus)
            // The demo month's 6th and 8th have no all-day event; one of them is in the week of the 7th.
            let day = (0..<7).map { first.adding(days: $0) }.first { $0.month == focus.month && ($0.day == 8 || $0.day == 6) } ?? focus
            var page = InkPage.empty(pageId: CardPageKey.bandWeek(firstDay: first))
            let cell = CardPageKey.bandCell(day)
            page.add(bandStroke("demo-stroke-band-week-1", cell: cell, color: "#1f2937", t: 0, from: CGPoint(x: 18, y: 20), count: 22, step: 6.4))
            page.add(bandStroke("demo-stroke-band-week-2", cell: cell, color: "#2563eb", t: 1_000, from: CGPoint(x: 18, y: 42), count: 14, step: 6.4))
            return page
        case .day:
            var page = InkPage.empty(pageId: CardPageKey.bandDay(focus))
            page.add(bandStroke("demo-stroke-band-day-1", cell: CardPageKey.bandDayCell, color: "#1f2937", t: 0,
                                from: CGPoint(x: 280, y: 62), count: 40, step: 6.4))
            return page
        case .month, .year:
            return nil
        }
    }

    /// `page` as if its handwriting were of the days when the all-day band was part of the paper (`--screenshot-band-restore`): what
    /// lies at 0:00 is offered back to the all-day row. The samples' own time (`baseTime`) never is, so no other photo has the row.
    static func ofTheOldBand(_ page: InkPage) -> InkPage {
        var out = page
        for id in page.strokes.keys { out.strokes[id]?.t = BandRestore.bandDays.lowerBound }
        return out
    }

    /// A short wavy line, as the demo's other waves.
    private static func bandStroke(_ id: String, cell: CellKey, color: String, t: Int, from: CGPoint, count: Int, step: CGFloat) -> InkStroke {
        InkStroke(id: id, cell: cell, tool: .pen, color: color, t: 1_760_000_000_000 + t, points: (0..<count).map { i in
            InkPoint(x: from.x + CGFloat(i) * step, y: from.y + 5 * sin(CGFloat(i) * 0.6), dtMs: i * 12, sizeW: 3, sizeH: 3, opacity: 1,
                     force: 0.5 + 0.2 * sin(CGFloat(i) * 0.3), azimuth: 0, altitude: 1.4)
        })
    }

    // MARK: - The event whose card has a long memo and a place

    /// The demo event the photos of an event's card show: the 7th's meeting at 10:00 (the photos' day; `demoEvents`).
    static let cardDemoEventId = "demo-24"

    /// The memo, the place and its coordinates of `cardDemoEventId` with `--screenshot-relief on` or `--screenshot-card`; nothing
    /// for every other event and every other argument. The map is the drawn sample (`CardMap`'s, no service asked). The place is
    /// made up.
    static func cardExtra(eventId: String, config: Config? = ScreenshotMode.current, language: UILanguage = L.language) -> EventCardFacts.DemoExtra {
        guard let config, config.relief == .on || config.card != nil, eventId == cardDemoEventId else { return EventCardFacts.DemoExtra() }
        return EventCardFacts.DemoExtra(location: L.text("demo.card.place", in: language),
                                        coordinate: CardCoordinate(latitude: 35.0, longitude: 135.0),
                                        notes: L.text("demo.card.memo", in: language), url: nil,
                                        alarms: [.relative(-15 * 60)])
    }
}

extension ReliefDayIndex {
    /// The screenshot procedure's index: `reliefPages` in place of the device's pages, its file in the temporary folder, so a photo
    /// and a UI test never depend on what a simulator kept, and leave nothing in `Caches`.
    static func shot(_ config: ScreenshotMode.Config) -> ReliefDayIndex {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("relief-shot", isDirectory: true)
        try? FileManager.default.removeItem(at: folder)
        return ReliefDayIndex(fileURL: folder.appendingPathComponent("relief-days.json"),
                              source: MediaPageList(ScreenshotMode.reliefPages(config)))
    }
}
