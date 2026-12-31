import Holidays
import Layout
import SwiftUI
import UIKit

/// The fixed all-day band of the week / day page (M4B_CONTRACT §2.2, DESIGN §2.4 / §2.5): under the
/// sticky header, above the canvas, outside the paper, like the web version's .sh-allday and the
/// iOS Calendar app. It cannot be written on (a SwiftUI view: neither the Pencil nor a finger
/// reaches the paper through it, M4B-16).
///
/// Every number and colour class comes from `AllDayBandLayout` (担当 K) and `AllDayBandMetrics`:
/// the x positions follow the paper's horizontal offset and zoom through `viewport` (D2: the
/// 「終日」 gutter flows left with the paper), the lanes have point minimums (M4B-1), the height is
/// capped at 35 % of the page's visible height and the band scrolls inside past that. A bar opens
/// the editor (`onBarTap`), the empty part of a column creates an all-day event on that day
/// (`onColumnTap`, M4B-14); a tap on the gutter does nothing. Without all-day events the band is
/// an `EmptyView` (height 0, no line; M4B-2). The view never judges weekdays or holidays itself:
/// `band.tones` and `band.todayColumn` decide the column tints.
///
/// M4c (M4C contract §4.2 / §5.2): on the week page a double tap on a column goes to that day's page
/// (`onColumnDoubleTap`, D5 / M4C-15; a SwiftUI `TapGesture` cannot tell the Pencil from a finger,
/// so the Pencil's double tap goes too). The day page's band keeps the plain tap (a double tap does
/// nothing there, so the tap is not delayed either). While a pinch is in progress the screen passes
/// `laneZoom` (the zoom at the start of the pinch): the lane height, gap and text are frozen at it so
/// the band's height does not change under the pinch (M4C-27); the column x and widths keep
/// following `viewport` (D6).
struct AllDayBandView: View {
    var band: AllDayBandLayout
    /// The paper's horizontal offset, zoom and container width (§1.1).
    var viewport: PaperViewport
    /// Height (pt) of the area holding the band and the canvas: the base of the 35 % cap.
    var pageHeight: CGFloat
    /// The zoom the lane height / gap / text are computed at instead of `viewport.zoom` (frozen
    /// during a pinch, M4C-27); nil = `viewport.zoom`.
    var laneZoom: CGFloat? = nil
    /// 1.3 (docs/M7C_CONTRACT.md §3.8): the window of joined weeks or days whose bands (`span.bands`, the
    /// lanes packed over the window's days, `AllDayBandLanes`) are shown side by side, each page's columns,
    /// 「終日」 and bars from its slot's x, with `viewport` over the whole window. Every page has the window's
    /// lane count, so one band height; an event across a boundary keeps its lane and continues square into
    /// the next page. Only on the joined path (`PaperSpan.isJoined`) does 「終日」 give way where it does not
    /// fit its time column (`spanGutterLabel`). nil: `band` alone, 1.2.3's band. A window of one page draws
    /// its one band as `band` would be drawn.
    var span: PaperSpan? = nil
    /// eventId → the edit sheet.
    var onBarTap: (String) -> Void
    /// A column's empty part → the create sheet for that day's all-day event.
    var onColumnTap: (DayKey) -> Void
    /// A finger (or Pencil) double tap on a week column → that day's page (M4C-15).
    var onColumnDoubleTap: (DayKey) -> Void = { _ in }
    /// 1.5 (docs/R1_5_CONTRACT.md §2 (the S row), §3.8, 0i-11, 0i-48): a bar's long-press menu, SwiftUI's `.contextMenu`
    /// with 「開く」「複製」「削除」: the items of an event (`EventDragController.bandMenu`; an invitation or a calendar that
    /// cannot be changed has 「開く」 only, an event with attendees 「開く」「複製」), asked when the menu opens. nil, the
    /// default, is no menu (1.4.4's bar). The tap (`onBarTap`) and the spoken words (`barLabel`) do not change. A known
    /// limit: `.contextMenu` cannot tell the touch, so a Pencil's long press opens it too (the band is not written on; 1.10
    /// makes the band again in UIKit, finger only).
    var barMenu: ((String) -> [EventMenuItem])? = nil
    /// The title of a menu item (the screen's words).
    var menuTitle: (EventMenuItem) -> String = { _ in "" }
    /// A menu item chosen for an event (`EventDragController.bandChose`).
    var onBarMenu: (String, EventMenuItem) -> Void = { _, _ in }
    /// 1.8 (docs/R1_8_CONTRACT.md §2 (the P・B row), §3.12, §3.13, §3.14): the relief of the band — its paper in the relief colour
    /// and each bar as a thin slab in the event's tint (`ReliefInk.tint`), drawn over today's bar, which keeps the tap, the menu
    /// and the spoken words (`barView` is not changed, §5.2 9). nil (the default): today's band, pixel for pixel.
    var relief: ReliefStyle? = nil
    /// 1.8 (§2, §3.11): which part of the band this view draws. `.all` (the default) is today's one view; with the band's ink canvas
    /// (role B) the screen lays `.columns` (the column tints, the 「終日」 gutter, the paper and the line under the band) below the
    /// canvas and `.bars` (the bars, on no paper) between the two: the handwriting is over the bars.
    var layer: BandLayer = .all
    /// 1.8 (§2 (the P・B row), §3.1 row 5, §3.15, §5.2 row 9): VoiceOver's default activation of a bar (the edit, the screen's
    /// `openEdit`) once the bar's tap opens the card; nil (the default): the button's own activation, today's bar (`BandBarSpoken`).
    var onBarSpokenOpen: ((String) -> Void)? = nil
    /// 1.8 (§3.7): the bar's named action 「この予定の中身」 (the event's card); only with `onBarSpokenOpen`.
    var onBarSpokenContent: ((String) -> Void)? = nil
    /// 1.8 (§3.11; role B, `AllDayInkBand`): the band's heights with the writable row, and its own scroll, when this view is one layer
    /// of the band that is written on: no `ScrollView` of its own then. nil (the default): today's band.
    var ink: BandInkFrame? = nil
    /// 1.8 (§3.11; role B): the lanes the height is made for while someone writes (`WritingHold`); nil (the default): the bands' own.
    var heldLanes: Int? = nil

