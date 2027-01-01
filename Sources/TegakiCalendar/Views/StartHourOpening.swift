import CoreGraphics
import DayKit
import Foundation
import Layout

/// 1.9: where 設定 「表示開始時刻」 (`StartHourChoice`) puts a week or a day page. Pure numbers in paper lu; the month and the year have
/// no hours, so every answer for them is nil. Without a chosen hour nothing here is asked and the page opens as 1.8's.
///
/// The paper goes on below 24:00, so the chosen hour can stand at the top at every zoom, without a fold and without another scale.
enum StartHourOpening {
    /// What the canvas of a page needs to open at the hour (`InkCanvasView.openingAt`). `y`: the paper y of the hour. `midX`: the
    /// middle of the page (the band's lu on the joined path). `zoom`: the zoom the page is expected to open at. `usesRect`: at the
    /// opening zoom and at 等倍 the canvas is told by a rect, since it does not read `initialScrollY` at the opening zoom; zoomed in by
    /// a pinch by `initialScrollY` alone, so the x stays on today's column.
    struct Start: Equatable {
        var y: CGFloat
        var midX: CGFloat
        var zoom: CGFloat
        var usesRect: Bool
    }

    /// Longer than any screen at any zoom, so `ZoomPolicy.revealOffset` lines the rect up with its start.
    static let longHeight: CGFloat = 10_000

    /// The paper y of `hour` on a week or a day page.
    static func y(_ hour: Int, in page: any PageLayout) -> CGFloat? {
        minuteY(hour * 60, in: page)
    }

    /// The rect that takes the paper to `y` and leaves its x alone: `midX` is a place on the screen, the rect has no width, and its start
    /// is `ZoomPolicy.revealMargin` below `y`, which the canvas takes off again. With `zoom` a little off the real one the page
    /// opens at most those 8 pt early, or under 1 pt late.
    static func rect(y: CGFloat, midX: CGFloat, zoom: CGFloat) -> CGRect {
        CGRect(x: midX, y: y + margin(zoom), width: 0, height: longHeight)
    }

    /// 「今日」 at the opening zoom on the page that holds today: the y it goes to when the now line is out of sight — the chosen hour, or
    /// before that hour an hour before now, not above 0:00 — and the now line's y (never above the first). nil for every other page.
    static func todayLines(_ hour: Int, in page: any PageLayout, now: Date, calendar: Calendar) -> (top: CGFloat, nowLine: CGFloat)? {
        guard holdsToday(page, now: now, calendar: calendar) else { return nil }
        let minute = TimedEventEngine.minutesOfDay(now, calendar: calendar)
        guard let top = minuteY(minute < hour * 60 ? max(0, minute - 60) : hour * 60, in: page), let line = minuteY(minute, in: page) else { return nil }
        return (top, line)
    }

    /// 「今日」 on the one page that already shows today, for the screen's `revealRect`. At the opening zoom `todayLines` as a rect in the
    /// middle of the page: the now line in sight and the paper not below the hour, nothing moves (the screen does not know the
    /// paper's y, so from below the hour it goes back to it). Zoomed in or at 等倍 today's column from an hour before now, as the
    /// joined pages' 「今日」 (`ScreenPaths.todayRect`). nil when the page does not hold today.
    static func todayRect(_ hour: Int, in page: any PageLayout, now: Date, calendar: Calendar = DayKey.deviceCalendar, zoom: CGFloat,
                          atOpening: Bool) -> CGRect? {
        guard let lines = todayLines(hour, in: page, now: now, calendar: calendar) else { return nil }
        guard atOpening else {
            var column = CGRect(origin: .zero, size: page.size)
            if let week = page as? WeekPageLayout, let index = week.days.firstIndex(of: DayKey(now, calendar: calendar)) { column = week.columnFrame(index) }
            let hourBefore = PageNavigation.initialScrollY(page, now: now, calendar: calendar)
            return CGRect(x: column.minX, y: hourBefore + margin(zoom), width: column.width, height: longHeight)
        }
        let start = lines.top + margin(zoom)
        return CGRect(x: page.size.width / 2, y: start, width: 0, height: max(0, lines.nowLine - start))
    }

