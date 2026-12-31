import SwiftUI
import UIKit
import Layout

/// 1.8 (docs/R1_8_CONTRACT.md §2, §3.13): what the heading and the all-day band look like with the relief on. In dark mode the
/// paper stays light and the desk around it is dark (R8-10), so the strips over the paper are the paper's colour only as far as the
/// paper goes. Nothing here is used with the relief off.
enum ReliefHeading {
    /// The ground of the month's weekday row: a shade under the paper; in dark mode the desk (the row is not on the paper there).
    static let rowGround = pair(ReliefPalette.rowGround, ReliefPalette.deskDark)
    /// The words of that row: a weekday, Saturday, Sunday, and the month's label over the joined months.
    static let weekday = pair(ReliefPalette.ink1, ReliefPalette.deskInk1)
    static let saturday = pair(ReliefPalette.blue, ReliefPalette.deskBlue)
    static let sunday = pair(ReliefPalette.redDeep, ReliefPalette.deskRed)
    static let label = pair(ReliefPalette.ink2, ReliefPalette.deskInk2)

    /// Below this width (pt) a date's slab is small: thin, tight corners and a faint shadow (an iPhone's week has 55 pt columns; the
    /// large slab looks like a key of a keyboard there).
    static let smallSlab: CGFloat = 60
    /// Below it a date has no slab: two digits of the smallest size (`StickyHeaderView.leastNumberPoints`) would touch its edges (one
    /// week's page on an iPhone in landscape).
    static let leastSlab: CGFloat = 19

    private static func pair(_ light: String, _ dark: String) -> UIColor {
        UIColor { PaperPalette.color(hex: $0.userInterfaceStyle == .dark ? dark : light) }
    }

    /// The part of a strip as wide as the window that lies over the paper (pt from the strip's left edge), or nil when the paper is
    /// not on the screen. `safe`: the strip's room beside the safe area, which the paper's colour fills only where the paper reaches
    /// that edge, and never under a clock at the side (`clockAtTheSide`).
    static func paperPart(paperWidth: CGFloat, viewport: PaperViewport, safe: EdgeInsets = EdgeInsets()) -> (x: CGFloat, width: CGFloat)? {
        let safe = clockAtTheSide(safe) ? EdgeInsets() : safe
        let left = viewport.x(ofPaper: 0), right = viewport.x(ofPaper: paperWidth)
        guard left.isFinite, right.isFinite, right > 0, left < viewport.width else { return nil }
        let from = left <= 0 ? -safe.leading : left
        let to = right >= viewport.width ? viewport.width + safe.trailing : right
        return (from, to - from)
    }

    /// 1.9: a margin of the safe area at one side alone: the closed iPhone Duo's column of the clock and the battery (an iPhone in landscape
    /// has the same margin at both sides, an iPad none). The system lays a pale, blurred box behind that clock: a strip that ran on under it
    /// showed the box's edges, so there every strip ends with the paper. A margin begins at half a point: SwiftUI's carry the rest of their
    /// sums (6e-14 pt at the other side of a 3x screen), and the notice ran on under a clock at the left.
    static func clockAtTheSide(_ safe: EdgeInsets) -> Bool {
        (safe.leading > 0.5) != (safe.trailing > 0.5)
    }
}

/// 1.9: the ground of a strip as wide as the screen's content: `background(color)`, which fills the safe area's margins too, but not the
/// clock's column (`ReliefHeading.clockAtTheSide`).
struct StripGround: View {
    var color: Color

    var body: some View {
        GeometryReader { geometry in
            color.ignoresSafeArea(edges: ReliefHeading.clockAtTheSide(geometry.safeAreaInsets) ? .vertical : .all)
        }
    }
}

/// A strip along the top of the paper: `color` over the paper, `beside` (the desk, or nothing) left and right of it. The first frame
/// has no viewport yet: all `color`.
struct ReliefStrip: View {
    var color: UIColor
    var beside: UIColor = ReliefLift.desk
    /// The paper's whole width (lu): one page's, or the joined window's.
    var paperWidth: CGFloat
    var viewport: PaperViewport

    var body: some View {
        if viewport.width > 0 {
            GeometryReader { geometry in
                if let part = ReliefHeading.paperPart(paperWidth: paperWidth, viewport: viewport, safe: geometry.safeAreaInsets) {
                    Color(uiColor: color)
                        .frame(width: part.width, height: geometry.size.height)
                        .offset(x: part.x)
                }
            }
            // The desk ends at the safe area, as the canvas's under it does.
            .background(Color(uiColor: beside), ignoresSafeAreaEdges: [])
        } else {
            Color(uiColor: color)
        }
    }
}

extension View {
    /// The ground of the heading's row or of the all-day band: `paper` alone with the relief off, else `ReliefStrip`.
    @ViewBuilder
    func paperGround(_ paper: Color, relief: ReliefStyle?, paperWidth: CGFloat, viewport: PaperViewport) -> some View {
        if relief == nil {
            background { StripGround(color: paper) }
        } else {
            background { ReliefStrip(color: ReliefInk.paper, paperWidth: paperWidth, viewport: viewport) }
        }
    }
}

/// The relief is on: the joined months' and years' labels, which stand on the row's colour, read it.
private struct ReliefHeadingKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var reliefHeading: Bool {
        get { self[ReliefHeadingKey.self] }
        set { self[ReliefHeadingKey.self] = newValue }
    }
}
