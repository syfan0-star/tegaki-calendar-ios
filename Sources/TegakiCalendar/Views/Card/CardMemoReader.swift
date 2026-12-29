import SwiftUI
import UIKit

/// 1.8 (docs/R1_8_CONTRACT.md §3.6, §3.7 「メモ」「読み物の形」, 0r-14; role D): an event's memo read as a text to read.
///
/// `CardMemo` is the pure part (the tests read it): the lines as headings (a line that starts with 「■」 or `#`), items
/// (「・」, "- ", "• ", "* ": hanging indent) and paragraphs; the table of contents when there are 4 headings or more; the
/// times in the text (「10:30」, 「10時30分」 and the forms of `L.locale`'s language), which can be pressed (the card closes
/// and the day page goes to that time); the reading time; and, for today's event, the section of now (「いまここ」).
/// `CardMemoReader` is the view: `UITextView`s (one per section) with lines 1.85 of the text's size apart, at most 40 characters a line on
/// iPad, the system's data detectors for links and telephone numbers — a touch of the Pencil opens none of them.
struct CardMemo: Equatable {
    /// The memo as EventKit holds it (white space at both ends left out).
    var text: String
    var blocks: [Block]

    /// One line of the memo.
    struct Block: Equatable {
        enum Kind: Equatable {
            case heading
            case item
            case paragraph
            case blank
        }

        var kind: Kind
        /// The line as shown: a heading without its mark, an item with its mark.
        var text: String
        /// The times in `text` (UTF-16 ranges of `text`).
        var times: [CardTime]
    }

    /// The number of headings from which the memo shows a table of contents (§3.7).
    static let contentsFrom = 4
    /// Reading speed: characters a minute for a text in Japanese, Chinese or Korean, words a minute for the others.
    static let charactersPerMinute = 500
    static let wordsPerMinute = 220

    init(text: String, locale: Locale = L.locale) {
        let memo = text.trimmingCharacters(in: .whitespacesAndNewlines)
        self.text = memo
        var blocks: [Block] = []
        for raw in memo.components(separatedBy: .newlines) {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.isEmpty {
                if blocks.last?.kind != .blank, !blocks.isEmpty { blocks.append(Block(kind: .blank, text: "", times: [])) }
                continue
            }
            let (kind, shown) = Self.classify(line)
            blocks.append(Block(kind: kind, text: shown, times: CardTime.find(in: shown, locale: locale)))
        }
        while blocks.last?.kind == .blank { blocks.removeLast() }
        self.blocks = blocks
    }

    /// A heading (「■」, 「□」, `#`…), an item (「・」, "- ", "• ", "* ") or a paragraph.
    static func classify(_ line: String) -> (Block.Kind, String) {
        for mark in ["\u{25A0}", "\u{25A1}", "\u{25C6}"] where line.hasPrefix(mark) {
            return (.heading, line.dropFirst(mark.count).trimmingCharacters(in: .whitespaces))
        }
        if line.hasPrefix("#") {
            let rest = line.drop { $0 == "#" }
            if rest.first == " " { return (.heading, rest.trimmingCharacters(in: .whitespaces)) }
        }
        for mark in ["\u{30FB}", "- ", "\u{2022}", "* "] where line.hasPrefix(mark) {
            return (.item, line)
        }
        return (.paragraph, line)
    }

    /// The indexes of the heading blocks, in order.
    var headings: [Int] {
        blocks.indices.filter { blocks[$0].kind == .heading }
    }

    /// The table of contents (block index and title), only from `contentsFrom` headings on.
    var contents: [(block: Int, title: String)] {
        let all = headings
        guard all.count >= Self.contentsFrom else { return [] }
        return all.map { ($0, blocks[$0].text) }
    }

    /// Characters of the memo (`Character`s, line feeds left out): the 「メモ n 字」 of the header.
    var characterCount: Int {
        text.filter { !$0.isNewline }.count
    }

