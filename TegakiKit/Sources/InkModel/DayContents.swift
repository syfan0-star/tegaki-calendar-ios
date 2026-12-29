import Foundation
import CoreGraphics

/// 1.7 (docs/R1_7_CONTRACT.md §2.1, §1.6 6; DESIGN_1_7_1_8 §10.1): what one day holds, counted: its events (timed and
/// all-day), the pages that hold handwriting of the day, and the items whose `day` is the day. 1.7 reads it aloud and
/// in the settings; 1.8's slabs and cards read the same numbers. A pure function, tested by table.
public struct DayContents: Equatable, Sendable {
    public var timedEvents: Int, allDayEvents: Int
    /// The ids of the pages that hold a live stroke of the day, sorted: the day page (any stroke), the week page (a `grid`
    /// stroke whose centre is in the day's column; the week memo `extra` is no day's), the month page (a stroke in the
    /// day's cell, also on the neighbour month's faded day) and the year page (a stroke in the day's `MM-DD` cell).
    public var inkPageIds: [String]
    public var photos: Int, pdfs: Int, labels: Int

    public init(timedEvents: Int = 0, allDayEvents: Int = 0, inkPageIds: [String] = [], photos: Int = 0, pdfs: Int = 0, labels: Int = 0) {
        self.timedEvents = timedEvents
        self.allDayEvents = allDayEvents
        self.inkPageIds = inkPageIds
        self.photos = photos
        self.pdfs = pdfs
        self.labels = labels
    }

    /// Nothing on the day.
    public var isEmpty: Bool {
        timedEvents == 0 && allDayEvents == 0 && inkPageIds.isEmpty && photos == 0 && pdfs == 0 && labels == 0
    }

    /// The contents of `day` (`YYYY-MM-DD`; anything else gives an empty value): the events of `events` that touch the day
    /// in `calendar` (`LayoutEvent.overlaps` of the day's [0:00, next 0:00): an all-day event's end is the next day's 0:00,
    /// exclusive), the pages of `pages` with handwriting of the day (`inkPageIds`) and the items of `pages` whose `day` is
    /// the day (`PaperItems.items(on:pages:)`, by kind). `calendar` defaults to the device's, as the layouts do.
    public static func make(day: String, events: [LayoutEvent], pages: [InkPage],
                            calendar: Calendar = DayKey.deviceCalendar) -> DayContents {
        guard let key = DayKey(ymd: day), key.description == day else { return DayContents() }
        var out = DayContents()
        let start = key.startOfDay(in: calendar)
        let end = key.adding(days: 1).startOfDay(in: calendar)
        for event in events where event.overlaps(start, end) {
            if event.allDay {
                out.allDayEvents += 1
            } else {
                out.timedEvents += 1
            }
        }
        out.inkPageIds = Array(Set(pages.filter { holdsInk(of: key, page: $0) }.map(\.pageId))).sorted()
        for item in PaperItems.items(on: day, pages: pages) {
            switch item.kind {
            case .photo: out.photos += 1
            case .pdf: out.pdfs += 1
            case .text: out.labels += 1
            }
        }
        return out
    }

    /// Does `page` hold a live stroke of `day` (see `inkPageIds`)?
    static func holdsInk(of day: DayKey, page: InkPage) -> Bool {
        if !MUT("RF-50"), let relief = holdsReliefInk(of: day, page: page) { return relief }
        guard let parsed = PageNavigation.parse(pageId: page.pageId) else { return false }
        let strokes = page.liveStrokes
        switch parsed.kind {
        case .day:
            return parsed.focus == day && !strokes.isEmpty
        case .week:
            let column = day.dayNumber - parsed.focus.dayNumber
            guard (0..<PaperSpec.weekColumns).contains(column) else { return false }
            return strokes.contains { stroke in
                guard stroke.cell == .grid, let bounds = stroke.paperBounds(cellOrigin: .zero) else { return false }
                return PaperItems.weekColumn(atX: bounds.midX) == column
            }
        case .month:
            return strokes.contains { $0.cell == .day(day) }
        case .year:
            guard parsed.focus.year == day.year else { return false }
            return strokes.contains { $0.cell == .yearDay(month: day.month, day: day.day) }
        }
    }
}