    /// Corner radius of a bar (0 on a side that continues past the band's range).
    static let barCorner: CGFloat = 4
    /// Horizontal padding of a bar's text, and the right padding of 「終日」.
    static let textPad: CGFloat = 6

    /// 1.3: one band of what the view shows and the paper x (lu) its page starts at.
    struct PlacedBand {
        /// The page's slot in the window (0 for `band` alone).
        var slot: Int
        var band: AllDayBandLayout
        /// `PaperSpan.origin(ofSlot:)`; 0 for `band` alone.
        var origin: CGFloat
    }

    /// The bands shown: `span`'s, each at its slot's x, or `band` alone at x 0 (1.2.3).
    static func placedBands(band: AllDayBandLayout, span: PaperSpan?) -> [PlacedBand] {
        guard let span = span, !span.bands.isEmpty else { return [PlacedBand(slot: 0, band: band, origin: 0)] }
        return span.bands.enumerated().map { PlacedBand(slot: $0.offset, band: $0.element, origin: span.origin(ofSlot: $0.offset)) }
    }

    private var placed: [PlacedBand] {
        Self.placedBands(band: band, span: span)
    }

    /// The lanes of the shown bands (the window's bands all have the window's count): `band.laneCount` alone.
    private var laneCount: Int {
        heldLanes ?? placed.reduce(0) { max($0, $1.band.laneCount) }
    }

    /// The kind whose lane gap and text size the band uses: the window's, or `band`'s.
    private var bandKind: PageKind {
        placed.first?.band.kind ?? band.kind
    }

    private var metrics: AllDayBandMetrics.Metrics {
        AllDayBandMetrics.metrics(kind: bandKind, laneCount: laneCount, zoom: laneZoom ?? viewport.zoom, pageHeight: pageHeight)
    }

