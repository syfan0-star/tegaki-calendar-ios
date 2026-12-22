import Foundation
import Layout

/// 1.8 (docs/R1_8_CONTRACT.md §2.1, §3.12, §3.14, 0r-50): what the paper draws in relief, keyed by day and by event so that the
/// joined window's pages each read their own part of one value (`PaperView.relief`; the paper's content type is not touched).
/// nil (the default everywhere) is today's flat paper. Only the canvas sets it on its paper (`InkCanvasView.paperRelief`, R8-2);
/// the PDF's own paper keeps nil.
///
/// The smallest form role Z needs for the canvas's declarations (R8-1, R8-2): the fields whose types exist so far. Role P (the
/// paper's slabs) completes it with the events' relief and the year's summaries of §2.1.
struct ReliefStyle: Equatable {
    /// The system's Increase Contrast and Reduce Transparency (§3.15).
    var increasedContrast = false
    var reduceTransparency = false
    /// The week and the day only (the now line, past events, the event in progress); nil on the month and the year, so no
    /// redraw comes every minute there.
    var now: Date?
    /// The month's and the year's day slabs (from each day's score, §3.12).
    var dayLevels: [DayKey: ReliefLevel] = [:]
}
