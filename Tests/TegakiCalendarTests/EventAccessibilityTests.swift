import Layout
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.5 (docs/R1_5_CONTRACT.md §3.14, §5.5 (the V row), §5.8 MV1–MV3; 0i-21, 0i-64): VoiceOver on the events of the paper
/// (`Paper/EventAccessibility.swift`).
/// - The names (MV1): 「10:00から11:00、会議」 and 「終日、会議」 in ja, en and de; the times are the event's own.
/// - The items of the week, the day, the month, the year and a joined window: how many, their paper rectangles, their order
///   (reading order on a page, the middle page of a window first) and their actions (the finger's menu rule: six for a
///   movable event of the time grid, open only for an invitation, a calendar that cannot be changed and an event with
///   attendees, open and delete over two days, zero-length and on the month and the year).
/// - The elements (MV2): their container is the canvas (the scroll view), never InkCanvasView's container; their frame is
///   the paper rectangle × the zoom in the canvas's coordinates, so it follows the scroll.
/// - The actions reach the screen's one dispatcher `perform` (S passes `EventDragController.perform(_:eventId:)`) with their
///   event and their action, once; 「削除」 asks it for `.delete` alone (its menu confirmation), no other action asks for
///   `.delete`, and an event that may not be deleted offers no 「削除」 (MV3's side here; the mutation of MV3 is the `.delete`
///   case of that `perform`, which S's tests catch).
@MainActor
final class EventAccessibilityTests: XCTestCase {
    // MARK: Data

    private let tue = DayKey(year: 2026, month: 10, day: 6)
    private let wed = DayKey(year: 2026, month: 10, day: 7)
    private let thu = DayKey(year: 2026, month: 10, day: 8)
    private let fri = DayKey(year: 2026, month: 10, day: 9)
    private let sat = DayKey(year: 2026, month: 10, day: 10)

    /// `day` at h:m on the device calendar (the layouts' and the names' calendar).
    private func at(_ day: DayKey, _ h: Int, _ m: Int = 0) -> Date {
        day.startOfDay().addingTimeInterval(TimeInterval(h * 3600 + m * 60))
    }

    private func event(_ id: String, _ title: String, _ start: Date, _ end: Date, allDay: Bool = false) -> LayoutEvent {
        LayoutEvent(id: id, title: title, allDay: allDay, start: start, end: end, colorHex: "#3366CC", calendarId: "cal-1")
    }

    /// The week of 2026-10-05 (Monday): an event of the person's own, an invitation, an event of a calendar that cannot be
    /// changed, one with attendees, one over midnight (two boxes), a zero-length one and an all-day one (not on the paper).
    private var weekEvents: [LayoutEvent] {
        [
            event("own", "会議", at(wed, 10), at(wed, 11)),
            event("invited", "招待", at(thu, 9), at(thu, 10)),
            event("readonly", "購読", at(thu, 13), at(thu, 14)),
            event("attendees", "打合せ", at(fri, 9), at(fri, 10)),
            event("overnight", "夜行", at(fri, 23), at(sat, 1)),
            event("zero", "メモ", at(tue, 15), at(tue, 15)),
            event("allday", "休み", wed.startOfDay(), thu.startOfDay(), allDay: true),
        ]
    }

    /// `EventMoveRules.canDrag`'s answers for the events above (nil = movable).
    private let refusals: [String: EventMoveRules.Refusal] = [
        "invited": .invited, "readonly": .readOnlyCalendar, "attendees": .hasAttendees, "overnight": .multiDay,
        "zero": .zeroLength, "allday": .allDay, "trip": .allDay, "cross": .allDay,
    ]

    private var now: Date { at(wed, 12) }

    private let six: [EventSpokenAction] = [.open, .earlier, .later, .previousDay, .nextDay, .delete]

    // MARK: Names (MV1)

