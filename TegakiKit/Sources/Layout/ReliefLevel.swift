import Foundation
import CoreGraphics

/// 1.8 (docs/R1_8_CONTRACT.md §3.12, 0r-17〜0r-19, 0r-49, 0r-58, 0r-59; DESIGN_1_7_1_8 §8.1; role K): how thick a slab is.
/// One formula for every page (`of(score:)`); the score of a day (month and year) and of an event (week and day) are
/// counted in two ways (`DayScore`, `EventScore`). Pure; the screen fills `ReliefStyle` with the levels.
public enum ReliefLevel: Int, Comparable, CaseIterable, Sendable {
    /// No slab (an empty day; never an event's).
    case flat = 0
    case one = 1
    case two = 2
    case three = 3

    /// The one formula: s ≤ 0 (or not a number) → flat, 0 < s < 1 → one, 1 ≤ s < 2.5 → two, 2.5 ≤ s → three.
    public static func of(score: Double) -> ReliefLevel {
        guard !score.isNaN, score > 0 else { return .flat }
        if score < (MUT("RF-12") ? 1.5 : 1) { return .one }
        if score < 2.5 { return .two }
        return .three
    }

    /// An event on the week and day pages is always a slab: max(one, `of(score:)`).
    public static func ofEvent(score: Double) -> ReliefLevel {
        max(.one, of(score: score))
    }

    public static func < (lhs: ReliefLevel, rhs: ReliefLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    // MARK: - Thickness (lu)

    /// The thickness of a slab on a page (lu): month 3 / 4.5 / 6 (0r-59, the numbers RP-3 drew with), year 2 / 3 / 4,
    /// week 3 / 4.5 / 6, day 4 / 6 / 8; 0 when flat.
    public static func thickness(_ level: ReliefLevel, on kind: PageKind) -> CGFloat {
        guard level != .flat else { return 0 }
        return thicknessTable(kind)[level.rawValue - 1]
    }

    /// The three thicknesses of `kind` (lu), one, two, three.
    public static func thicknessTable(_ kind: PageKind) -> [CGFloat] {
        switch kind {
        case .month: return MUT("RF-51") ? [2, 4, 5] : [3, 4.5, 6]
        case .year: return [2, 3, 4]
        case .week: return [3, 4.5, 6]
        case .day: return [4, 6, 8]
        }
    }
}

/// The score of a day on the month and year pages (§3.12): 0.5 per event + 1 per place with handwriting of the day + 0.5
/// per item whose `day` is the day. A place is one page (the year's cell, a month's cell, the week's column, the day
/// page, the band `wa-` / `da-`, the day card's margin `dc-`, each event card's margin `ec-`), counted once however many
/// lines it holds (`InkGather.inkDays`, the same rule as the cards gather by).
public struct DayScore: Equatable, Sendable {
    public var events: Int
    public var inkPlaces: Int
    public var items: Int

    public init(events: Int = 0, inkPlaces: Int = 0, items: Int = 0) {
        self.events = events
        self.inkPlaces = inkPlaces
        self.items = items
    }

    public static let perEvent = 0.5
    public static let perInkPlace = 1.0
    public static let perItem = 0.5

    public var score: Double {
        Self.perEvent * Double(max(0, events)) + Self.perInkPlace * Double(max(0, inkPlaces)) + Self.perItem * Double(max(0, items))
    }

    public var level: ReliefLevel { ReliefLevel.of(score: score) }
}

/// The score of an event on the week and day pages (§3.12): memo +1, a memo longer than 300 characters another +1, a place
/// with coordinates +1, a URL +0.5, the place's text +0.5, 0.5 per label or PDF near the box, 1 per photo near the box, +1
/// when handwriting lies near the box (`InkGather.nearStrokes`), +1 when the event card's margin holds handwriting. The
/// level is at least one (`ReliefLevel.ofEvent`). The items are added one by one, so a place with coordinates and its text
/// gives 1.5 (K's reading of the table, the same as the memo's two steps).
public struct EventScore: Equatable, Sendable {
    /// The memo's length in characters (grapheme clusters), 0 without a memo.
    public var memoLength: Int
    public var hasCoordinates: Bool
    public var hasURL: Bool
    public var hasLocationText: Bool
    public var nearLabelsAndPDFs: Int
    public var nearPhotos: Int
    public var nearInk: Bool
    public var cardInk: Bool

    public init(memoLength: Int = 0, hasCoordinates: Bool = false, hasURL: Bool = false, hasLocationText: Bool = false,
                nearLabelsAndPDFs: Int = 0, nearPhotos: Int = 0, nearInk: Bool = false, cardInk: Bool = false) {
        self.memoLength = memoLength
        self.hasCoordinates = hasCoordinates
        self.hasURL = hasURL
        self.hasLocationText = hasLocationText
        self.nearLabelsAndPDFs = nearLabelsAndPDFs
        self.nearPhotos = nearPhotos
        self.nearInk = nearInk
        self.cardInk = cardInk
    }

    /// A memo longer than this many characters counts once more.
    public static let longMemo = 300

    /// The memo's length as the score counts it: `Character`s of `memo` (nil and "" are 0).
    public static func memoLength(_ memo: String?) -> Int {
        memo?.count ?? 0
    }

    public var score: Double {
        var s = 0.0
        if memoLength > 0 { s += 1 }
        if memoLength > Self.longMemo { s += 1 }
        if hasCoordinates { s += 1 }
        if hasURL { s += 0.5 }
        if hasLocationText { s += 0.5 }
        s += 0.5 * Double(max(0, nearLabelsAndPDFs))
        s += 1 * Double(max(0, nearPhotos))
        if nearInk { s += 1 }
        if cardInk { s += 1 }
        return s
    }

    public var level: ReliefLevel { ReliefLevel.ofEvent(score: score) }
}

/// The thin form of the slabs (§3.12, L288 2, 0r-58): the side is only the band that shows below the face (the face is
/// not painted a second time underneath), corners are circles, and no edge line is drawn when one lu is smaller than one
/// pixel (the side band and the light line show the edge). The geometry only; the paper draws.
public enum ReliefThinForm {
    /// Is the edge line drawn at this scale (pixels per lu = zoom × the screen's scale)? From one pixel per lu up.
    public static func drawsEdge(pixelsPerLu: CGFloat) -> Bool {
        pixelsPerLu.isFinite && pixelsPerLu >= 1
    }

    /// The side band of a slab whose face is `face` and whose thickness is `thickness` (lu): the face's width, from the
    /// face's bottom edge `thickness` down. Empty when the thickness is 0 or not a number.
    public static func sideBand(face: CGRect, thickness: CGFloat) -> CGRect {
        guard thickness.isFinite, thickness > 0, !face.isNull, face.width > 0 else { return .zero }
        return CGRect(x: face.minX - (MUT("RF-48") ? 2 : 0), y: face.maxY, width: face.width + (MUT("RF-48") ? 4 : 0), height: thickness)
    }
}
