import Layout
import XCTest
@testable import TegakiCalendar

/// 1.5 (docs/R1_5_CONTRACT.md §5.5 (the S row `ScreenPathsEventTests`), §3.2, §3.4, §8.5; MK4): the joined window's finger on the
/// events.
/// - `ScreenPaths.eventAt` is the tap's answer (`ScreenPaths.tapTarget`): the event's id under the point, its rectangle in the
///   window's lu; 「+n件」, a date and an empty slot are nil.
/// - `ScreenPaths.eventTarget` is the page `SpanLayout.eventTarget` names and its column and minute; a point outside the window
///   stays on the end page; question 1's B (and the cut 1 of §8.5, `EventFeatures.carryAcrossPages` false) keeps the page.
/// - A lift carried by the controller onto the next week writes that week's day (when `EventFeatures.current` carries).
/// Monday and Sunday starts. MK4 (a target that keeps the original page) fails the carrying rows.
@MainActor
final class ScreenPathsEventTests: XCTestCase {
    private typealias F = EventDragFixture

    private func plan(_ kind: PageKind, _ weekStart: WeekStart) -> SpanPlan {
        SpanPlan(kind: kind, weekStart: weekStart, deviceClass: .iPad11, orientation: .portrait)
    }

    /// Tue 9-29 10:00 (the week before), Wed 10-07 10:00 (the focus week), Thu 10-15 14:00 (the week after).
    private let events = [
        F.facts("p", start: EventRange.timed(DayKey(year: 2026, month: 9, day: 29), startMinute: 600, endMinute: 660, calendar: F.calendar).start,
                end: EventRange.timed(DayKey(year: 2026, month: 9, day: 29), startMinute: 600, endMinute: 660, calendar: F.calendar).end),
        F.facts("a", start: F.at(7, 600), end: F.at(7, 660)),
        F.facts("n", start: F.at(15, 840), end: F.at(15, 900)),
    ]

    /// The week window of three pages around the 7th (the week memo below 24:00, as the app lays the window out).
    private func weekWindow(_ weekStart: WeekStart) -> SpanLayout {
        let plan = plan(.week, weekStart)
        let centre = plan.index(containing: F.day(7))
        let pages: [any PageLayout] = ((centre - 1)...(centre + 1)).map { index in
            WeekLayoutEngine.layout(WeekLayoutInput(focus: plan.firstDay(at: index), events: events.map { F.layoutEvent($0) }, inkBottoms: [:],
                                                    now: F.at(1, 540), weekStart: weekStart, freeMemo: true))
        }
        return SpanLayout(pages: pages, plan: plan, firstIndex: centre - 1)
    }

    /// The day under paper x of a week page's column `column` (0-based) on slot `slot`, and that column's middle in the window.
    private func columnMiddle(_ window: SpanLayout, slot: Int, column: Int) throws -> (x: CGFloat, day: DayKey) {
        let page = try XCTUnwrap(window.pages[slot] as? WeekPageLayout)
        let day = page.days[column]
        return (window.origin(ofSlot: slot) + page.columnFrame(column).midX, day)
    }

    // MARK: - eventAt

    func testEventAtIsTheTapAnswer() throws {
        for weekStart in WeekStart.allCases {
            let window = weekWindow(weekStart)
            XCTAssertEqual(window.timedBoxes.count, 3, "\(weekStart): one box per event")
            for facts in events {
                let box = try XCTUnwrap(window.timedBoxes.first { $0.eventId == facts.layoutId }, "\(weekStart) \(facts.layoutId)")
                let point = CGPoint(x: box.frame.midX, y: box.frame.midY)
                let tap = ScreenPaths.tapTarget(layout: window, point: point, zoom: 0.5, smallScreen: false, allowFinger: true, currentMonth: 10)
                XCTAssertEqual(tap, .timedBox(facts.layoutId), "\(weekStart)")
                let hit = try XCTUnwrap(ScreenPaths.eventAt(layout: window, point: point, zoom: 0.5, smallScreen: false, allowFinger: true,
                                                            currentMonth: 10), "\(weekStart) \(facts.layoutId)")
                XCTAssertEqual(hit, EventHit(eventId: facts.layoutId, paperRect: box.frame, kind: .timedBox), "the window's lu")
            }
            // An empty slot of each page: no event, as the tap.
            for slot in 0..<3 {
                let middle = try columnMiddle(window, slot: slot, column: 1)
                let point = CGPoint(x: middle.x, y: 20 * F.hour)
                XCTAssertNil(ScreenPaths.tapTarget(layout: window, point: point, zoom: 0.5, smallScreen: false, allowFinger: true, currentMonth: 10))
                XCTAssertNil(ScreenPaths.eventAt(layout: window, point: point, zoom: 0.5, smallScreen: false, allowFinger: true, currentMonth: 10))
            }
        }
    }

