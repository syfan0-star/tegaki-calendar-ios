import Layout
import UIKit

// 1.7 (docs/R1_7_CONTRACT.md §3.10, 0q-59, 0q-60, 0q-70): the events of a paper that shows items, in two parts.
//
// An event no item touches is drawn with the paper, as on a page without items: nothing lies over it, so it costs nothing more.
// An event an item touches (the item itself or its shadow) lies above the items, on its light ground, in a small picture of its
// own (`PaperEventsPiece`): drawn once, shown on the paper and in the canvas over a dark picture (`PaperItemsInCanvas`), and kept
// until what it shows or its scale changes. So every event is drawn once, and no picture is as big as the window. The window is
// up to four screens: the pictures off the screen are made in the turns after (`PaperItemsStage.drawTheRest`), or as soon as
// they come onto it. When an item is moved, the paper is not drawn again: the places of the events it came to or left are drawn
// over it (`PaperMendLayer`).

/// Which events of the pages a `PaperView` shows lie on items, and which stay with the paper. Made from the content, the items
/// and the zoom alone, so the paper's `draw` and the layers above it always agree.
@MainActor
struct PaperEventsSplit {
    /// Events above the items: one, or some that overlap one another (they share one ground), or the now line.
    struct Group {
        /// Which events these are, whatever page of a joined window they lie on.
        let id: String
        let slot: Int
        /// The slot's x in the window (paper units).
        let x: CGFloat
        /// The page with these events alone.
        let page: PaperContent
        /// What they cover when drawn (paper units of the window), inside their page.
        let rect: CGRect
        /// The items they meet (the page's units).
        let under: [CGRect]
        /// The page's rectangle in a joined window, when it cuts them.
        let cut: CGRect?
        let look: Look
        /// 1.8 (docs/R1_8_CONTRACT.md §3.12): the page's other events where these cast their shadow (the page's units): no shadow
        /// lies on a slab, wherever that slab is drawn. Empty on the flat paper.
        var beside: [CGRect] = []
    }

    /// Everything a group's drawing depends on besides the scale and the place.
    struct Look: Equatable {
        var kind: PageKind
        var bars: [AllDayBar] = []
        var chips: [TimedChip] = []
        /// The month's days among those the bars and the chips lie on (the others are drawn faint).
        var inMonth: [DayKey] = []
        var boxes: [TimedEventBox] = []
        var nowLine: NowLine?
        /// 1.8 (§3.12): what the relief paper adds to their drawing; nil: the flat paper.
        var relief: ReliefPaper.EventsLook?
    }

    let zoom: CGFloat
    /// The pages (by slot) with the events no item touches.
    let paper: [PaperContent]
    /// The others, in the order they are drawn: the now line of a page above its boxes.
    let groups: [Group]
    /// What each event in `groups` covers (paper units of the window), by event.
    let lifted: [String: CGRect]

    /// The items' shadow is gone this far from them (`shadowBlur` is the spread of a Gaussian).
    static let shadowReach = PaperItemStyle.shadowOffset + 3 * PaperItemStyle.shadowBlur

