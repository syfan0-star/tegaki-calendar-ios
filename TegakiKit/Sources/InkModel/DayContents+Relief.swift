import Foundation
import CoreGraphics

/// 1.8 (docs/R1_8_CONTRACT.md §1.5 row 6, §3.9, §3.12, 0r-68; role K): the four new pages in `DayContents.inkPageIds`, by
/// the same rule as the cards and the slabs (`InkGather`): the week band `wa-` by its column cells `band:YYYY-MM-DD`, the day
/// band `da-` and the day card's margin `dc-` by any line, an event's margin `ec-` by its cells `note:YYYY-MM-DD`. The four
/// pages of 1.0〜1.7 (`d-`, `w-`, `m1-`, `y-`) keep their answers: this gives nil for them and `holdsInk` goes on as before.
extension DayContents {
    /// Does `page`, one of the four 1.8 forms, hold a live line of `day`? nil for any other page id.
    static func holdsReliefInk(of day: DayKey, page: InkPage) -> Bool? {
        guard CardPageKey.kind(of: page.pageId) != nil else { return nil }
        return page.liveStrokes.contains { stroke in
            let s = InkGather.Stroke(id: stroke.id, cell: stroke.cell, bounds: nil)
            return InkGather.day(of: s, pageId: page.pageId) == day
        }
    }
}
