import Layout
import UIKit

// 1.8 (docs/R1_8_CONTRACT.md §3.12, §3.13): the shadow of the relief paper's slabs, and the small pictures they are drawn with.
//
// - The shadow begins at the slab's lower edge, where it is darkest, and fades out evenly: no gap under the side band, no hard
//   end (`ReliefShade`). It is a little weaker beside the slab and there is none above it (the light comes from above). It is
//   worked out pixel by pixel from the distance to the slab, not blurred, so its reach is known to the pixel: what is drawn again
//   and what 1.7's small pictures of events hold (`PaperEventsSplit`) follow from `ReliefShade.place`.
// - A slab lies on whole pixels (`ReliefPixels`) and is put together from a small prepared picture (`ReliefPicture`): its corners,
//   a piece of each edge laid side by side, and plain fills of the face between them. The same picture serves every slab of a
//   level at a zoom. A page of slabs costs little more than the flat one: no path as big as the window, no clip, no blur.
// - The pictures are few and small: `ReliefPictures.limit` bytes at most, the ones used last.

/// The shadow of a slab: how far below its lower edge it is gone, and how dark it is right at the edge (the alpha of
/// `ReliefInk.shadowBrown`).
struct ReliefShade: Hashable {
    var reach: CGFloat
    var strength: CGFloat

    /// How dark it is at `t` of its way out: full at the edge, gone at 1, without a step at either end.
    static func fade(_ t: CGFloat) -> CGFloat {
        guard t < 1 else { return 0 }
        let rest = 1 - max(0, t)
        return rest * rest
    }

    /// The slab that casts it is this much narrower on either side than the one that is seen: at its sides the shadow is weaker.
    var inset: CGFloat { reach * 0.4 }

    /// How far beside the slab it is gone.
    var side: CGFloat { reach - inset }

    /// The alpha at `point`, for a slab of `size` at (0, 0) with corners of `corner`; under the slab as if it were not there.
    func alpha(at point: CGPoint, under size: CGSize, corner: CGFloat) -> CGFloat {
        guard reach > 0 else { return 0 }
        // The shape that casts it begins `reach` below the slab's top, so nothing shows above.
        let inset = min(inset, size.width / 4), top = min(reach, size.height / 2)
        let half = CGSize(width: size.width / 2 - inset, height: (size.height - top) / 2)
        let r = max(0, min(corner, half.width, half.height))
        let x = abs(point.x - size.width / 2) - (half.width - r), y = abs(point.y - (top + half.height)) - (half.height - r)
        let distance = hypot(max(x, 0), max(y, 0)) + min(max(x, y), 0) - r
        return strength * Self.fade(distance / reach)
    }

    /// Where it falls: around `slab`, below and beside it. `slack`: what laying the slab on whole pixels can add.
    func place(under slab: CGRect, slack: CGFloat = 0) -> CGRect {
        CGRect(x: slab.minX - side - slack, y: slab.minY - slack, width: slab.width + 2 * (side + slack), height: slab.height + reach + 2 * slack)
    }
}

extension ReliefShade {
    /// Draws it under `slab` (units, as the shade is), inside `ReliefPixels.paint`; what the slab covers is left out.
    @MainActor
    func draw(under slab: CGRect, corner: CGFloat, in pixels: ReliefPixels, visible: CGRect) {
        guard reach > 0, strength > 0, slab.width > 0, slab.height > 0 else { return }
        let place = pixels.pixels(slab), scale = pixels.scale
        let look = ReliefPicture.look(corner: min(corner * scale, place.width / 2, place.height / 2),
                                      shade: ReliefShade(reach: min(reach * scale, place.height / 2), strength: strength), slab: nil, size: place.size)
        ReliefPictures.picture(look).draw(place, in: pixels, visible: visible)
    }
}

/// The device's pixels under a context that draws in paper units: where a slab's edges lie on whole ones. The page, a small
/// picture of some of its events and a mended place of it lie a whole number of pixels apart (`PaperPixelGrid`), so an edge is
/// rounded the same way in each.
@MainActor
struct ReliefPixels {
    let ctx: CGContext
    /// Pixels a unit.
    let scale: CGFloat
    /// The units' (0, 0) in pixels, counted down from the device's first row.
    private let origin: CGPoint
    private let toDevice: CGAffineTransform
    /// The device counts its rows upwards (every context UIKit makes).
    private let upwards: Bool

