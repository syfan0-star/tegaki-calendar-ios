import InkModel
import Layout
import SwiftUI
import UIKit

// 1.7 (docs/R1_7_CONTRACT.md §3.2 R1–R5): how the canvas's questions and gestures are shared between the events' controller
// and the items' (`PaperItemDragController`). The screen sets the events' arguments first (`withEvents`), then these
// (`withItems`), which keep every answer of the events and add the items' after them: an event wins over an item (R1).

/// What the screen hands the canvas for the items (`InkCanvasView.withItems`).
@MainActor
struct PaperItemCanvasWiring {
    /// The items' controller.
    var items: PaperItemDragController
    /// The events' controller: a tap on an item while an event is selected only clears it (R3), a press on an item puts back
    /// what the events' finger holds.
    var events: EventDragController
    /// The item's selection box on the canvas's paper (`PaperItemDragController.Mirror.selectionRect`); nil: the events'.
    var selection: CGRect?
    /// A press, a move or a resize of an item runs (`Mirror.active`): the canvas holds its paper as for an event.
    var holding: Bool
    /// An item's sheet or big view is up (`Mirror.presenting`): no long press on the paper.
    var covered: Bool
    /// VoiceOver's entries are made (`speaks(voiceOver:screenshot:itemShot:)`).
    var speaks: Bool
    /// Read only: the VoiceOver entries carry 「開く」 alone.
    var readOnly: Bool
    /// How many pictures arrived while the elements are made (the screen's count): a new value makes the screen give the
    /// canvas its elements again, so an item's 「まだ届いていません」 goes once its picture is here (§3.13).
    var arrivals = 0

    /// The items' elements are made with VoiceOver on outside the screenshot mode (as the events'), and always in the items'
    /// screenshot sets (`--screenshot-items`, §3.15): the items' UI tests read the elements there (§5.5: 「写真」, the PDF's
    /// value), while a picture of the screen does not change with them.
    static func speaks(voiceOver: Bool, screenshot: Bool, itemShot: Bool) -> Bool {
        itemShot || (voiceOver && !screenshot)
    }
}

/// The composition of the canvas's closures (pure, so the tests read it without a canvas).
@MainActor
enum PaperItemRouting {
    /// `eventAt`: the events' answer first, else the item under the point (an `EventHit` of kind `.item`), in
    /// `ItemHit.target`'s order (R1, `ItemHit.canvasHit`).
    static func eventAt(base: @escaping (CGPoint, CGFloat) -> EventHit?,
                        items: PaperItemDragController) -> (CGPoint, CGFloat) -> EventHit? {
        { point, zoom in
            let event = base(point, zoom)
            return ItemHit.canvasHit(point: point, event: event, placed: event == nil ? items.placements() : [])
        }
    }

    /// `tapLeavesPage`: a tap on an item (no event above it) is a command, never ink (`ItemHit.leavesPage`); else the screen's
    /// answer.
    static func tapLeavesPage(base: @escaping (CGPoint, CGFloat) -> Bool, eventAt: @escaping (CGPoint, CGFloat) -> EventHit?,
                              items: PaperItemDragController) -> (CGPoint, CGFloat) -> Bool {
        { point, zoom in
            let target = ItemHit.target(point: point, event: eventAt(point, zoom), placed: items.placements())
            return ItemHit.leavesPage(target) ?? base(point, zoom)
        }
    }

    /// `onTap` (R2, R3): on an event, an item's selection or menu only goes (else the screen's tap); on an item, an event's
    /// selection or menu only goes, else the item opens (or its selection goes); elsewhere an item's selection or menu goes,
    /// else the screen's tap.
    static func onTap(base: @escaping (CGPoint, CGFloat) -> Void, eventAt: @escaping (CGPoint, CGFloat) -> EventHit?,
                      items: PaperItemDragController, events: EventDragController) -> (CGPoint, CGFloat) -> Void {
        { point, zoom in
            if eventAt(point, zoom) != nil {
                if items.tapOnEvent() { return }
                base(point, zoom)
                return
            }
            if items.item(at: point) != nil {
                if events.tap(on: nil) { return }
                _ = items.tap(at: point)
                return
            }
            if items.tap(at: point) { return }
            base(point, zoom)
        }
    }

    /// `onEventGesture` (R5): the overlay to both; what the items' controller takes (`takes`) to it, after the events'
    /// finger put back what it holds; every other gesture to the events' controller, a press after the item's selection went.
    static func onGesture(base: @escaping (EventGesture) -> Void, items: PaperItemDragController,
                          events: EventDragController) -> (EventGesture) -> Void {
        { gesture in
            if case .overlay = gesture {
                items.handle(gesture)
                base(gesture)
                return
            }
            if items.takes(gesture) {
                if case .pressBegan = gesture { events.cancelForScreen() }
                items.handle(gesture)
                return
            }
            if case .pressBegan = gesture { items.cancelForScreen() }
            base(gesture)
        }
    }