    /// `pages`: the pages shown, each at its x; `joined`: cut to their rectangles. `relief`: the paper's (1.8); nil: flat.
    init(pages: [(page: PaperContent, x: CGFloat)], joined: Bool, pageWidth: CGFloat, items: [PaperItemPlacement], zoom: CGFloat, relief: ReliefStyle? = nil) {
        self.zoom = zoom
        var paper: [PaperContent] = []
        var groups: [Group] = []
        var lifted: [String: CGRect] = [:]
        let near = items.map { $0.rect.insetBy(dx: -Self.shadowReach, dy: -Self.shadowReach) }
        for (slot, entry) in pages.enumerated() {
            let (page, x) = entry
            let pageRect = CGRect(x: x, y: 0, width: pageWidth, height: page.size.height)
            let events = Events(page, zoom: zoom, relief: relief)
            let rects = events.rects.map { $0.offsetBy(dx: x, dy: 0) }, shapes = events.shapes.map { $0.offsetBy(dx: x, dy: 0) }
            var over = rects.map { rect in !rect.isEmpty && near.contains { $0.intersects(rect) } }
            // What is drawn over an event above the items is above them too.
            for i in rects.indices where over[i] {
                for j in rects.indices where j > i && !over[j] && shapes[j].intersects(shapes[i]) { over[j] = true }
            }
            guard over.contains(true) else {
                paper.append(page)
                continue
            }
            paper.append(events.page { !over[$0] })
            let under = items.filter { $0.slot == slot }.map(\.pageRect), pageId = page.layout.pageId + "#"
            for members in Self.together(shapes, over: over, apart: events.nowIndex) {
                let rect = members.reduce(CGRect.null) { $0.union(rects[$1]) }
                let shown = joined ? rect.intersection(pageRect) : rect
                let look = events.look(members)
                for i in members { lifted[pageId + events.name(i)] = rects[i] }
                var id = pageId + events.name(members[0])
                while groups.contains(where: { $0.id == id }) { id += "+" }
                guard !shown.isEmpty else { continue }
                let local = rect.offsetBy(dx: -x, dy: 0)
                groups.append(Group(id: id, slot: slot, x: x, page: events.page(of: look), rect: shown,
                                    under: under.filter { $0.intersects(local) }, cut: joined && !pageRect.contains(rect) ? pageRect : nil,
                                    look: look, beside: events.beside(members)))
            }
        }
        self.paper = paper
        self.groups = groups
        self.lifted = lifted
    }

    /// The events `over` items in groups that do not meet one another, each in its order; `apart` (the now line) always alone.
    private static func together(_ rects: [CGRect], over: [Bool], apart: Int?) -> [[Int]] {
        var groups: [(members: [Int], bounds: CGRect)] = []
        for i in rects.indices where over[i] && i != apart {
            var members = [i]
            var bounds = rects[i]
            groups.removeAll { group in
                guard group.bounds.intersects(rects[i]), group.members.contains(where: { rects[$0].intersects(rects[i]) }) else { return false }
                members += group.members
                bounds = bounds.union(group.bounds)
                return true
            }
            groups.append((members.sorted(), bounds))
        }
        var out = groups.map(\.members)
        if let apart, over[apart] { out.append([apart]) }
        return out
    }

    /// The events of one page in the order they are drawn.
    @MainActor
    private struct Events {
        let whole: PaperContent
        /// What each covers when it is drawn (the page's units); empty: it draws nothing.
        let rects: [CGRect]
        /// What the ones after it lie on: on the relief paper the slabs without their shadows, which lie under every slab; else
        /// `rects`.
        let shapes: [CGRect]
        let nowIndex: Int?
        private let relief: ReliefStyle?

        init(_ page: PaperContent, zoom: CGFloat, relief: ReliefStyle?) {
            whole = page
            self.relief = relief
            // A box's ring lies half outside its frame; so does a slab's edge.
            let ring = relief.map { ReliefPaper.edgeReach($0, zoom: zoom) } ?? PaperText.hairline(zoom)
            func ringed(_ frame: CGRect) -> CGRect { frame.isEmpty ? .zero : frame.insetBy(dx: -ring, dy: -ring) }
            func now(_ line: NowLine?, dot: CGFloat) -> [CGRect] { line.map { [TimeGridPaper.nowLineRect($0, dotRadius: dot, zoom: zoom)] } ?? [] }
            func shaded(_ boxes: [TimedEventBox]) -> [CGRect] {
                boxes.map { box in
                    guard let relief, !box.frame.isEmpty else { return ringed(box.frame) }
                    return ReliefPaper.slabPlace(box.frame, relief: relief, zoom: zoom)
                        .union(ReliefPaper.shadow(of: box, kind: page.kind, relief: relief, zoom: zoom) ?? .null)
                }
            }
            switch page {
            case .month(let month):
                shapes = month.bars.map(\.frame) + month.chips.map(\.frame)
                rects = relief.map { relief in
                    month.bars.map { $0.frame.isEmpty ? .zero : ReliefPaper.barPlace($0.frame, kind: .month, relief: relief, zoom: zoom) } + month.chips.map(\.frame)
                } ?? shapes
                nowIndex = nil
            case .week(let week):
                let line = now(week.layout.nowLine, dot: WeekPaper.nowDotRadius(zoom))
                shapes = week.layout.timedBoxes.map { ringed($0.frame) } + line
                rects = relief == nil ? shapes : shaded(week.layout.timedBoxes) + line
                nowIndex = line.isEmpty ? nil : week.layout.timedBoxes.count
            case .day(let day):
                let line = now(day.layout.nowLine, dot: DayPaper.nowDotRadius(zoom))
                shapes = day.layout.timedBoxes.map { ringed($0.frame) } + line
                rects = relief == nil ? shapes : shaded(day.layout.timedBoxes) + line
                nowIndex = line.isEmpty ? nil : day.layout.timedBoxes.count
            case .year:
                shapes = []
                rects = []
                nowIndex = nil
            }
        }