    /// An edge this near the middle of a pixel goes inwards on either side (`PaperPixelGrid.pixels` has the same hair).
    private static let hair: CGFloat = 0.002

    init(_ ctx: CGContext) {
        self.ctx = ctx
        toDevice = ctx.userSpaceToDeviceSpaceTransform
        upwards = toDevice.d < 0
        scale = max(abs(toDevice.a), 0.0001)
        origin = CGPoint(x: toDevice.tx, y: upwards ? -toDevice.ty : toDevice.ty)
    }

    private func low(_ v: CGFloat, _ o: CGFloat) -> CGFloat { (v * scale + o + 0.5 + Self.hair).rounded(.down) }
    private func high(_ v: CGFloat, _ o: CGFloat) -> CGFloat { (v * scale + o - 0.5 - Self.hair).rounded(.up) }

    /// `rect` (units) with its edges on the nearest pixels' edges, in pixels; at least one pixel each way.
    func pixels(_ rect: CGRect) -> CGRect {
        let x = low(rect.minX, origin.x), y = low(rect.minY, origin.y)
        return CGRect(x: x, y: y, width: max(1, high(rect.maxX, origin.x) - x), height: max(1, high(rect.maxY, origin.y) - y))
    }

    /// The pixels that hold `rect` (units).
    func covering(_ rect: CGRect) -> CGRect {
        CGRect(x: rect.minX * scale + origin.x, y: rect.minY * scale + origin.y, width: rect.width * scale, height: rect.height * scale).integral
    }

    /// `rect` (pixels) in units.
    func units(_ rect: CGRect) -> CGRect {
        CGRect(x: (rect.minX - origin.x) / scale, y: (rect.minY - origin.y) / scale, width: rect.width / scale, height: rect.height / scale)
    }

    /// `rect` (units) with its edges on the nearest pixels' edges, in units.
    func snapped(_ rect: CGRect) -> CGRect { units(pixels(rect)) }

    /// `y` (units) on the edge of the pixel row at or below it.
    func rowBelow(_ y: CGFloat) -> CGFloat { ((y * scale + origin.y - Self.hair).rounded(.up) - origin.y) / scale }

    /// `y` (units) on the edge of the pixel row at or above it.
    func rowAbove(_ y: CGFloat) -> CGFloat { ((y * scale + origin.y + Self.hair).rounded(.down) - origin.y) / scale }

    /// `body` draws in pixels, through the two functions below.
    func paint(_ body: () -> Void) {
        ctx.saveGState()
        ctx.concatenate(toDevice.inverted())
        ctx.interpolationQuality = .none
        body()
        ctx.restoreGState()
    }

    /// Inside `paint`: `rect` (pixels) in the current fill colour.
    func fill(_ rect: CGRect) {
        ctx.fill(upwards ? CGRect(x: rect.minX, y: -rect.maxY, width: rect.width, height: rect.height) : rect)
    }

    /// The radii of a rectangle's corners (px).
    struct Corners: Equatable {
        var topLeft: CGFloat
        var topRight: CGFloat
        var bottomRight: CGFloat
        var bottomLeft: CGFloat

        func grown(by d: CGFloat) -> Corners {
            Corners(topLeft: topLeft + d, topRight: topRight + d, bottomRight: bottomRight + d, bottomLeft: bottomLeft + d)
        }
    }

