import Layout
import SwiftUI
import UIKit

/// 1.5 (docs/R1_5_CONTRACT.md §7.1): the words the finger's overlay shows (`current`, which the screen passes): the new keys of
/// §7.1 — `event.menu.open`, `event.menu.duplicate`, `event.createHere`, `event.drag.recurring` — and today's `event.delete`,
/// `event.cancel`, `event.deleteConfirm`, `recurrence.title`, `recurrence.thisEvent`.
struct EventDragWords: Equatable {
    /// 「開く」 (`event.menu.open`).
    var open: String
    /// 「複製」 (`event.menu.duplicate`).
    var duplicate: String
    /// 「削除」 (`event.delete`).
    var delete: String
    /// 「キャンセル」 (`event.cancel`).
    var cancel: String
    /// 「この予定を削除しますか？」 (`event.deleteConfirm`).
    var deleteConfirm: String
    /// 「ここに予定を作る」 (`event.createHere`).
    var createHere: String
    /// 「繰り返しの予定です」 (`recurrence.title`).
    var recurringTitle: String
    /// 「この回だけ動かします。ほかの回は、編集画面で変えられます。」 (`event.drag.recurring`).
    var recurringMessage: String
    /// 「この回だけ」 (`recurrence.thisEvent`).
    var thisEvent: String

    /// The title of a menu item.
    func menuText(_ item: EventMenuItem) -> String {
        switch item {
        case .open: return open
        case .duplicate: return duplicate
        case .delete: return delete
        }
    }

    /// The words in the app's language (the screen's wiring, contract §8.3 (4)).
    static var current: EventDragWords {
        EventDragWords(open: L.text("event.menu.open"), duplicate: L.text("event.menu.duplicate"), delete: L.text("event.delete"),
                       cancel: L.text("event.cancel"), deleteConfirm: L.text("event.deleteConfirm"),
                       createHere: L.text("event.createHere"), recurringTitle: L.text("recurrence.title"),
                       recurringMessage: L.text("event.drag.recurring"), thisEvent: L.text("recurrence.thisEvent"))
    }
}

/// 1.5 (docs/R1_5_CONTRACT.md §2 (the S row), §3.4–§3.6, §3.9, §3.11, §5.6; 0i-46): what the finger's operations draw over
/// the paper, in SwiftUI (no `InkSnapshot`: the paper is never drawn again, 0i-46): the cover of the original place, the
/// floating box with the time 「10:15〜11:30」 by the finger, the selected box's frame and handles, the menu 「開く」「複製」
/// 「削除」, the draft box of a long press on an empty slot, 「ここに予定を作る」, the recurring question and the delete
/// confirmation; and screenshot mode's `events.state` with `--screenshot-event-writes` only (`eventState`).
///
/// It lies over the canvas's container, in its coordinates (the gestures' `screen` points and `EventOverlayGeometry`'s), and
/// takes no touch but its buttons: the paper below keeps every touch (the handles are drawn only; the canvas's
/// `EventSelectionPanRecognizer` finds them, `EventPress.selectionPart`).
struct EventDragOverlay: View {
    @ObservedObject var controller: EventDragController
    var words: EventDragWords
    /// Screenshot mode's `events.state` (`EventStoreModel.demoEventState`: with `--screenshot-event-writes` only); nil, no
    /// element (normal use and every other photo).
    var eventState: String? = nil

    /// The accessibility identifier of `events.state` (§5.6).
    static let stateIdentifier = "events.state"
    /// The accessibility identifier of 「ここに予定を作る」 (the UI tests find it in any language).
    static let createHereIdentifier = "event.createHere"

