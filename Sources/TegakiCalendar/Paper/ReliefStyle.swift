import Foundation
import Layout

/// 1.8 (docs/R1_8_CONTRACT.md §2.1, §3.12, §3.14, 0r-50): what the paper draws in relief, keyed by day and by event so that the
/// joined window's pages each read their own part of one value (`PaperView.relief`; the paper's content type is not touched).
/// nil (the default everywhere) is today's flat paper. Only the canvas sets it on its paper (`InkCanvasView.paperRelief`, R8-2);
/// the PDF's own paper keeps nil.
///
/// Role Z made the smallest form the canvas needed (R8-1, R8-2); role P (the paper's slabs, L295 9) completes it with the
/// events' relief and the year's summaries of §2.1, after `dayLevels` and with empty defaults, so `ReliefStyle()` and the
/// four-field memberwise init stay as they were.
struct ReliefStyle: Equatable {
    /// The system's Increase Contrast and Reduce Transparency (§3.15).
    var increasedContrast = false
    var reduceTransparency = false
    /// The week and the day only (the now line, past events, the event in progress); nil on the month and the year, so no
    /// redraw comes every minute there.
    var now: Date?
    /// The month's and the year's day slabs (from each day's score, §3.12). The week's and the day's headings read it too
    /// (a date in the heading is a slab only on a day whose score is above 0, §3.12), so the screen fills the shown days there.
    var dayLevels: [DayKey: ReliefLevel] = [:]
    /// The week's and the day's event slabs by event id (`LayoutEvent.id`, the boxes' `eventId`): the level from the event's
    /// score (§3.12; an event without an entry is a slab of `.one`, the least).
    var eventRelief: [String: EventRelief] = [:]
    /// The year's timed events of each day (the year page reads the all-day events only; the screen keeps these from the same
    /// EventKit loop, §3.12): how many and up to three colours, drawn as the grains of the day's slab.
    var yearSummaries: [DayKey: YearDaySummary] = [:]
}

/// 1.8 (§2.1, §3.12): one event's slab on the week and day pages.
struct EventRelief: Equatable {
    /// The slab's level, at least `.one` (`ReliefLevel.ofEvent`).
    var level: ReliefLevel
    /// Whether the event is over, and whether it is in progress; nil (the default): the paper reads them itself (the box's
    /// `isPast`, and `ReliefStyle.now` between the box's start and end).
    var past: Bool?
    var current: Bool?

    init(level: ReliefLevel, past: Bool? = nil, current: Bool? = nil) {
        self.level = max(.one, level)
        self.past = past
        self.current = current
    }

    /// From the event's score (`EventScore`, the Kit's one formula).
    init(score: EventScore, past: Bool? = nil, current: Bool? = nil) {
        self.init(level: score.level, past: past, current: current)
    }
}

/// 1.8 (§2.1, §3.12): the timed events of one day on the year page.
struct YearDaySummary: Equatable {
    /// How many timed events the day has (they count in the day's score as events, §3.12).
    var count: Int
    /// The colours ("#rrggbb") of the first timed events, at most `maxColors`, in the day's order: the grains.
    var colors: [String]

    /// At most three grains a day (§3.12, D78 §8.6 8).
    static let maxColors = 3

    init(count: Int, colors: [String]) {
        self.count = max(0, count)
        self.colors = Array(colors.prefix(Self.maxColors))
    }
}
