import Foundation
import CoreGraphics

/// 1.8 (docs/R1_8_CONTRACT.md §3.11, K-4, K-11, 0r-28〜0r-32; DESIGN_1_7_1_8 §9.2; M7_PLAN 1-A and P-7; role K): the
/// writable all-day band of the week and day pages — its page, its cells and their origins, and the height of the
/// writable row below the bars. The bars keep their lanes (`AllDayBandMetrics`, unchanged); the writable row is added
/// under them, and the band as a whole keeps today's cap (`AllDayBandMetrics.heightCap`, read here, never changed).
///
/// - Week: page `wa-<first day>`, one cell `band:YYYY-MM-DD` per column; a cell's origin is its column's left edge (paper x,
///   lu) and the band's top; its width is the week's column (190.857… lu).
/// - Day: page `da-YYYY-MM-DD`, one cell `band`; origin the band column's left edge (72 lu) and the band's top; it reaches
///   to the paper's right edge (928 lu wide).
/// - The lines are in lu from the band's top (K-4): when the band's height in points changes, the lines do not move.
public enum BandInkLayout {
    /// The least height of the writable row below the bars (pt), also on a day without events (today's band is 0 high
    /// then; P-7).
    public static let minWritablePoints: CGFloat = 48
    /// The row grows this much at a time when the handwriting reaches its bottom (pt).
    public static let growStepPoints: CGFloat = 24
    /// It grows at most this much over `minWritablePoints` (pt).
    public static let maxGrowPoints: CGFloat = 144
    /// The row grows when the handwriting's bottom comes closer than this to the row's bottom (pt). K's number (§3.11
    /// says only "to the bottom"); half a step.
    public static let growMarginPoints: CGFloat = 12

    /// The largest writable row (pt): 48 + 144.
    public static var maxWritablePoints: CGFloat { minWritablePoints + maxGrowPoints }

    /// The band's page id: `wa-<first day>` for a week band (its first day: `band.days[0]`), `da-YYYY-MM-DD` for a day
    /// band; nil for a band without days.
    public static func pageId(of band: AllDayBandLayout) -> String? {
        guard let first = band.days.first else { return nil }
        return band.kind == .day ? CardPageKey.bandDay(first) : CardPageKey.bandWeek(firstDay: first)
    }

    /// One writable cell of a band: its key, its origin (paper x of the column's left edge; y 0 is the band's top) and its
    /// width (lu).
    public struct Cell: Equatable, Sendable {
        public var key: CellKey
        public var day: DayKey
        public var origin: CGPoint
        public var width: CGFloat

        public init(key: CellKey, day: DayKey, origin: CGPoint, width: CGFloat) {
            self.key = key
            self.day = day
            self.origin = origin
            self.width = width
        }
    }

    /// The writable cells of `band`, in column order: a week's 7 `band:YYYY-MM-DD`, a day's one `band`.
    public static func cells(of band: AllDayBandLayout) -> [Cell] {
        let n = min(band.days.count, band.columnMinX.count)
        return (0..<n).map { i in
            let minX = band.columnMinX[i]
            let width = i + 1 < n ? band.columnMinX[i + 1] - minX : band.paperWidth - minX
            let key = band.kind == .day ? CardPageKey.bandDayCell : CardPageKey.bandCell(band.days[i])
            return Cell(key: key, day: band.days[i], origin: CGPoint(x: minX, y: 0), width: width)
        }
    }

    /// The cell a line whose bounding box's centre is at paper x `x` is written into: the nearest column (the 「終日」
    /// label at the left counts as the first column, right of the paper as the last), so a line is never lost; nil for a
    /// band without cells or an x that is not a number.
    public static func inkCell(forCenterX x: CGFloat, band: AllDayBandLayout) -> Cell? {
        let all = cells(of: band)
        guard x.isFinite, !all.isEmpty else { return nil }
        let index = all.lastIndex { $0.origin.x <= x + 1e-9 } ?? 0
        return all[index]
    }

    /// The origin (paper x, band top) of a cell of `band`; nil when the band has no such cell.
    public static func origin(of key: CellKey, band: AllDayBandLayout) -> CGPoint? {
        cells(of: band).first { $0.key == key }?.origin
    }

    /// The writable row's height (pt) for handwriting whose bottom is `inkBottom` points below the row's top (nil: no
    /// handwriting): 48, then 24 more each time the bottom comes within `growMarginPoints` of the row's bottom, at most
    /// 48 + 144.
    public static func writableHeight(inkBottom: CGFloat?) -> CGFloat {
        guard let bottom = inkBottom, bottom.isFinite, bottom > 0 else { return minWritablePoints }
        let need = bottom + growMarginPoints - minWritablePoints
        guard need > 0 else { return minWritablePoints }
        let steps = (need / growStepPoints).rounded(.up)
        return min(maxWritablePoints, minWritablePoints + steps * growStepPoints)
    }

    /// The band's heights (pt): the bars' lanes as today (`AllDayBandMetrics.metrics`), the writable row below them, the
    /// whole capped at today's 35 % of the page's height (`AllDayBandMetrics.heightCap`; beyond it the band scrolls inside).
    public struct Metrics: Equatable, Sendable {
        /// Today's lanes (0 high without events).
        public var bars: AllDayBandMetrics.Metrics
        /// The writable row.
        public var writable: CGFloat
        /// bars.contentHeight + writable.
        public var contentHeight: CGFloat
        /// min(contentHeight, floor(heightCap × pageHeight)).
        public var visibleHeight: CGFloat
        public var scrollsInside: Bool

        public init(bars: AllDayBandMetrics.Metrics, writable: CGFloat, contentHeight: CGFloat, visibleHeight: CGFloat, scrollsInside: Bool) {
            self.bars = bars
            self.writable = writable
            self.contentHeight = contentHeight
            self.visibleHeight = visibleHeight
            self.scrollsInside = scrollsInside
        }

        /// The writable row's top (pt from the band's top): below the bars.
        public var writableTop: CGFloat { bars.contentHeight }
    }

    /// The band's heights for `laneCount` bars at `zoom` in a page `pageHeight` high, with handwriting whose lowest point is
    /// `inkBottomLu` lu below the band's top (nil: none). The lines are lu × zoom points below the band's top.
    public static func metrics(kind: PageKind, laneCount: Int, zoom: CGFloat, pageHeight: CGFloat, inkBottomLu: CGFloat?) -> Metrics {
        let bars = AllDayBandMetrics.metrics(kind: kind, laneCount: laneCount, zoom: zoom, pageHeight: pageHeight)
        let z = zoom.isFinite && zoom > 0 ? zoom : 1
        let h = pageHeight.isFinite && pageHeight > 0 ? pageHeight : 0
        let inkBottom = inkBottomLu.flatMap { $0.isFinite ? $0 * z - bars.contentHeight : nil }
        let writable = MUT("RF-19") && laneCount == 0 && inkBottomLu == nil ? 0 : writableHeight(inkBottom: inkBottom)
        let content = bars.contentHeight + writable
        let visible = min(content, floor(AllDayBandMetrics.heightCap * h))
        return Metrics(bars: bars, writable: writable, contentHeight: content, visibleHeight: visible, scrollsInside: content > visible)
    }
}