    /// Inside `paint`: a line `width` wide along `rect` (pixels, the middle of the line) in the current stroke colour.
    func stroke(_ rect: CGRect, corners: Corners, width: CGFloat) {
        func at(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: upwards ? -y : y) }
        let path = CGMutablePath()
        path.move(to: at(rect.minX, rect.midY))
        path.addArc(tangent1End: at(rect.minX, rect.minY), tangent2End: at(rect.midX, rect.minY), radius: corners.topLeft)
        path.addArc(tangent1End: at(rect.maxX, rect.minY), tangent2End: at(rect.maxX, rect.midY), radius: corners.topRight)
        path.addArc(tangent1End: at(rect.maxX, rect.maxY), tangent2End: at(rect.midX, rect.maxY), radius: corners.bottomRight)
        path.addArc(tangent1End: at(rect.minX, rect.maxY), tangent2End: at(rect.minX, rect.midY), radius: corners.bottomLeft)
        path.closeSubpath()
        ctx.setLineWidth(width)
        ctx.addPath(path)
        ctx.strokePath()
    }

    /// Inside `paint`: from here on only what lies in `place` and not in `hole` (pixels) is drawn.
    func clip(outside hole: CGRect, in place: CGRect) {
        for rect in [place.union(hole), hole] { ctx.addRect(upwards ? CGRect(x: rect.minX, y: -rect.maxY, width: rect.width, height: rect.height) : rect) }
        ctx.clip(using: .evenOdd)
    }

    /// Inside `paint`: `image`, one of its pixels on each of `rect`'s.
    func draw(_ image: CGImage, in rect: CGRect) {
        if upwards {
            ctx.draw(image, in: CGRect(x: rect.minX, y: -rect.maxY, width: rect.width, height: rect.height))
        } else {
            ctx.saveGState()
            ctx.translateBy(x: 0, y: rect.minY + rect.maxY)
            ctx.scaleBy(x: 1, y: -1)
            ctx.draw(image, in: rect)
            ctx.restoreGState()
        }
    }
}

/// The rounded face of an event's slab. A big one is filled and stroked in three: its rounded ends as paths, the straight part
/// between them, on whole pixels, as plain rectangles (a path costs by its whole area, each further call a little).
@MainActor
struct ReliefPlate {
    let rect: CGRect
    let corner: CGFloat
    let path: CGPath
    /// The rows between which its sides are straight; nil: drawn in one.
    private let straight: (from: CGFloat, to: CGFloat)?

    /// Worth it from this many pixels, and rows between the ends.
    private static let leastArea: CGFloat = 48_000
    private static let leastRows: CGFloat = 16

    init(_ rect: CGRect, corner: CGFloat, pixels: ReliefPixels) {
        self.rect = rect
        self.corner = max(0, min(corner, rect.width / 2, rect.height / 2))
        path = CGPath(roundedRect: rect, cornerWidth: self.corner, cornerHeight: self.corner, transform: nil)
        let from = pixels.rowBelow(rect.minY + self.corner), to = pixels.rowAbove(rect.maxY - self.corner)
        let isBig = rect.width * rect.height * pixels.scale * pixels.scale >= Self.leastArea && (to - from) * pixels.scale >= Self.leastRows
        straight = isBig ? (from, to) : nil
    }

    /// The rounded end at the top (down to `row`) or at the bottom (up to it), open at `row`.
    private func end(_ edge: CGFloat, _ row: CGFloat) -> CGPath {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: rect.minX, y: row))
        path.addArc(tangent1End: CGPoint(x: rect.minX, y: edge), tangent2End: CGPoint(x: rect.midX, y: edge), radius: corner)
        path.addArc(tangent1End: CGPoint(x: rect.maxX, y: edge), tangent2End: CGPoint(x: rect.maxX, y: row), radius: corner)
        path.addLine(to: CGPoint(x: rect.maxX, y: row))
        return path
    }

    /// In the current fill colour.
    func fill(_ ctx: CGContext) {
        guard let (from, to) = straight else {
            ctx.addPath(path)
            ctx.fillPath()
            return
        }
        for end in [end(rect.minY, from), end(rect.maxY, to)] {
            ctx.addPath(end)
            ctx.fillPath()
        }
        ctx.fill(CGRect(x: rect.minX, y: from, width: rect.width, height: to - from))
    }

    /// Its edge, `width` wide, in the current stroke colour and the same fill colour.
    func stroke(_ ctx: CGContext, width: CGFloat) {
        ctx.setLineWidth(width)
        guard let (from, to) = straight else {
            ctx.addPath(path)
            ctx.strokePath()
            return
        }
        for end in [end(rect.minY, from), end(rect.maxY, to)] {
            ctx.addPath(end)
            ctx.strokePath()
        }
        for x in [rect.minX, rect.maxX] { ctx.fill(CGRect(x: x - width / 2, y: from, width: width, height: to - from)) }
    }
}