    /// Where the page behind the settings goes when the choice changed: the hour, or with 「自動」 (`hour` nil) where 1.8 opens the page —
    /// 0:00 at the opening zoom (`capped`, the iPhone on its side: today's page an hour before now), else an hour before now or 7:00.
    static func changedY(_ hour: Int?, in page: any PageLayout, now: Date, calendar: Calendar = DayKey.deviceCalendar, atOpening: Bool,
                         capped: Bool = false) -> CGFloat? {
        if let hour { return y(hour, in: page) }
        guard minuteY(0, in: page) != nil else { return nil }
        let opensAtMidnight = atOpening && !(capped && holdsToday(page, now: now, calendar: calendar))
        return opensAtMidnight ? 0 : PageNavigation.initialScrollY(page, now: now, calendar: calendar)
    }

    /// Whether `zoom` is the opening zoom (or below it) of the one page or the window `layout` in a paper area of `area`.
    @MainActor static func isOpeningZoom(_ zoom: CGFloat, of layout: any PageLayout, area: CGSize) -> Bool {
        let bounds = (layout as? SpanLayout).map { $0.plan.zoomBounds(overview: InkCanvasView.bandOverview($0), viewport: area) }
            ?? ZoomPolicy.bounds(layout.kind, overview: ZoomPolicy.overviewSize(layout), viewport: area)
        return ZoomPolicy.ratio(forZoom: zoom, bounds: bounds) <= ScreenPaths.overviewRatio
    }

    static func holdsToday(_ page: any PageLayout, now: Date, calendar: Calendar) -> Bool {
        let today = DayKey(now, calendar: calendar)
        return (page as? WeekPageLayout)?.days.contains(today) ?? ((page as? DayPageLayout)?.day == today)
    }

    private static func minuteY(_ minute: Int, in page: any PageLayout) -> CGFloat? {
        (page as? WeekPageLayout)?.minutesToY(minute) ?? (page as? DayPageLayout)?.minutesToY(minute)
    }

    private static func margin(_ zoom: CGFloat) -> CGFloat {
        zoom.isFinite && zoom > 0 ? ZoomPolicy.revealMargin / zoom : 0
    }
}

extension InkCanvasView {
    /// 1.9: this canvas opening at the chosen hour. nil gives the canvas back as it is, and so does a rect that waits already (a time in a
    /// card, 「元のページで見る」, 「今日」): that place wins. The first layout reads no rect beside `initialPaperOffset` (today's page of an
    /// iPhone on its side has one), so that one goes; the page still opens in the middle of the screen.
    @MainActor func openingAt(_ start: StartHourOpening.Start?) -> InkCanvasView {
        guard let start, revealRect == nil || MUT("S7") else { return self }
        var canvas = self
        canvas.initialPaperOffset = nil
        canvas.initialScrollY = start.y
        if start.usesRect { canvas.revealRect = StartHourOpening.rect(y: start.y, midX: start.midX, zoom: start.zoom) }
        return canvas
    }
}

extension ScreenPaths {
    /// 1.9: where the week or day `page` (its left edge at `origin` in the canvas's lu) opens with an hour chosen, for
    /// `InkCanvasView.openingAt`. nil, 1.8's opening: without an hour, on a month or a year, with a photo's own place
    /// (`--screenshot-offset`, `--screenshot-offset-x`), and for a page 「今日」 opened (`openedByToday`) wherever the whole day is not on the
    /// screen, since 1.8 opens that an hour before now. 「今日」 at the opening zoom: the hour, or before it an hour before now.
    /// `atOpening`: the page opens at its opening zoom. `fit`: at 等倍. `capped`: at the iPhone's opening zoom on its side.
    func openingStart(page: any PageLayout, origin: CGFloat, zoom: CGFloat, atOpening: Bool, fit: Bool, capped: Bool, now: Date) -> StartHourOpening.Start? {
        guard let hour = startHour(), shot?.offset == nil, shot?.spanOpeningOffsetX == nil, var y = StartHourOpening.y(hour, in: page) else { return nil }
        if openedByToday, let today = StartHourOpening.todayLines(hour, in: page, now: now, calendar: startHourCalendar) {
            guard atOpening, !capped else { return nil }
            y = today.top
        }
        return StartHourOpening.Start(y: y, midX: origin + page.size.width / 2, zoom: zoom, usesRect: atOpening || fit)
    }

