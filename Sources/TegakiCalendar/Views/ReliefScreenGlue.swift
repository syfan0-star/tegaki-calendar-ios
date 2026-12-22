import Layout
import SwiftUI

// 1.8 integration glue (r18-w-int2; docs/R1_8_CONTRACT.md §3.3, §3.15, §5.2 rows 9, 12 and 15): the screen hands the header's
// and the band's new values on new lines after their calls (the calls' own lines stay as they are): the header's date frames
// for the swipe up (`StickyHeaderView.onDateFrames`, role P) and the bar's spoken activation and named action
// (`AllDayBandView.onBarSpokenOpen` / `onBarSpokenContent`, role P).

extension StickyHeaderView {
    /// The same header, telling its dates' frames (window pt) each time they change.
    func reliefDateFrames(_ report: @escaping ([DayKey: CGRect]) -> Void) -> StickyHeaderView {
        var copy = self
        copy.onDateFrames = report
        return copy
    }
}

extension AllDayBandView {
    /// The same band, with VoiceOver's activation of a bar (`open`) and its named action 「この予定の中身」 (`content`).
    func reliefSpoken(open: @escaping (String) -> Void, content: @escaping (String) -> Void) -> AllDayBandView {
        var copy = self
        copy.onBarSpokenOpen = open
        copy.onBarSpokenContent = content
        return copy
    }
}
