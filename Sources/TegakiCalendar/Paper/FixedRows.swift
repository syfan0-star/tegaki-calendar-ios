import CoreGraphics
import Layout

/// 1.4.4 (the owner, 2026-11-30: 「月、年カレンダーにてがきしても、枠が拡大しないよう仕様変更してください」;
/// docs/R1_4_4_CONTRACT.md §3.2, 0h-2, 0h-3, 0h-6): handwriting alone no longer makes a row of a month or a year taller.
/// What goes past a cell's bottom is drawn where it was written, over the row below (option A); a row still grows for its
/// events.
///
/// The layout engines (`MonthLayoutEngine`, `YearLayoutEngine`) keep their 1.4.3 rule (`inkBottom + 12`): it is what a
/// 1.0–1.4.3 device shows for the same page, and what KitChecks and the compat checks read as "an older version's look".
/// Only the handwriting depths the app hands them change, here, in one place. Its two callers are the only places the app
/// lays out a month or a year (§3.2): `CalendarRootScreen.makePaper` (the one-page path: the first paper and `relayout()`)
/// and `SpanSession.monthInput` / `yearInput` (the joined path: every page of a window, its natural numbers and so its
/// floors). The PDF, the canvas, the ledger and what is saved do not call it, and nothing stored changes (a row's height
/// was never stored, `PaperGrowth`).
enum FixedRows {
    /// The handwriting depths a page of `kind` hands its layout engine:
    /// - month: the memo's (`.memo`) alone. The memo stays open to 6,000 lu and grows past 5,950 lu as before
    ///   (`PaperGrowth.tailHeight`, question 4's default); nothing moves below it, so it cannot split a character.
    /// - year: none (a year has no memo; its rows grow for their all-day events alone).
    /// - week, day: every depth as given (the free memo below 24:00 grows as before).
    static func inkBottoms(_ kind: PageKind, _ bottoms: [CellKey: CGFloat]) -> [CellKey: CGFloat] {
        switch kind {
        case .month:
            // MUTATION MF1: the month hands its engine every depth as given (was: bottoms.filter { $0.key == .memo })
            // MUTATION MF3: and the memo's depth is dropped too (was, after MF1: bottoms; alone: [:])
            return bottoms.filter { $0.key != .memo }
        case .year:
            // MUTATION MF2: the year hands its engine every depth as given (was: [:])
            return bottoms
        case .week, .day:
            return bottoms
        }
    }
}