/// A slab of any size in a few small pieces, in whole pixels: its corners as they are, its edges as strips laid side by side, the
/// face between them as a plain fill; the shadow is in the pieces. Or the shadow alone (an event's slab has its own colours).
@MainActor
final class ReliefPicture {
    /// What a picture shows, in pixels: two slabs with the same one are drawn with the same picture.
    struct Look: Hashable {
        /// The slab over its shadow: its measures in pixels, its colours as `ReliefPicture.packed` has them.
        struct Slab: Hashable {
            /// The side band's height.
            var thickness: CGFloat
            var face: UInt32
            var side: UInt32
            /// The line around the face; 0 wide: none.
            var edge: UInt32
            var edgeWidth: CGFloat
            /// How far outside the face the middle of that line lies.
            var edgeShift: CGFloat = 0
            /// The light at the face's top.
            var light: CGFloat = 0
            /// The event's own colour down the left of the face.
            var stripe: UInt32 = 0
            var stripeWidth: CGFloat = 0
            /// The corners that are square (`UIRectCorner`), for a bar or a chip, whose others have the paper's curve
            /// (`PaperText.roundedPath`); nil: a day's slab.
            var square: UInt?
        }

        var corner: CGFloat
        var shade: ReliefShade
        /// nil: the shadow alone.
        var slab: Slab?
        /// The slab's size where it is too small to be put together from corners and strips, or small enough to be one piece; nil: any.
        var width: Int?
        var height: Int?
    }

    /// Where a piece lies along one side of the slab's place: this far from its beginning or its end, or all the way between.
    private enum Span {
        case fromStart(Int)
        case fromEnd(Int)
        case between(start: Int, end: Int)
    }

    private struct Piece {
        var image: CGImage
        var x: Span
        var y: Span
    }

    private struct Fill {
        var x: Span
        /// Its width where it does not lie between the two ends.
        var width = 0
        var y: Span
    }

    /// Strips are this long and laid side by side (px).
    private static let strip = 256
    /// A slab of so few pixels is one piece: fewer pieces to lay for a little more memory. The size of a bigger one is not in its look,
    /// or a full page in eight colours would need more pictures than `ReliefPictures` keeps, and make them again at every draw.
    static let wholeArea = 8_192

    /// How far the picture reaches out of the slab (px).
    let left: Int
    let top: Int
    let right: Int
    let bottom: Int
    private let pieces: [Piece]
    private let fills: [Fill]
    private let face: CGColor?
    /// The memory of its pieces.
    let bytes: Int
    /// Strips cut to the length left at the end (no memory of their own).
    private var cuts: [Cut: CGImage] = [:]

    private struct Cut: Hashable {
        var piece: Int
        var width: Int
        var height: Int
    }

    /// How much of a slab of `look` its corners take, without what lies out of it: the pieces between them are the same all along.
    private static func corners(_ look: Look) -> (side: Int, top: Int, bottom: Int) {
        let r = look.corner, slab = look.slab, edge = slab?.edgeWidth ?? 0
        // UIKit's curve begins further from the corner than its radius says.
        let curve = (slab?.square == nil ? r : r * 1.6) + (slab?.edgeShift ?? 0)
        return (Int(max(curve, look.shade.inset + r, edge, slab?.stripeWidth ?? 0).rounded(.up)) + 1,
                Int(max(curve, look.shade.reach + r, edge, slab?.light ?? 0).rounded(.up)) + 1,
                Int((curve + (slab?.thickness ?? 0) + edge).rounded(.up)) + 1)
    }