    /// The names say the times: ja exactly as the contract writes it, en and de with the app's short times; all-day says so.
    func testNamesSayTheTimes() {
        XCTAssertEqual(EventAccessibility.label(title: "会議", start: at(wed, 10), end: at(wed, 11), allDay: false, language: .ja),
                       "10:00から11:00、会議")
        XCTAssertEqual(EventAccessibility.label(title: "会議", start: at(wed, 10), end: at(wed, 11), allDay: false), "10:00から11:00、会議",
                       "the screen's language (the tests run in ja)")
        XCTAssertEqual(EventAccessibility.label(title: "会議", start: wed.startOfDay(), end: thu.startOfDay(), allDay: true, language: .ja),
                       "終日、会議")
        XCTAssertEqual(EventAccessibility.label(title: "夜行", start: at(fri, 23), end: at(sat, 1), allDay: false, language: .ja),
                       "23:00から1:00、夜行", "an event over midnight says its own start and end")
        XCTAssertEqual(EventAccessibility.timeText(at(wed, 9, 5), language: .ja), "9:05", "ja's short time")

        let en = EventAccessibility.label(title: "Meeting", start: at(wed, 10), end: at(wed, 11), allDay: false, language: .en)
        let enStart = EventAccessibility.timeText(at(wed, 10), language: .en)
        let enEnd = EventAccessibility.timeText(at(wed, 11), language: .en)
        XCTAssertEqual(en, "\(enStart) to \(enEnd), Meeting")
        XCTAssertTrue(enStart.contains("10:00") && enEnd.contains("11:00"), "\(enStart) \(enEnd)")
        XCTAssertTrue(en.contains("10:00") && en.contains("11:00") && en.hasSuffix(", Meeting"), en)
        XCTAssertEqual(EventAccessibility.label(title: "Meeting", start: wed.startOfDay(), end: thu.startOfDay(), allDay: true, language: .en),
                       "All-day, Meeting")

        XCTAssertEqual(EventAccessibility.label(title: "Besprechung", start: at(wed, 10), end: at(wed, 11), allDay: false, language: .de),
                       "Von 10:00 bis 11:00, Besprechung")
        XCTAssertEqual(EventAccessibility.label(title: "Besprechung", start: wed.startOfDay(), end: thu.startOfDay(), allDay: true,
                                                language: .de), "Ganztägig, Besprechung")
    }

    // MARK: Actions

    /// The finger's menu rule (`EventMoveRules.menu`) with VoiceOver's moves (§3.14): six for a movable event of the time
    /// grid, open only for an invitation, a calendar that cannot be changed and attendees, open and delete for the rest.
    func testActionsFollowTheMenuRule() {
        XCTAssertEqual(EventAccessibility.actions(for: nil, onTimeGrid: true), six)
        XCTAssertEqual(EventAccessibility.actions(for: nil, onTimeGrid: true, moves: false), [.open, .delete],
                       "the spoken moves left for 1.5.1 (§8.5): 6 → 2")
        for refusal: EventMoveRules.Refusal in [.invited, .readOnlyCalendar, .hasAttendees] {
            XCTAssertEqual(EventAccessibility.actions(for: refusal, onTimeGrid: true), [.open], "\(refusal)")
            XCTAssertEqual(EventAccessibility.actions(for: refusal, onTimeGrid: false), [.open], "\(refusal)")
        }
        for refusal: EventMoveRules.Refusal in [.multiDay, .zeroLength, .allDay] {
            XCTAssertEqual(EventAccessibility.actions(for: refusal, onTimeGrid: true), [.open, .delete], "\(refusal)")
            XCTAssertEqual(EventAccessibility.actions(for: refusal, onTimeGrid: false), [.open, .delete], "\(refusal)")
        }
        XCTAssertEqual(EventAccessibility.actions(for: nil, onTimeGrid: false), [.open, .delete], "the month's and the year's own event")
        XCTAssertEqual(EventAccessibility.actions(for: .notFound, onTimeGrid: true), [], "gone: nothing")
        XCTAssertEqual(EventSpokenAction.allCases, six, "the same order as the type")
    }

    // MARK: Items of the pages

