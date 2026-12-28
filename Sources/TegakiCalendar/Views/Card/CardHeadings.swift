import Layout
import SwiftUI
import UIKit

/// 1.8 (docs/R1_8_CONTRACT.md §3.7 「読んでいる節（見出しが隠れた時だけ上に残る）」, §18.3; int3): the title of the section being
/// read, in the host's frame.
///
/// Alone (`CardChromeForm.own`) the event card pins its section headers itself. In the frame the UIKit `CardScrollView` scrolls,
/// so the card only tells where its headings are (`CardHeadingKey`, in its own points) and the frame writes the one being read
/// under its head, over the paper that scrolls (`CardHeadingStrip`): nothing of the content moves for it. The strip's words lie
/// exactly where the heading's own lie when it goes under the head, and the next heading pushes them away, so the title seems to
/// stay behind. The memo's own headings count too (a long memo is read by them), and its table of contents goes to them.
struct CardHeading: Equatable {
    var id: String
    var title: String
    /// The top of its words, from the content's top (pt).
    var top: CGFloat
    /// It stays at the top while its section is read (the event card's; the day card's memos only answer their table of contents).
    var stays: Bool
}

/// Which heading the frame shows, and how far the next one has pushed it (pure).
enum CardHeadings {
    /// The strip's words begin this far under the head (pt).
    static let above: CGFloat = 4
    /// The paper under the strip's words, and its soft edge below (pt).
    static let below: CGFloat = 6
    static let edge: CGFloat = 8

    /// The strip's height with words `line` high (pt), without its soft edge.
    static func height(line: CGFloat) -> CGFloat { above + line + below }

    /// The heading being read when `offset` of the content lies under the head: the last one whose own words went under it. nil
    /// while the first one still shows. `push` (0 or less) moves the strip up when the next heading comes to its place.
    static func shown(_ headings: [CardHeading], offset: CGFloat, line: CGFloat) -> (heading: CardHeading, push: CGFloat)? {
        let staying = headings.filter(\.stays).sorted { $0.top < $1.top }
        guard let i = staying.lastIndex(where: { $0.top < offset + above }) else { return nil }
        guard i + 1 < staying.count else { return (staying[i], 0) }
        return (staying[i], min(0, staying[i + 1].top - offset - height(line: line) - edge))
    }

    /// The offset that puts `heading`'s own words where the strip's lie (a table of contents goes there).
    static func offset(of heading: CardHeading) -> CGFloat { heading.top - above }
}

struct CardHeadingKey: PreferenceKey {
    static let defaultValue: [CardHeading] = []
    static func reduce(value: inout [CardHeading], nextValue: () -> [CardHeading]) {
        value += nextValue()
    }
}

/// The frame a card's face lies in, for its content: where a heading is to be shown. nil: the card is alone.
@MainActor
final class CardFaceLink {
    /// The face it was made for (a face put away tells nothing any more).
    weak var face: UIViewController?
    var tell: ([CardHeading], UIViewController?) -> Void = { _, _ in }
    /// Brings the heading `id` under the head.
    var show: (String) -> Void = { _ in }

    /// The face's coordinate space: its own points, from its top.
    static let space = "card-face"
}

private struct CardFaceLinkKey: EnvironmentKey {
    static let defaultValue: CardFaceLink? = nil
}

private struct CardHeadingsStayKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var cardFace: CardFaceLink? {
        get { self[CardFaceLinkKey.self] }
        set { self[CardFaceLinkKey.self] = newValue }
    }

    /// The headings below stay at the frame's top while they are read (the event card in the frame).
    var cardHeadingsStay: Bool {
        get { self[CardHeadingsStayKey.self] }
        set { self[CardHeadingsStayKey.self] = newValue }
    }
}

/// A face as the frame holds it: its content, its link and its headings told.
struct CardFaceRoot: View {
    let link: CardFaceLink
    let content: AnyView

    var body: some View {
        content
            .coordinateSpace(name: CardFaceLink.space)
            .environment(\.cardFace, link)
            .onPreferenceChange(CardHeadingKey.self) { headings in
                MainActor.assumeIsolated { link.tell(headings, link.face) }
            }
    }
}

