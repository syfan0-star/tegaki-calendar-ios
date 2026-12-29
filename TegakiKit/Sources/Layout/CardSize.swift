import Foundation
import CoreGraphics

/// 1.8 (docs/R1_8_CONTRACT.md §3.5, 0r-11; DESIGN_1_7_1_8 §8.2; role K): the size and the place of the open card in the
/// screen's area. iPad (600 pt wide or more): width min(720, area − 64), height min(86 % of the area, 940). iPhone and any
/// area narrower than 600 pt (Split View, Slide Over): width area − 20, height min(area − 24, 1000). A day or event with
/// little content gets a card of at least 470 pt (the content's height, up to the largest). Centred, on whole points. The
/// card measures again when the area turns or changes size and stays open.
public enum CardSize {
    /// Narrower than this the iPhone's form is used.
    public static let compactBelow: CGFloat = 600
    public static let regularMaxWidth: CGFloat = 720
    public static let regularSideMargin: CGFloat = 64
    public static let regularHeightShare: CGFloat = 0.86
    public static let regularMaxHeight: CGFloat = 940
    public static let compactSideMargin: CGFloat = 20
    public static let compactVerticalMargin: CGFloat = 24
    public static let compactMaxHeight: CGFloat = 1000
    /// The least height of a card with little content (when the area allows it).
    public static let lightContentHeight: CGFloat = 470

    /// Is an area this wide shown in the iPhone's form?
    public static func isCompact(width: CGFloat) -> Bool {
        width < compactBelow
    }

    /// The card's frame in an area of `size` (its own coordinates, origin top-left), the form chosen by the width.
    public static func frame(in size: CGSize, contentHeight: CGFloat? = nil) -> CGRect {
        frame(in: size, compact: isCompact(width: size.width), contentHeight: contentHeight)
    }

    /// The card's frame in an area of `size` in the form `compact` asks for. `contentHeight` (pt) is what the card's content
    /// needs; nil means as tall as allowed. Not finite or not positive sizes give `.zero`.
    public static func frame(in size: CGSize, compact: Bool, contentHeight: CGFloat?) -> CGRect {
        let w = size.width, h = size.height
        guard w.isFinite, h.isFinite, w > 0, h > 0 else { return .zero }
        var width: CGFloat
        var maxHeight: CGFloat
        if compact {
            width = w - compactSideMargin
            maxHeight = min(h - compactVerticalMargin, compactMaxHeight)
        } else {
            width = MUT("RF-18") ? w - 32 : min(regularMaxWidth, w - regularSideMargin)
            maxHeight = min(h * regularHeightShare, regularMaxHeight)
        }
        width = max(0, width).rounded(.down)
        maxHeight = max(0, maxHeight).rounded(.down)
        var height = maxHeight
        if let content = contentHeight, content.isFinite {
            height = min(maxHeight, max(lightContentHeight, content.rounded(.up)))
        }
        let x = ((w - width) / 2).rounded(.down)
        let y = ((h - height) / 2).rounded(.down)
        return CGRect(x: x, y: y, width: width, height: height)
    }
}