    /// The look for a slab of `size` (px): its size is in it only where that matters.
    static func look(corner: CGFloat, shade: ReliefShade, slab: Look.Slab?, size: CGSize) -> Look {
        func whole(_ v: CGFloat) -> CGFloat { (v * 256).rounded() / 256 }
        let slab = slab.map { slab -> Look.Slab in
            var slab = slab
            slab.thickness = whole(slab.thickness)
            slab.edgeWidth = whole(slab.edgeWidth)
            slab.edgeShift = whole(slab.edgeShift)
            slab.light = whole(slab.light)
            slab.stripeWidth = slab.stripeWidth.rounded()
            return slab
        }
        var look = Look(corner: whole(corner), shade: ReliefShade(reach: whole(shade.reach), strength: shade.strength), slab: slab)
        let width = Int(size.width), height = Int(size.height), corners = corners(look)
        let isSmall = slab != nil && width * height <= wholeArea
        if isSmall || width <= corners.side * 2 { look.width = width }
        if isSmall || height <= corners.top + corners.bottom { look.height = height }
        return look
    }

    init(_ look: Look) {
        let corners = Self.corners(look), shift = look.slab?.edgeShift ?? 0, line = shift + (look.slab?.edgeWidth ?? 0) / 2, out = Int(line.rounded(.up))
        left = max(out, Int(look.shade.side.rounded(.up)))
        right = left
        top = out
        bottom = Int((shift > 0 && !MUT("RF-103.1") ? max(look.shade.reach, line - (look.slab?.thickness ?? 0)) : look.shade.reach).rounded(.up))
        let slab = CGSize(width: look.width ?? corners.side * 2 + 1, height: look.height ?? corners.top + corners.bottom + 1)
        let width = left + Int(slab.width) + right, height = top + Int(slab.height) + bottom
        let pixels = Self.draw(look, slab: slab, at: CGPoint(x: left, y: top), width: width, height: height)

        // The column and the row that the strips repeat.
        let column = look.width == nil ? left + corners.side : nil, row = look.height == nil ? top + corners.top : nil
        let centre = column.flatMap { x in row.map { pixels[$0 * width + x] } } ?? row.map { pixels[$0 * width + width / 2] }
        var bytes = 0, pieces: [Piece] = [], fills: [Fill] = []

        /// The pixels of `xs` × `ys` as an image, a repeated column or row `strip` times; nil: they are all clear.
        func image(_ xs: Range<Int>, _ ys: Range<Int>, wide: Bool = false, tall: Bool = false) -> CGImage? {
            guard !xs.isEmpty, !ys.isEmpty, ys.contains(where: { y in xs.contains { pixels[y * width + $0] != 0 } }) else { return nil }
            let w = wide ? Self.strip : xs.count, h = tall ? Self.strip : ys.count
            var cut = [UInt32](repeating: 0, count: w * h)
            for y in 0..<h {
                let from = (tall ? ys.lowerBound : ys.lowerBound + y) * width
                for x in 0..<w { cut[y * w + x] = pixels[from + (wide ? xs.lowerBound : xs.lowerBound + x)] }
            }
            guard let image = Self.image(cut, width: w, height: h) else { return nil }
            bytes += w * h * 4
            return image
        }
        func add(_ image: CGImage?, _ x: Span, _ y: Span) {
            if let image { pieces.append(Piece(image: image, x: x, y: y)) }
        }

        let sides: [(Range<Int>, Span)] = column.map { [(0..<$0, .fromStart(0)), ($0 + 1..<width, .fromEnd(width - $0 - 1))] } ?? [(0..<width, .fromStart(0))]
        let ends: [(Range<Int>, Span)] = row.map { [(0..<$0, .fromStart(0)), ($0 + 1..<height, .fromEnd(height - $0 - 1))] } ?? [(0..<height, .fromStart(0))]
        for (xs, x) in sides {
            for (ys, y) in ends { add(image(xs, ys), x, y) }
        }
        if let column {
            let all: Span = .between(start: column, end: width - column - 1)
            if let row, let centre {
                // Only as many rows as differ from the middle; the rest is the fill's.
                let first = (0..<row).last { pixels[$0 * width + column] != centre }.map { $0 + 1 } ?? 0
                let last = (row..<height).first { pixels[$0 * width + column] != centre } ?? height
                add(image(column..<column + 1, 0..<first, wide: true), all, .fromStart(0))
                add(image(column..<column + 1, last..<height, wide: true), all, .fromEnd(height - last))
                fills.append(Fill(x: all, y: .between(start: first, end: height - last)))
            } else {
                add(image(column..<column + 1, 0..<height, wide: true), all, .fromStart(0))
            }
        }
        if let row, let centre {
            let all: Span = .between(start: row, end: height - row - 1), middle = column ?? width / 2
            let first = (0..<middle).last { pixels[row * width + $0] != centre }.map { $0 + 1 } ?? 0
            let last = (middle..<width).first { pixels[row * width + $0] != centre } ?? width
            add(image(0..<first, row..<row + 1, tall: true), .fromStart(0), all)
            add(image(last..<width, row..<row + 1, tall: true), .fromEnd(width - last), all)
            if let column {
                if first < column { fills.append(Fill(x: .fromStart(first), width: column - first, y: all)) }
                if last > column + 1 { fills.append(Fill(x: .fromEnd(width - column - 1), width: last - column - 1, y: all)) }
            } else {
                fills.append(Fill(x: .between(start: first, end: width - last), y: all))
            }
        }
        self.bytes = bytes
        self.pieces = pieces
        face = centre.flatMap { $0 >> 24 == 255 ? Self.color($0) : nil }
        self.fills = face == nil ? [] : fills
    }