    /// The container width; never negative or non-finite (a `frame` must not get those).
    private var width: CGFloat {
        viewport.width.isFinite ? max(0, viewport.width) : 0
    }

    var body: some View {
        if let ink {
            inkLayer(ink)
        } else if laneCount > 0 {
            let metrics = self.metrics
            ScrollView(.vertical, showsIndicators: true) {
                content(metrics)
                    .frame(width: width, height: metrics.contentHeight, alignment: .topLeading)
            }
            .scrollDisabled(!metrics.scrollsInside)
            .frame(width: width, height: metrics.visibleHeight)
            .paperGround(paperColor, relief: relief, paperWidth: paperWidth, viewport: viewport)
            .overlay(alignment: .bottom) { bandLine }
            .clipped()
        }
    }

    /// The line under the band; with the relief on only over the paper (`ReliefStrip`).
    @ViewBuilder
    private var bandLine: some View {
        if relief == nil {
            Rectangle().fill(lineStrongColor).frame(height: 1)
        } else {
            ReliefStrip(color: ReliefInk.lineStrong, beside: .clear, paperWidth: paperWidth, viewport: viewport).frame(height: 1)
        }
    }

    /// The width (lu) of the paper under the band: the window's, or one page's.
    var paperWidth: CGFloat { span?.size.width ?? ZoomPolicy.paperWidth(bandKind) }

    /// 1.8 (§3.11): the heights of this band with the writable row, for handwriting down to `inkBottom` (lu; nil: none); `before`, the row
    /// as it was last drawn, and `under`: `BandInkFrame`.
    func inkFrame(inkBottom: CGFloat?, before: CGFloat? = nil, under: CGFloat = 0) -> BandInkFrame {
        BandInkFrame(kind: bandKind, laneCount: laneCount, zoom: viewport.zoom, laneZoom: laneZoom, pageHeight: pageHeight, inkBottom: inkBottom,
                     before: before, under: under, headingPlay: BandInkFrame.headingPlay(relief: relief != nil, joined: span?.isJoined == true))
    }

    /// 1.8 (§3.11): this layer of the band that is written on: the content (as deep as the writable row) moved up by the band's own
    /// scroll, on the paper with the line under it (`.columns`), or alone (`.bars`). The canvas over both takes the touches.
    @ViewBuilder
    private func inkLayer(_ ink: BandInkFrame) -> some View {
        let layer = content(ink.lanes)
            .offset(y: -ink.scrollY)
            .frame(width: width, height: ink.visibleHeight, alignment: .topLeading)
        if self.layer == .bars {
            layer.clipped()
        } else {
            layer
                .paperGround(paperColor, relief: relief, paperWidth: paperWidth, viewport: viewport)
                .overlay(alignment: .bottom) { bandLine }
                .clipped()
        }
    }

    /// 1.8 (§3.11): the bar at `point` (pt, in the content of `metrics`: the band's own scroll is in it) and its place there, where
    /// `barView` lays it; the one drawn last of two. For the band's canvas, which lies over the bars.
    func bar(at point: CGPoint, _ metrics: AllDayBandMetrics.Metrics) -> (eventId: String, rect: CGRect)? {
        for page in placed.reversed() {
            for bar in page.band.bars.reversed() {
                let rect = CGRect(x: viewport.x(ofPaper: page.origin + bar.minX), y: metrics.laneTop(bar.lane),
                                  width: max(0, viewport.width(ofPaper: bar.maxX - bar.minX)), height: metrics.lane)
                if rect.contains(point) { return (bar.eventId, rect) }
            }
        }
        return nil
    }

    /// 1.8 (§3.11): the bar's long-press menu as UIKit's, for the same canvas: `BandMenuItems`'s buttons.
    func uiMenu(of eventId: String) -> UIMenu? {
        guard let items = barMenu?(eventId), !items.isEmpty else { return nil }
        return UIMenu(children: items.map { item in
            UIAction(title: menuTitle(item), image: UIImage(systemName: EventDragOverlay.symbol(for: item)),
                     attributes: item == .delete ? .destructive : []) { _ in onBarMenu(eventId, item) }
        })
    }