    /// The accessibility identifier of a menu button: "event.menu.open", "event.menu.duplicate", "event.menu.delete".
    static func menuIdentifier(_ item: EventMenuItem) -> String {
        switch item {
        case .open: return "event.menu.open"
        case .duplicate: return "event.menu.duplicate"
        case .delete: return "event.menu.delete"
        }
    }
    /// The handle's look (pt; its target is `EventPress.handleTarget`, 44).
    static let handleDiameter: CGFloat = 12
    /// The time label's distance from the finger (pt): up and to the left of it.
    static let labelGap: CGFloat = 14
    /// The floating box's lift (§3.4: a little larger, with a shadow).
    static let liftScale: CGFloat = 1.04

    @State private var menuSize = CGSize(width: 220, height: 44)
    @State private var labelSize = CGSize(width: 120, height: 34)
    @State private var buttonSize = CGSize(width: 180, height: 40)

    var body: some View {
        GeometryReader { proxy in
            let bounds = CGRect(origin: .zero, size: proxy.size)
            ZStack(alignment: .topLeading) {
                if let geometry = controller.geometry {
                    drawn(geometry, bounds: bounds)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                    menuBar(geometry, bounds: bounds)
                }
                createHereButton(bounds: bounds)
                stateElement
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
        }
        .confirmationDialog(words.recurringTitle, isPresented: questionShown, titleVisibility: .visible) {
            Button(words.thisEvent) { controller.answerRecurring(thisEvent: true) }
            Button(words.cancel, role: .cancel) { controller.answerRecurring(thisEvent: false) }
        } message: {
            Text(words.recurringMessage)
        }
        .confirmationDialog(words.deleteConfirm, isPresented: deleteShown, titleVisibility: .visible) {
            Button(words.delete, role: .destructive) { controller.confirmDelete() }
            Button(words.cancel, role: .cancel) { controller.cancelDelete() }
        }
        .recurrenceScopeDialog(isPresented: scopeShown, kind: .delete) { span in
            controller.chooseDeleteScope(span)
        }
    }

    // MARK: The dialogs' bindings (closing in any way tells the controller, which treats an unanswered close as a cancel)

    private var questionShown: Binding<Bool> {
        Binding(get: { controller.question != nil }, set: { shown in
            if !shown { controller.recurringQuestionClosed() }
        })
    }

    private var deleteShown: Binding<Bool> {
        Binding(get: { controller.deleteQuestion?.stage == .confirm }, set: { shown in
            if !shown { controller.deleteDialogClosed(.confirm) }
        })
    }

    private var scopeShown: Binding<Bool> {
        Binding(get: { controller.deleteQuestion?.stage == .scope }, set: { shown in
            if !shown { controller.deleteDialogClosed(.scope) }
        })
    }

    // MARK: What is drawn

    @ViewBuilder
    private func drawn(_ geometry: EventOverlayGeometry, bounds: CGRect) -> some View {
        ZStack(alignment: .topLeading) {
            if let draft = controller.draft, let rect = draft.paperRect {
                draftBox(geometry.screenRect(paper: rect), timeText: draft.timeText, bounds: bounds)
            }
            if let selected = controller.selection, controller.floating == nil {
                selectionFrame(selected.paperRect, geometry: geometry)
            }
            if let floating = controller.floating {
                if Self.coversOriginal(floating) {
                    let original = geometry.screenRect(paper: floating.originalRect)
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(Color(uiColor: PaperPalette.paper).opacity(0.6))
                        .frame(width: max(0, original.width), height: max(0, original.height))
                        .offset(x: original.minX, y: original.minY)
                }
                let rect = Self.floatingRect(floating, geometry: geometry)
                floatingBox(floating, rect: rect)
                // A photo's lift (`--screenshot-drag`) holds nothing for the canvas but shows its label as a finger's does.
                if floating.mode != .placed, controller.holdForEvent || controller.photo != nil {
                    timeLabel(floating.timeText, at: floating.fingerScreen, bounds: bounds)
                }
            }
        }
    }

    /// The floating box (§3.4): the event's colour and title, a shadow, a little larger while it follows the finger.
    private func floatingBox(_ floating: EventDragController.Floating, rect: CGRect) -> some View {
        let fill = Color(uiColor: PaperPalette.color(hex: floating.colorHex))
        let text = Color(uiColor: PaperPalette.readableText(on: floating.colorHex))
        let lifted = floating.mode != .placed
        return Text(floating.title)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(text)
            .lineLimit(2)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .frame(width: max(0, rect.width), height: max(0, rect.height), alignment: .topLeading)
            .background(RoundedRectangle(cornerRadius: 4, style: .continuous).fill(fill))
            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
            .scaleEffect(lifted ? Self.liftScale : 1)
            .shadow(color: .black.opacity(lifted ? 0.28 : 0.12), radius: lifted ? 10 : 4, y: lifted ? 4 : 1)
            .offset(x: rect.minX, y: rect.minY)
    }

    /// 「10:15〜11:30」 up and to the left of the finger, kept inside the overlay.
    private func timeLabel(_ text: String, at finger: CGPoint, bounds: CGRect) -> some View {
        let origin = Self.labelOrigin(finger: finger, size: labelSize, bounds: bounds)
        return Text(text)
            .font(.system(size: 17, weight: .semibold).monospacedDigit())
            .foregroundStyle(.primary)
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(.regularMaterial, in: Capsule())
            .overlay(Capsule().strokeBorder(Color.primary.opacity(0.1)))
            .background(
                GeometryReader { measured in
                    Color.clear
                        .onAppear { labelSize = measured.size }
                        .onChange(of: measured.size) { labelSize = measured.size }
                }
            )
            .offset(x: origin.x, y: origin.y)
    }

    /// The selected box's frame and its two round handles (§3.5; drawn small, found by their 44 pt target).
    private func selectionFrame(_ paperRect: CGRect, geometry: EventOverlayGeometry) -> some View {
        let rect = geometry.screenRect(paper: paperRect)
        let top = geometry.screenPoint(paper: EventPress.handleCentre(.start, of: paperRect))
        let bottom = geometry.screenPoint(paper: EventPress.handleCentre(.end, of: paperRect))
        let d = Self.handleDiameter
        return ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .strokeBorder(Color.accentColor, lineWidth: 2)
                .frame(width: max(0, rect.width), height: max(0, rect.height))
                .offset(x: rect.minX, y: rect.minY)
            ForEach(Array([top, bottom].enumerated()), id: \.offset) { _, point in
                Circle()
                    .fill(Color.white)
                    .overlay(Circle().strokeBorder(Color.accentColor, lineWidth: 2))
                    .frame(width: d, height: d)
                    .offset(x: point.x - d / 2, y: point.y - d / 2)
            }
        }
    }

