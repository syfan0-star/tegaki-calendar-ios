import InkModel
import Layout
import UIKit

// 1.9 (the start hour): the sign that something lies above the chosen hour.
//
// With a start hour chosen, a week or a day opens with that hour at the top edge, and what begins earlier is out of sight. A small
// grey triangle at the top edge of a column says that something is up there: an event, handwriting (also in the day page's memo
// column, which people write in from its top), a photo, a PDF or a label. It is lit only while the highest such thing of its column
// is above the edge and the hours are still in sight; what begins at the hour or later never lights it, and the free memo below 24:00
// never counts. Without a start hour there are no marks, and the paper has no layer for them.

/// What of a week or day page begins before the start hour.
enum EarlyMarks {
    /// One column with something early.
    struct Mark: Equatable {
        var day: DayKey
        /// The right end of the column (lu of the page).
        var rightX: CGFloat
        /// Where the column's highest early thing begins (lu of the page).
        var topY: CGFloat
    }

    /// Handwriting counts when it begins more than this long above the hour: a letter written at the hour's own line reaches a
    /// little over it.
    static let inkMinutes = 15

    /// The marks of one page, left to right: at most one per column. None at 0:00, and none on a month or a year (nor for a
    /// window of joined pages: ask for each of its pages).
    static func marks(_ page: any PageLayout, startHour: Int, ink: InkPage, items: [PaperItem]) -> [Mark] {
        marks(page, startHour: startHour, inkTops: inkTops(page, startHour: startHour, ink: ink), items: items)
    }

    /// The same with the handwriting read before (`inkTops`).
    static func marks(_ page: any PageLayout, startHour: Int, inkTops: [Int: CGFloat], items: [PaperItem]) -> [Mark] {
        guard let grid = Grid(page, startHour: startHour) else { return [] }
        var tops = inkTops
        func add(_ y: CGFloat, _ column: Int) { tops[column] = min(tops[column] ?? y, y) }
        // An event that runs on from the day before begins at 0:00 here (its box's `startMinute`).
        for box in grid.boxes where box.startMinute < startHour * 60 {
            guard let column = grid.column(of: box) else { continue }
            add(box.frame.minY, column)
        }
        for item in items {
            guard let rect = PaperItems.paperRect(of: item, layout: page), rect.minY < grid.hourY else { continue }
            add(rect.minY, grid.column(atX: rect.midX))
        }
        return grid.columns.enumerated().compactMap { index, column in
            tops[index].map { Mark(day: column.day, rightX: column.rightX, topY: $0) }
        }
    }

    /// The top of each column's early handwriting, by the column's place. This is the part that reads every line of the page
    /// (`EarlyMarksBoard.feed` keeps it while the page's lines are the same). A line counts for the column its middle is in, as
    /// everywhere (`InkGather`); the lines of another page, which a page just opened can still hold, do not count.
    static func inkTops(_ page: any PageLayout, startHour: Int, ink: InkPage) -> [Int: CGFloat] {
        guard ink.pageId == page.pageId, let grid = Grid(page, startHour: startHour) else { return [:] }
        var tops: [Int: CGFloat] = [:]
        // `grid` begins at the paper's corner on both pages, so a line's own coordinates are the paper's.
        for stroke in ink.strokes.values where stroke.cell == .grid && ink.deleted[stroke.id] == nil {
            guard let bounds = stroke.paperBounds(cellOrigin: .zero), bounds.minY < grid.inkY else { continue }
            let column = grid.column(atX: bounds.midX)
            tops[column] = min(tops[column] ?? bounds.minY, bounds.minY)
        }
        return tops
    }

    /// Is the sign of `mark` lit while the paper's y `edge` (lu) is at the top edge? One lu of room, so it does not flicker when
    /// the thing's own top is at the edge.
    static func isLit(_ mark: Mark, edge: CGFloat) -> Bool {
        mark.topY < edge - 1
    }