/// Tells the frame where a heading's words are; nothing while the card is alone.
private struct CardHeadingMark: ViewModifier {
    let id: String
    let title: String
    let down: CGFloat
    @Environment(\.cardFace) private var face
    @Environment(\.cardHeadingsStay) private var stays

    func body(content: Content) -> some View {
        content.background {
            if face != nil {
                GeometryReader { proxy in
                    Color.clear.preference(key: CardHeadingKey.self, value: [
                        CardHeading(id: id, title: title, top: proxy.frame(in: .named(CardFaceLink.space)).minY + down, stays: stays),
                    ])
                }
            }
        }
    }
}

extension View {
    /// This view is (or begins with) the heading `title`, its words `down` pt under the view's top.
    func cardHeading(_ id: String, title: String, down: CGFloat = 0) -> some View {
        modifier(CardHeadingMark(id: id, title: title, down: down))
    }
}

/// The head's paper over what scrolls under it, and the title of the section being read under it. It takes no touch (the frame's
/// `hitTest` keeps a touch on it from what it hides) and VoiceOver does not read it (the heading itself is read in the content).
@MainActor
final class CardHeadingStrip: UIView {
    private let sheet = UIView()
    private let paper = UIView()
    private let paperEdge = CardPaperEdge()
    private let headEdge = CardPaperEdge()
    private let label = UILabel()
    private(set) var heading: CardHeading?

    /// The read bar lies left of this (`CardReadBar`: 8 + 2 pt): the paper leaves it in sight.
    static let left: CGFloat = 12
    /// The content's own margin: the words lie over the heading's.
    static let textLeft: CGFloat = 20

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        accessibilityElementsHidden = true
        clipsToBounds = true
        paper.backgroundColor = PaperPalette.color(hex: ReliefPalette.paper)
        label.font = .preferredFont(forTextStyle: .headline)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = ReliefInk.ink1
        label.lineBreakMode = .byTruncatingTail
        // One line: a title too long for it at the accessibility sizes is set smaller before it is cut.
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.6
        addSubview(sheet)
        addSubview(headEdge)
        for view in [paper, paperEdge, label] { sheet.addSubview(view) }
        sheet.isHidden = true
    }

    required init?(coder: NSCoder) {
        nil
    }

    private var line: CGFloat { label.font.lineHeight }

    /// How far the strip hides the content under the head now (pt; 0 without a title).
    var hides: CGFloat { sheet.isHidden ? 0 : max(0, sheet.frame.minY + CardHeadings.height(line: line)) }

    /// The title and its push at `offset`, in a card `width` wide whose head ends at `y`.
    func update(_ headings: [CardHeading], offset: CGFloat, width: CGFloat, y: CGFloat) {
        let line = self.line, height = CardHeadings.height(line: line)
        let shown = CardHeadings.shown(headings, offset: offset, line: line)
        heading = shown?.heading
        UIView.performWithoutAnimation {
            frame = CGRect(x: 0, y: y, width: width, height: height + CardHeadings.edge)
            let wide = max(0, width - Self.left)
            headEdge.frame = CGRect(x: Self.left, y: 0, width: wide, height: CardHeadings.edge)
            sheet.isHidden = shown == nil
            // A title pushed under the head goes softly too; one at rest keeps its words whole.
            headEdge.alpha = shown.map { min(1, -$0.push / CardHeadings.above) } ?? 1
            guard let shown else { return }
            sheet.frame = CGRect(x: 0, y: shown.push, width: width, height: height + CardHeadings.edge)
            paper.frame = CGRect(x: Self.left, y: 0, width: wide, height: height)
            paperEdge.frame = CGRect(x: Self.left, y: height, width: wide, height: CardHeadings.edge)
            label.frame = CGRect(x: Self.textLeft, y: CardHeadings.above, width: max(0, width - Self.textLeft * 2), height: line)
            if label.text != shown.heading.title { label.text = shown.heading.title }
        }
    }
}

/// The paper's soft lower edge: from the paper to nothing.
private final class CardPaperEdge: UIView {
    override class var layerClass: AnyClass { CAGradientLayer.self }

    override init(frame: CGRect) {
        super.init(frame: frame)
        let paper = PaperPalette.color(hex: ReliefPalette.paper)
        (layer as? CAGradientLayer)?.colors = [paper.cgColor, paper.withAlphaComponent(0).cgColor]
    }

    required init?(coder: NSCoder) {
        nil
    }
}