        /// 1.8 (§3.12): the boxes of the others where the shadows of `members` reach.
        func beside(_ members: [Int]) -> [CGRect] {
            guard relief != nil else { return [] }
            let boxes: [TimedEventBox]
            switch whole {
            case .week(let week): boxes = week.layout.timedBoxes
            case .day(let day): boxes = day.layout.timedBoxes
            case .month, .year: return []
            }
            let shaded = members.filter { $0 != nowIndex }.map { rects[$0] }
            return boxes.indices.filter { i in
                !boxes[i].frame.isEmpty && !members.contains(i) && shaded.contains { $0.intersects(boxes[i].frame) }
            }.map { boxes[$0].frame }
        }

        /// The event's name on its page: its id and its place there.
        func name(_ index: Int) -> String {
            let event: String
            switch whole {
            case .month(let month):
                event = index < month.bars.count ? "bar " + month.bars[index].eventId : "chip " + (month.chips[index - month.bars.count].eventId ?? "")
            case .week(let week):
                event = index == nowIndex ? "now" : week.layout.timedBoxes[index].eventId
            case .day(let day):
                event = index == nowIndex ? "now" : day.layout.timedBoxes[index].eventId
            case .year:
                event = ""
            }
            return index == nowIndex ? event : "\(event) \(Int(shapes[index].minX)) \(Int(shapes[index].minY))"
        }

        /// The page with only the events `keeps` says.
        func page(_ keeps: (Int) -> Bool) -> PaperContent {
            func kept<T>(_ all: [T], from first: Int = 0) -> [T] { all.enumerated().filter { keeps(first + $0.offset) }.map(\.element) }
            switch whole {
            case .month(var month):
                month.chips = kept(month.chips, from: month.bars.count)
                month.bars = kept(month.bars)
                return .month(month)
            case .week(var week):
                week.layout.timedBoxes = kept(week.layout.timedBoxes)
                if let nowIndex, !keeps(nowIndex) { week.layout.nowLine = nil }
                return .week(week)
            case .day(var day):
                day.layout.timedBoxes = kept(day.layout.timedBoxes)
                if let nowIndex, !keeps(nowIndex) { day.layout.nowLine = nil }
                return .day(day)
            case .year:
                return whole
            }
        }

        /// The page with the events of `look` alone (and of a month's labels those that say how the events are drawn).
        func page(of look: Look) -> PaperContent {
            switch whole {
            case .month(var month):
                month.bars = look.bars
                month.chips = look.chips
                month.labels = month.labels.filter { look.inMonth.contains($0.day) && $0.inMonth }
                return .month(month)
            case .week(var week):
                week.layout.timedBoxes = look.boxes
                week.layout.nowLine = look.nowLine
                return .week(week)
            case .day(var day):
                day.layout.timedBoxes = look.boxes
                day.layout.nowLine = look.nowLine
                return .day(day)
            case .year:
                return whole
            }
        }