    /// How wide (lu) the column is that ends at `rightX` of a page of `kind`.
    static func columnWidth(endingAt rightX: CGFloat, kind: PageKind) -> CGFloat {
        guard kind == .day else { return PaperSpec.weekColumnWidth }
        return rightX > PaperSpec.dayTimelineRight ? PaperSpec.dayWidth - PaperSpec.dayTimelineRight : PaperSpec.dayTimelineRight - PaperSpec.dayGutter
    }

    /// The columns of a week (its 7 days, the hours' gutter with the first) or of a day (the hours, the memo).
    private struct Grid {
        var columns: [(day: DayKey, rightX: CGFloat)]
        var boxes: [TimedEventBox]
        /// The hour, and `inkMinutes` above it (lu).
        var hourY: CGFloat
        var inkY: CGFloat
        private var isWeek: Bool

        /// nil: this page has no marks.
        init?(_ page: any PageLayout, startHour: Int) {
            guard startHour > 0 else { return nil }
            if let week = page as? WeekPageLayout {
                columns = week.days.enumerated().map { ($0.element, week.columnFrame($0.offset).maxX) }
                boxes = week.timedBoxes
                hourY = week.minutesToY(startHour * 60)
                inkY = week.minutesToY(startHour * 60 - EarlyMarks.inkMinutes)
                isWeek = true
            } else if let day = page as? DayPageLayout {
                columns = [(day.day, day.timeline.maxX), (day.day, day.memo.maxX)]
                boxes = day.timedBoxes
                hourY = day.minutesToY(startHour * 60)
                inkY = day.minutesToY(startHour * 60 - EarlyMarks.inkMinutes)
                isWeek = false
            } else {
                return nil
            }
        }

        func column(atX x: CGFloat) -> Int {
            isWeek ? InkGather.weekColumn(atX: x) : (x < PaperSpec.dayTimelineRight ? 0 : 1)
        }

        func column(of box: TimedEventBox) -> Int? {
            isWeek ? columns.firstIndex { $0.day == box.day } : 0
        }
    }
}

/// The marks of the pages the screen has open, by page id (the shape of `PaperItemsBoard`): the screen feeds each page it shows,
/// and the paper reads the marks of the pages it draws. Nothing here is stored, and a change is posted only when marks changed.
@MainActor
final class EarlyMarksBoard {
    /// The board of the screen (the paper's default, `PaperView.earlyBoard`).
    static let shared = EarlyMarksBoard()

    /// Posted (object: the board) after a change; `userInfo[pageIdsKey]` is the `Set<String>` of the page ids whose marks changed.
    static let didChange = Notification.Name("EarlyMarksBoard.didChange")
    static let pageIdsKey = "pageIds"

    private var byPage: [String: [EarlyMarks.Mark]] = [:]
    /// The hour the board was fed with last, and each page's handwriting as read for it.
    private var hour: Int?
    private var readings: [String: Reading] = [:]

    /// A page's early handwriting, and what the page was when it was read.
    private struct Reading {
        var updatedAt, strokes, deleted: Int
        var tops: [Int: CGFloat]

        func isOf(_ ink: InkPage) -> Bool {
            updatedAt == ink.updatedAt && strokes == ink.strokes.count && deleted == ink.deleted.count
        }
    }

    /// How many times a page's lines were read; the tests watch it.
    private(set) var inkReadCount = 0

    /// A board of its own (the tests; the screen uses `shared`).
    init() {}

    /// The marks of the page `pageId`, left to right; empty when it has none.
    func marks(pageId: String) -> [EarlyMarks.Mark] {
        byPage[pageId] ?? []
    }

    /// The page ids that hold at least one mark.
    var pageIds: Set<String> {
        Set(byPage.keys)
    }

    var isEmpty: Bool {
        byPage.isEmpty
    }

    /// Puts `marks` as the page's marks; nothing is posted when it has these already.
    func set(pageId: String, marks: [EarlyMarks.Mark]) {
        guard self.marks(pageId: pageId) != marks else { return }
        byPage[pageId] = marks.isEmpty ? nil : marks
        post([pageId])
    }