    /// 「約 n 分で読めます」: at least 1 minute; characters for a text mostly in Japanese, Chinese or Korean, words otherwise.
    var readingMinutes: Int {
        let letters = text.unicodeScalars.filter { !CharacterSet.whitespacesAndNewlines.contains($0) }
        guard !letters.isEmpty else { return 0 }
        let wide = letters.filter(Self.isWide).count
        if wide * 10 >= letters.count * 3 {
            return max(1, Int((Double(characterCount) / Double(Self.charactersPerMinute)).rounded(.up)))
        }
        let words = text.split { $0.isWhitespace || $0.isNewline }.count
        return max(1, Int((Double(words) / Double(Self.wordsPerMinute)).rounded(.up)))
    }

    private static func isWide(_ scalar: Unicode.Scalar) -> Bool {
        switch scalar.value {
        case 0x3040...0x30FF, 0x3400...0x4DBF, 0x4E00...0x9FFF, 0xAC00...0xD7AF, 0xF900...0xFAFF, 0xFF00...0xFFEF: return true
        default: return false
        }
    }

    /// The sections: a section starts at a heading (the lines before the first heading are a section of their own).
    var sections: [Range<Int>] {
        var starts = headings
        if starts.first != 0 { starts.insert(0, at: 0) }
        guard !blocks.isEmpty else { return [] }
        return starts.indices.map { i in starts[i]..<(i + 1 < starts.count ? starts[i + 1] : blocks.count) }
    }

    /// 「いまここ」 (today's event only; the caller decides that): the block of now. When headings carry times (in their line
    /// or as the section's first time), the heading of the last section that has begun at `nowMinute`; otherwise the last
    /// line whose first time has come. nil when the memo has no time, or none has come yet.
    func nowBlock(nowMinute: Int) -> Int? {
        var timedSections: [(block: Int, minute: Int)] = []
        for section in sections where blocks[section.lowerBound].kind == .heading {
            if let first = section.lazy.compactMap({ self.blocks[$0].times.first?.minute }).first {
                timedSections.append((section.lowerBound, first))
            }
        }
        if !timedSections.isEmpty {
            return timedSections.last { $0.minute <= nowMinute }?.block
        }
        let lines = blocks.indices.compactMap { i in blocks[i].times.first.map { (i, $0.minute) } }
        return lines.last { $0.1 <= nowMinute }?.0
    }

    /// The share of the text read (the thin bar on the left of the event card): how far the reader has scrolled, 0…1.
    static func readRatio(offset: CGFloat, contentHeight: CGFloat, viewportHeight: CGFloat) -> CGFloat {
        let room = contentHeight - viewportHeight
        guard room > 0, offset.isFinite else { return contentHeight > 0 ? 1 : 0 }
        return min(1, max(0, offset / room))
    }
}

/// A time written in a memo: where it is and the minute of the day it names (0…1439).
struct CardTime: Equatable {
    var range: NSRange
    var minute: Int

    /// The times of `text`: 「10:30」 (and "10:30 am"), 「10時30分」・「10時半」・「午後3時」 always (a memo is often in Japanese
    /// whatever the screen's language), and the forms of `locale`'s language: "3 pm" (en), 「10.30 Uhr」 and 「10 Uhr」 (de),
    /// 「10h30」 (fr). Full-width digits and colon count as their ASCII forms. Overlapping finds keep the first and longest.
    static func find(in text: String, locale: Locale = L.locale) -> [CardTime] {
        let plain = halfWidth(text)
        let ns = plain as NSString
        let full = NSRange(location: 0, length: ns.length)
        var found: [CardTime] = []
        let language = locale.language.languageCode?.identifier ?? "en"
        for pattern in patterns(language: language) {
            for match in pattern.regex.matches(in: plain, range: full) {
                guard let minute = pattern.minute(match, ns) else { continue }
                found.append(CardTime(range: match.range, minute: minute))
            }
        }
        found.sort { a, b in a.range.location != b.range.location ? a.range.location < b.range.location : a.range.length > b.range.length }
        var out: [CardTime] = []
        for time in found where !out.contains(where: { NSIntersectionRange($0.range, time.range).length > 0 }) {
            out.append(time)
        }
        return out
    }

    private struct Pattern {
        var regex: NSRegularExpression
        var minute: (NSTextCheckingResult, NSString) -> Int?
    }

    private static func number(_ match: NSTextCheckingResult, _ group: Int, _ ns: NSString) -> Int? {
        let range = match.range(at: group)
        guard range.location != NSNotFound else { return nil }
        return Int(ns.substring(with: range))
    }