        func look(_ members: [Int]) -> Look {
            var look = Look(kind: whole.kind)
            switch whole {
            case .month(let month):
                var days: Set<DayKey> = []
                for i in members {
                    if i < month.bars.count {
                        let bar = month.bars[i]
                        look.bars.append(bar)
                        if month.layout.rows.indices.contains(bar.row) { days.formUnion(month.layout.rows[bar.row].days) }
                    } else {
                        look.chips.append(month.chips[i - month.bars.count])
                        days.insert(month.chips[i - month.bars.count].day)
                    }
                }
                look.inMonth = month.labels.filter { $0.inMonth && days.contains($0.day) }.map(\.day)
            case .week(let week):
                fill(&look, members, week.layout.timedBoxes, week.layout.nowLine)
            case .day(let day):
                fill(&look, members, day.layout.timedBoxes, day.layout.nowLine)
            case .year:
                break
            }
            look.relief = MUT("RF-75") ? nil : relief.map { ReliefPaper.EventsLook(look.boxes, relief: $0) }
            return look
        }

        private func fill(_ look: inout Look, _ members: [Int], _ boxes: [TimedEventBox], _ line: NowLine?) {
            for i in members {
                if i == nowIndex { look.nowLine = line } else { look.boxes.append(boxes[i]) }
            }
        }
    }
}

/// The pixels CoreAnimation gives a layer of `size` points at `scale`: a whole number of them, the rows counted from the layer's
/// bottom, then stretched over the layer. A layer above the paper that shows whole pixels of this grid shows what the paper
/// would have drawn there, also when the paper's window is not a whole number of pixels.
struct PaperPixelGrid {
    let scale: CGFloat
    /// The size of the layer in pixels.
    let width: CGFloat
    let height: CGFloat
    /// The row of the layer's top edge.
    let shift: CGFloat
    /// What a pixel covers when it is shown (pt).
    let pixel: CGSize
    /// The pixels are the points × `scale`.
    let isWhole: Bool

    init(size: CGSize, scale: CGFloat) {
        self.scale = scale
        width = (size.width * scale).rounded()
        height = (size.height * scale).rounded()
        shift = height - size.height * scale
        pixel = CGSize(width: width > 0 ? size.width / width : 1 / scale, height: height > 0 ? size.height / height : 1 / scale)
        isWhole = abs(shift) < 0.002 && abs(width - size.width * scale) < 0.002
    }

    /// The pixels that hold `rect` (pt of the layer). The hair keeps an edge on a pixel's edge from taking the next pixel too.
    func pixels(over rect: CGRect) -> CGRect {
        guard !rect.isNull else { return .zero }
        let x = (rect.minX * scale + 0.002).rounded(.down), y = (rect.minY * scale + shift + 0.002).rounded(.down)
        return CGRect(x: x, y: y, width: max(0, (rect.maxX * scale - 0.002).rounded(.up) - x),
                      height: max(0, (rect.maxY * scale + shift - 0.002).rounded(.up) - y))
    }

    /// Where `pixels` show in the layer (pt).
    func frame(of pixels: CGRect) -> CGRect {
        CGRect(x: pixels.minX * pixel.width, y: pixels.minY * pixel.height, width: pixels.width * pixel.width, height: pixels.height * pixel.height)
    }
}

/// A picture of one group of events: some pixels of a grid over the paper's window.
@MainActor
struct PaperEventsPicture {
    let group: PaperEventsSplit.Group
    let zoom: CGFloat
    let scale: CGFloat
    /// Its size in pixels.
    let size: CGSize
    /// Where the page's top left lies in it (pixels, from its own top left).
    let page: CGPoint
    /// What it was made of: another one is another picture.
    let key: Key

    struct Key: Equatable {
        var look: PaperEventsSplit.Look
        var zoom: CGFloat
        var scale: CGFloat
        /// Its size, where the page lies in it, what it is cut to, the items under the events and the slabs beside them, in 1/256 px.
        var place: [Int]
    }