    /// The page's marks made again from what it holds now; `startHour` nil (none is chosen) takes them away. The screen can call
    /// this as often as it feeds its events and items: the lines are read again only when the page's lines changed. Another hour
    /// than before clears the board first, since the marks of the pages not shown now are for the old hour.
    func feed(_ page: any PageLayout, startHour: Int?, ink: InkPage, items: [PaperItem]) {
        if startHour != hour {
            removeAll()
            hour = startHour
        }
        guard let startHour, startHour > 0 else { return }
        let tops: [Int: CGFloat]
        if ink.pageId == page.pageId, let reading = readings[page.pageId], reading.isOf(ink) {
            tops = reading.tops
        } else {
            tops = EarlyMarks.inkTops(page, startHour: startHour, ink: ink)
            inkReadCount += 1
            // Not kept for another page's lines (a page just opened): its own are read when they come.
            readings[page.pageId] = ink.pageId == page.pageId
                ? Reading(updatedAt: ink.updatedAt, strokes: ink.strokes.count, deleted: ink.deleted.count, tops: tops) : nil
        }
        set(pageId: page.pageId, marks: EarlyMarks.marks(page, startHour: startHour, inkTops: tops, items: items))
    }

    /// Empties the board (another hour, 全て消す, the change of account): one `didChange` with every page id it held.
    func removeAll() {
        readings = [:]
        let ids = pageIds
        guard !ids.isEmpty else { return }
        byPage = [:]
        post(ids)
    }

    private func post(_ ids: Set<String>) {
        NotificationCenter.default.post(name: Self.didChange, object: self, userInfo: [Self.pageIdsKey: ids])
    }
}

/// The signs of one `PaperView`: a layer over the paper's own (under the ink, which is another view's), with one small picture per
/// marked column. The paper is never drawn again for them: a scroll moves the one layer along the top edge and lights or hides
/// signs. They keep their size at every zoom, and are hidden while the paper is only stretched (a pinch).
@MainActor
final class EarlyMarksLayer {
    /// The triangle (pt), its distance from the top edge and from the column's right end, and the rim of paper round it, which keeps
    /// it in sight on a coloured box. A round spot of 14 pt hid more of the words beside it: a week's column on an iPhone on its
    /// side is 34 pt wide.
    static let triangle = CGSize(width: 9, height: 7)
    static let topGap: CGFloat = 2
    static let rightGap: CGFloat = 4
    static let rim: CGFloat = 1.5
    /// From a column's right end to the left of its sign, and as much air there as on the right.
    private static let room = 2 * rightGap + triangle.width
    /// The picture, from the top edge down.
    static let size = CGSize(width: triangle.width + 2 * rim, height: 11)

    /// One sign: its mark, the right end of its column in the units of the view (the joined window's: at its page's x) and the
    /// column's width, its picture.
    struct Sign {
        var mark: EarlyMarks.Mark
        var rightX: CGFloat
        var width: CGFloat
        let layer: CALayer
    }

    /// Its y is the top edge of what the screen shows, its x the view's.
    let layer = CALayer()
    private(set) var signs: [Sign] = []
    private var look: Look?

    /// What the picture depends on.
    private struct Look: Hashable {
        var scale: CGFloat
        var relief: Bool
    }

    private static var pictures: [Look: CGImage] = [:]

    init() {
        layer.actions = PaperItemLayerActions.none
        // Over the items' and events' layers, whatever is added after it.
        layer.zPosition = 1
        layer.isHidden = true
    }

