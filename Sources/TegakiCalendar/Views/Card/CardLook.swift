import Layout
import SwiftUI
import UIKit

/// 1.8 (docs/R1_8_CONTRACT.md §3.5 「見た目」, §3.13; int3): the colours and the grounds of what is written on a card. A card is
/// paper, in light and in dark mode, so its words, links and lines have the paper's own colours (`ReliefPalette`), never the
/// system's: the same dark ink on the same paper everywhere.
enum CardLook {
    static let ink1 = Color(uiColor: ReliefInk.ink1)
    static let ink2 = Color(uiColor: ReliefInk.ink2)
    static let accent = Color(uiColor: ReliefInk.accent)
    /// A holiday, 「今」 and 「いまここ」: the red that can be read on a chip too.
    static let red = Color(uiColor: PaperPalette.color(hex: ReliefPalette.redDeep))
    /// The face of what lies on the card (an event's row, a picture of handwriting, the margin, a table of contents).
    static let face = Color(uiColor: ReliefInk.slabFace)
    static let line = Color(uiColor: ReliefInk.line)
    static let rule = Color(uiColor: ReliefInk.rule)
    /// A chip's ground: the ink at this strength (more, and the holiday's red and a source's grey fall under 4.5 : 1).
    static let chip = Color(uiColor: ReliefInk.ink1).opacity(chipShare)
    static let chipShare = 0.04
    /// The ground of a quiet button: the system's tint thinned, so the blue words on it can be read.
    static let buttonTint = accent.opacity(0.4)
    /// The line around a face (pt), its corner, and the corner of a smaller one【仮】.
    static let edge: CGFloat = 0.5
    static let corner: CGFloat = 12
    static let smallCorner: CGFloat = 10

    /// An event's row: the share of its colour in the face, and the strength of its band. One that is over sinks into the card by its
    /// ground and its band alone; its words keep their ink (§3.13: 4.5 : 1)【仮】.
    static func rowShare(past: Bool) -> Double { past ? 0 : ReliefPalette.pastFaceShare }
    static func bandStrength(past: Bool) -> Double { past ? 0.45 : 1 }
}

extension View {
    /// The words and the controls below in the card's colours. A secondary word names `CardLook.ink2` itself: `.secondary` under a
    /// colour is that colour at half its strength, too faint on paper.
    func cardInk() -> some View {
        foregroundStyle(CardLook.ink1).tint(CardLook.accent)
    }

    /// The words of a link or a button: `cardInk` gives every word the ink, a button's too.
    func cardLink() -> some View { foregroundStyle(CardLook.accent) }

    /// A quiet button of the card (the system's bordered form in the card's colours).
    func cardButton() -> some View { buttonStyle(.bordered).tint(CardLook.buttonTint).cardLink() }

    /// A chip: its ground and a hairline (the ground alone is faint on the paper).
    func cardChip<S: InsettableShape>(_ shape: S, tint: Color = CardLook.chip) -> some View {
        background(shape.fill(tint).overlay(shape.strokeBorder(CardLook.line, lineWidth: CardLook.edge)))
    }

    /// A face on the card: `slabFace`, `tint` over it, a hairline around it.
    func cardFace(corner: CGFloat = CardLook.corner, tint: Color = .clear) -> some View {
        let shape = RoundedRectangle(cornerRadius: corner, style: .continuous)
        return background {
            shape.fill(CardLook.face)
                .overlay(shape.fill(tint))
                .overlay(shape.strokeBorder(CardLook.line, lineWidth: CardLook.edge))
        }
    }
}

/// A fact with its symbol: the symbols, wide or narrow, stand in one column, so the words begin at one line.
struct CardFactLabel: LabelStyle {
    @ScaledMetric(relativeTo: .subheadline) private var column: CGFloat = 22

    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            configuration.icon.frame(width: column)
            configuration.title
        }
    }
}

/// Views side by side; one under the other at the accessibility sizes of the text, where two columns leave no room for words.
struct CardPair<Content: View>: View {
    var alignment: VerticalAlignment = .center
    var spacing: CGFloat = 8
    @ViewBuilder var content: () -> Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: spacing))
            : AnyLayout(HStackLayout(alignment: alignment, spacing: spacing))
        layout { content() }
    }
}