    /// Draws the slab whose outline is `slab` (px; as big as its look's size where that has one), as much of it as `visible` holds.
    func draw(_ slab: CGRect, in pixels: ReliefPixels, visible: CGRect) {
        let place = CGRect(x: slab.minX - CGFloat(left), y: slab.minY - CGFloat(top), width: slab.width + CGFloat(left + right), height: slab.height + CGFloat(top + bottom))
        guard place.intersects(visible) else { return }
        if let face {
            pixels.ctx.setFillColor(face)
            for fill in fills {
                let x = range(fill.x, from: place.minX, to: place.maxX, length: fill.width)
                let y = range(fill.y, from: place.minY, to: place.maxY, length: 0)
                let rect = CGRect(x: x.start, y: y.start, width: x.end - x.start, height: y.end - y.start).intersection(visible)
                if !rect.isEmpty { pixels.fill(rect) }
            }
        }
        for (index, piece) in pieces.enumerated() {
            let w = CGFloat(piece.image.width), h = CGFloat(piece.image.height)
            let x = range(piece.x, from: place.minX, to: place.maxX, length: piece.image.width), y = range(piece.y, from: place.minY, to: place.maxY, length: piece.image.height)
            // From the first strip that is seen to the last.
            var top = y.start + max(0, ((visible.minY - y.start) / h).rounded(.down)) * h
            while top < min(y.end, visible.maxY) {
                let height = min(h, y.end - top)
                var left = x.start + max(0, ((visible.minX - x.start) / w).rounded(.down)) * w
                while left < min(x.end, visible.maxX) {
                    let width = min(w, x.end - left)
                    if let image = width == w && height == h ? piece.image : cut(index, width: Int(width), height: Int(height)) {
                        pixels.draw(image, in: CGRect(x: left, y: top, width: width, height: height))
                    }
                    left += w
                }
                top += h
            }
        }
    }

    private func range(_ span: Span, from: CGFloat, to: CGFloat, length: Int) -> (start: CGFloat, end: CGFloat) {
        switch span {
        case .fromStart(let offset): return (from + CGFloat(offset), from + CGFloat(offset + length))
        case .fromEnd(let offset): return (to - CGFloat(offset), to - CGFloat(offset) + CGFloat(length))
        case .between(let start, let end): return (from + CGFloat(start), max(from + CGFloat(start), to - CGFloat(end)))
        }
    }

    private func cut(_ index: Int, width: Int, height: Int) -> CGImage? {
        let key = Cut(piece: index, width: width, height: height)
        if let made = cuts[key] { return made }
        if cuts.count >= 64 { cuts = [:] }
        let made = pieces[index].image.cropping(to: CGRect(x: 0, y: 0, width: width, height: height))
        cuts[key] = made
        return made
    }

    // MARK: Its pixels

