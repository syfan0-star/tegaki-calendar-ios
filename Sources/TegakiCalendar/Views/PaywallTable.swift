import DayKit
import SwiftUI

/// The small table of the purchase sheet (1.9; a review of 2026-12-30: that writing stops after the free days must be clear
/// before one starts them): what one can do free and what with the subscription. Which rows are free is not
/// written here: it follows from the operations of the row (`GatedAction`), so the table cannot say anything else than the
/// app does. The marks are shapes, not colours, and VoiceOver reads a row as one sentence. The buy button is under
/// it, so where the words get too little room beside the two columns, and at the accessibility text sizes, the same rows stand
/// under two headings instead, which is lower (`Form.list`, `tableStands`).
struct PaywallTable: View {
    enum Row: CaseIterable, Identifiable {
        case see, export, sync, write, events, paste

        var id: Self { self }

        /// What the row is about, as the screen gates it.
        var actions: [GatedAction] {
            switch self {
            case .see: return [.viewEvent, .navigate, .zoom]
            case .export: return [.export]
            case .sync: return [.receiveCloud] // there is nothing new to send while read only, and the row says so
            case .write: return [.draw, .erase]
            case .events: return [.createEvent, .editEvent, .deleteEvent]
            case .paste: return [PasteRefusal.gatedAction, .moveSelection, .deleteSelection]
            }
        }

        /// Free: no operation of the row stops while the app is read only.
        var isFree: Bool { actions.allSatisfy { !$0.isGated } }

        func title(in language: UILanguage = L.language) -> String {
            switch self {
            case .see: return L.text("paywall.table.see", in: language)
            case .export: return L.text("paywall.table.export", in: language)
            case .sync: return L.text("paywall.table.sync", in: language)
            case .write: return L.text("paywall.table.write", in: language)
            case .events: return L.text("paywall.table.events", in: language)
            case .paste: return L.text("paywall.table.paste", in: language)
            }
        }

        /// VoiceOver's one sentence: 「書く・消す。無料では使えません。購読で使えます」.
        func spoken(in language: UILanguage = L.language) -> String {
            let sentence = isFree ? L.text("paywall.table.spoken.both", in: language) : L.text("paywall.table.spoken.paid", in: language)
            return KitStrings.fill(sentence, [title(in: language)])
        }
    }

    enum Form: Equatable {
        /// The table or the list (`tableStands`).
        case fitting
        case table, list
    }

    /// ○ is what a Japanese table says for yes; elsewhere it reads as an empty box, a tick does not.
    static func mark(_ included: Bool, in language: UILanguage = L.language) -> String {
        guard included else { return "minus" }
        return language == .ja ? "circle" : "checkmark"
    }

    /// Whether the table stands, from the heights of the two at the width there is. Up to the default text size it does while its
    /// words have room and it is hardly higher than the list: two of its rows may take two lines (the long languages on an iPhone of
    /// 375 pt), not three. Above that size, where every line counts, only while it is not higher at all.
    static func tableStands(table: CGFloat, list: CGFloat, hasRoom: Bool, text: DynamicTypeSize) -> Bool {
        text.isAboveDefault ? table <= list : hasRoom && table <= list + 30
    }

    /// A small line about the whole table: in the empty corner beside the two headings, so it costs no height; in the list beside
    /// the heading 「無料」, or under it when the row is too narrow for both.
    var note: String?
    var form: Form = .fitting
    /// Another language than the screen's only in the tests, which measure the ten.
    var language: UILanguage = L.language