    /// `pixels` of `grid`, which lies over `window` (the paper × `zoom`).
    init(_ group: PaperEventsSplit.Group, pixels: CGRect, grid: PaperPixelGrid, window: CGRect, zoom: CGFloat) {
        let scale = grid.scale, big = zoom * grid.scale
        let page = CGPoint(x: (group.x * zoom - window.minX) * scale - pixels.minX, y: -window.minY * scale + grid.shift - pixels.minY)
        self.group = group
        self.zoom = zoom
        self.scale = scale
        self.page = page
        size = pixels.size
        func number(_ v: CGFloat) -> Int { Int((v * 256).rounded()) }
        func numbers(_ r: CGRect) -> [Int] {
            r.isNull ? [] : [number(r.minX * big + page.x), number(r.minY * big + page.y), number(r.width * big), number(r.height * big)]
        }
        let own = group.rect.offsetBy(dx: -group.x, dy: 0)
        key = Key(look: group.look, zoom: zoom, scale: scale,
                  place: [Int(size.width), Int(size.height), number(page.x + own.minX * big), number(page.y + own.minY * big)]
                      + (group.cut.map { numbers($0.offsetBy(dx: -group.x, dy: 0)) } ?? []) + group.under.flatMap { numbers($0.intersection(own)) }
                      + (MUT("RF-76") ? [] : group.beside.flatMap(numbers)))
    }

    /// Draws it into `ctx`, which is empty and counts in its pixels from its top left.
    func draw(in ctx: CGContext, view: PaperView) {
        let big = zoom * scale
        UIGraphicsPushContext(ctx)
        defer { UIGraphicsPopContext() }
        ctx.saveGState()
        ctx.translateBy(x: page.x, y: page.y)
        ctx.scaleBy(x: big, y: big)
        if let cut = group.cut { ctx.clip(to: cut.offsetBy(dx: -group.x, dy: 0)) }
        let dirty = CGRect(x: -page.x / big, y: -page.y / big, width: size.width / big, height: size.height / big)
        switch group.page {
        case .month(let month):
            MonthPaper.drawEvents(month, in: ctx, dirty: dirty, zoom: zoom, view: view, under: group.under, onClear: true)
        case .week(let week):
            WeekPaper.drawEvents(week, in: ctx, dirty: dirty, zoom: zoom, view: view, under: group.under, onClear: true, beside: group.beside)
        case .day(let day):
            DayPaper.drawEvents(day, in: ctx, dirty: dirty, zoom: zoom, view: view, under: group.under, onClear: true, beside: group.beside)
        case .year:
            break
        }
        ctx.restoreGState()
    }

    /// The picture as an image.
    func image(in view: PaperView) -> CGImage? {
        PaperPixelGrid.image(size) { draw(in: $0, view: view) }
    }
}

extension PaperPixelGrid {
    /// What `draw` draws into `size` pixels, which are empty and count from their top left. The image takes over the memory it was drawn in
    /// (`makeImage` would copy it).
    static func image(_ size: CGSize, _ draw: (CGContext) -> Void) -> CGImage? {
        let width = Int(size.width), height = Int(size.height), row = (width * 4 + 63) / 64 * 64
        let info = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)
        guard width > 0, height > 0, let space = CGColorSpace(name: CGColorSpace.sRGB), let memory = calloc(height, row) else { return nil }
        guard let provider = CGDataProvider(dataInfo: nil, data: memory, size: height * row, releaseData: { _, data, _ in
            free(UnsafeMutableRawPointer(mutating: data))
        }) else {
            free(memory)
            return nil
        }
        // From here on the provider frees it.
        guard let ctx = CGContext(data: memory, width: width, height: height, bitsPerComponent: 8, bytesPerRow: row, space: space, bitmapInfo: info.rawValue) else { return nil }
        ctx.translateBy(x: 0, y: size.height)
        ctx.scaleBy(x: 1, y: -1)
        draw(ctx)
        ctx.flush()
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: row, space: space, bitmapInfo: info,
                       provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }
}

/// One group of events above the items, over the paper's window. Its picture is whole pixels of the paper's own, a big one cut
/// to the window. A small one on a dark picture is one image for the paper's layer and the canvas's, when their pixels are the
/// same ones; any other is drawn by its layer.
@MainActor
final class PaperEventsPiece {
    /// Above this (px) a picture is cut to the window, and drawn again over a dark picture instead of held as an image.
    static let wholePixels: CGFloat = 1_500_000
    static let wholeSide: CGFloat = 4_096