    /// `openingStart` for the canvas of `layout`, the one page or the window (then `focusPageId` is the page it opens on): `zoom` is the
    /// screen's estimate over the paper area `area`, `fit` whether the kind is kept at 等倍.
    func openingStart(layout: any PageLayout, focusPageId: String, zoom: CGFloat, area: CGSize, fit: Bool, now: Date) -> StartHourOpening.Start? {
        guard startHour() != nil, let (page, origin) = Self.startHourPage(focusPageId, of: layout) else { return nil }
        return openingStart(page: page, origin: origin, zoom: zoom, atOpening: StartHourOpening.isOpeningZoom(zoom, of: layout, area: area),
                            fit: fit, capped: Self.isCapped(layout, width: area.width, zoom: zoom), now: now)
    }

    /// The choice changed: the rect that takes the page on the screen there for the screen's `revealRect`, at the zoom and the x `viewport`
    /// says it has. nil when a month or a year is shown, or nothing is measured yet: the next week or day opens there.
    func startHourChangedRect(layout: any PageLayout, focusPageId: String, viewport: PaperViewport, area: CGSize, now: Date) -> CGRect? {
        guard viewport.width > 0, viewport.zoom > 0, let (page, _) = Self.startHourPage(focusPageId, of: layout),
              let y = StartHourOpening.changedY(startHour(), in: page, now: now, calendar: startHourCalendar,
                                                atOpening: StartHourOpening.isOpeningZoom(viewport.zoom, of: layout, area: area),
                                                capped: Self.isCapped(layout, width: viewport.width, zoom: viewport.zoom)) else { return nil }
        let rect = StartHourOpening.rect(y: y, midX: (viewport.offsetX + viewport.width / 2) / viewport.zoom, zoom: viewport.zoom)
        return revealOnWindow(rect) ?? rect
    }

    /// 「今日」 on the one page `layout` that shows today already, for the screen's `revealRect` (`StartHourOpening.todayRect`, at the zoom
    /// `viewport` says it has). nil without an hour (1.8: nothing moves), and for a page without today.
    func startHourTodayRect(onePage layout: any PageLayout, viewport: PaperViewport, area: CGSize, now: Date) -> CGRect? {
        guard let hour = startHour(), viewport.zoom > 0 else { return nil }
        return StartHourOpening.todayRect(hour, in: layout, now: now, zoom: viewport.zoom,
                                          atOpening: StartHourOpening.isOpeningZoom(viewport.zoom, of: layout, area: area))
    }

    /// 「元のページで見る」 came to the week or day `focusPageId` of `layout`, whose lines may stand above the hour: the rect that takes it to 0:00
    /// (`bandTopRect`; with 0:00 on the screen nothing moves), for the screen's `revealRect`. nil, and the page opens or stays as any
    /// other: without an hour (1.8), on a month or a year, zoomed in, at 等倍 and at the iPhone's opening zoom on its side, where the
    /// screen holds a part of the day and the hour is the better place to look.
    func startHourSourceRect(layout: any PageLayout, focusPageId: String, viewport: PaperViewport, area: CGSize) -> CGRect? {
        guard startHour() != nil, viewport.width > 0, viewport.zoom > 0, let (page, _) = Self.startHourPage(focusPageId, of: layout),
              StartHourOpening.y(0, in: page) != nil, StartHourOpening.isOpeningZoom(viewport.zoom, of: layout, area: area),
              !Self.isCapped(layout, width: viewport.width, zoom: viewport.zoom) else { return nil }
        return bandTopRect(midX: (viewport.offsetX + viewport.width / 2) / viewport.zoom)
    }

    /// The page `id` of what the canvas shows, and its left edge there (0 on the one page).
    private static func startHourPage(_ id: String, of layout: any PageLayout) -> (page: any PageLayout, origin: CGFloat)? {
        guard let band = layout as? SpanLayout else { return (layout, 0) }
        return band.slot(ofPage: id).map { (band.pages[$0], band.origin(ofSlot: $0)) }
    }

    private static func isCapped(_ layout: any PageLayout, width: CGFloat, zoom: CGFloat) -> Bool {
        (layout as? SpanLayout).map { atCappedOverview(layout: $0, width: width, zoom: zoom) } ?? false
    }

    /// The calendar the pages on the screen were laid out with.
    private var startHourCalendar: Calendar { span?.context.calendar ?? DayKey.deviceCalendar }
}