    // MARK: - Content

    /// The columns (tint + tap target), the 「終日」 gutter and the bars, all placed by paper x
    /// through `viewport` and by lane through `metrics`. 1.3: of every placed band in turn (the columns of
    /// all, then the gutters, then the bars), each moved by its page's x; `band` alone is at x 0.
    /// 1.8: `.columns` leaves out the bars, `.bars` the columns and the gutters; with `relief` each bar's slab lies over it.
    private func content(_ metrics: AllDayBandMetrics.Metrics) -> some View {
        let placed = self.placed
        let joined = span?.isJoined == true
        return ZStack(alignment: .topLeading) {
            if layer != .bars {
                ForEach(placed, id: \.slot) { page in
                    ForEach(page.band.days.indices, id: \.self) { index in
                        column(page, index, metrics)
                    }
                }
                ForEach(placed, id: \.slot) { page in
                    gutterLabel(page, joined: joined, metrics)
                }
            }
            if layer != .columns {
                ForEach(placed, id: \.slot) { page in
                    ForEach(page.band.bars) { bar in
                        barView(page, bar, metrics)
                    }
                }
                if let relief {
                    ForEach(placed, id: \.slot) { page in
                        ForEach(page.band.bars) { bar in
                            reliefBar(page, bar, metrics, relief: relief)
                        }
                    }
                }
            }
        }
        .frame(width: width, height: metrics.contentHeight, alignment: .topLeading)
    }