    /// Its events' (`PaperEventsSplit.Group.id`).
    let id: String
    private(set) var picture: PaperEventsPicture
    /// The picture's place in the view.
    private(set) var frame: CGRect
    /// All of the events, not cut to the window.
    private(set) var isWhole: Bool
    /// The canvas shows the paper's image.
    private(set) var isShared = false
    /// Goes up when the picture is another one.
    private(set) var version = 0
    /// Off the screen and not drawn yet: its layers are empty.
    private(set) var isWaiting = false
    private var image: CGImage?
    let layer = PaperEventsLayer()
    /// Every layer that shows it: `layer` and those in the canvas.
    private let shownIn = NSHashTable<PaperEventsLayer>.weakObjects()

    var group: PaperEventsSplit.Group { picture.group }

    /// nil: off the window.
    init?(_ group: PaperEventsSplit.Group, in view: PaperView, zoom: CGFloat) {
        guard let (picture, frame, whole) = Self.place(group, in: view, zoom: zoom) else { return nil }
        id = group.id
        self.picture = picture
        self.frame = frame
        isWhole = whole
    }

    private static func place(_ group: PaperEventsSplit.Group, in view: PaperView, zoom: CGFloat) -> (PaperEventsPicture, frame: CGRect, whole: Bool)? {
        let window = view.contentWindow, rect = view.placeInView(group.rect)
        guard rect.intersects(view.bounds) else { return nil }
        let grid = PaperPixelGrid(size: view.bounds.size, scale: view.contentScaleFactor)
        var pixels = grid.pixels(over: rect)
        // Stretched, an event's edge mixes with the clear pixel next to it: that one is in the picture too.
        if !grid.isWhole { pixels = pixels.insetBy(dx: -1, dy: -1) }
        let whole = pixels.width * pixels.height <= wholePixels && max(pixels.width, pixels.height) <= wholeSide
        if !whole { pixels = pixels.intersection(CGRect(x: 0, y: 0, width: grid.width, height: grid.height)) }
        guard !pixels.isEmpty else { return nil }
        return (PaperEventsPicture(group, pixels: pixels, grid: grid, window: window, zoom: zoom), grid.frame(of: pixels), whole)
    }

    /// Measures the words of the month's chips on items on another thread while this one draws the paper: the pictures of `groups`,
    /// drawn after it, lay their ground as wide as these words (`MonthPaper.chipTextBox`), and words never seen before took a
    /// quarter of the time the pictures took. A width that is not kept by then is measured there, the same number.
    static func measureAhead(_ groups: [PaperEventsSplit.Group], zoom: CGFloat) {
        let chips = groups.flatMap { group in group.look.chips.filter { chip in group.under.contains { $0.intersects(chip.frame) } } }
        guard !chips.isEmpty else { return }
        DispatchQueue.global(qos: .userInteractive).async {
            for chip in chips { _ = MonthPaper.chipTextBox(chip, zoom: zoom) }
        }
    }

    /// Takes `group` as it lies in `view` now; false: off the window. The picture is kept when nothing of it changed; another one
    /// waits while it is off the screen.
    func update(_ group: PaperEventsSplit.Group, in view: PaperView, zoom: CGFloat, onDark: (CGRect) -> Bool) -> Bool {
        guard let (next, place, whole) = Self.place(group, in: view, zoom: zoom) else { return false }
        let shared = whole && PaperPixelGrid(size: view.bounds.size, scale: view.contentScaleFactor).isWhole && onDark(place)
        if version == 0 || picture.key != next.key || shared != isShared {
            image = nil
            version += 1
            isWaiting = !view.isOnScreen(place)
        } else if isWaiting, view.isOnScreen(place) {
            isWaiting = false
        }
        picture = next
        frame = place
        isWhole = whole
        isShared = shared
        show(next, in: layer, at: place, of: view, imageOf: shared ? self : nil)
        return true
    }

