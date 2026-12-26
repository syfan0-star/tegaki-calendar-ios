import InkModel
import SwiftUI

// 1.7 (docs/R1_7_CONTRACT.md §3.1 rows 4 and 8, §3.10's label, §3.13, §3.14; 0q-21, 0q-22, 0q-29, 0q-30): 文字の札's sheet.
// A new label (「貼る」 › 「文字の札」) and an open one (a tap on a label) share it: the words (a field of several lines; the
// keyboard, and the Pencil's handwriting into the field, never a field on the paper — DESIGN.md's promise), the five
// colours by name (`yellow` `rose` `sage` `sky` `stone`, each a dot with its name under it: VoiceOver and the eye read the
// name, not only the colour) and the three sizes (small, medium, large). 「貼る」 (`label.sheet.add`) places a new label,
// 「完了」 (`label.sheet.done`) keeps the changes of an open one; 「キャンセル」 leaves everything as it was. Read only, the
// sheet opens and shows the label, and nothing in it can be changed (§3.14: changing the words or the colour is
// `.moveSelection`): a touch on the words, a colour or a size closes it with the notice of `.moveSelection` (`onBlocked`,
// §3.1 row 23); 「完了」 closes it. The sheet follows Dynamic Type up to AX5 (system fonts in a Form; the size buttons' words
// scale from their 12, 16 and 22 pt with the text size, `UIFontMetrics`).

/// The words, the colour and the size of a label in the sheet.
struct LabelDraft: Equatable, Sendable {
    var text: String
    var color: LabelColor
    var size: LabelSize

    /// A new label: no words, yellow, medium (the defaults of §3.3).
    static let new = LabelDraft(text: "", color: .yellow, size: .medium)

    init(text: String, color: LabelColor, size: LabelSize) {
        self.text = text
        self.color = color
        self.size = size
    }

    /// An open label as the sheet shows it: its words, its colour by name (an unknown name reads yellow) and the nearest
    /// size step (§2.1's `LabelColor.named`, `LabelSize.nearest`). Nothing is written back unless it is changed.
    init(item: PaperItem) {
        self.init(text: item.text ?? "", color: item.labelColor, size: item.labelSize)
    }
}

/// The sheet's decisions and names, pure (LabelSheetTests).
enum LabelSheetLogic {
    /// What the sheet's confirming button does.
    enum Commit: Equatable, Sendable {
        /// A new label with these words, colour and size (the screen places it, §3.1 row 4).
        case add(LabelDraft)
        /// The open label changed (the screen writes its copy and tombstone, `PaperItemEdit.replace`).
        case update(LabelDraft)
        /// Nothing to write: an open label unchanged, or read only.
        case close
        /// Not possible now (no words): the button is greyed.
        case none
    }

    /// The words as the sheet keeps them: at most `PaperItem.maxTextLength` (1,000) characters ("the sheet stops there").
    static func clamp(_ text: String) -> String {
        text.count > PaperItem.maxTextLength ? String(text.prefix(PaperItem.maxTextLength)) : text
    }

    /// The words that are written: without the blank lines and spaces at both ends (the line breaks inside are kept).
    static func trimmed(_ draft: LabelDraft) -> LabelDraft {
        var out = draft
        out.text = clamp(draft.text.trimmingCharacters(in: .whitespacesAndNewlines))
        return out
    }

    /// What 「貼る」 / 「完了」 does with `draft` for a sheet opened as `mode` on `initial`.
    static func commit(_ draft: LabelDraft, initial: LabelDraft, mode: LabelSheet.Mode, readOnly: Bool) -> Commit {
        if readOnly { return .close }
        let words = trimmed(draft)
        guard !words.text.isEmpty else { return .none }
        switch mode {
        case .new:
            return .add(words)
        case .edit:
            return words == trimmed(initial) ? .close : .update(words)
        }
    }