    /// The draft box of a long press on an empty slot (§3.6) and its time.
    private func draftBox(_ rect: CGRect, timeText: String, bounds: CGRect) -> some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(Color.accentColor.opacity(0.18))
                .overlay(
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .strokeBorder(Color.accentColor, style: StrokeStyle(lineWidth: 2, dash: [5, 3]))
                )
                .frame(width: max(0, rect.width), height: max(0, rect.height))
                .offset(x: rect.minX, y: rect.minY)
            timeLabel(timeText, at: CGPoint(x: rect.midX + labelSize.width / 2, y: rect.minY), bounds: bounds)
        }
    }

    // MARK: Buttons

    /// The menu 「開く」「複製」「削除」 above the event's box (below it when there is no room), as the lasso's menu. It is
    /// offered the overlay's width inside the margins (`fittingWidth`), so `EventMenuBar` picks the first arrangement that
    /// fits there (the lead's decision 1 of 12/2, §7.1): nothing is cut and nothing leaves the screen.
    @ViewBuilder
    private func menuBar(_ geometry: EventOverlayGeometry, bounds: CGRect) -> some View {
        if let menu = controller.menu, controller.floating == nil || controller.floating?.mode == .placed {
            let origin = SelectionMenuView.placement(
                anchor: geometry.screenRect(paper: menu.anchor),
                size: menuSize,
                bounds: bounds.insetBy(dx: SelectionMenuView.margin, dy: SelectionMenuView.margin)
            )
            EventMenuBar(items: menu.items, words: words) { controller.menuChose($0) }
                .background(
                    GeometryReader { measured in
                        Color.clear
                            .onAppear { menuSize = measured.size }
                            .onChange(of: measured.size) { menuSize = measured.size }
                    }
                )
                // The width it may take (the shown arrangement keeps its own size at the frame's top-leading corner; the
                // rest of the frame is empty and takes no touch).
                .frame(width: Self.fittingWidth(in: bounds), alignment: .topLeading)
                .offset(x: origin.x, y: origin.y)
        }
    }

    /// 「ここに予定を作る」 above where the finger let go (§3.6, P-3 D), offered the width inside the margins as the menu.
    @ViewBuilder
    private func createHereButton(bounds: CGRect) -> some View {
        if let button = controller.createHere {
            let origin = SelectionMenuView.placement(
                anchor: CGRect(origin: button.screen, size: .zero),
                size: buttonSize,
                bounds: bounds.insetBy(dx: SelectionMenuView.margin, dy: SelectionMenuView.margin)
            )
            EventCreateHereButton(title: words.createHere) { controller.pressCreateHere() }
                .background(
                    GeometryReader { measured in
                        Color.clear
                            .onAppear { buttonSize = measured.size }
                            .onChange(of: measured.size) { buttonSize = measured.size }
                    }
                )
                .frame(width: Self.fittingWidth(in: bounds), alignment: .topLeading)
                .offset(x: origin.x, y: origin.y)
        }
    }

    /// The width the menu and 「ここに予定を作る」 may take: the overlay's inside `SelectionMenuView.margin` on both sides (an
    /// iPhone in portrait 375 → 359, an iPad's Slide Over window 304 → 288).
    static func fittingWidth(in bounds: CGRect) -> CGFloat {
        max(0, bounds.width - 2 * SelectionMenuView.margin)
    }

    /// Screenshot mode's state for the UI tests (§5.6), like `l10n.state`: 1 × 1 pt, clear, in the accessibility tree only,
    /// no touch. Only with `--screenshot-event-writes` (the screen passes `model.demoEventState`, nil otherwise).
    @ViewBuilder
    private var stateElement: some View {
        if let eventState {
            Color.clear
                .frame(width: 1, height: 1)
                .accessibilityElement()
                .accessibilityIdentifier(Self.stateIdentifier)
                .accessibilityLabel(eventState)
                .allowsHitTesting(false)
        }
    }

    // MARK: Pure placement

    /// The original place is covered while the event floats or waits for its paper elsewhere (not under a duplicate's copy,
    /// which lies over its original on purpose).
    static func coversOriginal(_ floating: EventDragController.Floating) -> Bool {
        floating.mode != .placed || floating.landingRect != floating.originalRect
    }

    /// Where the floating box is on the screen: following the finger (the original box moved by the finger's move on the
    /// paper, so a still finger keeps it while the auto scroll moves the paper and the geometry's origin with it, §3.4), at
    /// its new length (a handle), or where it landed; a box lower than `thinBoxPoints` floats `liftedThinHeight` tall around
    /// its middle while it follows or resizes (§3.4).
    static func floatingRect(_ floating: EventDragController.Floating, geometry: EventOverlayGeometry) -> CGRect {
        var rect: CGRect
        switch floating.mode {
        case .following:
            rect = geometry.screenRect(paper: floating.originalRect.offsetBy(dx: floating.fingerPaper.x - floating.anchorPaper.x,
                                                                              dy: floating.fingerPaper.y - floating.anchorPaper.y))
        case .resizing, .placed:
            rect = geometry.screenRect(paper: floating.landingRect ?? floating.originalRect)
        }
        if floating.mode != .placed, rect.height < EventDragController.thinBoxPoints {
            rect = CGRect(x: rect.minX, y: rect.midY - EventDragController.liftedThinHeight / 2, width: rect.width,
                          height: EventDragController.liftedThinHeight)
        }
        return rect
    }

    /// The time label's top-left corner: its bottom-right `labelGap` up and to the left of the finger, kept inside `bounds`.
    static func labelOrigin(finger: CGPoint, size: CGSize, bounds: CGRect) -> CGPoint {
        let x = finger.x - labelGap - size.width
        let y = finger.y - labelGap - size.height
        let maxX = max(bounds.minX, bounds.maxX - size.width)
        let maxY = max(bounds.minY, bounds.maxY - size.height)
        return CGPoint(x: min(max(x, bounds.minX), maxX), y: min(max(y, bounds.minY), maxY))
    }

    /// The SF Symbol of a menu item (the overlay's menu and the band's `.contextMenu`).
    static func symbol(for item: EventMenuItem) -> String {
        switch item {
        case .open: return "square.and.pencil"
        case .duplicate: return "plus.square.on.square"
        case .delete: return "trash"
        }
    }
}