    /// The week: one item per box (two for the event over midnight), none for the all-day event, in reading order, each
    /// with its box's paper rectangle, its name and the actions of its refusal.
    func testWeekItems() {
        let events = weekEvents
        let week = WeekLayoutEngine.layout(WeekLayoutInput(focus: wed, events: events, inkBottoms: [:], now: now))
        let items = EventAccessibility.items(for: week, events: events, refusal: { self.refusals[$0] }, language: .ja)
        XCTAssertEqual(items.map(\.eventId), ["zero", "own", "invited", "readonly", "attendees", "overnight", "overnight"])
        let boxes = week.timedBoxes.sorted { ($0.day.dayNumber, $0.frame.minY) < ($1.day.dayNumber, $1.frame.minY) }
        XCTAssertEqual(boxes.count, 7)
        XCTAssertEqual(items.map(\.paperRect), boxes.map(\.frame), "the boxes' paper rectangles")
        XCTAssertEqual(Set(items.map(\.eventId)), Set(week.timedBoxes.map(\.eventId)))
        XCTAssertFalse(items.contains { $0.eventId == "allday" }, "the band keeps its buttons")

        let own = items[1]
        XCTAssertEqual(own.label, "10:00から11:00、会議")
        XCTAssertEqual(own.actions, six)
        XCTAssertEqual(items[2].actions, [.open], "invited")
        XCTAssertEqual(items[3].actions, [.open], "a calendar that cannot be changed")
        XCTAssertEqual(items[4].actions, [.open], "attendees: open only (no 「複製」 in VoiceOver)")
        XCTAssertEqual(items[5].actions, [.open, .delete], "over two days")
        XCTAssertEqual(items[6].label, "23:00から1:00、夜行", "the second day's box says the event's times")
        XCTAssertEqual(items[0].actions, [.open, .delete], "zero-length")

        let noMoves = EventAccessibility.items(for: week, events: events, refusal: { self.refusals[$0] }, moves: false, language: .ja)
        XCTAssertEqual(noMoves[1].actions, [.open, .delete])
    }

    /// The day: two overlapping events in the order of their tops; both movable.
    func testDayItems() {
        let events = [event("later", "昼", at(wed, 10, 30), at(wed, 11, 30)), event("own", "会議", at(wed, 10), at(wed, 11))]
        let day = DayLayoutEngine.layout(DayLayoutInput(day: wed, events: events, inkBottoms: [:], now: now))
        let items = EventAccessibility.items(for: day, events: events, refusal: { _ in nil }, language: .ja)
        XCTAssertEqual(items.map(\.eventId), ["own", "later"])
        XCTAssertEqual(items.map(\.label), ["10:00から11:00、会議", "10:30から11:30、昼"])
        for item in items {
            XCTAssertEqual(item.paperRect, day.timedBoxes.first { $0.eventId == item.eventId }?.frame)
            XCTAssertEqual(item.actions, six)
        }
    }