    private static func isSet(_ match: NSTextCheckingResult, _ group: Int) -> Bool {
        match.range(at: group).location != NSNotFound
    }

    /// hour (0…23, or 1…12 with a meridiem) and minute (0…59) → the minute of the day.
    private static func minuteOfDay(hour: Int, minute: Int, pm: Bool?) -> Int? {
        guard (0...59).contains(minute) else { return nil }
        var h = hour
        if let pm {
            guard (1...12).contains(hour) else { return nil }
            h = hour % 12 + (pm ? 12 : 0)
        }
        guard (0...23).contains(h) || (h == 24 && minute == 0) else { return nil }
        return (h % 24) * 60 + minute
    }

    private static func regex(_ pattern: String) -> NSRegularExpression {
        // The patterns are constants of this file; a broken one is a programming error the tests catch at once.
        (try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive])) ?? never
    }

    /// A pattern that matches nothing.
    private static let never = try! NSRegularExpression(pattern: "(?!)")

    // 午前 午後 時 分 半, written as escapes (lint L-1).
    private static let am = "\u{5348}\u{524D}", pm = "\u{5348}\u{5F8C}", ji = "\u{6642}", fun = "\u{5206}", han = "\u{534A}"

    private static func patterns(language: String) -> [Pattern] {
        var out: [Pattern] = []
        // 10時30分, 10時半, 午後3時
        out.append(Pattern(regex: regex("(?:(\(am)|\(pm))\\s?)?(?<![0-9])([0-9]{1,2})\(ji)(?:([0-9]{1,2})\(fun)|(\(han)))?")) { m, ns in
            let meridiem = isSet(m, 1) ? ns.substring(with: m.range(at: 1)) == pm : nil
            guard let hour = number(m, 2, ns) else { return nil }
            let minute = isSet(m, 4) ? 30 : (number(m, 3, ns) ?? 0)
            return minuteOfDay(hour: hour, minute: minute, pm: meridiem)
        })
        // 10:30, 10:30 am, 10:30 p.m.
        out.append(Pattern(regex: regex("(?<![0-9:.])([0-9]{1,2}):([0-5][0-9])(?![0-9:])(?:\\s?([ap])\\.?m\\b\\.?)?")) { m, ns in
            guard let hour = number(m, 1, ns), let minute = number(m, 2, ns) else { return nil }
            let meridiem = isSet(m, 3) ? ns.substring(with: m.range(at: 3)).lowercased() == "p" : nil
            return minuteOfDay(hour: hour, minute: minute, pm: meridiem)
        })
        if language == "en" {
            // 3 pm, 11am
            out.append(Pattern(regex: regex("(?<![0-9:.])([0-9]{1,2})\\s?([ap])\\.?m\\b\\.?")) { m, ns in
                guard let hour = number(m, 1, ns) else { return nil }
                return minuteOfDay(hour: hour, minute: 0, pm: ns.substring(with: m.range(at: 2)).lowercased() == "p")
            })
        }
        if language == "de" {
            // 10.30 Uhr, 10:30 Uhr, 10 Uhr
            out.append(Pattern(regex: regex("(?<![0-9:.])([0-9]{1,2})(?:[.:]([0-5][0-9]))?\\s?Uhr\\b")) { m, ns in
                guard let hour = number(m, 1, ns) else { return nil }
                return minuteOfDay(hour: hour, minute: number(m, 2, ns) ?? 0, pm: nil)
            })
        }
        if language == "fr" {
            // 10h30, 10 h
            out.append(Pattern(regex: regex("(?<![0-9:.])([0-9]{1,2})\\s?h\\s?([0-5][0-9])?\\b")) { m, ns in
                guard let hour = number(m, 1, ns) else { return nil }
                return minuteOfDay(hour: hour, minute: number(m, 2, ns) ?? 0, pm: nil)
            })
        }
        return out
    }

    /// Full-width digits and colon as ASCII (one UTF-16 unit each way, so the ranges stay those of the text).
    static func halfWidth(_ text: String) -> String {
        String(String.UnicodeScalarView(text.unicodeScalars.map { scalar in
            switch scalar.value {
            case 0xFF10...0xFF19, 0xFF1A: return Unicode.Scalar(scalar.value - 0xFEE0) ?? scalar
            default: return scalar
            }
        }))
    }

    /// The URL of a pressable time inside the reader (never leaves the app).
    static let scheme = "tegaki-card-time"

    static func url(minute: Int) -> URL? {
        URL(string: "\(scheme)://\(minute)")
    }

    static func minute(of url: URL) -> Int? {
        guard url.scheme == scheme, let host = url.host, let minute = Int(host), (0..<1440).contains(minute) else { return nil }
        return minute
    }
}