    /// `makeEventElements`: the events' entries to the events' maker, the items' (`ItemHit.eventIdPrefix`) to the items'.
    static func elements(base: @escaping ([EventSpokenItem], CGFloat, UIView) -> [UIAccessibilityElement],
                         items: PaperItemDragController) -> ([EventSpokenItem], CGFloat, UIView) -> [UIAccessibilityElement] {
        { spoken, zoom, container in
            let mine = spoken.filter { ItemHit.itemId(of: $0.eventId) != nil }
            let theirs = spoken.filter { ItemHit.itemId(of: $0.eventId) == nil }
            // 1.8 (§3.15): with the days in the list, a day, its events, then its items (`DayAccessibility.onPaper`; without days as it was).
            if theirs.contains(where: { ReliefCanvasWiring.day(of: $0.eventId) != nil }) { return DayAccessibility.onPaper(container) { base(theirs, zoom, $0) + PaperItemAccessibilityHook.elements(mine, zoom: zoom, container: $0, controller: items) } }
            return base(theirs, zoom, container)
                + PaperItemAccessibilityHook.elements(mine, zoom: zoom, container: container, controller: items)
        }
    }
}

extension InkCanvasView {
    /// 1.7 (§3.2): the items' answers added to the canvas's event arguments (set by `withEvents` before this).
    @MainActor
    func withItems(_ wiring: PaperItemCanvasWiring) -> InkCanvasView {
        var canvas = self
        let items = wiring.items
        let baseAt = eventAt
        canvas.eventAt = PaperItemRouting.eventAt(base: baseAt, items: items)
        canvas.tapLeavesPage = PaperItemRouting.tapLeavesPage(base: tapLeavesPage, eventAt: baseAt, items: items)
        canvas.onTap = PaperItemRouting.onTap(base: onTap, eventAt: baseAt, items: items, events: wiring.events)
        canvas.onEventGesture = PaperItemRouting.onGesture(base: onEventGesture, items: items, events: wiring.events)
        canvas.eventSelection = wiring.selection ?? eventSelection
        canvas.holdForEvent = holdForEvent || wiring.holding
        if wiring.covered { canvas.eventPressMode = .off }
        if wiring.speaks {
            canvas.eventSpoken = eventSpoken + PaperItemAccessibilityHook.spokenItems(items.placements(), readOnly: wiring.readOnly)
        }
        canvas.makeEventElements = PaperItemRouting.elements(base: makeEventElements, items: items)
        return canvas
    }
}

extension PaperItemsGrowth {
    /// 1.7 (docs/R1_7_CONTRACT.md §3.3): the deepest bottom of `page`'s items in the week's and the day's free memo
    /// (`extra`, their stored rects); nil on the month and the year (their memo does not grow on the screen) and when the
    /// memo has none. The one page lays its paper out again when this changes (an item pasted, moved, resized, deleted or
    /// brought by iCloud low in the memo); the ink's own growth goes the canvas's way as before.
    static func extraItemsBottom(of page: InkPage, kind: PageKind) -> CGFloat? {
        guard kind == .week || kind == .day, !page.unknownStrokes.isEmpty else { return nil }
        return PaperItems.items(in: page).filter { $0.cell == CellKey.extra.raw }.map { max(0, $0.rect.maxY) }.max()
    }
}

/// 1.7 (docs/R1_7_CONTRACT.md §3.1 row 2, §3.5): the paper seen now, where a paste goes. The frozen canvas tells the screen its
/// x, its zoom and its width (`PaperViewport`), never its y, so the screen reads the canvas on the screen itself: its bounds
/// (the content offset and the size) over its zoom, in the canvas's paper units (a joined window's band lu, as the viewport's
/// x). Without a canvas (before the first layout) the screen keeps its viewport's x and the page's top.
@MainActor
enum PaperSeen {
    /// The visible paper of a canvas whose bounds are `bounds` (origin: the content offset) at `zoom`; nil without a positive,
    /// finite zoom and size.
    static func visible(bounds: CGRect, zoom: CGFloat) -> CGRect? {
        guard zoom.isFinite, zoom > 0, bounds.width > 0, bounds.height > 0, bounds.minX.isFinite, bounds.minY.isFinite else {
            return nil
        }
        return CGRect(x: bounds.minX / zoom, y: bounds.minY / zoom, width: bounds.width / zoom, height: bounds.height / zoom)
    }

    /// The canvas on the screen (the largest canvas container in the active scene's key window) and its zoom; nil before one
    /// is laid out.
    static func onScreen() -> (visible: CGRect, zoom: CGFloat)? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let scene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
        guard let window = scene?.windows.first(where: \.isKeyWindow) ?? scene?.windows.first else { return nil }
        var best: InkCanvasContainerView?
        var bestArea: CGFloat = 0
        var stack: [UIView] = [window]
        while let view = stack.popLast() {
            if let container = view as? InkCanvasContainerView {
                let area = container.bounds.width * container.bounds.height
                if !container.isHidden, container.window != nil, area > bestArea {
                    best = container
                    bestArea = area
                }
                continue
            }
            stack.append(contentsOf: view.subviews)
        }
        guard let canvas = best?.canvasView, let seen = visible(bounds: canvas.bounds, zoom: canvas.zoomScale) else { return nil }
        return (seen, canvas.zoomScale)
    }
}