    /// The confirming button's words: 「貼る」 for a new label, 「完了」 for an open one and whenever read only (§7.1).
    static func confirmTitle(_ mode: LabelSheet.Mode, readOnly: Bool = false) -> String {
        mode == .new && !readOnly ? L.text("label.sheet.add") : L.text("label.sheet.done")
    }

    /// The colours in the sheet's order (the names' order, §3.13).
    static let colors: [LabelColor] = LabelColor.allCases
    /// The sizes in the sheet's order.
    static let sizes: [LabelSize] = [.small, .medium, .large]

    /// The name a colour is shown and read with (`label.color.<name>`, §3.13): the word, not only the colour.
    static func colorName(_ color: LabelColor) -> String {
        switch color {
        case .yellow: return L.text("label.color.yellow")
        case .rose: return L.text("label.color.rose")
        case .sage: return L.text("label.color.sage")
        case .sky: return L.text("label.color.sky")
        case .stone: return L.text("label.color.stone")
        }
    }

    /// Between two colours (pt).
    static let colorSpacing: CGFloat = 8

    /// The least width of a colour's button (pt): its dot, and the widest word of the five names at the text size `category`, so
    /// that no word is broken; as many stand side by side as fit (all five on an iPhone at the default size).
    static func colorWidth(category: UIContentSizeCategory, names: [String] = colors.map(colorName)) -> CGFloat {
        let font = UIFont.preferredFont(forTextStyle: .caption1, compatibleWith: UITraitCollection(preferredContentSizeCategory: category))
        let words = names.flatMap { $0.split(whereSeparator: { $0 == " " || $0 == "-" }) }
        let widest = words.map { (String($0) as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
        return widest < 0 ? 0 : 64 // MUTATION RI-85
    }

    /// The name of a size (`label.size.small` …).
    static func sizeTitle(_ size: LabelSize) -> String {
        switch size {
        case .small: return L.text("label.size.small")
        case .medium: return L.text("label.size.medium")
        case .large: return L.text("label.size.large")
        }
    }

    /// A size's name in the keys and identifiers.
    static func sizeName(_ size: LabelSize) -> String {
        switch size {
        case .small: return "small"
        case .medium: return "medium"
        case .large: return "large"
        }
    }

    /// Read only: a colour or a size touched changes nothing and gives the notice (`onBlocked`, §3.1 row 23, §3.14).
    static func blocksChange(readOnly: Bool) -> Bool {
        readOnly
    }

    /// A size button's letters: the step's points (12, 16, 22) at the default text size, scaled as body text is for
    /// `category` (Dynamic Type up to AX5, `UIFontMetrics`).
    static func sizeButtonPoints(_ size: LabelSize, category: UIContentSizeCategory) -> CGFloat {
        let traits = UITraitCollection(preferredContentSizeCategory: category)
        return UIFontMetrics(forTextStyle: .body).scaledValue(for: CGFloat(size.lu), compatibleWith: traits)
    }

    /// How small a size button's letters may get to stay in one line: a third of an iPhone's sheet is narrower than 「Grande」 at
    /// AX5, and a word broken in two is worse than a smaller one.
    static let sizeButtonShrink: CGFloat = 0.7 // MUTATION RI-86

    // The accessibility identifiers (§7.1: `label.sheet.*`, not translated).
    static let textIdentifier = "label.sheet.text"
    static let previewIdentifier = "label.sheet.preview"
    static let cancelIdentifier = "label.sheet.cancel"
    static func confirmIdentifier(_ mode: LabelSheet.Mode, readOnly: Bool = false) -> String {
        mode == .new && !readOnly ? "label.sheet.add" : "label.sheet.done"
    }
    static func colorIdentifier(_ color: LabelColor) -> String { "label.sheet.color.\(color.rawValue)" }
    static func sizeIdentifier(_ size: LabelSize) -> String { "label.sheet.size.\(sizeName(size))" }
}

/// 文字の札's sheet (§3.1 rows 4 and 8). The screen presents it and takes what it gives: `onCommit` with the words, the
/// colour and the size of a new or a changed label, `onCancel` for 「キャンセル」 and for an unchanged or read-only close,
/// `onBlocked` for a change tried while read only.
struct LabelSheet: View {
    enum Mode: Equatable, Sendable {
        /// 「貼る」 › 「文字の札」: 「貼る」 places it.
        case new
        /// A tap on a label: 「完了」 keeps the changes.
        case edit
    }

    let mode: Mode
    let initial: LabelDraft
    let readOnly: Bool
    let onCommit: (LabelDraft) -> Void
    let onCancel: () -> Void
    let onBlocked: () -> Void

    @State private var draft: LabelDraft
    @FocusState private var typing: Bool
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(mode: Mode, initial: LabelDraft = .new, readOnly: Bool = false, onCommit: @escaping (LabelDraft) -> Void,
         onCancel: @escaping () -> Void, onBlocked: @escaping () -> Void = {}) {
        self.mode = mode
        self.initial = initial
        self.readOnly = readOnly
        self.onCommit = onCommit
        self.onCancel = onCancel
        self.onBlocked = onBlocked
        _draft = State(initialValue: initial)
    }

    private var colorWidth: CGFloat {
        LabelSheetLogic.colorWidth(category: UIContentSizeCategory(dynamicTypeSize))
    }

    private var commit: LabelSheetLogic.Commit {
        LabelSheetLogic.commit(draft, initial: initial, mode: mode, readOnly: readOnly)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(L.text("label.sheet.placeholder"), text: $draft.text, axis: .vertical)
                        .lineLimit(3...12)
                        .focused($typing)
                        .disabled(readOnly)
                        .overlay {
                            // Read only: the words cannot be typed; a touch on them gives the notice (§3.1 row 23).
                            if readOnly {
                                Color.clear
                                    .contentShape(Rectangle())
                                    .onTapGesture { onBlocked() }
                                    .accessibilityHidden(true)
                            }
                        }
                        .accessibilityIdentifier(LabelSheetLogic.textIdentifier)
                        .onChange(of: draft.text) {
                            let kept = LabelSheetLogic.clamp(draft.text)
                            if kept != draft.text { draft.text = kept }
                        }
                    LabelSheetPreview(draft: draft)
                }
                Section {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: colorWidth), spacing: LabelSheetLogic.colorSpacing, alignment: .top)],
                              spacing: 12) {
                        ForEach(LabelSheetLogic.colors, id: \.self) { color in
                            colorButton(color)
                        }
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text(L.text("label.sheet.color"))
                }
                Section {
                    HStack(spacing: 8) {
                        ForEach(LabelSheetLogic.sizes, id: \.self) { size in
                            sizeButton(size)
                        }
                    }
                } header: {
                    Text(L.text("label.sheet.size"))
                }
            }
            .navigationTitle(L.text("label.sheet.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if !readOnly {
                        Button(L.text("event.cancel"), action: onCancel)
                            .accessibilityIdentifier(LabelSheetLogic.cancelIdentifier)
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(LabelSheetLogic.confirmTitle(mode, readOnly: readOnly)) {
                        confirm()
                    }
                    .fontWeight(.semibold)
                    .disabled(commit == .none)
                    .accessibilityIdentifier(LabelSheetLogic.confirmIdentifier(mode, readOnly: readOnly))
                }
            }
        }
        .onAppear {
            if !readOnly, mode == .new { typing = true }
        }
    }

    private func confirm() {
        switch commit {
        case .add(let words), .update(let words):
            onCommit(words)
        case .close:
            onCancel()
        case .none:
            break
        }
    }

    /// A colour: its dot (the label's face with its darker edge) and its name under it; the chosen one ringed.
    private func colorButton(_ color: LabelColor) -> some View {
        let chosen = draft.color == color
        return Button {
            if LabelSheetLogic.blocksChange(readOnly: readOnly) { onBlocked() } else { draft.color = color }
        } label: {
            VStack(spacing: 4) {
                Circle()
                    .fill(Color(uiColor: PaperItemStyle.face(color)))
                    .overlay(Circle().strokeBorder(Color(uiColor: PaperItemStyle.edge(color)), lineWidth: 2))
                    .frame(width: 30, height: 30)
                    .padding(4)
                    .overlay(Circle().strokeBorder(chosen ? Color.accentColor : Color.clear, lineWidth: 2.5))
                Text(LabelSheetLogic.colorName(color))
                    .font(.caption)
                    .foregroundStyle(chosen ? Color.accentColor : Color.primary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .opacity(readOnly && !chosen ? 0.45 : 1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(LabelSheetLogic.colorName(color))
        .accessibilityAddTraits(chosen ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier(LabelSheetLogic.colorIdentifier(color))
    }

    /// A size: its name in letters of that step (12, 16, 22 pt at the default text size, scaled with Dynamic Type up to AX5,
    /// `LabelSheetLogic.sizeButtonPoints`).
    private func sizeButton(_ size: LabelSize) -> some View {
        let chosen = draft.size == size
        return Button {
            if LabelSheetLogic.blocksChange(readOnly: readOnly) { onBlocked() } else { draft.size = size }
        } label: {
            Text(LabelSheetLogic.sizeTitle(size))
                .font(.system(size: LabelSheetLogic.sizeButtonPoints(size, category: UIContentSizeCategory(dynamicTypeSize))))
                .lineLimit(1)
                .minimumScaleFactor(LabelSheetLogic.sizeButtonShrink)
                .frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(chosen ? Color.accentColor : Color.primary)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(chosen ? Color.accentColor.opacity(0.14) : Color.clear)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .opacity(readOnly && !chosen ? 0.45 : 1)
        .accessibilityLabel(LabelSheetLogic.sizeTitle(size))
        .accessibilityAddTraits(chosen ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier(LabelSheetLogic.sizeIdentifier(size))
    }
}

/// The label as it will look on the paper (§3.10: the face, the darker bottom edge, the dark brown words from the top left),
/// at the paper's size, for the eye only (VoiceOver reads the field).
struct LabelSheetPreview: View {
    let draft: LabelDraft

    var body: some View {
        let words = draft.text.trimmingCharacters(in: .whitespacesAndNewlines)
        Text(words.isEmpty ? L.text("label.sheet.placeholder") : words)
            .font(.system(size: CGFloat(draft.size.lu)))
            .foregroundStyle(Color(uiColor: PaperItemStyle.labelText).opacity(words.isEmpty ? 0.45 : 1))
            .lineLimit(6)
            .frame(maxWidth: PaperItemStyle.labelWidth, alignment: .topLeading)
            .padding(PaperItemStyle.labelPadding)
            // The face lies on the edge (a later background is further back); one group, so the shadow is the label's and not
            // its letters'.
            .background(
                RoundedRectangle(cornerRadius: PaperItemStyle.corner, style: .continuous)
                    .fill(Color(uiColor: PaperItemStyle.edge(draft.color))) // MUTATION RI-49
            )
            .background(
                RoundedRectangle(cornerRadius: PaperItemStyle.corner, style: .continuous)
                    .fill(Color(uiColor: PaperItemStyle.face(draft.color))) // MUTATION RI-49
                    .offset(y: PaperItemStyle.labelEdge)
            )
            .compositingGroup()
            .shadow(color: Color(uiColor: PaperItemStyle.shadowColor).opacity(Double(PaperItemStyle.shadowOpacity)),
                    radius: PaperItemStyle.shadowBlur, y: PaperItemStyle.shadowOffset)
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.vertical, 6)
            .accessibilityHidden(true)
            .accessibilityIdentifier(LabelSheetLogic.previewIdentifier)
    }
}
