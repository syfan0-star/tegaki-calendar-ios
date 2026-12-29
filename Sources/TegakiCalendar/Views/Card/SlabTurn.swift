import Layout
import UIKit

// 1.8 (docs/R1_8_CONTRACT.md §3.4, §3.16 3; int3): what makes a turning picture a slab: its side, seen only while it turns (as deep
// as the slab is thick on the paper), and the light. The light comes from above and in front, so a face that turns away from it darkens a
// little and comes back; as the card comes round, a band of light runs once over it.

/// How round the corners of a slab's picture are (pt), as the paper draws them, and the sides where the slab goes on under the header, the
/// band or the screen's edge: a corner there is not round.
struct SlabShape: Equatable {
    var corner: CGFloat = 0
    var cut: UIRectEdge = []
    /// The paper's slabs have circles' corners, the card Apple's.
    var curve: CALayerCornerCurve = .circular

    /// Is the corner at the left and at `edge` (top or bottom) round?
    func isRound(_ edge: UIRectEdge) -> Bool { corner > 0 && cut.isDisjoint(with: [.left, edge]) }

    private var corners: CACornerMask {
        var corners: CACornerMask = []
        if cut.isDisjoint(with: [.left, .top]) { corners.insert(.layerMinXMinYCorner) }
        if cut.isDisjoint(with: [.right, .top]) { corners.insert(.layerMaxXMinYCorner) }
        if cut.isDisjoint(with: [.left, .bottom]) { corners.insert(.layerMinXMaxYCorner) }
        if cut.isDisjoint(with: [.right, .bottom]) { corners.insert(.layerMaxXMaxYCorner) }
        return corners
    }

    @MainActor
    func round(_ layer: CALayer) {
        layer.cornerRadius = corner
        layer.cornerCurve = curve
        layer.maskedCorners = corners
    }

    /// Cuts the paper's picture to the slab: what the paper shows beside its round corners stays on the paper.
    @MainActor
    func cut(_ picture: UIView) {
        round(picture.layer)
        picture.layer.masksToBounds = corner > 0
    }
}

/// A picture with a side: the slab under the finger and as it turns, and the card on its way back. Turned by its own `transform3D`; its
/// layers keep their depth (`CATransformLayer`), so the side stands at right angles behind the face's left edge, the one that comes
/// towards the reader.
@MainActor
final class SlabPicture: UIView {
    override class var layerClass: AnyClass { CATransformLayer.self }

    let face: UIView
    private let side = CALayer()
    private let shade = UIView()
    /// The back of a face with round corners, as far behind it as the side is deep; the picture's shadow lies on it.
    private let back = UIView()

    /// `face` in place of itself: the same frame, untransformed. `depth`: how far the side goes back (pt; 0: none is drawn). `shape`: the
    /// face's round corners: the straight side ends where they begin (it would stand beside them like a post), the back goes round.
    init(_ face: UIView, depth: CGFloat, shape: SlabShape = SlabShape()) {
        self.face = face
        super.init(frame: face.frame)
        isUserInteractionEnabled = false
        face.frame = bounds
        back.frame = bounds
        back.backgroundColor = depth > 0 && shape.corner > 0 ? ReliefInk.slabSide : .clear
        back.layer.zPosition = -depth
        shape.round(back.layer)
        shape.round(shade.layer)
        addSubview(back)
        addSubview(face)
        shade.frame = bounds
        shade.backgroundColor = ReliefInk.shadowBrown
        shade.alpha = 0
        shade.isUserInteractionEnabled = false
        // A hair nearer than the face: two layers in one plane cut each other.
        shade.layer.zPosition = 0.01
        addSubview(shade)
        guard depth > 0 else { return }
        side.backgroundColor = ReliefInk.slabSide.cgColor
        let from = shape.isRound(.top) || MUT("RF-96.2") ? shape.corner : 0, to = bounds.height - (shape.isRound(.bottom) ? shape.corner : 0)
        side.bounds = CGRect(x: 0, y: 0, width: depth, height: max(0, to - from))
        side.anchorPoint = CGPoint(x: 1, y: 0.5)
        side.position = CGPoint(x: 0, y: (from + to) / 2)
        side.transform = CATransform3DMakeRotation(-.pi / 2, 0, 1, 0)
        layer.addSublayer(side)
    }

    required init?(coder: NSCoder) {
        nil
    }

    /// How far back the side goes, and how tall it is (pt; the tests).
    var depth: CGFloat { side.superlayer == nil ? 0 : side.bounds.width }
    var sideHeight: CGFloat { side.bounds.height }

