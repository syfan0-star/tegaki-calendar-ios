import SwiftUI
import UIKit

// 1.7 (docs/R1_7_CONTRACT.md §3.1 rows 12 and 13, §3.2's R0 and R5, §3.10's 「選んだ時」, §5.4 ItemHandlesTests, §5.5 tests 2
// and 3; 0q-6): the four corners of the selected item. They lie over the paper in the overlay's layer (where
// `EventDragOverlay` floats), not in the frozen canvas (whose `selectionPart` stays the events'): a UIKit view, because
// SwiftUI's drag also takes the Apple Pencil — the grip's way (`PaletteGripView.PanView`, the same pan, gate, 10 pt start
// and cancel, not copied).
//
// - Each corner is a white dot with a blue rim, 12 pt (`ItemHandles.dotSide`), whose target is 44 × 44 pt centred on the
//   corner (`ItemHandles.targetSide`); a thin light-blue ring goes round the item (§3.10). Where two targets overlap (an
//   item smaller than 44 pt), the nearest corner takes the touch.
// - Only a finger, a trackpad or a mouse drag a corner (`ItemHandles.allowedTouchTypes`, the grip's). The Apple Pencil on a
//   corner ends the selection (`onPencil`; that one stroke is not written — the known small limit of §3.2's R5).
// - The drag reports its corner and the touch's point in this view's own coordinates (those of `itemFrame`): the screen's
//   `PaperItemDragController` keeps the ratio of a photo or a PDF, the width only of a label, 44 pt at least, the page's
//   width at most (§3.1 row 13). A new `cancelTrigger` ends a running drag (a second finger, a pinch, a sheet, the
//   background), which then puts the item back (`onCancelled`).
// - Everywhere else the view lets the touch through to the paper (a tap outside clears the selection there).
// - The corners are the UI tests' elements (`item.handle.tl|tr|bl|br`, §7.1). VoiceOver does not read them while it runs: an
//   item's own element has 「大きくする」「小さくする」 (§3.13), the same work without a drag.

/// A corner of the selected item.
enum ItemHandleCorner: String, CaseIterable, Sendable {
    case tl, tr, bl, br

    /// The corner that stays where it is while this one is dragged.
    var opposite: ItemHandleCorner {
        switch self {
        case .tl: return .br
        case .tr: return .bl
        case .bl: return .tr
        case .br: return .tl
        }
    }

    /// The corner's point of `rect`.
    func point(of rect: CGRect) -> CGPoint {
        switch self {
        case .tl: return CGPoint(x: rect.minX, y: rect.minY)
        case .tr: return CGPoint(x: rect.maxX, y: rect.minY)
        case .bl: return CGPoint(x: rect.minX, y: rect.maxY)
        case .br: return CGPoint(x: rect.maxX, y: rect.maxY)
        }
    }

    /// The UI tests' handle (§7.1: `item.handle.<tl|tr|bl|br>`).
    var identifier: String { "item.handle.\(rawValue)" }
}

/// The corners' sizes and rules, pure (ItemHandlesTests).
enum ItemHandles {
    /// The dot's side (pt): a white circle with a blue rim.
    static let dotSide: CGFloat = 12
    /// The touch target's side (pt), centred on the corner.
    static let targetSide: CGFloat = 44
    /// The dot's rim and the ring round the item (pt).
    static let rimWidth: CGFloat = 1.5
    static let ringWidth: CGFloat = 2
    /// The ring's light blue (the system blue at this opacity).
    static let ringOpacity: CGFloat = 0.35
    /// The touches that drag a corner: a finger, a trackpad, a mouse (the grip's). Not the Apple Pencil (R0).
    static let allowedTouchTypes: [UITouch.TouchType] = PaletteGripView.allowedTouchTypes

