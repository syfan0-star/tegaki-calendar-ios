import Layout
import SwiftUI
import TipKit

// 1.8 (docs/R1_8_CONTRACT.md §2 (the F rows), §3.16 11, 0r-38, R19, RF-25; role F): the one-time tip (TipKit). With 「指でも書く」
// off it says that a press opens and a pull up turns the slab over; with it on, that a press opens. Never in the screenshot
// procedure and the UI tests (`Tips.hideAllTipsForTesting()` at the screenshot procedure's entrance, role S; `mayShow` here).
// The words are the localized catalog's (role X adds the keys and their ten languages at D2): until then `words` answers nil and
// no tip is shown.

/// The tip's words for 「指でも書く」 (nil: no words yet, no tip).
enum ReliefTipWords {
    static var words: (_ fingerWrites: Bool) -> String? = { _ in nil }
}

@available(iOS 17.0, *)
struct ReliefTip: Tip {
    /// 「指でも書く」 when the tip was made (the words differ).
    var fingerWrites: Bool

    var title: Text {
        Text(verbatim: ReliefTipWords.words(fingerWrites) ?? "")
    }

    var options: [any TipOption] {
        [Tips.MaxDisplayCount(1)]
    }

    /// The tip may be shown: not in screenshot mode, not under the UI tests, and only when its words exist.
    static func mayShow(screenshot: Bool, uiTesting: Bool, fingerWrites: Bool) -> Bool {
        !screenshot && !uiTesting && ReliefTipWords.words(fingerWrites) != nil
    }

    /// The slab's little tilt while the tip shows (§3.16 11: 10° and back; `MotionPlan`'s one number).
    static var tiltDegrees: CGFloat { MotionPlan.full.tipTiltDegrees }
}