// MARK: - The view

/// The memo as a text to read: the table of contents (4 headings or more), then each section in its own `UITextView`
/// (headings bold, items with a hanging indent, the times pressable, links and telephone numbers detected), 「いまここ」
/// beside the block of now, 「文をコピー」 in the menu.
struct CardMemoReader: View {
    var memo: CardMemo
    /// The block of now (`CardMemo.nowBlock`), for today's event only.
    var nowBlock: Int?
    /// A time was pressed (the card closes and the day page goes to it).
    var onTime: (Int) -> Void

    @Environment(\.horizontalSizeClass) private var sizeClass
    @ScaledMetric(relativeTo: .body) private var bodySize: CGFloat = 17
    /// The frame the card lies in: the table of contents goes to a heading by its scroll (a card alone has its own).
    @Environment(\.cardFace) private var face
    /// This memo among the memos of one card (a day's card shows several).
    @State private var memoId = UUID().uuidString

    /// The space over a section, of the text's size【仮】: with the heading's own line it is about twice the space under the heading, so
    /// a heading stands with what follows it.
    static let sectionGap: CGFloat = 0.9

    /// At most 40 characters a line on iPad (§3.7).
    static let maxCharacters: CGFloat = 40

    var body: some View {
        ScrollViewReader { proxy in
            VStack(alignment: .leading, spacing: bodySize * Self.sectionGap) {
                if !memo.contents.isEmpty {
                    contents(proxy)
                }
                ForEach(Array(memo.sections.enumerated()), id: \.offset) { _, section in
                    sectionView(section)
                        .id(section.lowerBound)
                }
            }
            .frame(maxWidth: sizeClass == .regular ? Self.maxCharacters * bodySize : .infinity, alignment: .leading)
        }
        .contextMenu {
            Button {
                UIPasteboard.general.string = memo.text
            } label: {
                Label(L.text("card.copyText"), systemImage: "doc.on.doc")
            }
        }
    }

    private func contents(_ proxy: ScrollViewProxy) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(L.text("card.contents"))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(CardLook.ink2)
            ForEach(memo.contents, id: \.block) { entry in
                Button {
                    if let face {
                        face.show(headingId(entry.block))
                    } else {
                        withAnimation(.easeInOut(duration: 0.25)) { proxy.scrollTo(entry.block, anchor: .top) }
                    }
                } label: {
                    Text(entry.title)
                        .font(.subheadline)
                        .multilineTextAlignment(.leading)
                }
                .buttonStyle(.plain)
                .cardLink()
            }
        }
        .padding(12)
        .cardFace()
    }

    private func headingId(_ block: Int) -> String { "memo-\(memoId)-\(block)" }

    /// A section; one that begins with a heading tells the frame where its words are. 「いまここ」 stands over the words of now, at the
    /// left (the heading, or the line in a memo without headings), and the text keeps its width.
    @ViewBuilder
    private func sectionView(_ section: Range<Int>) -> some View {
        if let nowBlock, section.contains(nowBlock) {
            VStack(alignment: .leading, spacing: 0) {
                if !CardMemoText.shown(Array(memo.blocks[section.lowerBound..<nowBlock])).isEmpty { sectionText(section.lowerBound..<nowBlock) }
                nowHere
                    // The words lie under the top of their line: the chip goes into that room.
                    .padding(.bottom, Self.nowGap - CardMemoText.down(blocksAt: nowBlock, of: memo))
                sectionText(nowBlock..<section.upperBound)
            }
        } else {
            sectionText(section)
        }
    }

    /// The chip's place over the words of now (pt)【仮】.
    private static let nowGap: CGFloat = 5

    private var nowHere: some View {
        Text(L.text("card.nowHere"))
            .font(.caption2.weight(.bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 7)
            .padding(.vertical, 2)
            .background(Capsule().fill(CardLook.red))
            .accessibilityAddTraits(.isStaticText)
    }

    @ViewBuilder
    private func sectionText(_ part: Range<Int>) -> some View {
        let blocks = Array(memo.blocks[part])
        if let first = blocks.first, first.kind == .heading {
            CardMemoText(blocks: blocks, onTime: onTime)
                .cardHeading(headingId(part.lowerBound), title: first.text, down: CardMemoText.headingDown)
        } else {
            CardMemoText(blocks: blocks, onTime: onTime)
        }
    }
}