    private func show(_ picture: PaperEventsPicture, in layer: PaperEventsLayer, at place: CGRect, of view: PaperView, imageOf source: PaperEventsPiece?) {
        shownIn.add(layer)
        layer.show(picture, at: place, of: view, imageOf: source, waits: isWaiting)
    }

    /// Asks its layers for the picture that waited.
    func stopWaiting() {
        guard isWaiting else { return }
        isWaiting = false
        for layer in shownIn.allObjects { layer.stopWaiting() }
    }

    /// Makes the picture that waited now.
    func drawWaiting() {
        stopWaiting()
        for layer in shownIn.allObjects { layer.displayIfNeeded() }
    }

    /// The image for both, made when it is first asked for.
    func sharedImage(in view: PaperView) -> CGImage? {
        if image == nil { image = picture.image(in: view) }
        return image
    }

    /// Shows the events over a dark picture at `cover` (in the view) in `layer` (nil: a new one), which lies in the layer cut to
    /// the picture. nil: none of them is there.
    func show(in layer: PaperEventsLayer?, over cover: CGRect, of view: PaperView) -> PaperEventsLayer? {
        guard frame.intersects(cover) else { return nil }
        if isShared {
            let layer = layer ?? PaperEventsLayer()
            show(picture, in: layer, at: frame.offsetBy(dx: -cover.minX, dy: -cover.minY), of: view, imageOf: self)
            return layer
        }
        // The canvas's pixels are the points × the scale; only what lies on the picture.
        let grid = PaperPixelGrid(size: CGSize(width: 1, height: 1), scale: view.contentScaleFactor)
        let pixels = grid.pixels(over: view.placeInView(group.rect).intersection(cover).intersection(view.bounds))
        guard !pixels.isEmpty else { return nil }
        let layer = layer ?? PaperEventsLayer()
        let made = PaperEventsPicture(group, pixels: pixels, grid: grid, window: view.contentWindow, zoom: picture.zoom)
        show(made, in: layer, at: grid.frame(of: pixels).offsetBy(dx: -cover.minX, dy: -cover.minY), of: view, imageOf: nil)
        return layer
    }
}

/// 1.7 (§3.10, 0q-59): the layer of events above the items: `PaperItemsStage.eventsLayer` holds one per piece and draws nothing
/// itself; `PaperItemsInCanvas` has its own over a dark picture. It is drawn again only when it shows another picture.
final class PaperEventsLayer: CALayer {
    private weak var paper: PaperView?
    private var picture: PaperEventsPicture?
    /// Whose image to show instead of drawing.
    private weak var source: PaperEventsPiece?
    /// Shows nothing until the picture is asked for (`PaperEventsPiece.isWaiting`).
    private var waits = false

    override init() {
        super.init()
        isOpaque = false
    }

    /// No implicit animation (`PaperItemLayerActions` without a table for each of the many layers).
    override func action(forKey event: String) -> CAAction? {
        nil
    }

    override init(layer: Any) {
        super.init(layer: layer)
    }

    required init?(coder: NSCoder) {
        nil
    }

    /// True while events show here (for the tests).
    var drawsEvents: Bool { contents != nil || !(sublayers ?? []).isEmpty }

    /// Shows `picture` at `frame`: the image of `source`, or drawn here; `waits`: nothing yet.
    @MainActor
    func show(_ picture: PaperEventsPicture, at frame: CGRect, of view: PaperView, imageOf source: PaperEventsPiece?, waits: Bool) {
        let same = self.picture?.key == picture.key && self.source === source && self.waits == waits
        paper = view
        self.picture = picture
        self.source = source
        self.waits = waits
        if self.frame != frame { self.frame = frame }
        if contentsScale != picture.scale { contentsScale = picture.scale }
        if same { return }
        if waits { contents = nil } else { setNeedsDisplay() }
    }

    func stopWaiting() {
        waits = false
        setNeedsDisplay()
    }

    override func display() {
        guard let paper, picture != nil, !waits, !bounds.isEmpty else {
            contents = nil
            return
        }
        if let source {
            MainActor.assumeIsolated { contents = source.sharedImage(in: paper) }
        } else {
            super.display()
        }
    }

