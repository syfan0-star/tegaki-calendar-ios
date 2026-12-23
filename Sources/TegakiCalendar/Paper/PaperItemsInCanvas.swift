import Layout
import UIKit

// 1.7 (docs/R1_7_CONTRACT.md §3.10; the local run before D1): the handwriting over a dark picture.
//
// The container (`InkCanvasContainerView`, a frozen file) multiplies the whole canvas with the paper below it, so the words
// of the paper and of the events show through the marker. Over a dark photo the same blend makes every ink almost black. The
// blend belongs to the whole canvas and stays as it is; the dark pictures are handed to the canvas instead: they lie in it, as
// its first subview, under the ink, which is then drawn over them in its own colour, and the paper is white where they are, so
// that the blend leaves them as they are. Nothing changes anywhere else on the page, and nothing at all on a page without a
// dark picture.

/// Which picture is dark: ink multiplied with it would be hard to see. A picture as bright as paper — a PDF's white page, a photo
/// of a document — stays on the paper, where the marker lets its words through.
@MainActor
enum PaperInkGround {
    /// The mean brightness (0…1, of the sRGB values) from which a picture counts as paper.
    static let paperLike: CGFloat = 0.7
    /// One look for each picture (by its sha), not for each layer and size of it.
    private static var seen: [String: Bool] = [:]
    private static let seenLimit = 2_000

    /// Whether the picture `sha`, decoded as `image`, is dark.
    static func isDark(sha: String, image: CGImage) -> Bool {
        if let known = seen[sha] { return known }
        let dark = isDark(image)
        if seen.count >= seenLimit { seen = [:] }
        seen[sha] = dark
        return dark
    }

    static func isDark(_ image: CGImage) -> Bool {
        brightness(of: image).map { $0 < paperLike } ?? true
    }

    /// The mean brightness of `image` (made 16 × 16 px: a few ms for the largest picture the paper decodes); nil: not drawn.
    static func brightness(of image: CGImage) -> CGFloat? {
        let side = 16
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let ctx = CGContext(data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4, space: space,
                                  bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return nil }
        ctx.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
        ctx.fill(CGRect(x: 0, y: 0, width: side, height: side))
        ctx.interpolationQuality = .medium
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: side, height: side))
        guard let data = ctx.data else { return nil }
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        var sum: CGFloat = 0
        for i in 0..<(side * side) {
            sum += 0.2126 * CGFloat(bytes[i * 4]) + 0.7152 * CGFloat(bytes[i * 4 + 1]) + 0.0722 * CGFloat(bytes[i * 4 + 2])
        }
        return sum / CGFloat(side * side) / 255
    }
}

/// The dark pictures of a `PaperView` in its canvas (`PaperItemsStage.inCanvas`). For each: a white layer over its place on the
/// paper (`white`, the view's top layer), and in `host` a layer cut to the picture's frame with the picture and the items that lie
/// over it, then the part of the events over the picture. `host` has the paper view's window: it stays with the canvas's
/// content while the paper scrolls and is stretched with the window during a pinch (`follow`).
@MainActor
final class PaperItemsInCanvas {
    /// An image view without an image: the canvas's coordinator looks for the subview to zoom among the canvas's subviews (the
    /// first of PencilKit's, else the first that is not an image view), so this one is never taken for it.
    let host = UIImageView()
    let white = CALayer()

    /// One picture: the layer cut to it, its white place, the copies of the item layers in it and the events over it.
    private final class Window {
        let cut = CALayer()
        let white = CALayer()
        let events = PaperEventsLayer()
        var copies: [String: PaperItemLayer] = [:]
    }

    private var windows: [String: Window] = [:]
    /// The lasso's picture of the strokes being moved (`InkOverlayView`): drawn over a dark picture as the ink is, so without its
    /// own blend while one is here.
    private weak var moved: CALayer?
    private var movedBlend: Any?

    init() {
        host.isUserInteractionEnabled = false
        host.accessibilityElementsHidden = true
        host.clipsToBounds = true
        // Under the ink whatever subviews PencilKit adds later.
        host.layer.zPosition = -1
        white.actions = PaperItemLayerActions.none
    }

    /// The layers cut to the pictures, bottom first (for the tests).
    var cuts: [CALayer] { host.layer.sublayers ?? [] }

    /// The events drawn again (`PaperItemsStage.redrawEvents`).
    func redrawEvents() {
        for window in windows.values { window.events.setNeedsDisplay() }
    }