    /// How dark the face is, turned by `degrees` (0: facing the light; 90: on its edge).
    func turned(_ degrees: CGFloat, plan: MotionPlan) {
        shade.alpha = Self.shade(degrees, plan: plan)
    }

    /// The strength of the dark over the face (0…1).
    var dark: CGFloat {
        get { shade.alpha }
        set { shade.alpha = newValue }
    }

    /// `layer`'s shadow goes on under the picture (the card's own is not in its picture); `shadow` 0 takes it away.
    func takeShadow(of layer: CALayer) {
        setShadow(layer.shadowColor, radius: layer.shadowRadius, offset: layer.shadowOffset, opacity: layer.shadowOpacity)
    }

    /// A shadow under the picture, on its back: the face is cut to its round corners, and would cut a shadow of its own away.
    func setShadow(_ color: CGColor?, radius: CGFloat, offset: CGSize, opacity: Float) {
        back.layer.shadowColor = color
        back.layer.shadowRadius = radius
        back.layer.shadowOffset = offset
        back.layer.shadowPath = UIBezierPath(roundedRect: bounds, cornerRadius: back.layer.cornerRadius).cgPath
        back.layer.shadowOpacity = opacity
    }

    var shadow: Float {
        get { back.layer.shadowOpacity }
        set { back.layer.shadowOpacity = newValue }
    }

    /// Stands still where its motion has brought it.
    func hold() {
        for layer in [layer, shade.layer, face.layer, back.layer] {
            if let shown = layer.presentation() {
                layer.transform = shown.transform
                layer.opacity = shown.opacity
                layer.shadowOpacity = shown.shadowOpacity
            }
            layer.removeAllAnimations()
        }
    }

    static func shade(_ degrees: CGFloat, plan: MotionPlan) -> CGFloat {
        plan.turnShade * sin(min(90, abs(degrees)) * .pi / 180)
    }
}

/// The light over a card as it comes round: the whole face a little dark, a bright band in it that runs across once, and it is gone when
/// the card lies flat. Over the card's contents, takes no touch, takes itself away.
@MainActor
final class SlabLight: UIView {
    private let band = CAGradientLayer()

    /// Runs once over `card` in `duration`. Nothing without a light in `plan`.
    static func run(over card: UIView, corner: CGFloat, plan: MotionPlan, duration: TimeInterval) {
        guard plan.lightSweep, plan.turnShade > 0, card.bounds.width > 0 else { return }
        let light = SlabLight(frame: card.bounds)
        light.layer.cornerRadius = corner
        light.layer.cornerCurve = .continuous
        card.addSubview(light)
        light.start(plan.turnShade, duration)
    }

    /// How strong the dark over `card` is now (0…1 of the plan's shade; 0 without a light).
    static func strength(over card: UIView) -> CGFloat {
        let light = card.subviews.last { $0 is SlabLight }
        return CGFloat(light?.layer.presentation()?.opacity ?? 0)
    }

    private override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        isAccessibilityElement = false
        clipsToBounds = true
        layer.addSublayer(band)
    }

    required init?(coder: NSCoder) {
        nil
    }

    private func start(_ shade: CGFloat, _ duration: TimeInterval) {
        // Three times as wide as the card: dark, the band, dark. It runs from the band before the left edge to the band past the right.
        let width = bounds.width
        let dark = ReliefInk.shadowBrown.withAlphaComponent(shade).cgColor, clear = ReliefInk.shadowBrown.withAlphaComponent(0).cgColor
        band.colors = [dark, dark, clear, dark, dark]
        band.locations = [0, 0.36, 0.5, 0.64, 1]
        band.startPoint = CGPoint(x: 0, y: 0.45)
        band.endPoint = CGPoint(x: 1, y: 0.55)
        band.frame = CGRect(x: -2 * width, y: 0, width: 3 * width, height: bounds.height)
        let run = CABasicAnimation(keyPath: "position.x")
        run.fromValue = band.position.x
        run.toValue = band.position.x + 2 * width
        run.duration = duration
        run.timingFunction = CAMediaTimingFunction(name: .easeOut)
        band.position.x += 2 * width
        band.add(run, forKey: "run")
        UIView.animate(withDuration: duration, delay: 0, options: [.curveEaseIn, .allowUserInteraction], animations: { self.alpha = 0 },
                       completion: { [weak self] _ in self?.removeFromSuperview() })
    }
}