    /// The 44 × 44 target of `corner` of the item at `rect`.
    static func targetFrame(_ corner: ItemHandleCorner, of rect: CGRect) -> CGRect {
        let center = corner.point(of: rect)
        return CGRect(x: center.x - targetSide / 2, y: center.y - targetSide / 2, width: targetSide, height: targetSide)
    }

    /// The 12 pt dot of `corner`.
    static func dotFrame(_ corner: ItemHandleCorner, of rect: CGRect) -> CGRect {
        let center = corner.point(of: rect)
        return CGRect(x: center.x - dotSide / 2, y: center.y - dotSide / 2, width: dotSide, height: dotSide)
    }

    /// The corner whose target holds `point`, the nearest when targets overlap; nil elsewhere (the touch goes to the paper).
    static func corner(at point: CGPoint, of rect: CGRect) -> ItemHandleCorner? {
        guard rect.width.isFinite, rect.height.isFinite, !rect.isNull else { return nil }
        var best: (corner: ItemHandleCorner, distance: CGFloat)?
        for corner in ItemHandleCorner.allCases where targetFrame(corner, of: rect).contains(point) {
            let c = corner.point(of: rect)
            let distance = hypot(point.x - c.x, point.y - c.y)
            if best == nil || distance < best!.distance { best = (corner, distance) }
        }
        return best?.corner
    }

    /// Does a touch of `type` drag a corner?
    static func drags(_ type: UITouch.TouchType) -> Bool {
        allowedTouchTypes.contains(type)
    }
}

/// The four corners over the paper (§3.1 row 12). `itemFrame` nil: nothing is shown and every touch goes through.
struct ItemHandlesView: UIViewRepresentable {
    /// The selected item's frame in this view's coordinates; nil: no selection.
    var itemFrame: CGRect?
    /// May a drag begin now (the palm rule, the screen's)?
    var mayBegin: () -> Bool
    /// A corner's drag started (10 pt from where the finger came down), at this point.
    var onBegan: (ItemHandleCorner, CGPoint) -> Void
    /// The finger moved.
    var onChanged: (ItemHandleCorner, CGPoint) -> Void
    /// The finger lifted: the new size is kept.
    var onEnded: (ItemHandleCorner, CGPoint) -> Void
    /// The drag was ended without a drop (`cancelTrigger`, the system, the view's removal): the item goes back.
    var onCancelled: (ItemHandleCorner) -> Void
    /// The Apple Pencil touched a corner: the selection ends.
    var onPencil: () -> Void
    /// A new value ends a running drag (the value at creation ends nothing).
    var cancelTrigger: Int

    func makeUIView(context: Context) -> HandlesView {
        let view = HandlesView(frame: .zero)
        view.lastCancelTrigger = cancelTrigger
        view.configure(self)
        return view
    }

    func updateUIView(_ view: HandlesView, context: Context) {
        view.configure(self)
        view.apply(cancelTrigger: cancelTrigger)
    }

    static func dismantleUIView(_ view: HandlesView, coordinator: ()) {
        view.cancelDrags()
    }

    /// The overlay: the ring and the four corners; touches elsewhere go through. Internal so the tests drive it without
    /// SwiftUI.
    final class HandlesView: UIView {
        private(set) var itemFrame: CGRect?
        private(set) var handles: [ItemHandleCorner: HandleView] = [:]
        private let ring = CAShapeLayer()
        var lastCancelTrigger = 0
        var onPencil: () -> Void = {}

        override init(frame: CGRect) {
            super.init(frame: frame)
            backgroundColor = .clear
            // The view is as big as the canvas: the ring and the dots of an item scrolled past the canvas's edge pass below the
            // date row that stands still there, as the item does.
            clipsToBounds = true
            ring.fillColor = nil
            ring.strokeColor = UIColor.systemBlue.withAlphaComponent(ItemHandles.ringOpacity).cgColor
            ring.lineWidth = ItemHandles.ringWidth
            layer.addSublayer(ring)
            for corner in ItemHandleCorner.allCases {
                let handle = HandleView(corner: corner)
                handle.isHidden = true
                addSubview(handle)
                handles[corner] = handle
            }
        }