    /// Lays the pictures out after the item layers `items` (bottom first; `PaperItemsStage.layout`, whose transaction has the
    /// implicit animations off).
    func layout(in view: PaperView, items: [PaperItemLayer]) {
        let bounds = view.bounds
        let dark = items.filter { $0.isDark && $0.frame.intersects(bounds) }
        guard !dark.isEmpty, let container = view.superview as? InkCanvasContainerView else {
            detach()
            return
        }
        if host.superview !== container.canvasView { container.canvasView.insertSubview(host, at: 0) }
        if white.superlayer !== view.layer { view.layer.addSublayer(white) }
        if white.frame != bounds { white.frame = bounds }
        takeTheBlend(from: container.overlayView)
        follow(view)

        let zoom = max(view.zoomScale, 0.01)
        let scale = view.contentScaleFactor
        let corner = PaperItemStyle.corner * zoom
        let origin = view.contentWindow.origin
        let events = view.eventsPartFrames().map {
            CGRect(x: $0.minX * zoom - origin.x, y: $0.minY * zoom - origin.y, width: $0.width * zoom, height: $0.height * zoom)
                .intersection(bounds)
        }
        var kept: [String: Window] = [:]
        var cuts: [CALayer] = []
        var whites: [CALayer] = []
        for (index, item) in items.enumerated() where item.isDark && item.frame.intersects(bounds) {
            guard let key = item.placement?.key else { continue }
            let window = windows[key] ?? Self.makeWindow()
            kept[key] = window
            let frame = item.frame
            if window.cut.frame != frame { window.cut.frame = frame }
            if window.white.frame != frame { window.white.frame = frame }
            if window.white.cornerRadius != corner { window.white.cornerRadius = corner }
            cuts.append(window.cut)
            whites.append(window.white)
            // The picture, then what lies over it (another dark picture has its own layer above).
            var copies: [String: PaperItemLayer] = [:]
            var ordered: [PaperItemLayer] = []
            for (other, above) in items.enumerated() where other == index || (other > index && !above.isDark) {
                guard !above.isHidden, let placement = above.placement else { continue }
                let whole = CGRect(origin: CGPoint(x: above.frame.minX + above.drawOffset.x, y: above.frame.minY + above.drawOffset.y),
                                   size: above.itemSize)
                guard whole.intersects(frame) else { continue }
                let copy = window.copies[placement.key] ?? PaperItemLayer()
                copies[placement.key] = copy
                let picture: PaperItemLayer.Picture
                if let image = above.shownImage {
                    picture = .image(image)
                } else if let status = above.placeholderStatus {
                    picture = .missing(status)
                } else {
                    picture = .none
                }
                let seen = frame.intersection(bounds)
                copy.update(placement, frame: whole.offsetBy(dx: -frame.minX, dy: -frame.minY),
                            window: seen.offsetBy(dx: -frame.minX, dy: -frame.minY), zoom: zoom, scale: scale, picture: picture, over: true)
                ordered.append(copy)
            }
            window.copies = copies
            // The events over the picture, in a layer around them (so never bigger than the window), cut to it.
            var rect = CGRect.null
            for event in events where event.intersects(frame) { rect = rect.union(event.intersection(frame)) }
            if rect.isEmpty {
                window.events.part = nil
                window.events.contents = nil
                Self.set(ordered, in: window.cut)
                continue
            }
            let part = rect.integral
            let place = part.offsetBy(dx: -frame.minX, dy: -frame.minY)
            window.events.paper = view
            if window.events.frame != place { window.events.frame = place }
            if window.events.part != part || window.events.contentsScale != scale {
                window.events.part = part
                window.events.contentsScale = scale
                window.events.setNeedsDisplay()
            }
            Self.set(ordered + [window.events], in: window.cut)
        }
        windows = kept
        Self.set(whites, in: white)
        Self.set(cuts, in: host.layer)
    }

    /// `host` over the paper view's window, in the canvas's content (where `PaperView.show` puts the view on the screen).
    func follow(_ view: PaperView) {
        guard host.superview != nil else { return }
        let window = view.contentWindow
        let s = view.transform.a
        if host.bounds.size != window.size { host.bounds = CGRect(origin: .zero, size: window.size) }
        if host.transform != view.transform { host.transform = view.transform }
        let center = CGPoint(x: window.midX * s, y: window.midY * s)
        if host.center != center { host.center = center }
    }

    /// Everything as without a dark picture.
    func detach() {
        if let moved, let movedBlend { moved.compositingFilter = movedBlend }
        moved = nil
        movedBlend = nil
        guard host.superview != nil || !windows.isEmpty else { return }
        host.removeFromSuperview()
        white.removeFromSuperlayer()
        host.layer.sublayers = nil
        white.sublayers = nil
        windows = [:]
    }

    private func takeTheBlend(from overlay: UIView) {
        guard moved == nil, let layer = overlay.layer.sublayers?.first(where: { $0.compositingFilter != nil }) else { return }
        moved = layer
        movedBlend = layer.compositingFilter
        layer.compositingFilter = nil
    }

    private static func makeWindow() -> Window {
        let window = Window()
        window.cut.actions = PaperItemLayerActions.none
        window.cut.masksToBounds = true
        window.white.actions = PaperItemLayerActions.none
        window.white.backgroundColor = UIColor.white.cgColor
        return window
    }

    private static func set(_ sublayers: [CALayer], in layer: CALayer) {
        if (layer.sublayers ?? []).map(ObjectIdentifier.init) != sublayers.map(ObjectIdentifier.init) {
            layer.sublayers = sublayers.isEmpty ? nil : sublayers
        }
    }
}