    /// The slab of `look`, `slab` big, at `origin` of a clear picture of `width` × `height` (premultiplied BGRA, sRGB).
    private static func draw(_ look: Look, slab: CGSize, at origin: CGPoint, width: Int, height: Int) -> [UInt32] {
        var pixels = [UInt32](repeating: 0, count: width * height)
        let brown = parts(ReliefInk.shadowBrown), paper = parts(ReliefInk.paper)
        // The colour that a pixel gives to the relief paper is right to the last step (at this low an alpha its own is coarse).
        func colour(_ alpha: CGFloat) -> UInt32 {
            let a = Int((alpha * 255).rounded())
            guard a > 0 else { return 0 }
            func part(_ i: Int) -> UInt32 {
                let seen = Int((paper[i] + (brown[i] - paper[i]) * alpha).rounded()), through = Int((paper[i] * CGFloat(255 - a) / 255).rounded())
                return UInt32(max(0, min(a, seen - through)))
            }
            return UInt32(a) << 24 | part(0) << 16 | part(1) << 8 | part(2)
        }
        // Under a slab no shadow is worked out: the shadow alone has a hole there, and an opaque slab hides it (all but its outermost
        // pixels, whose curve UIKit draws a little inside this one).
        let inset: CGFloat? = look.slab.map { $0.face >> 24 == 255 && ($0.side >> 24 == 255 || $0.thickness == 0) ? 1 : nil } ?? 0
        for y in 0..<height {
            for x in 0..<width {
                let point = CGPoint(x: CGFloat(x) + 0.5 - origin.x, y: CGFloat(y) + 0.5 - origin.y)
                if let inset, covers(slab, corner: look.corner, inset: inset, point) { continue }
                pixels[y * width + x] = colour(look.shade.alpha(at: point, under: slab, corner: look.corner))
            }
        }
        guard let shape = look.slab else { return pixels }
        pixels.withUnsafeMutableBytes { memory in
            guard let space = CGColorSpace(name: CGColorSpace.sRGB),
                  let ctx = CGContext(data: memory.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: space, bitmapInfo: info.rawValue) else { return }
            ctx.translateBy(x: origin.x, y: CGFloat(height) - origin.y)
            ctx.scaleBy(x: 1, y: -1)
            let face = CGRect(x: 0, y: 0, width: slab.width, height: max(1, slab.height - shape.thickness)), r = min(look.corner, face.width / 2, face.height / 2)
            func rounded(_ rect: CGRect, _ r: CGFloat) -> CGPath {
                guard let square = shape.square else { return CGPath(roundedRect: rect, cornerWidth: min(r, rect.width / 2), cornerHeight: min(r, rect.height / 2), transform: nil) }
                let corners = UIRectCorner(rawValue: square)
                return PaperText.roundedPath(rect, radius: r, squareLeft: corners.isSuperset(of: [.topLeft, .bottomLeft]), squareRight: corners.isSuperset(of: [.topRight, .bottomRight]),
                                             squareTop: corners.isSuperset(of: [.topLeft, .topRight]), squareBottom: corners.isSuperset(of: [.bottomLeft, .bottomRight]))
            }
            // The side band is the face again, lower by the thickness: a sheet of even thickness, round its corners too.
            if shape.thickness > 0 {
                ctx.setFillColor(color(shape.side))
                ctx.addPath(rounded(face.offsetBy(dx: 0, dy: slab.height - face.maxY), r))
                ctx.fillPath()
            }
            let path = rounded(face, r), shift = shape.edgeShift
            ctx.setFillColor(color(shape.face))
            ctx.addPath(path)
            ctx.fillPath()
            if shape.stripeWidth > 0 {
                ctx.saveGState()
                ctx.clip(to: CGRect(x: 0, y: 0, width: min(shape.stripeWidth, slab.width), height: slab.height))
                ctx.setFillColor(color(shape.stripe))
                ctx.addPath(path)
                ctx.fillPath()
                ctx.restoreGState()
            }
            if shape.light > 0 {
                ctx.setFillColor(ReliefInk.light.cgColor)
                ctx.fill(CGRect(x: r, y: 0, width: max(0, face.width - 2 * r), height: min(shape.light, face.height)))
            }
            if shape.edgeWidth > 0 {
                ctx.setStrokeColor(color(shape.edge))
                ctx.setLineWidth(shape.edgeWidth)
                ctx.addPath(shift > 0 ? rounded(face.insetBy(dx: -shift, dy: -shift), r + shift) : path)
                ctx.strokePath()
            }
        }
        return pixels
    }