/// The menu of an event (§3.5): the lasso menu's look (`SelectionMenuView`), one button per item, 「削除」 in red.
///
/// The lead's decision 1 of 12/2 (§7.1: the new keys' widths in de, fr and the doubled pseudo language must not cut the menu):
/// the first `Arrangement` whose own size fits the offered width is shown (`ViewThatFits`) — the bar across (1.5's look, every
/// language on an iPhone in portrait but the pseudo one), else the items one under another (de and fr in an iPad's Slide Over
/// window, the pseudo language on an iPhone), else the symbols alone (their words stay the buttons' VoiceOver labels). Each
/// arrangement keeps its own size, so no word is cut; offered no width (`fixedSize`), it is the bar across.
struct EventMenuBar: View {
    var items: [EventMenuItem]
    var words: EventDragWords
    var onChoose: (EventMenuItem) -> Void

    /// How the items are laid out, in the order they are tried.
    enum Arrangement: CaseIterable {
        /// One row: the symbol and the word of each item, a divider between (the lasso menu's look).
        case across
        /// One item under another, as wide as the widest, a divider between.
        case stacked
        /// One row of the symbols alone, 44 pt each.
        case symbols
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            arranged(.across)
            arranged(.stacked)
            arranged(.symbols)
        }
    }

    /// The menu in `arrangement`, at its own size (`fixedSize`; the tests measure each one).
    func arranged(_ arrangement: Arrangement) -> some View {
        Group {
            switch arrangement {
            case .across:
                HStack(spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                        if index > 0 {
                            Rectangle()
                                .fill(Color.primary.opacity(0.12))
                                .frame(width: 1, height: 24)
                        }
                        button(item, index: index, words: true)
                            .padding(.horizontal, 12)
                            .frame(height: 44)
                            .contentShape(Rectangle())
                            .menuButton(item, words: words, onChoose: onChoose)
                    }
                }
                .frame(height: 44)
            case .stacked:
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                        if index > 0 {
                            Rectangle()
                                .fill(Color.primary.opacity(0.12))
                                .frame(height: 1)
                        }
                        button(item, index: index, words: true)
                            .padding(.horizontal, 12)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            .contentShape(Rectangle())
                            .menuButton(item, words: words, onChoose: onChoose)
                    }
                }
            case .symbols:
                HStack(spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                        if index > 0 {
                            Rectangle()
                                .fill(Color.primary.opacity(0.12))
                                .frame(width: 1, height: 24)
                        }
                        button(item, index: index, words: false)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                            .menuButton(item, words: words, onChoose: onChoose)
                    }
                }
                .frame(height: 44)
            }
        }
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08))
        )
        .shadow(color: .black.opacity(0.12), radius: 8, y: 2)
        .accessibilityElement(children: .contain)
        .fixedSize()
    }

    /// The symbol and (with `words`) the word of an item, in its colour: 「削除」 red, the first the accent.
    private func button(_ item: EventMenuItem, index: Int, words shown: Bool) -> some View {
        HStack(spacing: 5) {
            Image(systemName: EventDragOverlay.symbol(for: item))
                .font(.system(size: 15, weight: .medium))
            if shown {
                Text(words.menuText(item))
                    .font(.system(size: 14, weight: index == 0 ? .semibold : .regular))
            }
        }
        .foregroundStyle(item == .delete ? Color.red : (index == 0 ? Color.accentColor : Color.primary))
    }
}