/// One section of the memo in a `UITextView` (read only, selectable): the lines of the reading form (1.85 of the text's size apart), the
/// times as links of `CardTime.scheme`, data detectors for links and telephone numbers. A link touched by the Pencil does
/// nothing (the Pencil writes; it does not open things).
struct CardMemoText: UIViewRepresentable {
    var blocks: [CardMemo.Block]
    var onTime: (Int) -> Void
    /// Counts the times the view came into a window after a size was asked for without a width: SwiftUI asks again (`ownWidth`).
    @State private var windows = 0

    /// From one line to the next, of the text's size (§3.7), and the space after a paragraph or an item.
    static let linePitch: CGFloat = 1.85
    static let paragraphGap: CGFloat = 0.35
    /// The least height of a line of `font`: the font's own leading comes under it, so the two make the pitch.
    private static func lineHeight(_ font: UIFont) -> CGFloat { font.pointSize * linePitch - font.leading }
    /// The room over the words in a line of `font`: the words' own height, larger than the size, takes a part of the pitch.
    private static func down(_ font: UIFont) -> CGFloat { max(0, lineHeight(font) - font.lineHeight) }
    /// A heading's words lie this far under the top of its line (the line grows above the words).
    static var headingDown: CGFloat { down(UIFont.preferredFont(forTextStyle: .headline)) }