        required init?(coder: NSCoder) {
            nil
        }

        /// Takes the representable's frame and closures.
        func configure(_ view: ItemHandlesView) {
            onPencil = view.onPencil
            for (corner, handle) in handles {
                handle.takeDrag(
                    mayBegin: view.mayBegin,
                    onBegan: { [weak self] point in self.map { view.onBegan(corner, $0.convert(point, from: nil)) } },
                    onChanged: { [weak self] point, _ in self.map { view.onChanged(corner, $0.convert(point, from: nil)) } },
                    onEnded: { [weak self] point, _ in self.map { view.onEnded(corner, $0.convert(point, from: nil)) } },
                    onCancelled: { view.onCancelled(corner) },
                    onMove: { _ in }, moveTargets: [])
                handle.onPencil = { [weak self] in self?.onPencil() }
            }
            show(view.itemFrame)
        }

        /// Shows the corners and the ring at `frame` (nil hides them and ends a running drag).
        func show(_ frame: CGRect?) {
            guard frame != itemFrame else { return }
            itemFrame = frame
            let spoken = !UIAccessibility.isVoiceOverRunning
            for (corner, handle) in handles {
                if let frame {
                    handle.frame = ItemHandles.targetFrame(corner, of: frame)
                    handle.isHidden = false
                    handle.isAccessibilityElement = spoken
                } else {
                    handle.cancelDrag()
                    handle.isHidden = true
                }
            }
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            ring.path = frame.map { UIBezierPath(roundedRect: $0, cornerRadius: 2).cgPath }
            CATransaction.commit()
        }

        /// A new trigger ends every running drag; the same value does nothing.
        func apply(cancelTrigger: Int) {
            guard cancelTrigger != lastCancelTrigger else { return }
            lastCancelTrigger = cancelTrigger
            cancelDrags()
        }

        func cancelDrags() {
            for handle in handles.values {
                handle.cancelDrag()
            }
        }

        /// Only the corners take touches (the nearest where targets overlap); everything else goes to the paper.
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            guard let itemFrame, !isHidden, isUserInteractionEnabled, bounds.contains(point),
                  let corner = ItemHandles.corner(at: point, of: itemFrame) else { return nil }
            return handles[corner]
        }
    }

    /// One corner: the grip's pan (`PanView`) and the dot.
    final class HandleView: PaletteGripView.PanView {
        let corner: ItemHandleCorner
        var onPencil: () -> Void = {}
        private let dot = UIView()

        init(corner: ItemHandleCorner) {
            self.corner = corner
            super.init(frame: .zero)
            dot.backgroundColor = .white
            dot.layer.borderColor = UIColor.systemBlue.cgColor
            dot.layer.borderWidth = ItemHandles.rimWidth
            dot.layer.cornerRadius = ItemHandles.dotSide / 2
            dot.layer.shadowColor = UIColor.black.cgColor
            dot.layer.shadowOpacity = 0.18
            dot.layer.shadowRadius = 1.5
            dot.layer.shadowOffset = CGSize(width: 0, height: 0.5)
            dot.isUserInteractionEnabled = false
            addSubview(dot)
            accessibilityIdentifier = corner.identifier
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) {
            nil
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            let side = ItemHandles.dotSide
            dot.frame = CGRect(x: (bounds.width - side) / 2, y: (bounds.height - side) / 2, width: side, height: side)
        }

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
            for touch in touches {
                noteTouch(touch.type)
            }
            super.touchesBegan(touches, with: event)
        }

        /// A touch came down on the corner (internal: the tests stand in for UIKit with it): the Apple Pencil ends the
        /// selection; a finger and a pointer are the pan's.
        func noteTouch(_ type: UITouch.TouchType) {
            if type == .pencil {
                onPencil()
            }
        }
    }
}
