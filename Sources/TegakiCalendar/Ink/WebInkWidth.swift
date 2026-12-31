import CoreGraphics
import InkModel

/// 1.9: how wide a pen line from the web version is put on the canvas. Only what PencilKit is handed changes: the page, its file, the export and
/// iCloud keep the widths as they were read (`WebImport.nibSize`), and the canvas's lines are told by date, count, ink and first point
/// (`StrokeGeometry.fingerprint`), never by width, so nothing of this is taken for a change.
///
/// PencilKit does not draw a pen point of size s that wide: it draws 2s - 4 lu (measured on iOS 27.2 and 27.3, 2x and 3x, at every zoom, whatever
/// the force and the opacity; `PKDrawing.image`, so the PDF and the cards, as well). A point under 2 has no ink but a trace on a page seen from far
/// away. PencilKit's own points never come near that (the app's thin pen under a Pencil that hardly presses: 2.67), but the web version's are true
/// widths: its thin pen has 1.7 with a mouse or a finger and about 1.2 with a Pencil, its middle pen about 2.1 with a Pencil. Those lines were on
/// the page and could not be seen, or hardly.
enum WebInkWidth {
    /// Drawn 1.2 lu wide, as the web version drew its thin pen under an ordinary Pencil. Below every point of the app's own pens, and below the web
    /// version's middle pen under a mouse (2.98): a line that was always seen is drawn as it always was.
    static let thinnest: CGFloat = 2.6

    /// The size of `point` for PencilKit: its own, but never below `thinnest` for a pen line of the web version.
    static func drawn(_ point: InkPoint, of stroke: InkStroke) -> CGSize {
        guard point.sizeW < thinnest || point.sizeH < thinnest, stroke.tool == .pen, stroke.dev == WebImport.deviceId else {
            return CGSize(width: point.sizeW, height: point.sizeH)
        }
        return CGSize(width: max(point.sizeW, thinnest), height: max(point.sizeH, thinnest))
    }
}