    override func draw(in ctx: CGContext) {
        guard let picture, let paper else { return }
        MainActor.assumeIsolated {
            // The layer's points → the picture's pixels: they end at the layer's bottom (`PaperPixelGrid`).
            ctx.translateBy(x: 0, y: bounds.height - picture.size.height / picture.scale)
            ctx.scaleBy(x: 1 / picture.scale, y: 1 / picture.scale)
            picture.draw(in: ctx, view: paper)
        }
    }
}

/// 1.7 (§3.10, 0q-60): a place of the paper as it is now, over the paper's own picture and under the items: since that picture
/// was made, an item came to an event there (it is above the items now) or left it (it is back in the paper). When an item was
/// moved, this alone is drawn, not the paper. It goes when the paper is drawn again.
final class PaperMendLayer: CALayer {
    private weak var paper: PaperView?
    /// Its pixels, of the paper's (`grid`).
    private(set) var place = CGRect.null
    private var grid: PaperPixelGrid?
    /// The events above the items that it leaves out.
    private var above: Set<String> = []

    override init() {
        super.init()
        isOpaque = true
    }

    override init(layer: Any) {
        super.init(layer: layer)
    }

    required init?(coder: NSCoder) {
        nil
    }

    /// No implicit animation (as `PaperEventsLayer`).
    override func action(forKey event: String) -> CAAction? {
        nil
    }

    /// Shows `place` of the paper without the events of `above` that lie there.
    @MainActor
    func show(_ place: CGRect, of grid: PaperPixelGrid, in view: PaperView, without above: Set<String>) {
        let same = paper === view && self.place == place && self.above == above
        paper = view
        self.place = place
        self.grid = grid
        self.above = above
        let frame = grid.frame(of: place)
        if self.frame != frame { self.frame = frame }
        if contentsScale != grid.scale { contentsScale = grid.scale }
        if !same { setNeedsDisplay() }
    }

    private func exact() { contents = place.isEmpty ? nil : PaperPixelGrid.image(place.size) { draw(in: $0) } }

    /// Drawn one pixel larger on every side and cut to the place: a line whose path lies just beyond what is drawn into is left out,
    /// though half of its width reaches in (the edge of an event that begins where the place ends).
    override func display() {
        if MUT("RF-79") { exact(); return }
        let larger = place.insetBy(dx: -1, dy: -1).size, own = CGRect(origin: CGPoint(x: 1, y: 1), size: place.size)
        contents = place.isEmpty ? nil : PaperPixelGrid.image(larger) { draw(in: $0) }?.cropping(to: own)
    }

    override func draw(in ctx: CGContext) {
        guard let paper, let grid else { return }
        MainActor.assumeIsolated {
            UIGraphicsPushContext(ctx)
            defer { UIGraphicsPopContext() }
            // The pixels of `display`'s picture → the paper's units.
            let place = place.insetBy(dx: MUT("RF-79") ? 0 : -1, dy: MUT("RF-79") ? 0 : -1)
            let scale = grid.scale, zoom = max(paper.zoomScale, 0.01), big = zoom * scale, window = paper.contentWindow
            let page = CGPoint(x: -window.minX * scale - place.minX, y: -window.minY * scale + grid.shift - place.minY)
            ctx.translateBy(x: page.x, y: page.y)
            ctx.scaleBy(x: big, y: big)
            // A little more than the place: the ring of an event next to it reaches in.
            let part = CGRect(x: -page.x / big, y: -page.y / big, width: place.width / big, height: place.height / big).insetBy(dx: -4 / zoom, dy: -4 / zoom)
            // 1.8 (§3.13): as `PaperView.draw`.
            if paper.relief != nil {
                ReliefPaper.fillPaper(ctx, dirty: part)
            } else {
                ctx.setFillColor(PaperPalette.paper.cgColor)
                ctx.fill(part)
            }
            paper.drawPaperPart(in: ctx, dirty: part, zoom: zoom)
        }
    }
}