private extension View {
    /// A menu item's button around its label: the plain style, the word as its VoiceOver label (also with the symbols alone)
    /// and its identifier.
    func menuButton(_ item: EventMenuItem, words: EventDragWords, onChoose: @escaping (EventMenuItem) -> Void) -> some View {
        Button { onChoose(item) } label: { self }
            .buttonStyle(.plain)
            .accessibilityLabel(words.menuText(item))
            .accessibilityIdentifier(EventDragOverlay.menuIdentifier(item))
    }
}

/// 「ここに予定を作る」 (§3.6, P-3 D) in the look of the lasso's menu: on one line where it fits the offered width, else its words
/// wrap onto more lines, never cut and never wider than offered (the lead's decision 1 of 12/2, §7.1: the pseudo language's is
/// wider than an iPad's Slide Over window). Offered no width (`fixedSize`), it is the one line.
struct EventCreateHereButton: View {
    var title: String
    var onPress: () -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            arranged(oneLine: true)
            arranged(oneLine: false)
        }
    }

    /// The button on one line (at its own size, 40 pt tall, in a capsule: 1.5's look) or wrapping in the offered width (as
    /// tall as its lines need, in a rounded rectangle, which leaves the lines' corners inside).
    @ViewBuilder
    func arranged(oneLine: Bool) -> some View {
        if oneLine {
            Button(action: onPress) {
                Label(title, systemImage: "calendar.badge.plus")
                    .font(.system(size: 15, weight: .semibold))
                    .lineLimit(1)
                    .fixedSize()
                    .padding(.horizontal, 14)
                    .frame(height: 40)
                    .contentShape(Capsule())
            }
            .styledCreateHere(Capsule(), title: title)
            .fixedSize()
        } else {
            let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
            Button(action: onPress) {
                Label(title, systemImage: "calendar.badge.plus")
                    .font(.system(size: 15, weight: .semibold))
                    .lineLimit(nil)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .frame(minHeight: 40)
                    .contentShape(shape)
            }
            .styledCreateHere(shape, title: title)
        }
    }
}

private extension View {
    /// 「ここに予定を作る」's look around its label in `shape`, its VoiceOver label and its identifier.
    func styledCreateHere<S: InsettableShape>(_ shape: S, title: String) -> some View {
        buttonStyle(.plain)
            .foregroundStyle(Color.accentColor)
            .background(.regularMaterial, in: shape)
            .overlay(shape.strokeBorder(Color.primary.opacity(0.08)))
            .shadow(color: .black.opacity(0.12), radius: 8, y: 2)
            .accessibilityLabel(title)
            .accessibilityIdentifier(EventDragOverlay.createHereIdentifier)
    }
}

/// 1.5: tells the screen when `EventDragController.mirror` changes. It alone (with `EventDragOverlay`) observes the controller,
/// so the screen, which keeps the controller in a `@State` without observing it, is drawn again only when what the canvas and
/// the toolbar take from it changes — not at every move of the finger. A clear view that takes no touch and is not read.
struct EventDragWatch: View {
    @ObservedObject var controller: EventDragController
    var onChange: (EventDragController.Mirror) -> Void

    var body: some View {
        Color.clear
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .onAppear { onChange(controller.mirror) }
            .onChange(of: controller.mirror) { onChange(controller.mirror) }
    }
}