    /// The month: one item per bar (two for the all-day event over two week rows) and per event chip, none for 「+n件」, in
    /// reading order (row, day column, top); no moves on the month.
    func testMonthItems() throws {
        let busyDay = DayKey(year: 2026, month: 10, day: 20)
        let events = weekEvents
            + [event("trip", "旅行", fri.startOfDay(), DayKey(year: 2026, month: 10, day: 14).startOfDay(), allDay: true)]
            + (0..<7).map { event("busy\($0)", "用事\($0)", at(busyDay, 8 + $0), at(busyDay, 9 + $0)) }
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: events, inkBottoms: [:], now: now))
        let items = EventAccessibility.items(for: month, events: events, refusal: { self.refusals[$0] }, language: .ja)

        let more = try XCTUnwrap(month.timedChips.first { $0.moreCount > 0 }, "a day with 「+n件」")
        let eventChips = month.timedChips.filter { $0.eventId != nil && $0.moreCount == 0 }
        XCTAssertEqual(items.count, month.allDayBars.count + eventChips.count)
        XCTAssertEqual(month.allDayBars.filter { $0.eventId == "trip" }.count, 2, "the trip crosses a week row")
        XCTAssertFalse(items.contains { $0.paperRect == more.frame }, "「+n件」 is not an event")
        let rects = month.allDayBars.map(\.frame) + eventChips.map(\.frame)
        XCTAssertTrue(items.allSatisfy { item in rects.contains(item.paperRect) }, "the bars' and the chips' paper rectangles")
        XCTAssertTrue(rects.allSatisfy { rect in items.contains { $0.paperRect == rect } })

        XCTAssertEqual(Array(items.prefix(10).map(\.eventId)),
                       ["zero", "allday", "own", "invited", "readonly", "trip", "attendees", "overnight", "overnight", "trip"],
                       "row by row, day by day, from the top")
        XCTAssertTrue(items.dropFirst(10).allSatisfy { $0.eventId.hasPrefix("busy") })

        let byId = Dictionary(items.map { ($0.eventId, $0) }, uniquingKeysWith: { first, _ in first })
        XCTAssertEqual(byId["own"]?.label, "10:00から11:00、会議")
        XCTAssertEqual(byId["own"]?.actions, [.open, .delete], "moving by days on the month is 1.5.1")
        XCTAssertEqual(byId["trip"]?.label, "終日、旅行")
        XCTAssertEqual(byId["trip"]?.actions, [.open, .delete])
        XCTAssertEqual(byId["invited"]?.actions, [.open])
        XCTAssertEqual(byId["attendees"]?.actions, [.open])
        XCTAssertEqual(byId["busy0"]?.label, "8:00から9:00、用事0")
    }

    /// The year: an all-day event's chips of one month are one item (their union), an event over two months is two, a timed
    /// event and a thin chip (whose tap opens the day) are none.
    func testYearItems() throws {
        let events = [
            event("trip", "旅行", fri.startOfDay(), DayKey(year: 2026, month: 10, day: 14).startOfDay(), allDay: true),
            event("cross", "出張", DayKey(year: 2026, month: 10, day: 30).startOfDay(), DayKey(year: 2026, month: 11, day: 3).startOfDay(),
                  allDay: true),
            event("own", "会議", at(wed, 10), at(wed, 11)),
        ]
        let year = YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: events, inkBottoms: [:], now: now))
        let items = EventAccessibility.items(for: year, events: events, refusal: { self.refusals[$0] }, language: .ja)
        XCTAssertEqual(items.map(\.eventId), ["trip", "cross", "cross"])
        func union(_ id: String, month: Int) -> CGRect? {
            year.chips.filter { $0.eventId == id && $0.day.month == month && !$0.isThin }.map(\.frame).reduce(nil) { $0?.union($1) ?? $1 }
        }
        XCTAssertEqual(year.chips.filter { $0.eventId == "trip" }.count, 5)
        XCTAssertEqual(items[0].paperRect, try XCTUnwrap(union("trip", month: 10)))
        XCTAssertEqual(items[1].paperRect, try XCTUnwrap(union("cross", month: 10)))
        XCTAssertEqual(items[2].paperRect, try XCTUnwrap(union("cross", month: 11)))
        XCTAssertEqual(items[0].label, "終日、旅行")
        XCTAssertEqual(items[0].actions, [.open, .delete], "the person's own all-day event on the year")
        let invited = EventAccessibility.items(for: year, events: events, refusal: { _ in .invited }, language: .ja)
        XCTAssertEqual(invited.map(\.actions), [[.open], [.open], [.open]])

        // A thin chip opens its day, not the event: no item.
        let thin = YearChip(eventId: "thin", frame: CGRect(x: 100, y: 40, width: 50, height: 2), day: DayKey(year: 2026, month: 1, day: 2),
                            lane: 3, continuesUp: false, continuesDown: false, linkToY: nil, title: "細", colorHex: "#3366CC",
                            isThin: true, fontScale: 1)
        var thick = thin
        thick.eventId = "thick"
        thick.isThin = false
        thick.frame = CGRect(x: 100, y: 20, width: 50, height: 16)
        let hand = YearPageLayout(pageId: "y-2026", year: 2026, size: CGSize(width: 1_400, height: 2_000), rows: [], cells: [:],
                                  invalidCells: [], chips: [thin, thick], dateLabels: [], todayCell: nil)
        let handItems = EventAccessibility.items(for: hand, events: [], refusal: { _ in nil }, language: .ja)
        XCTAssertEqual(handItems.map(\.eventId), ["thick"])
        XCTAssertEqual(handItems.first?.label, "細", "an event not in `events` is named by its chip's title")
    }

    /// A joined window: each page's items moved to the window, the middle page first, then the right one, then the left one.
    func testJoinedWindowStartsOnTheMiddlePage() throws {
        let plan = SpanPlan(kind: .week, weekStart: .monday, deviceClass: .iPad11, orientation: .portrait)
        let centre = plan.index(containing: wed)
        let previous = DayKey(year: 2026, month: 9, day: 30)
        let next = DayKey(year: 2026, month: 10, day: 14)
        let events = weekEvents + [event("previous", "前", at(previous, 9), at(previous, 10)), event("next", "次", at(next, 9), at(next, 10))]
        let pages: [any PageLayout] = (centre - 1...centre + 1).map {
            WeekLayoutEngine.layout(WeekLayoutInput(focus: plan.firstDay(at: $0), events: events, inkBottoms: [:], now: now))
        }
        let span = SpanLayout(pages: pages, plan: plan, firstIndex: centre - 1)
        XCTAssertEqual(span.middleSlot, 1)
        let byPage = Dictionary(uniqueKeysWithValues: pages.map { ($0.pageId, events) })
        let items = EventAccessibility.items(for: span, events: byPage, refusal: { self.refusals[$0] }, language: .ja)
        XCTAssertEqual(items.map(\.eventId), ["zero", "own", "invited", "readonly", "attendees", "overnight", "overnight", "next", "previous"])

        let width = plan.pageWidth
        XCTAssertTrue(items.prefix(7).allSatisfy { $0.paperRect.minX >= width && $0.paperRect.maxX <= 2 * width }, "the middle page first")
        XCTAssertGreaterThanOrEqual(items[7].paperRect.minX, 2 * width, "then the right page")
        XCTAssertLessThan(items[8].paperRect.maxX, width, "then the left page")
        let ownBox = try XCTUnwrap(pages[1].timedBoxes.first { $0.eventId == "own" })
        XCTAssertEqual(items[1].paperRect, ownBox.frame.offsetBy(dx: span.origin(ofSlot: 1), dy: 0), "in the window's lu")
        let nextBox = try XCTUnwrap(pages[2].timedBoxes.first { $0.eventId == "next" })
        XCTAssertEqual(items[7].paperRect, nextBox.frame.offsetBy(dx: span.origin(ofSlot: 2), dy: 0))
        XCTAssertEqual(items[1].actions, six)

        let asPage = EventAccessibility.items(for: span as any PageLayout, events: events, refusal: { self.refusals[$0] }, language: .ja)
        XCTAssertEqual(asPage, items, "a window passed as a page gives the same items")

        XCTAssertEqual(EventAccessibility.pageOrder(count: 5, middle: 2), [2, 3, 1, 4, 0])
        XCTAssertEqual(EventAccessibility.pageOrder(count: 7, middle: 3), [3, 4, 2, 5, 1, 6, 0])
        XCTAssertEqual(EventAccessibility.pageOrder(count: 4, middle: 2), [2, 3, 1, 0])
        XCTAssertEqual(EventAccessibility.pageOrder(count: 1, middle: 0), [0])
        XCTAssertEqual(EventAccessibility.pageOrder(count: 0, middle: 0), [])
    }

    // MARK: Elements (MV2)

    /// A canvas (a scroll view) inside InkCanvasView's container, as the canvas is built.
    private func canvasInContainer() -> (container: UIView, canvas: UIScrollView) {
        let container = UIView(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
        let canvas = UIScrollView(frame: CGRect(x: 0, y: 0, width: 400, height: 600))
        canvas.contentSize = CGSize(width: 400, height: 5_000)
        // As the app's canvas (`InkCanvasView` sets it in `attach`): a layout pass in a window must not add the safe area to
        // the offset, or the 1,500 pt scroll below would be off by the inset (the independent review of 20b1980).
        canvas.contentInsetAdjustmentBehavior = .never
        container.addSubview(canvas)
        return (container, canvas)
    }

    private func item(_ id: String, _ rect: CGRect, _ actions: [EventSpokenAction], label: String = "10:00から11:00、会議") -> EventSpokenItem {
        EventSpokenItem(eventId: id, paperRect: rect, label: label, actions: actions)
    }

    /// The elements belong to the canvas, never to its container; their frame is the paper rectangle × the zoom in the
    /// canvas's coordinates; nothing is attached here (the canvas sets its own `accessibilityElements`, R4-13).
    func testElementsAreOnTheCanvasNotItsContainer() throws {
        let (container, canvas) = canvasInContainer()
        let items = [item("own", CGRect(x: 448, y: 801, width: 183, height: 78), six),
                     item("invited", CGRect(x: 639, y: 721, width: 183, height: 78), [.open], label: "9:00から10:00、招待")]
        let elements = EventAccessibility.elements(items, zoom: 0.5, container: canvas) { _, _ in true }
        XCTAssertEqual(elements.count, 2)
        for (element, item) in zip(elements, items) {
            let owner = element.accessibilityContainer as AnyObject?
            XCTAssertTrue(owner === canvas, "the canvas is the container")
            XCTAssertFalse(owner === container, "never InkCanvasView's container")
            XCTAssertEqual(element.accessibilityFrameInContainerSpace,
                           CGRect(x: item.paperRect.minX * 0.5, y: item.paperRect.minY * 0.5,
                                  width: item.paperRect.width * 0.5, height: item.paperRect.height * 0.5))
            XCTAssertTrue(element.isAccessibilityElement)
            XCTAssertEqual(element.accessibilityLabel, item.label)
            XCTAssertTrue(element.accessibilityTraits.contains(.button))
            let spoken = try XCTUnwrap(element as? EventSpokenElement)
            XCTAssertEqual(spoken.eventId, item.eventId)
            XCTAssertEqual(spoken.actions, item.actions)
        }
        XCTAssertNil(container.accessibilityElements, "nothing on the container")
        XCTAssertEqual(EventAccessibility.frame(of: CGRect(x: 10, y: 20, width: 30, height: 40), zoom: 0), CGRect(x: 10, y: 20, width: 30, height: 40),
                       "a zoom that is not positive counts as 1")
        XCTAssertEqual(EventAccessibility.elements([], zoom: 1, container: canvas) { _, _ in true }.count, 0)
    }

    /// Where VoiceOver puts `element` on the screen, worked out as the accessibility runtime works out `accessibilityFrame`
    /// for an element with an `accessibilityFrameInContainerSpace` (UIAccessibility.framework's
    /// `-[UIAccessibilityElementSuperCategory accessibilityFrame]`): the element's container view converts the rectangle to
    /// its window (`convertRect:toView:nil`), and the window converts that to the screen (`convertRect:toWindow:nil`), at the
    /// time it is read. The runtime is loaded only for an assistive technology (VoiceOver, the UI tests' automation,
    /// Accessibility Inspector; a Mac Catalyst app loads it at launch). The unit tests' host on the simulator has none, and
    /// there UIKitCore's own getter answers the stored frame, `.zero` (`-[UIAccessibilityElement accessibilityFrame]` is
    /// `[super accessibilityFrame]`; the quick lane's run 46785936973 read 0 for all), and
    /// `UIAccessibilityConvertFrameToScreenCoordinates` answers its rectangle unchanged. So the test does the runtime's two
    /// conversions itself, and when the runtime is there it checks that its `accessibilityFrame` says the same.
    private func spokenFrame(of element: UIAccessibilityElement) throws -> CGRect {
        let view = try XCTUnwrap(element.accessibilityContainer as? UIView, "the element's container is a view")
        let window = try XCTUnwrap(view.window, "the container is in a window")
        let onScreen = window.convert(view.convert(element.accessibilityFrameInContainerSpace, to: nil), to: nil as UIWindow?)
        let runtime = element.accessibilityFrame
        if runtime != .zero {
            XCTAssertEqual(runtime.minX, onScreen.minX, accuracy: 0.5, "the runtime's frame \(runtime)")
            XCTAssertEqual(runtime.minY, onScreen.minY, accuracy: 0.5, "the runtime's frame \(runtime)")
            XCTAssertEqual(runtime.width, onScreen.width, accuracy: 0.5, "the runtime's frame \(runtime)")
            XCTAssertEqual(runtime.height, onScreen.height, accuracy: 0.5, "the runtime's frame \(runtime)")
        }
        return onScreen
    }

    /// The frame is in the canvas's bounds coordinates, so it follows the scroll (§3.14's 【推定】, checked here): scrolled
    /// down by 1,500 pt, the element is 1,500 pt higher on the screen, its size the same (MV2: on InkCanvasView's container,
    /// which does not scroll, it would stay where it was).
    func testElementFramesFollowTheCanvasScroll() throws {
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else {
            throw XCTSkip("the test host has no window scene")
        }
        let window = UIWindow(windowScene: scene)
        window.frame = scene.coordinateSpace.bounds
        let root = UIViewController()
        window.rootViewController = root
        window.isHidden = false
        root.view.frame = window.bounds
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        let (container, canvas) = canvasInContainer()
        root.view.addSubview(container)
        let elements = EventAccessibility.elements([item("own", CGRect(x: 10, y: 1_000, width: 100, height: 50), six)], zoom: 2,
                                                   container: canvas) { _, _ in true }
        let element = try XCTUnwrap(elements.first)
        XCTAssertEqual(element.accessibilityFrameInContainerSpace, CGRect(x: 20, y: 2_000, width: 200, height: 100))
        let before = try spokenFrame(of: element)
        canvas.contentOffset = CGPoint(x: 0, y: 1_500)
        let after = try spokenFrame(of: element)
        XCTAssertEqual(before.width, 200, accuracy: 0.5, "\(before)")
        XCTAssertEqual(before.height, 100, accuracy: 0.5, "\(before)")
        XCTAssertEqual(after.minY, before.minY - 1_500, accuracy: 0.5, "\(before) → \(after)")
        XCTAssertEqual(after.minX, before.minX, accuracy: 0.5)
        XCTAssertEqual(after.size.width, before.size.width, accuracy: 0.5)
        XCTAssertEqual(after.size.height, before.size.height, accuracy: 0.5)
    }

    // MARK: The screen's perform (MV3's side here)

    /// What the screen's `perform` was asked, in order ("<action> <event id>"), and what it answers.
    private final class Screen {
        var log: [String] = []
        var answer = true

        var perform: (String, EventSpokenAction) -> Bool {
            { id, action in
                self.log.append("\(action.rawValue) \(id)")
                return self.answer
            }
        }
    }

    /// Each action asks the screen's `perform` once, with its event and its action: the custom actions in the menu's order
    /// (「開く」 first when the screen names it), the activation for 「開く」; a custom action answers what the screen answers,
    /// the activation answers true either way; an event without 「開く」 asks nothing on a double tap.
    func testActionsReachTheScreen() throws {
        let (_, canvas) = canvasInContainer()
        let screen = Screen()
        let rect = CGRect(x: 448, y: 801, width: 183, height: 78)
        let element = try XCTUnwrap(EventAccessibility.elements([item("own", rect, six)], zoom: 1, container: canvas,
                                                                perform: screen.perform).first)
        let actions = try XCTUnwrap(element.accessibilityCustomActions)
        XCTAssertEqual(actions.map(\.name), ["15分早く", "15分遅く", "前の日へ", "次の日へ", "削除"])
        XCTAssertEqual(actions.map(\.name), [EventSpokenAction.earlier, .later, .previousDay, .nextDay, .delete].compactMap(EventAccessibility.actionName))
        for action in actions {
            XCTAssertEqual(action.actionHandler?(action), true)
        }
        XCTAssertTrue(element.accessibilityActivate())
        XCTAssertEqual(screen.log, ["earlier own", "later own", "previousDay own", "nextDay own", "delete own", "open own"])

        screen.answer = false
        screen.log = []
        let earlier = try XCTUnwrap(actions.first)
        XCTAssertEqual(earlier.actionHandler?(earlier), false, "the screen's answer (it did nothing)")
        XCTAssertTrue(element.accessibilityActivate(), "handled either way: VoiceOver does not tap the paper in its place")
        XCTAssertEqual(screen.log, ["earlier own", "open own"])
        screen.answer = true

        let named = try XCTUnwrap(EventAccessibility.elements([item("own", rect, six)], zoom: 1, container: canvas, openName: "開く",
                                                              perform: screen.perform).first)
        XCTAssertEqual(named.accessibilityCustomActions?.map(\.name), ["開く", "15分早く", "15分遅く", "前の日へ", "次の日へ", "削除"])
        let open = try XCTUnwrap(named.accessibilityCustomActions?.first)
        screen.log = []
        XCTAssertEqual(open.actionHandler?(open), true)
        XCTAssertEqual(screen.log, ["open own"])

        let openOnly = try XCTUnwrap(EventAccessibility.elements([item("invited", rect, [.open])], zoom: 1, container: canvas,
                                                                 perform: screen.perform).first)
        XCTAssertEqual(openOnly.accessibilityCustomActions?.count ?? 0, 0)
        screen.log = []
        XCTAssertTrue(openOnly.accessibilityActivate())
        XCTAssertEqual(screen.log, ["open invited"])

        let gone = try XCTUnwrap(EventAccessibility.elements([item("gone", rect, [])], zoom: 1, container: canvas,
                                                             perform: screen.perform).first)
        screen.log = []
        XCTAssertTrue(gone.accessibilityActivate(), "handled: VoiceOver does not tap the paper in its place")
        XCTAssertEqual(screen.log, [])
        XCTAssertFalse(gone.accessibilityTraits.contains(.button))
    }

    /// 「削除」 asks the screen for `.delete` alone, once (the screen's `perform` opens the finger's menu confirmation there;
    /// E-1); no other action asks for `.delete`; an invitation, a calendar that cannot be changed and an event with
    /// attendees offer no 「削除」. `EventAccessibility` has no other way to the event (no delete port).
    func testDeleteOnlyAsksTheScreenForItsConfirmation() throws {
        let (_, canvas) = canvasInContainer()
        let screen = Screen()
        let rect = CGRect(x: 0, y: 0, width: 10, height: 10)
        let deleteName = try XCTUnwrap(EventAccessibility.actionName(.delete))
        XCTAssertEqual(deleteName, L.text("event.delete"), "the menu's 「削除」")

        let element = try XCTUnwrap(EventAccessibility.elements([item("other", rect, [.open, .delete])], zoom: 1, container: canvas,
                                                                perform: screen.perform).first)
        let delete = try XCTUnwrap(element.accessibilityCustomActions?.first { $0.name == deleteName })
        XCTAssertEqual(delete.actionHandler?(delete), true)
        XCTAssertEqual(screen.log, ["delete other"], "the screen's confirmation, asked once, and nothing else")

        let all = try XCTUnwrap(EventAccessibility.elements([item("own", rect, six)], zoom: 1, container: canvas, openName: "開く",
                                                            perform: screen.perform).first)
        screen.log = []
        for action in try XCTUnwrap(all.accessibilityCustomActions) where action.name != deleteName {
            _ = action.actionHandler?(action)
        }
        _ = all.accessibilityActivate()
        XCTAssertEqual(screen.log, ["open own", "earlier own", "later own", "previousDay own", "nextDay own", "open own"],
                       "no other action asks for `.delete`")

        for refusal: EventMoveRules.Refusal in [.invited, .readOnlyCalendar, .hasAttendees] {
            let offered = try XCTUnwrap(EventAccessibility.elements([item("x", rect, EventAccessibility.actions(for: refusal, onTimeGrid: true))],
                                                                    zoom: 1, container: canvas, openName: "開く", perform: screen.perform).first)
            XCTAssertEqual(offered.accessibilityCustomActions?.map(\.name), ["開く"], "\(refusal): open only, no 「削除」")
        }
    }
}
