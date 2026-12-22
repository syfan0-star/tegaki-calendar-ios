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
    /// VoiceOver's entries are made (VoiceOver on, not the screenshot mode).
    var speaks: Bool
    /// Read only: the VoiceOver entries carry 「開く」 alone.
    var readOnly: Bool
}

/// The composition of the canvas's closures (pure, so the tests read it without a canvas).
@MainActor
enum PaperItemRouting {
    /// `eventAt`: the events' answer first, else the item under the point (an `EventHit` of kind `.item`, R1).
    static func eventAt(base: @escaping (CGPoint, CGFloat) -> EventHit?,
                        items: PaperItemDragController) -> (CGPoint, CGFloat) -> EventHit? {
        { point, zoom in
            base(point, zoom) ?? items.eventHit(at: point)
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