    /// 1.8 (§3.12, §3.13): a bar's thin slab, laid over today's bar (`barView`) at its place: the face in the event's tint over a
    /// side band of `ReliefPaper.barThickness` in the edge colour, the event's stripe on the left (not where it continues), the
    /// title in the tint's text colour, a trace of a shadow below. Neither touched nor read (the bar below takes the tap, the menu and VoiceOver); half a
    /// point wider on every side, so no edge of the bar below shows past it.
    private func reliefBar(_ page: PlacedBand, _ bar: AllDayBandBar, _ metrics: AllDayBandMetrics.Metrics, relief: ReliefStyle) -> some View {
        let x = viewport.x(ofPaper: page.origin + bar.minX)
        let barWidth = max(0, viewport.width(ofPaper: bar.maxX - bar.minX))
        let shape = Self.barShape(bar)
        let tint = ReliefInk.tint(hex: bar.colorHex, past: false, increasedContrast: relief.increasedContrast)
        let side = ReliefPaper.barThickness
        let stripe: CGFloat = bar.continuesLeft ? 0 : ReliefPaper.eventStripe
        let cover: CGFloat = 0.5
        // The sides where the bar runs over the week's edge (a day's bar ends inside its column).
        let goesOn: Edge.Set = page.band.kind == .day ? [] : [bar.continuesLeft ? .leading : [], bar.continuesRight ? .trailing : []]
        let title = Self.barTitle(bar.title, width: barWidth, size: metrics.text, stripe: stripe, least: 1.5)
        return Text(title.text)
            .font(.system(size: title.size, weight: .semibold))
            .foregroundStyle(Color(uiColor: tint.text))
            .lineLimit(1)
            .truncationMode(.tail)
            .fixedSize(horizontal: title.isShort, vertical: false)
            .padding(.leading, title.leading)
            .padding(.trailing, title.isShort ? 0 : Self.textPad)
            .frame(width: barWidth + 2 * cover, height: max(0, metrics.lane + 2 * cover - side), alignment: .leading)
            .background(alignment: .leading) {
                Rectangle().fill(Color(uiColor: tint.event)).frame(width: stripe + cover)
            }
            .background(Color(uiColor: tint.face))
            .clipShape(shape)
            .overlay {
                shape.stroke(Color(uiColor: tint.edge), lineWidth: relief.increasedContrast ? ReliefPalette.increasedEdgeWidth : 0.5)
            }
            .frame(width: barWidth + 2 * cover, height: metrics.lane + 2 * cover, alignment: .top)
            .background(shape.fill(Color(uiColor: tint.edge)))
            .background {
                if !relief.reduceTransparency {
                    let sheets = ReliefSheets(shape: shape, shade: ReliefPaper.bandShade)
                    if goesOn.isEmpty {
                        sheets
                    } else {
                        // Cut there, so nothing of it lies beside the week.
                        sheets.mask { Rectangle().padding(-4).padding(goesOn, 4 + cover) }
                    }
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .offset(x: x - cover, y: metrics.laneTop(bar.lane) - cover)
    }

    /// One day column: the today / weekend tint over the whole content height, tappable for 「その日の
    /// 終日予定を追加」. On the week page a double tap goes to the day page instead (M4C-15): the two
    /// taps are one exclusive gesture, so the single tap waits for the double tap to fail (about 0.3 s,
    /// M4C-6); the day page's band keeps the plain tap.
    private func column(_ page: PlacedBand, _ index: Int, _ metrics: AllDayBandMetrics.Metrics) -> some View {
        let band = page.band
        let day = band.days[index]
        let x = index < band.columnMinX.count ? viewport.x(ofPaper: page.origin + band.columnMinX[index]) : 0
        let columnWidth = max(0, viewport.width(ofPaper: band.columnWidth))
        let shape = Rectangle()
            .fill(Self.columnTint(band, index) ?? Color.clear)
            .frame(width: columnWidth, height: metrics.contentHeight)
            .contentShape(Rectangle())
        return Group {
            if band.kind == .day {
                shape.onTapGesture { onColumnTap(day) }
            } else {
                shape
                    .gesture(
                        TapGesture(count: 2).onEnded { onColumnDoubleTap(day) }
                            .exclusively(before: TapGesture(count: 1).onEnded { onColumnTap(day) })
                    )
                    // VoiceOver's activate is the single tap (`.gesture` does not add one itself).
                    .accessibilityAction { onColumnTap(day) }
            }
        }
        .accessibilityLabel(Self.columnLabel(day))
        .accessibilityAddTraits(.isButton)
        .offset(x: x)
    }

    /// 「終日」 in the gutter `[paper 0, paper gutter]`, right-aligned, on the first lane. It moves
    /// with the paper (D2), so it leaves the screen when the paper is scrolled to the right. 1.2 (F-7):
    /// a language whose word does not fit the gutter takes the short form, or shows nothing; ja is
    /// 1.1's, also where the gutter cuts it. 1.3: in every page's time column of the window, and on the
    /// joined path only where it fits whole (`spanGutterLabel`; a cut 「終日」 in each of 9 narrow gutters
    /// would be a row of marks). With the relief on: a whole word or nothing, in every language (`allDayWord`).
    @ViewBuilder
    private func gutterLabel(_ page: PlacedBand, joined: Bool, _ metrics: AllDayBandMetrics.Metrics) -> some View {
        let gutterWidth = max(0, viewport.width(ofPaper: page.band.gutter))
        // 1.8: with the relief on the whole word, smaller in a narrow column, as the hours under it are; the same rule joined or not.
        let pad = relief == nil ? Self.textPad : min(Self.textPad, gutterWidth * 0.12), plain = AllDayBandMetrics.labelPoints
        let label: (word: String, size: CGFloat)? = relief != nil
            ? PaperWords.allDayWord(room: gutterWidth - pad, fontSize: plain, L.language)
            : (joined ? Self.spanGutterLabel(widthPoints: gutterWidth, language: L.language)
                : PaperWords.allDayLabel(widthPoints: gutterWidth, fontSize: plain, L.language)).map { ($0, plain) }
        if let label {
            Text(label.word)
                .font(.system(size: label.size))
                .foregroundStyle(ink3)
                .lineLimit(1)
                .fixedSize(horizontal: relief != nil, vertical: false)
                .padding(.trailing, pad)
                .frame(width: gutterWidth, height: metrics.lane, alignment: .trailing)
                .clipped()
                .accessibilityHidden(true)
                .offset(x: viewport.x(ofPaper: page.origin), y: metrics.laneTop(0))
        }
    }

    /// 1.3 (the lead's decision 4): 「終日」 of a joined page's gutter — `PaperWords.allDayLabel`'s word, in
    /// every language (ja included) only when it fits `widthPoints` with `textPad` and 2 pt to spare, else
    /// nothing.
    static func spanGutterLabel(widthPoints: CGFloat, language: UILanguage) -> String? {
        guard widthPoints.isFinite,
              let label = PaperWords.allDayLabel(widthPoints: widthPoints, fontSize: AllDayBandMetrics.labelPoints, language) else { return nil }
        let font = UIFont.systemFont(ofSize: AllDayBandMetrics.labelPoints)
        return PaperText.naturalWidth(of: label, font: font) + textPad + 2 <= widthPoints ? label : nil
    }

    /// One bar: the event's colour, its title cut at the bar's edge (D4), round corners except on a
    /// side that continues past the band. A button: a Pencil tap works like a finger tap.
    private func barView(_ page: PlacedBand, _ bar: AllDayBandBar, _ metrics: AllDayBandMetrics.Metrics) -> some View {
        let x = viewport.x(ofPaper: page.origin + bar.minX)
        let barWidth = max(0, viewport.width(ofPaper: bar.maxX - bar.minX))
        let shape = Self.barShape(bar)
        let fill = Color(uiColor: PaperPalette.color(hex: bar.colorHex))
        let text = Color(uiColor: PaperPalette.readableText(on: bar.colorHex))
        let title = Self.barTitle(bar.title, width: barWidth, size: metrics.text)
        return Button {
            onBarTap(bar.eventId)
        } label: {
            Text(title.text)
                .font(.system(size: title.size, weight: .semibold))
                .foregroundStyle(text)
                .lineLimit(1)
                .truncationMode(.tail)
                .fixedSize(horizontal: title.isShort, vertical: false)
                .padding(.leading, title.leading)
                .padding(.trailing, title.isShort ? 0 : Self.textPad)
                .frame(width: barWidth, height: metrics.lane, alignment: .leading)
                .background(shape.fill(fill))
                .clipShape(shape)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .modifier(BandBarMenu(eventId: bar.eventId, items: barMenu, title: menuTitle, onChoose: onBarMenu))
        .accessibilityLabel(Self.barLabel(bar))
        .modifier(BandBarSpoken(eventId: bar.eventId, open: onBarSpokenOpen, content: onBarSpokenContent))
        .offset(x: x, y: metrics.laneTop(bar.lane))
    }

    /// What a bar says of its title in `width` pt, the event's `stripe` at its left end.
    struct BarTitle: Equatable {
        var text: String
        var size: CGFloat
        var leading: CGFloat
        /// Laid out as wide as it is, not cut to the bar with 「…」.
        var isShort = false
    }

    /// The whole title, or cut at the bar's end with 「…」, as ever, unless that leaves hardly a letter of it: under `least` times the type's size
    /// of letters (0: none at all, as in 1.2.3's bars), or none. Up to 1.8 the bars of a narrow week said 「…」 and nothing else. There the title
    /// goes to the bar's edges, whole where a little smaller does (`shortTitleLeast`), else as many whole letters as there is room for, without
    /// a 「…」 that would take the place of two of them; in a bar too narrow for one its first letter, as small as it can be read.
    static func barTitle(_ title: String, width: CGFloat, size: CGFloat, stripe: CGFloat = 0, least: CGFloat = 0) -> BarTitle {
        let usual = BarTitle(text: title, size: size, leading: textPad + stripe), room = width - 2 * textPad - stripe
        func wide(_ text: String, _ size: CGFloat) -> CGFloat { PaperText.keptWidth(of: text, font: .systemFont(ofSize: size, weight: .semibold)) }
        // A page's bars are asked at every step of a pinch: a wide bar's title is not measured.
        guard width.isFinite, width > 0, room < size * 6, let first = title.first, wide(title, size) > room else { return usual }
        // The longest start of the title in `room`, `more` after it.
        func start(_ room: CGFloat, _ more: String) -> String {
            var kept = ""
            for letter in title.prefix(24) {
                guard wide(kept + String(letter) + more, size) <= room else { break }
                kept.append(letter)
            }
            return kept
        }
        let kept = start(room, "…")
        if !kept.isEmpty, wide(kept, size) >= size * least { return usual }
        let leading = stripe + shortTitlePad, all = width - leading - 1
        if let smaller = stride(from: size, through: min(size, shortTitleLeast), by: -0.5).first(where: { wide(title, $0) <= all }) {
            return BarTitle(text: title, size: smaller, leading: leading, isShort: true)
        }
        let whole = start(all, "")
        if !whole.isEmpty { return BarTitle(text: whole, size: size, leading: leading, isShort: true) }
        let letter = String(first), small = stride(from: size, to: leastTitle, by: -0.5).first { wide(letter, $0) <= all } ?? leastTitle
        return BarTitle(text: letter, size: small, leading: leading, isShort: true)
    }

    /// Before a title that goes to its bar's edges (pt), the least size of a whole one there, and of a single letter.
    static let shortTitlePad: CGFloat = 2.5
    static let shortTitleLeast: CGFloat = 9
    static let leastTitle: CGFloat = 6

    // MARK: - Helpers

    /// The tint of column `index`: today wins (`todayTint` on the week page, `todayTintSoft` on the
    /// day page), then Saturday / Sunday / holiday (`weekendTint` / `weekendTintSoft`, the same as
    /// the paper's columns); nil for a plain weekday.
    private static func columnTint(_ band: AllDayBandLayout, _ index: Int) -> Color? {
        let soft = band.kind == .day
        if band.todayColumn == index {
            return Color(uiColor: soft ? PaperPalette.todayTintSoft : PaperPalette.todayTint)
        }
        guard index < band.tones.count, band.tones[index] != .normal else { return nil }
        return Color(uiColor: soft ? PaperPalette.weekendTintSoft : PaperPalette.weekendTint)
    }

    /// Round corners of `barCorner`, squared off on the side the event continues past.
    static func barShape(_ bar: AllDayBandBar) -> UnevenRoundedRectangle {
        let left: CGFloat = bar.continuesLeft ? 0 : barCorner
        let right: CGFloat = bar.continuesRight ? 0 : barCorner
        return UnevenRoundedRectangle(
            topLeadingRadius: left,
            bottomLeadingRadius: left,
            bottomTrailingRadius: right,
            topTrailingRadius: right
        )
    }

    /// 「題名（予定を編集）」
    static func barLabel(_ bar: AllDayBandBar) -> String {
        L.format("allday.bar.spoken", bar.title)
    }

    /// 「2026年10月7日(水) の終日予定を追加」
    static func columnLabel(_ day: DayKey) -> String {
        L.format("allday.column.spoken", DateText.spokenDay(day, L.language))
    }

    // 1.8 (§3.13, §3.14): the relief colours when `relief` is set, no paper and no line on the `.bars` layer; today's otherwise.
    private var paperColor: Color { layer == .bars ? Color.clear : Color(uiColor: relief == nil ? PaperPalette.paper : ReliefInk.paper) }
    private var ink3: Color { Color(uiColor: relief == nil ? PaperPalette.ink3 : ReliefInk.ink3) }
    private var lineStrongColor: Color {
        layer == .bars ? Color.clear : Color(uiColor: relief == nil ? PaperPalette.lineStrong : ReliefInk.lineStrong)
    }
}

/// 1.8 (docs/R1_8_CONTRACT.md §2, §3.11): the part of the all-day band an `AllDayBandView` draws (`AllDayBandView.layer`).
enum BandLayer: Equatable, Sendable {
    /// The whole band, today's one view (the default).
    case all
    /// The column tints and taps, the 「終日」 gutter, the paper and the line under the band: below the band's ink canvas.
    case columns
    /// The bars, on no paper: over the columns, below the band's ink canvas too.
    case bars
}

/// 1.5 (docs/R1_5_CONTRACT.md §3.8): a bar's `.contextMenu`, only when the screen gives the items (`AllDayBandView.barMenu`);
/// without them the bar is 1.4.4's. The items are read when the menu is shown (`BandMenuItems`), not on every scroll.
private struct BandBarMenu: ViewModifier {
    var eventId: String
    var items: ((String) -> [EventMenuItem])?
    var title: (EventMenuItem) -> String
    var onChoose: (String, EventMenuItem) -> Void

    func body(content: Content) -> some View {
        if let items {
            content.contextMenu {
                BandMenuItems(eventId: eventId, items: items, title: title, onChoose: onChoose)
            }
        } else {
            content
        }
    }
}

/// The buttons of a bar's menu, in the order of `EventMoveRules.menu` (「削除」 destructive; it asks before it removes).
private struct BandMenuItems: View {
    var eventId: String
    var items: (String) -> [EventMenuItem]
    var title: (EventMenuItem) -> String
    var onChoose: (String, EventMenuItem) -> Void

    var body: some View {
        ForEach(Array(items(eventId).enumerated()), id: \.offset) { _, item in
            Button(role: item == .delete ? .destructive : nil) {
                onChoose(eventId, item)
            } label: {
                Label(title(item), systemImage: EventDragOverlay.symbol(for: item))
            }
        }
    }
}

/// 1.3 (docs/M7C_CONTRACT.md §3.8, B_DESIGN.md §3.1): the lanes of a window's all-day band through one
/// session. The window's bands are laid out together over all of its days (`AllDayBandEngine.pages`), so
/// an event across the boundary of two pages keeps one lane (packed page by page, its lanes could swap
/// there). The lane count is decided again only when the window is laid out — at a shift, a reopening, an
/// event change — never while the band merely slides sideways, and it never goes down in a session: each
/// layout asks for at least the most lanes the session has shown (`minimumLaneCount`). A new session (the
/// screen's new `SpanSession`) starts a new value at 0. The pages' event lists may simply be put one after
/// another: an event in several of them counts once (`bands`). Nothing is stored.
struct AllDayBandLanes: Equatable {
    /// The most lanes this session has shown (0 before the first layout).
    private(set) var floor = 0

    init() {}

    /// The bands of a window whose days, left to right, are `days` (`PaperSpan.days`, or the days of the
    /// session's `SpanLayout` pages): one band per week (7 days each) or per day, every one with the
    /// window's lane count, at least `floor`; `floor` becomes that count.
    ///
    /// `events` may name an event more than once: the session keeps its events page by page
    /// (`[pageId: [LayoutEvent]]`, §3.8), and an event across two pages is in both lists. They are taken once
    /// per `LayoutEvent.id`, the first of each in the given order (`uniqueEvents`, as `EventKitService.events`
    /// does within one query), so the pages' lists put one after another give the window one bar per page
    /// for each event and the lane count of the events themselves. Without this the packing would place
    /// every copy (`MonthLayoutEngine.packAllDayLanes` keeps them all): the event twice on each page, on two
    /// lanes, with one lane too many — and two bars with one id in `ForEach(page.band.bars)`.
    mutating func bands(_ kind: PageKind, days: [DayKey], events: [LayoutEvent], now: Date, calendar: Calendar = DayKey.deviceCalendar,
                        holidays: HolidayCalendar) -> [AllDayBandLayout] {
        let bands = AllDayBandEngine.pages(kind, days: days, events: Self.uniqueEvents(events), now: now, calendar: calendar,
                                           holidays: holidays, minimumLaneCount: floor)
        floor = max(floor, bands.reduce(0) { max($0, $1.laneCount) })
        return bands
    }

    /// `events` with each `LayoutEvent.id` once, the first of it, in their order.
    static func uniqueEvents(_ events: [LayoutEvent]) -> [LayoutEvent] {
        var seen = Set<String>()
        return events.filter { seen.insert($0.id).inserted }
    }
}