    /// The same for the words of any block of `memo`.
    static func down(blocksAt block: Int, of memo: CardMemo) -> CGFloat {
        guard memo.blocks.indices.contains(block), memo.blocks[block].kind != .heading else { return headingDown }
        return down(UIFont.preferredFont(forTextStyle: .body))
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onTime: onTime)
    }

    func makeUIView(context: Context) -> UITextView {
        let view = Words()
        view.onWindow = { [coordinator = context.coordinator] in
            guard coordinator.hadNoWidth else { return }
            coordinator.hadNoWidth = false
            windows += 1
        }
        view.isEditable = false
        view.isSelectable = true
        view.isScrollEnabled = false
        view.backgroundColor = .clear
        view.textContainerInset = .zero
        view.textContainer.lineFragmentPadding = 0
        view.dataDetectorTypes = [.link, .phoneNumber]
        view.linkTextAttributes = [.foregroundColor: ReliefInk.accent]
        view.adjustsFontForContentSizeCategory = true
        view.delegate = context.coordinator
        let spy = TouchKindRecognizer()
        context.coordinator.spy = spy
        view.addGestureRecognizer(spy)
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return view
    }

    func updateUIView(_ view: UITextView, context: Context) {
        context.coordinator.onTime = onTime
        _ = windows
        let text = Self.attributed(blocks)
        if view.attributedText != text { view.attributedText = text }
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UITextView, context: Context) -> CGSize? {
        guard let width = proposal.width ?? Self.ownWidth(of: uiView) else {
            context.coordinator.hadNoWidth = true
            return nil
        }
        let size = uiView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
        return CGSize(width: width, height: ceil(size.height))
    }

    /// Tells when it has come into a window, after the layout that put it there.
    private final class Words: UITextView {
        var onWindow: (() -> Void)?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard window != nil else { return }
            DispatchQueue.main.async { [weak self] in self?.onWindow?() }
        }
    }

    /// The width where none is proposed: the view's own, never wider than its window; the window's while it has none; nil in no window.
    static func ownWidth(of view: UIView) -> CGFloat? {
        let widths = [view.bounds.width, MUT("RF-87") ? 0 : view.window?.bounds.width ?? 0].filter { $0 > 0 }
        return widths.min()
    }

    /// The blocks that are shown: an empty line just before a heading, and at the end, is the heading's own space
    /// (`CardMemoReader.sectionGap`), not a line of its own as well. The copied text keeps every line (`CardMemo.text`).
    static func shown(_ blocks: [CardMemo.Block]) -> [CardMemo.Block] {
        var out: [CardMemo.Block] = []
        for block in blocks {
            if block.kind == .heading { while out.last?.kind == .blank { out.removeLast() } }
            out.append(block)
        }
        while out.last?.kind == .blank { out.removeLast() }
        return out
    }

    /// The section's text: headings bold, items with a hanging indent, the times as links; an empty line as high as its letters.
    static func attributed(_ all: [CardMemo.Block]) -> NSAttributedString {
        let blocks = shown(all)
        let out = NSMutableAttributedString()
        let body = UIFont.preferredFont(forTextStyle: .body)
        let heading = UIFont.preferredFont(forTextStyle: .headline)
        for (i, block) in blocks.enumerated() {
            let style = NSMutableParagraphStyle()
            let font = block.kind == .heading ? heading : body
            // Of the size, not of the font's line: the same pitch in every script, taller only where a script's own line is.
            if block.kind != .blank { style.minimumLineHeight = lineHeight(font) }
            switch block.kind {
            case .heading:
                style.paragraphSpacingBefore = i == 0 ? 0 : body.pointSize * CardMemoReader.sectionGap
            case .item:
                let mark = (block.text.prefix(1) as NSString).size(withAttributes: [.font: body]).width
                style.headIndent = mark + 2
                style.paragraphSpacing = body.pointSize * paragraphGap
            case .paragraph:
                style.paragraphSpacing = body.pointSize * paragraphGap
            case .blank:
                break
            }
            let line = NSMutableAttributedString(string: block.text, attributes: [
                .font: font, .foregroundColor: ReliefInk.ink1, .paragraphStyle: style,
            ])
            for time in block.times {
                if let url = CardTime.url(minute: time.minute), NSMaxRange(time.range) <= line.length {
                    line.addAttribute(.link, value: url, range: time.range)
                }
            }
            out.append(line)
            if i < blocks.count - 1 { out.append(NSAttributedString(string: "\n", attributes: [.font: body, .paragraphStyle: style])) }
        }
        return out
    }

    final class Coordinator: NSObject, UITextViewDelegate {
        /// A size was asked for without a width, and there was none to take.
        var hadNoWidth = false
        var onTime: (Int) -> Void
        weak var spy: TouchKindRecognizer?

        init(onTime: @escaping (Int) -> Void) {
            self.onTime = onTime
        }

        func textView(_ textView: UITextView, primaryActionFor textItem: UITextItem, defaultAction: UIAction) -> UIAction? {
            if spy?.lastKind == .pencil { return nil }
            if case .link(let url) = textItem.content, let minute = CardTime.minute(of: url) {
                return UIAction { [weak self] _ in self?.onTime(minute) }
            }
            return defaultAction
        }

        func textView(_ textView: UITextView, menuConfigurationFor textItem: UITextItem, defaultMenu: UIMenu) -> UITextItem.MenuConfiguration? {
            if spy?.lastKind == .pencil { return nil }
            if case .link(let url) = textItem.content, CardTime.minute(of: url) != nil { return nil }
            return UITextItem.MenuConfiguration(menu: defaultMenu)
        }
    }
}

/// Notes the kind of the last touch on its view (the finger or the Pencil) and never takes the touch.
final class TouchKindRecognizer: UIGestureRecognizer {
    private(set) var lastKind: UITouch.TouchType = .direct

    override init(target: Any?, action: Selector?) {
        super.init(target: target, action: action)
        cancelsTouchesInView = false
        delaysTouchesBegan = false
        delaysTouchesEnded = false
    }

    convenience init() {
        self.init(target: nil, action: nil)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        lastKind = touches.first?.type ?? .direct
        state = .failed
    }

    override func canPrevent(_ preventedGestureRecognizer: UIGestureRecognizer) -> Bool { false }
    override func canBePrevented(by preventingGestureRecognizer: UIGestureRecognizer) -> Bool { false }
}