    /// The pixel around `point` lies wholly under a slab of `size` at (0, 0), at least `inset` from its edge.
    private static func covers(_ size: CGSize, corner: CGFloat, inset: CGFloat, _ point: CGPoint) -> Bool {
        guard point.x > inset, point.y > inset, point.x < size.width - inset, point.y < size.height - inset else { return false }
        let r = min(corner, size.width / 2, size.height / 2)
        let x = max(r - point.x, point.x - (size.width - r)), y = max(r - point.y, point.y - (size.height - r))
        return x <= 0 || y <= 0 || hypot(x, y) < r - 1
    }

    private static let info = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)

    /// A colour as a number: its alpha, red, green and blue, a byte each.
    nonisolated static func packed(_ color: UIColor) -> UInt32 {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        return [a, r, g, b].reduce(0) { $0 << 8 | UInt32(max(0, min(255, ($1 * 255).rounded()))) }
    }

    private static func color(_ packed: UInt32) -> CGColor {
        func part(_ shift: UInt32) -> CGFloat { CGFloat(packed >> shift & 255) / 255 }
        return CGColor(srgbRed: part(16), green: part(8), blue: part(0), alpha: part(24))
    }

    /// The colour's red, green and blue, 0 to 255.
    private static func parts(_ color: UIColor) -> [CGFloat] {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        return [r * 255, g * 255, b * 255]
    }

    private static func image(_ pixels: [UInt32], width: Int, height: Int) -> CGImage? {
        guard let space = CGColorSpace(name: CGColorSpace.sRGB), let provider = CGDataProvider(data: pixels.withUnsafeBytes { Data($0) } as CFData) else { return nil }
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4, space: space, bitmapInfo: info, provider: provider,
                       decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    }
}

/// The pictures of the slabs drawn last, for every paper of the app: at most `limit` bytes of them. A page shows a few looks a colour;
/// the year in eight colours, an all-day event on every day, takes 3.5 MB at the worst zoom.
@MainActor
enum ReliefPictures {
    static let limit = 4 * 1_024 * 1_024

    private static var kept: [ReliefPicture.Look: (picture: ReliefPicture, use: Int)] = [:]
    private static var uses = 0
    /// What the kept ones hold (bytes), how many they are, and how many were made so far (the tests).
    private(set) static var bytes = 0
    static var count: Int { kept.count }
    private(set) static var made = 0

    static func picture(_ look: ReliefPicture.Look) -> ReliefPicture {
        uses += 1
        if let made = kept[look]?.picture {
            kept[look]?.use = uses
            return made
        }
        let picture = ReliefPicture(look)
        made += 1
        kept[look] = (picture, uses)
        bytes += picture.bytes
        while bytes > limit, let oldest = kept.min(by: { $0.value.use < $1.value.use }) {
            kept[oldest.key] = nil
            bytes -= oldest.value.picture.bytes
        }
        return picture
    }

    /// Lets go of all of them (the tests).
    static func removeAll() {
        kept = [:]
        bytes = 0
    }
}

/// The slabs' colours by event colour (`ReliefInk.tint`), kept: a page asks for the same few for each of its events at every draw.
@MainActor
enum ReliefTints {
    private struct Key: Hashable {
        var hex: String
        var past: Bool
        var increasedContrast: Bool
    }

    /// At most this many (a colour's three or four numbers each); then it begins again.
    static let limit = 256
    private static var kept: [Key: ReliefInk.Tint] = [:]
    static var count: Int { kept.count }

    static func tint(hex: String, past: Bool, increasedContrast: Bool) -> ReliefInk.Tint {
        let key = Key(hex: hex, past: past, increasedContrast: increasedContrast)
        if let made = kept[key] { return made }
        if kept.count >= limit { kept = [:] }
        let made = ReliefInk.tint(hex: hex, past: past, increasedContrast: increasedContrast)
        kept[key] = made
        return made
    }
}