    /// A joined month window: a chip is the month's item (with its rectangle in the window), 「+n件」 and a date are nil.
    func testEventAtOfTheMonth() throws {
        let plan = plan(.month, .monday)
        let centre = plan.index(containing: F.day(7))
        let busy = (0..<5).map { F.layoutEvent(F.facts("m\($0)", start: F.at(7, 600 + 60 * $0), end: F.at(7, 630 + 60 * $0))) }
        let pages: [any PageLayout] = ((centre - 1)...(centre + 1)).map { index in
            let first = plan.firstDay(at: index)
            return MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: first.year, month: first.month), events: busy, inkBottoms: [:],
                                                             now: F.at(1, 540), words: LayoutWords.of(.ja), weekStart: .monday))
        }
        let window = SpanLayout(pages: pages, plan: plan, firstIndex: centre - 1)
        let october = try XCTUnwrap(pages[1] as? MonthPageLayout)
        let x0 = window.origin(ofSlot: 1)
        let chip = try XCTUnwrap(october.timedChips.first { $0.eventId != nil && !$0.isMore })
        let chipPoint = CGPoint(x: x0 + chip.frame.midX, y: chip.frame.midY)
        let hit = try XCTUnwrap(ScreenPaths.eventAt(layout: window, point: chipPoint, zoom: 0.4, smallScreen: false, allowFinger: false, currentMonth: 10))
        XCTAssertEqual(hit, EventHit(eventId: chip.eventId!, paperRect: chip.frame.offsetBy(dx: x0, dy: 0), kind: .monthItem))
        XCTAssertEqual(ScreenPaths.tapTarget(layout: window, point: chipPoint, zoom: 0.4, smallScreen: false, allowFinger: false, currentMonth: 10),
                       .timedChip(chip.eventId!))
        let more = try XCTUnwrap(october.timedChips.first { $0.isMore })
        let morePoint = CGPoint(x: x0 + more.frame.midX, y: more.frame.midY)
        XCTAssertEqual(ScreenPaths.tapTarget(layout: window, point: morePoint, zoom: 0.4, smallScreen: false, allowFinger: false, currentMonth: 10),
                       .moreChips(F.day(7)))
        XCTAssertNil(ScreenPaths.eventAt(layout: window, point: morePoint, zoom: 0.4, smallScreen: false, allowFinger: false, currentMonth: 10))
        let label = try XCTUnwrap(october.dateLabels.first { $0.day == F.day(20) })
        let datePoint = CGPoint(x: x0 + label.frame.midX, y: label.frame.midY)
        XCTAssertEqual(ScreenPaths.tapTarget(layout: window, point: datePoint, zoom: 0.4, smallScreen: false, allowFinger: false, currentMonth: 10),
                       .date(F.day(20)))
        XCTAssertNil(ScreenPaths.eventAt(layout: window, point: datePoint, zoom: 0.4, smallScreen: false, allowFinger: false, currentMonth: 10))
    }

    // MARK: - eventTarget

    /// The page under the point and its column's day and minute (MK4: on every page of the window, not the original one);
    /// outside the window, the end page's end column; question 1's B keeps the original page at its edge column.
    func testEventTarget() throws {
        for weekStart in WeekStart.allCases {
            let window = weekWindow(weekStart)
            let y = 10 * F.hour
            for slot in 0..<3 {
                for column in [0, 3, 6] {
                    let middle = try columnMiddle(window, slot: slot, column: column)
                    let place = try XCTUnwrap(ScreenPaths.eventTarget(layout: window, point: CGPoint(x: middle.x, y: y)), "\(weekStart) \(slot)")
                    XCTAssertEqual(place.pageId, window.pages[slot].pageId, "\(weekStart) slot \(slot)")
                    XCTAssertEqual(place.day, middle.day, "\(weekStart) slot \(slot) column \(column)")
                    XCTAssertEqual(place.minute, 600, accuracy: 1e-9)
                }
            }
            // Left and right of the window: the end pages' end columns.
            let left = try XCTUnwrap(ScreenPaths.eventTarget(layout: window, point: CGPoint(x: -500, y: y)))
            XCTAssertEqual(left.pageId, window.pages[0].pageId)
            XCTAssertEqual(left.day, (window.pages[0] as? WeekPageLayout)?.days.first)
            let right = try XCTUnwrap(ScreenPaths.eventTarget(layout: window, point: CGPoint(x: window.size.width + 500, y: y)))
            XCTAssertEqual(right.pageId, window.pages[2].pageId)
            XCTAssertEqual(right.day, (window.pages[2] as? WeekPageLayout)?.days.last)
            // Kept on the focus page (question 1's B, the cut 1): a point on the next page lands on its last column, one on the
            // page before on its first; a point on it is its own answer.
            let focus = window.pages[1].pageId
            let focusDays = try XCTUnwrap((window.pages[1] as? WeekPageLayout)?.days)
            let next = try columnMiddle(window, slot: 2, column: 2)
            let before = try columnMiddle(window, slot: 0, column: 4)
            XCTAssertEqual(ScreenPaths.eventTarget(layout: window, point: CGPoint(x: next.x, y: y), keepingPage: focus)?.day, focusDays.last)
            XCTAssertEqual(ScreenPaths.eventTarget(layout: window, point: CGPoint(x: before.x, y: y), keepingPage: focus)?.day, focusDays.first)
            let own = try columnMiddle(window, slot: 1, column: 2)
            XCTAssertEqual(ScreenPaths.eventTarget(layout: window, point: CGPoint(x: own.x, y: y), keepingPage: focus)?.day, own.day)
            // The features' form: the shipped switch carries, the cut keeps.
            var cut = EventFeatures.current
            cut.carryAcrossPages = false
            let carried = ScreenPaths.eventTarget(layout: window, point: CGPoint(x: next.x, y: y), from: focus)
            XCTAssertEqual(carried?.day, EventFeatures.current.carryAcrossPages ? next.day : focusDays.last)
            XCTAssertEqual(ScreenPaths.eventTarget(layout: window, point: CGPoint(x: next.x, y: y), from: focus, features: cut)?.day, focusDays.last)
            XCTAssertNil(ScreenPaths.eventTarget(layout: window, point: CGPoint(x: CGFloat.nan, y: y)))
        }
    }

    /// VoiceOver's 「前の日へ」「次の日へ」 on the window go where a finger could (§3.4 「窓の外へは運ばない」, §3.11, §8.5): never
    /// out of the window (the undo frame of an event whose day left it is thrown away at the next layout, so 「取り消す」 would
    /// do nothing); onto the next or the previous page of the window when `EventFeatures` carries, not with the cut 1 (question
    /// 1's B); inside a page always. Monday and Sunday starts; the shipped switches and both ways by hand.
    func testSpokenDayMovesStayInTheWindow() throws {
        var carrying = EventFeatures.current
        carrying.spokenMoves = true
        carrying.carryAcrossPages = true
        var cut = carrying
        cut.carryAcrossPages = false
        func timed(_ day: DayKey) -> EventRange {
            EventRange.timed(day, startMinute: 600, endMinute: 660, calendar: F.calendar)
        }
        func facts(_ item: String, _ day: DayKey) -> EventFacts {
            F.facts(item, start: timed(day).start, end: timed(day).end)
        }
        for weekStart in WeekStart.allCases {
            let window = weekWindow(weekStart)
            let first = try XCTUnwrap((window.pages[0] as? WeekPageLayout)?.days.first)
            let focus = try XCTUnwrap((window.pages[1] as? WeekPageLayout)?.days)
            let last = try XCTUnwrap((window.pages[2] as? WeekPageLayout)?.days.last)
            for features in [EventFeatures.current, carrying, cut] {
                let rows: [(String, EventFacts, EventSpokenAction, DayKey?)] = [
                    ("out on the right", facts("r", last), .nextDay, nil),
                    ("out on the left", facts("l", first), .previousDay, nil),
                    ("onto the next page", facts("c", focus[6]), .nextDay, features.carryAcrossPages ? focus[6].adding(days: 1) : nil),
                    ("onto the page before", facts("b", focus[0]), .previousDay, features.carryAcrossPages ? focus[0].adding(days: -1) : nil),
                    ("inside the page", facts("i", focus[3]), .nextDay, focus[4]),
                ]
                for (name, event, action, day) in rows {
                    let label = "\(weekStart) carry \(features.carryAcrossPages) spoken \(features.spokenMoves): \(name)"
                    let model = EventDragFakeModel()
                    model.store[event.layoutId] = event
                    let controller = EventDragController(model: model, clock: EventDragFakeClock(), haptics: EventDragFakeHaptics(),
                                                         calendar: F.calendar, words: LayoutWords.of(.ja), features: features)
                    controller.layout = window
                    let written = features.spokenMoves ? day : nil
                    XCTAssertEqual(controller.perform(action, eventId: event.layoutId), written != nil, label)
                    XCTAssertEqual(model.moves.map(\.start), written.map { [timed($0).start] } ?? [], label)
                    if written != nil {
                        controller.layout = window
                        XCTAssertNotNil(controller.undoFrame, "\(label): in the window, the frame (and the toast's 「取り消す」) stays")
                    }
                }
            }
        }
    }

    /// The controller on the window: an event of the focus week dragged onto the next week's Tuesday is written there when
    /// `EventFeatures.current` carries (else on the focus week's last day), the time kept; the cut keeps it on its week.
    func testALiftIsCarriedToTheNextWeek() throws {
        for weekStart in WeekStart.allCases {
            for features in [EventFeatures.current, EventFeatures(carryAcrossPages: false, createHere: true, spokenMoves: true, fingerDrawingPress: true)] {
                let window = weekWindow(weekStart)
                let model = EventDragFakeModel()
                for facts in events { model.store[facts.layoutId] = facts }
                let controller = EventDragController(model: model, clock: EventDragFakeClock(), haptics: EventDragFakeHaptics(),
                                                     calendar: F.calendar, words: LayoutWords.of(.ja), features: features)
                controller.layout = window
                let box = try XCTUnwrap(window.timedBoxes.first { $0.eventId == events[1].layoutId })
                let point = CGPoint(x: box.frame.midX, y: box.frame.midY)
                let hit = try XCTUnwrap(ScreenPaths.eventAt(layout: window, point: point, zoom: 0.5, smallScreen: false, allowFinger: false,
                                                            currentMonth: 10))
                controller.handle(.pressBegan(hit, paper: point, screen: point, zoom: 0.5))
                let next = try columnMiddle(window, slot: 2, column: 1)
                let to = CGPoint(x: next.x, y: point.y)
                controller.handle(.moved(paper: to, screen: to))
                controller.handle(.ended(paper: to, screen: to, moved: true))
                let lastFocusDay = try XCTUnwrap((window.pages[1] as? WeekPageLayout)?.days.last)
                let day = features.carryAcrossPages ? next.day : lastFocusDay
                let start = EventRange.timed(day, startMinute: 600, endMinute: 660, calendar: F.calendar)
                XCTAssertEqual(model.moves.map(\.start), [start.start], "\(weekStart) carry \(features.carryAcrossPages)")
                XCTAssertEqual(model.moves.map(\.end), [start.end])
            }
        }
    }
}