    /// The marks to show, each with its page's x in the view (lu); `kind`: the pages'.
    func set(_ marks: [(mark: EarlyMarks.Mark, pageX: CGFloat)], kind: PageKind) {
        let old = signs
        signs = marks.enumerated().map { index, place in
            let picture = index < old.count ? old[index].layer : Self.makePicture()
            if picture.superlayer !== layer { layer.addSublayer(picture) }
            return Sign(mark: place.mark, rightX: place.pageX + place.mark.rightX,
                        width: EarlyMarks.columnWidth(endingAt: place.mark.rightX, kind: kind), layer: picture)
        }
        old.dropFirst(signs.count).forEach { $0.layer.removeFromSuperlayer() }
        look = nil
    }

    /// Lays the signs along the top edge of what the screen shows of `view`.
    func follow(_ view: PaperView, live: Bool) {
        guard !live, let part = view.screenPart else {
            if !layer.isHidden { layer.isHidden = true }
            return
        }
        if layer.isHidden { layer.isHidden = false }
        takeLook(of: view)
        let zoom = max(view.zoomScale, 0.01)
        let scale = max(view.contentScaleFactor, 1)
        let edge = (view.contentWindow.minY + part.minY) / zoom
        if layer.position.y != part.minY { layer.position = CGPoint(x: 0, y: part.minY) }
        // With 24:00 above the edge only the free memo is on the screen, which has no columns: a sign would seem to speak of its lines.
        let showsHours = edge < 24 * (view.content.kind == .day ? PaperSpec.dayHourHeight : PaperSpec.weekHourHeight)
        for sign in signs {
            let isLit = showsHours && EarlyMarks.isLit(sign.mark, edge: edge)
            if sign.layer.isHidden == isLit { sign.layer.isHidden = !isLit }
            guard isLit else { continue }
            // On whole pixels of the paper, so the picture stays sharp.
            var right = (sign.rightX * zoom * scale).rounded() / scale - view.contentWindow.minX
            // The day page made larger: its hours can be wider than the screen, and their right end out of sight. A column at least
            // half as wide as the screen keeps its sign at the screen's right end, as long as the sign lies in the column.
            if right > part.maxX, sign.width * zoom >= part.width / 2, part.maxX - Self.room >= right - sign.width * zoom {
                right = part.maxX
            }
            let x = right - Self.rightGap - Self.triangle.width - Self.rim
            if sign.layer.position.x != x { sign.layer.position = CGPoint(x: x, y: 0) }
        }
    }

    private func takeLook(of view: PaperView) {
        let now = Look(scale: max(view.contentScaleFactor, 1), relief: view.relief != nil)
        guard look != now else { return }
        look = now
        let picture = Self.picture(now)
        for sign in signs {
            sign.layer.contents = picture
            sign.layer.contentsScale = now.scale
        }
    }

    private static func makePicture() -> CALayer {
        let layer = CALayer()
        layer.actions = PaperItemLayerActions.none
        layer.anchorPoint = .zero
        layer.bounds = CGRect(origin: .zero, size: size)
        return layer
    }

    /// The triangle in the paper's second ink (its hour labels' grey is too light for a sign: 2.5 : 1) on the paper's colour.
    private static func picture(_ look: Look) -> CGImage? {
        if let made = pictures[look] { return made }
        let format = UIGraphicsImageRendererFormat()
        format.scale = look.scale
        let image = UIGraphicsImageRenderer(size: size, format: format).image { context in
            let ctx = context.cgContext
            let path = CGMutablePath()
            path.move(to: CGPoint(x: size.width / 2, y: topGap))
            path.addLine(to: CGPoint(x: size.width - rim, y: topGap + triangle.height))
            path.addLine(to: CGPoint(x: rim, y: topGap + triangle.height))
            path.closeSubpath()
            ctx.setStrokeColor((look.relief ? ReliefInk.paper : PaperPalette.paper).cgColor)
            ctx.setLineWidth(2 * rim)
            ctx.setLineJoin(.round)
            ctx.addPath(path)
            ctx.strokePath()
            ctx.setFillColor((look.relief ? ReliefInk.ink2 : PaperPalette.ink2).cgColor)
            ctx.addPath(path)
            ctx.fillPath()
        }.cgImage
        pictures[look] = image
        return image
    }
}
