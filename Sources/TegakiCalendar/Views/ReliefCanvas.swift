import CoreGraphics
import Layout
import SwiftUI
import UIKit

// 1.8 (docs/R1_8_CONTRACT.md §2 (the F rows), §2.1, §3.1, §3.2, §3.3, §3.15, §5.2 rows 1, 21 and 22; 0r-66, 0r-67; L295 2, 3; role F):
// the relief's answers on the canvas, in 1.7's form (`Views/PaperItemCanvas.swift`'s `withItems` and `PaperItemRouting`). The
// screen chains `.withEvents(…)` → `.withRelief(…)` → `.withItems(itemCanvas)` → `.id(…)`: 1.7's items decide first (an item's
// tap, a tap while an item is selected), then the relief (an event's or a day's card, or nothing after the Pencil), then the
// screen's own closures as before (the date frames, the paper). The four R8-1 properties of the frozen canvas are set only
// here, on the value, never as arguments of the screen's two `InkCanvasView` calls (the frozen `ZoomFitWiringTests` counts how
// those calls end; RF-49).

/// What the screen hands the canvas for the relief (`InkCanvasView.withRelief`).
@MainActor
struct ReliefCanvasWiring {
    /// What the paper draws in relief and the desk with it (R8-1 `paperRelief`; nil: today's flat paper).
    var paperRelief: ReliefStyle?
    /// The slab under a paper point at a zoom (R8-1 `reliefSlabAt`; `ReliefTap.slab`).
    var slabAt: (CGPoint, CGFloat) -> ReliefSlab?
    /// Hold then up on or off (R8-1 `reliefLiftMode`; `liftMode(…)`: off while read only and with 「指でも書く」 on, L295 2).
    var liftMode: ReliefLiftMode
    /// What the finger did on a slab (R8-1 `onReliefLift`).
    var onLift: (ReliefLiftEvent) -> Void
    /// Where a tap goes: the screen's `ReliefTap.target` with the window's watch of that tap (`PencilRecency.Snapshot`).
    var target: (CGPoint, CGFloat) -> ReliefTarget
    /// Opens what `target` answered: an event's or a day's card (true), nothing for `.quiet` (true); false otherwise (the
    /// screen's tap goes on).
    var open: (ReliefTarget) -> Bool
    /// 1.9: the tap is a writing finger's, whose next stroke may turn a card back (`LateStroke`): the tap's dot stays until then, and the
    /// screen takes it away (`PaperItemDragController.takeTapsDot`), as an item's.
    var keepsDot: () -> Bool = { false }
    /// The days' VoiceOver entries (`day:YYYY-MM-DD`, §3.15; role Y's `DayAccessibility`): before the events'.
    var daySpoken: [EventSpokenItem] = []
    /// The days' elements for their entries (role Y); the others go to the screen's maker as before.
    var makeDayElements: ([EventSpokenItem], CGFloat, UIView) -> [UIAccessibilityElement] = { _, _, _ in [] }

    /// Hold then up (§3.3, R8-5, L295 2): on only on a writable paper with 「指でも書く」 off, nothing over the paper (a card, a
    /// sheet, a question) and no item selected. The canvas itself does not look at read only: the screen hands `.off`. Off
    /// everywhere in a release without it (`ReliefFeatures.stopUp`, §8.5).
    static func liftMode(readOnly: Bool, allowFinger: Bool, covered: Bool, itemSelected: Bool) -> ReliefLiftMode {
        !ReliefFeatures.stopUp || readOnly || allowFinger || covered || itemSelected ? .off : .on
    }

    /// The prefix of a day's VoiceOver id (`day:YYYY-MM-DD`, §3.15).
    static let dayIdPrefix = "day:"

    /// The day of a `day:` entry's id; nil for any other id.
    static func day(of eventId: String) -> DayKey? {
        guard eventId.hasPrefix(dayIdPrefix) else { return nil }
        let rest = String(eventId.dropFirst(dayIdPrefix.count))
        guard let day = DayKey(ymd: rest), day.description == rest else { return nil }
        return day
    }
}

/// The composition of the canvas's closures (pure, so the tests read it without a canvas).
@MainActor
enum ReliefRouting {
    /// `tapLeavesPage`: a card's tap is a command (true), a quiet one is not (false); otherwise the screen's closure (today's
    /// `CalendarRootScreen.leavesPage`). `keepsDot`: false for a card too, its dot is the screen's to take.
    static func tapLeavesPage(base: @escaping (CGPoint, CGFloat) -> Bool, target: @escaping (CGPoint, CGFloat) -> ReliefTarget,
                              keepsDot: @escaping () -> Bool = { false }) -> (CGPoint, CGFloat) -> Bool {
        { point, zoom in
            ReliefTap.leavesPage(target(point, zoom)).map { $0 && !keepsDot() } ?? base(point, zoom)
        }
    }

    /// `onTap`: what `open` takes ends there; anything else is the screen's tap (1.5's `withEvents` composition included).
    static func onTap(base: @escaping (CGPoint, CGFloat) -> Void, target: @escaping (CGPoint, CGFloat) -> ReliefTarget,
                      open: @escaping (ReliefTarget) -> Bool) -> (CGPoint, CGFloat) -> Void {
        { point, zoom in
            if open(target(point, zoom)) { return }
            base(point, zoom)
        }
    }

    /// `eventSpoken`: the days first (the month's and the year's cells in order), then the events (1.7's items are added after
    /// them by `withItems`). Without days, the events' list as it was.
    static func spoken(days: [EventSpokenItem], events: [EventSpokenItem]) -> [EventSpokenItem] {
        days.isEmpty ? events : days + events
    }

    /// `makeEventElements`: the days' entries to the days' maker, the others to the screen's (1.7's items are taken out before
    /// this by `withItems`).
    static func elements(base: @escaping ([EventSpokenItem], CGFloat, UIView) -> [UIAccessibilityElement],
                         days: @escaping ([EventSpokenItem], CGFloat, UIView) -> [UIAccessibilityElement])
        -> ([EventSpokenItem], CGFloat, UIView) -> [UIAccessibilityElement] {
        { spoken, zoom, container in
            let mine = spoken.filter { ReliefCanvasWiring.day(of: $0.eventId) != nil }
            guard !mine.isEmpty else { return base(spoken, zoom, container) }
            let theirs = spoken.filter { ReliefCanvasWiring.day(of: $0.eventId) == nil }
            return days(mine, zoom, container) + base(theirs, zoom, container)
        }
    }
}

extension InkCanvasView {
    /// 1.8 (§2.1): the relief's answers on the canvas (after `withEvents`, before `withItems`). Sets the four R8-1 properties.
    @MainActor
    func withRelief(_ wiring: ReliefCanvasWiring) -> InkCanvasView {
        var canvas = self
        canvas.paperRelief = wiring.paperRelief
        canvas.reliefSlabAt = wiring.slabAt
        canvas.reliefLiftMode = wiring.liftMode
        canvas.onReliefLift = wiring.onLift
        canvas.tapLeavesPage = ReliefRouting.tapLeavesPage(base: tapLeavesPage, target: wiring.target, keepsDot: wiring.keepsDot)
        canvas.onTap = ReliefRouting.onTap(base: onTap, target: wiring.target, open: wiring.open)
        canvas.eventSpoken = ReliefRouting.spoken(days: wiring.daySpoken, events: eventSpoken)
        canvas.makeEventElements = ReliefRouting.elements(base: makeEventElements, days: wiring.makeDayElements)
        return canvas
    }
}