    /// The least room the rows' words get beside the two columns (`tableStands`: `hasRoom`), growing with the text. With less, most
    /// of them take two lines (measured on 320 pt in the long languages).
    @ScaledMetric(relativeTo: .subheadline) private var wordsRoom: CGFloat = 200
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        switch form {
        case .table:
            table
        case .list:
            list
        case .fitting:
            if typeSize.isAccessibilitySize {
                list
            } else {
                TableOrList(text: typeSize) {
                    table.hidden()
                    list.hidden()
                    ViewThatFits(in: .vertical) {
                        table
                        list
                    }
                }
            }
        }
    }

    // MARK: - The table

    private var table: some View {
        VStack(spacing: 0) {
            line {
                if let note {
                    noteText(note)
                } else {
                    Color.clear.frame(height: 1)
                }
            } free: {
                Text(freeTitle).font(Self.headFont).accessibilityHidden(true) // every row says both words itself
            } paid: {
                Text(paidTitle).font(Self.headFont).accessibilityHidden(true)
            }
            .foregroundStyle(.secondary)
            ForEach(Row.allCases) { row in
                Divider()
                line {
                    Text(row.title(in: language))
                        .fixedSize(horizontal: false, vertical: true)
                } free: {
                    markView(row.isFree)
                } paid: {
                    markView(true)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(row.spoken(in: language))
                .accessibilityAddTraits(.isStaticText)
            }
        }
        .font(rowFont)
    }

    /// Above the default size the font of the terms further down: a step smaller, so fewer rows take two lines, and still not
    /// smaller than at the default size.
    private var rowFont: Font { typeSize.isAboveDefault ? .footnote : .subheadline }
    private static let headFont = Font.caption.weight(.semibold)
    private var freeTitle: String { L.text("paywall.table.free", in: language) }
    private var paidTitle: String { L.text("paywall.table.paid", in: language) }

    /// One line: the words, then the two columns, each as wide as its heading on every line.
    private func line(@ViewBuilder _ words: () -> some View, @ViewBuilder free: () -> some View, @ViewBuilder paid: () -> some View) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            words()
                .frame(idealWidth: wordsRoom, maxWidth: .infinity, alignment: .leading)
            column(freeTitle, free())
            column(paidTitle, paid())
        }
        .padding(.vertical, typeSize.isAboveDefault ? 1 : 2)
    }

    private func column(_ heading: String, _ content: some View) -> some View {
        ZStack(alignment: Alignment(horizontal: .center, vertical: .firstTextBaseline)) {
            Text(heading)
                .font(Self.headFont)
                .hidden()
            content
        }
        .lineLimit(1)
        .fixedSize()
        .frame(minWidth: 32)
    }

    private func noteText(_ note: String) -> some View {
        Text(note)
            .font(.footnote)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func markView(_ included: Bool) -> some View {
        Image(systemName: Self.mark(included, in: language))
            .font(rowFont.weight(.semibold))
            .foregroundStyle(included ? Color.accentColor : Color.secondary)
    }

    // MARK: - The list

    private var list: some View {
        VStack(alignment: .leading, spacing: typeSize.isAboveDefault ? 0 : typeSize.isAccessibilitySize ? 8 : 3) {
            ForEach([true, false], id: \.self) { free in
                if free, let note {
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            heading(free)
                            noteText(note)
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            heading(free)
                            noteText(note)
                        }
                    }
                } else {
                    heading(free)
                        .padding(.top, free ? 0 : 6)
                }
                ForEach(Row.allCases.filter { $0.isFree == free }) { row in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("•")
                        Text(row.title(in: language))
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(row.spoken(in: language))
                    .accessibilityAddTraits(.isStaticText)
                }
            }
        }
        .font(rowFont)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func heading(_ free: Bool) -> some View {
        Text(free ? freeTitle : L.text("paywall.table.list.paid", in: language))
            .fontWeight(.semibold)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Three views: the table and the list, hidden, to be measured, and a `ViewThatFits(in: .vertical)` of the same two. That one gets
/// the height of the form that is to stand; the table comes first in it, and does not fit the height of a lower list. (A hidden view
/// is neither drawn nor heard, and the one `ViewThatFits` leaves out does not exist.)
private struct TableOrList: Layout {
    var text: DynamicTypeSize

    private func offer(_ width: CGFloat?, _ subviews: Subviews) -> ProposedViewSize {
        let free = ProposedViewSize(width: width, height: nil)
        let table = subviews[0].sizeThatFits(free).height, list = subviews[1].sizeThatFits(free).height
        let hasRoom = subviews[0].sizeThatFits(.unspecified).width <= width ?? .infinity
        return ProposedViewSize(width: width, height: PaywallTable.tableStands(table: table, list: list, hasRoom: hasRoom, text: text) ? table : list)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        subviews[2].sizeThatFits(offer(proposal.width, subviews))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let offer = offer(bounds.width, subviews)
        for subview in subviews { subview.place(at: bounds.origin, proposal: offer) }
    }
}

extension DynamicTypeSize {
    /// xLarge to xxxLarge, the ordinary text sizes above the default, and the first accessibility size. The purchase sheet stands closer
    /// there, so the buy button keeps its place on the first screen (at the first accessibility size in most of the places where 1.8 had
    /// it there). Above that the sheet scrolls in any case, and it has its room again.
    var isAboveDefault: Bool { self > .large && self <= .accessibility1 }
}
