import Layout
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.5 (docs/R1_5_CONTRACT.md §5.5 (the S row `EventDragControllerTests`), §5.8 MS1–MS3, MS5–MS10, ME3): the screen's side of
// the finger with a fake model that counts the writes, a fake clock whose timers the tests fire, and a fake haptics player.
// The gestures are the canvas's (`EventGesture`) as `EventPressTracker` sends them; the layout is a real week page (the
// boxes, the day and the minute under a point). The cut of §8.5 is read from `EventFeatures.current` where it decides what
// is expected, and the parts it may cut are also run off by hand.

// MARK: - The fakes (also used by AllDayBandMenuTests)

/// The writes, counted: a move gives a new id as EventKit does for an event that does not recur (`<item>@<start>`), a
/// recurring occurrence keeps its id; a duplicate is `copy-<n>`; `find` and `facts` read the store.
@MainActor
final class EventDragFakeModel: EventDragModel {
    struct Move: Equatable {
        var eventId: String
        var expected: EventFacts
        var start: Date
        var end: Date
    }

    var revision = 0
    var store: [String: EventFacts] = [:]
    private(set) var moves: [Move] = []
    private(set) var duplicates: [String] = []
    private(set) var deletes: [(id: String, span: EventSpan)] = []
    private(set) var factsCalls = 0
    var moveError: Error?

    func facts(eventId: String) -> EventFacts? {
        factsCalls += 1
        return store[eventId]
    }

    func move(eventId: String, expected: EventFacts, start: Date, end: Date) throws -> String {
        moves.append(Move(eventId: eventId, expected: expected, start: start, end: end))
        if let moveError { throw moveError }
        let newId = expected.recurring ? eventId : "\(expected.calendarItemIdentifier)@\(Int(start.timeIntervalSince1970))"
        store.removeValue(forKey: eventId)
        store[newId] = expected.moving(id: newId, start: start, end: end)
        return newId
    }

    func duplicate(eventId: String) throws -> (id: String, written: EventFacts) {
        duplicates.append(eventId)
        guard var copy = store[eventId] else { throw EventWriteError.eventNotFound }
        let item = "copy-\(duplicates.count)"
        copy.calendarItemIdentifier = item
        copy.layoutId = "\(item)@\(Int(copy.start.timeIntervalSince1970))"
        copy.occurrence = nil
        copy.recurring = false
        copy.hasAttendees = false
        copy.organizerIsSomeoneElse = false
        store[copy.layoutId] = copy
        return (copy.layoutId, copy)
    }

    func find(id: String, near: Date) -> EventFacts? {
        store[id]
    }

    func delete(eventId: String, span: EventSpan) throws {
        deletes.append((eventId, span))
        store.removeValue(forKey: eventId)
    }
}

/// A clock the tests move: `advance` fires the timers that came due, in order (and those they schedule, when due).
@MainActor
final class EventDragFakeClock: EventDragClock {
    private struct Timer {
        var id: Int
        var due: Date
        var work: () -> Void
    }

    var now = Date(timeIntervalSince1970: 1_790_000_000)
    private var timers: [Timer] = []
    private var cancelled: Set<Int> = []
    private var nextId = 0

    func schedule(after seconds: TimeInterval, _ work: @escaping () -> Void) -> EventDragTimer {
        nextId += 1
        let id = nextId
        timers.append(Timer(id: id, due: now.addingTimeInterval(max(0, seconds)), work: work))
        return EventDragTimer { [weak self] in self?.cancelled.insert(id) }
    }

    /// The timers waiting (not cancelled, not fired).
    var waiting: Int {
        timers.filter { !cancelled.contains($0.id) }.count
    }

    func advance(_ seconds: TimeInterval) {
        now = now.addingTimeInterval(seconds)
        while let index = timers.indices.filter({ timers[$0].due <= now }).min(by: { (timers[$0].due, timers[$0].id) < (timers[$1].due, timers[$1].id) }) {
            let timer = timers.remove(at: index)
            if !cancelled.contains(timer.id) {
                timer.work()
            }
        }
    }
}

/// The haptics played, in order.
@MainActor
final class EventDragFakeHaptics: EventHapticsPlaying {
    private(set) var played: [EventHaptic] = []
    private(set) var prepared = 0

    func prepare() {
        prepared += 1
    }

    func play(_ haptic: EventHaptic) {
        played.append(haptic)
    }
}

/// What VoiceOver was told, in order (`EventAnnouncing`).
@MainActor
final class EventDragFakeAnnouncer: EventAnnouncing {
    private(set) var announced: [String] = []

    func announce(_ text: String) {
        announced.append(text)
    }
}

/// The week of Monday 2026-10-05 on the device's calendar, its events and their facts.
enum EventDragFixture {
    static let calendar = DayKey.deviceCalendar

    static func day(_ d: Int) -> DayKey {
        DayKey(year: 2026, month: 10, day: d)
    }

    /// `minute` of October `d` (wall clock).
    static func at(_ d: Int, _ minute: Int) -> Date {
        EventRange.timed(day(d), startMinute: minute, endMinute: minute, calendar: calendar).start
    }

    static func id(_ item: String, _ start: Date) -> String {
        "\(item)@\(Int(start.timeIntervalSince1970))"
    }

    static func facts(_ item: String, start: Date, end: Date, allDay: Bool = false, writable: Bool = true, invited: Bool = false,
                      attendees: Bool = false, recurring: Bool = false, title: String = "Event") -> EventFacts {
        EventFacts(layoutId: id(item, start), calendarItemIdentifier: item, occurrence: recurring ? start : nil, start: start, end: end,
                   allDay: allDay, writable: writable, organizerIsSomeoneElse: invited, hasAttendees: attendees, recurring: recurring,
                   title: title, location: nil, notes: nil, url: nil, calendarId: "cal")
    }

    static func layoutEvent(_ facts: EventFacts, colorHex: String = "#4A90D9") -> LayoutEvent {
        LayoutEvent(id: facts.layoutId, title: facts.title, allDay: facts.allDay, start: facts.start, end: facts.end, colorHex: colorHex,
                    calendarId: facts.calendarId)
    }

    /// The week page of the 7th with `events` (the week memo below 24:00, as both paths lay it out).
    static func week(_ events: [EventFacts], weekStart: WeekStart = .monday) -> WeekPageLayout {
        WeekLayoutEngine.layout(WeekLayoutInput(focus: day(7), events: events.map { layoutEvent($0) }, inkBottoms: [:], now: at(1, 9 * 60),
                                                weekStart: weekStart, freeMemo: true))
    }

    /// The box of `id` and its centre.
    static func box(_ id: String, in layout: any PageLayout) -> TimedEventBox? {
        layout.timedBoxes.first { $0.eventId == id }
    }

    /// One hour of the week's time grid (lu).
    static let hour = PaperSpec.weekHourHeight
}

// MARK: - The rig

@MainActor
private final class Rig {
    let model = EventDragFakeModel()
    let clock = EventDragFakeClock()
    let haptics = EventDragFakeHaptics()
    let announcer = EventDragFakeAnnouncer()
    var effects: [EventDragEffect] = []
    let controller: EventDragController
    let layout: WeekPageLayout

    /// Wed 7th 10:00–11:00 (`a`), Thu 8th 9:00–10:00 recurring (`r`), Fri 9th 14:00–15:00 (`b`).
    nonisolated static let a = EventDragFixture.facts("a", start: EventDragFixture.at(7, 600), end: EventDragFixture.at(7, 660), title: "A")
    nonisolated static let r = EventDragFixture.facts("r", start: EventDragFixture.at(8, 540), end: EventDragFixture.at(8, 600), recurring: true, title: "R")
    nonisolated static let b = EventDragFixture.facts("b", start: EventDragFixture.at(9, 840), end: EventDragFixture.at(9, 900), title: "B")

    init(features: EventFeatures = .current, allowFinger: Bool = false, events: [EventFacts] = [Rig.a, Rig.r, Rig.b]) {
        layout = EventDragFixture.week(events)
        controller = EventDragController(model: model, clock: clock, haptics: haptics, announcer: announcer, calendar: EventDragFixture.calendar,
                                         words: LayoutWords.of(.ja), features: features)
        for facts in events {
            model.store[facts.layoutId] = facts
        }
        controller.layout = layout
        controller.allowFinger = allowFinger
        controller.onEffect = { [weak self] in self?.effects.append($0) }
    }

    var toasts: [EventDragNotice] {
        effects.compactMap { if case .toast(let notice, _) = $0 { return notice } else { return nil } }
    }

    var undoButtons: [UUID] {
        effects.compactMap { if case .toast(_, let undo) = $0 { return undo } else { return nil } }
    }

    var blocked: [GatedAction] {
        effects.compactMap { if case .blocked(let action) = $0 { return action } else { return nil } }
    }

    func traces(_ mark: String) -> Int {
        effects.filter { $0 == .trace(mark) }.count
    }

    /// The week page laid out again from the model's events now (what the screen's relayout gives after a write).
    func relaid() -> WeekPageLayout {
        EventDragFixture.week(model.store.values.sorted { $0.layoutId < $1.layoutId })
    }

    /// The column of `day` on the week page (paper).
    func column(_ day: DayKey) throws -> CGRect {
        layout.columnFrame(try XCTUnwrap(layout.days.firstIndex(of: day)))
    }

    /// The centre of `facts`' box and the canvas's hit there (`EventDragController.eventHit` of the tap's answer).
    func target(_ facts: EventFacts) -> (point: CGPoint, hit: EventHit)? {
        guard let box = EventDragFixture.box(facts.layoutId, in: layout) else { return nil }
        let point = CGPoint(x: box.frame.midX, y: box.frame.midY)
        guard let hit = EventDragController.eventHit(target: layout.hit(at: point), layout: layout, point: point) else { return nil }
        return (point, hit)
    }

    func press(_ point: CGPoint, _ hit: EventHit?) {
        controller.handle(.pressBegan(hit, paper: point, screen: point, zoom: 1))
    }

    func move(_ point: CGPoint) {
        controller.handle(.moved(paper: point, screen: point))
    }

    func end(_ point: CGPoint, moved: Bool) {
        controller.handle(.ended(paper: point, screen: point, moved: moved))
    }

    /// A press on `facts`' box let go in place: it is selected (a movable event).
    func select(_ facts: EventFacts) throws -> CGPoint {
        let t = try XCTUnwrap(target(facts))
        press(t.point, t.hit)
        end(t.point, moved: false)
        return t.point
    }

    /// Lifts `facts`, moves it `hours` down and lets go: one write for an event that does not recur.
    @discardableResult
    func liftAndMove(_ facts: EventFacts, hours: CGFloat = 1) throws -> CGPoint {
        let t = try XCTUnwrap(target(facts))
        press(t.point, t.hit)
        let to = CGPoint(x: t.point.x, y: t.point.y + hours * EventDragFixture.hour)
        move(CGPoint(x: t.point.x, y: t.point.y + hours * EventDragFixture.hour / 2))
        move(to)
        end(to, moved: true)
        return to
    }
}

@MainActor
final class EventDragControllerTests: XCTestCase {
    private typealias F = EventDragFixture

    // MARK: - Lift, move, let go

    /// A lift moved an hour down and let go writes exactly once: the start and the end an hour later, `expected` the facts
    /// read at the lift; the haptics lift → step → put; the toast 「予定を移動しました」 carries 「取り消す」; nothing is held after.
    func testLiftMoveAndLetGoWritesOnce() throws {
        let rig = Rig()
        let t = try XCTUnwrap(rig.target(Rig.a))
        XCTAssertEqual(t.hit.kind, .timedBox)
        rig.press(t.point, t.hit)
        XCTAssertTrue(rig.controller.holdForEvent, "a floating event holds the paper")
        XCTAssertNotNil(rig.controller.floating)
        XCTAssertEqual(rig.controller.floating?.timeText, rig.controller.timeText(EventDragRange(start: Rig.a.start, end: Rig.a.end)))
        let to = CGPoint(x: t.point.x, y: t.point.y + F.hour)
        rig.move(to)
        XCTAssertEqual(rig.controller.floating?.timeText,
                       rig.controller.timeText(EventDragRange(start: F.at(7, 660), end: F.at(7, 720))), "the label shows where it lands")
        XCTAssertTrue(rig.model.moves.isEmpty, "nothing is written before the finger lifts")
        rig.end(to, moved: true)
        XCTAssertEqual(rig.model.moves.count, 1)
        XCTAssertEqual(rig.model.moves.first?.eventId, Rig.a.layoutId)
        XCTAssertEqual(rig.model.moves.first?.expected, Rig.a)
        XCTAssertEqual(rig.model.moves.first?.start, F.at(7, 660))
        XCTAssertEqual(rig.model.moves.first?.end, F.at(7, 720))
        XCTAssertEqual(rig.haptics.played.first, .lift)
        XCTAssertTrue(rig.haptics.played.contains(.snap))
        XCTAssertEqual(rig.haptics.played.last, .drop)
        XCTAssertEqual(rig.toasts, [.moved])
        XCTAssertNotNil(rig.undoButtons.first, "the toast has 「取り消す」")
        XCTAssertFalse(rig.controller.holdForEvent)
        XCTAssertEqual(rig.controller.floating?.mode, .placed, "the box stays where it landed until the paper comes")
        rig.controller.layout = rig.relaid()
        rig.controller.handle(.paperApplied)
        XCTAssertNil(rig.controller.floating)
        XCTAssertEqual(rig.traces("EL"), 1, "lifted")
        XCTAssertEqual(rig.traces("EW"), 1, "written")
        XCTAssertEqual(rig.traces("EP") + rig.traces("EM"), 0, "the canvas's marks of the gesture are not repeated")
    }

    /// A move to another column of the week carries the day (the time kept); the paper not applied, the box goes after 1 s.
    func testSidewaysMoveChangesTheDay() throws {
        let rig = Rig()
        let t = try XCTUnwrap(rig.target(Rig.a))
        let thursday = try rig.column(F.day(8))
        rig.press(t.point, t.hit)
        let to = CGPoint(x: thursday.midX, y: t.point.y)
        rig.move(to)
        rig.end(to, moved: true)
        XCTAssertEqual(rig.model.moves.map(\.start), [F.at(8, 600)])
        XCTAssertEqual(rig.model.moves.map(\.end), [F.at(8, 660)])
        XCTAssertNotNil(rig.controller.floating)
        rig.clock.advance(EventDragController.paperWait)
        XCTAssertNil(rig.controller.floating, "the box goes after 1 s without the paper")
    }

    /// §3.4, §3.10 「ちらつかせない」: the canvas's first apply after the hold may carry no new paper (`.paperApplied` comes all
    /// the same), and the screen's new layout comes after it. The landed box goes only when both are there — the paper applied
    /// and the layout showing the written event (its new id) on its new day and minutes — in either order, or after 1 s. A
    /// recurring occurrence keeps its id: the layout from before the write (the box at the old place) does not count.
    func testTheLandedBoxWaitsForThePaperAndTheLayout() throws {
        let paperFirst = Rig()
        try paperFirst.liftAndMove(Rig.a)
        paperFirst.controller.handle(.paperApplied)
        XCTAssertEqual(paperFirst.controller.floating?.mode, .placed, "the paper came before the new layout: the box stays")
        paperFirst.controller.layout = paperFirst.layout
        XCTAssertNotNil(paperFirst.controller.floating, "the old layout again: the box stays")
        paperFirst.controller.layout = paperFirst.relaid()
        XCTAssertNil(paperFirst.controller.floating, "the layout shows the moved event: the box goes")

        let layoutFirst = Rig()
        try layoutFirst.liftAndMove(Rig.a)
        layoutFirst.controller.layout = layoutFirst.relaid()
        XCTAssertNotNil(layoutFirst.controller.floating, "the layout before the paper: the box stays")
        layoutFirst.controller.handle(.paperApplied)
        XCTAssertNil(layoutFirst.controller.floating)

        let recurring = Rig()
        try recurring.liftAndMove(Rig.r)
        recurring.controller.answerRecurring(thisEvent: true)
        let frame = try XCTUnwrap(recurring.controller.undoFrame)
        XCTAssertEqual(frame.writtenId, Rig.r.layoutId, "the fake keeps a recurring occurrence's id, as EventKit does")
        recurring.controller.handle(.paperApplied)
        XCTAssertNotNil(recurring.controller.floating, "the box of the same id at the old place is not the landed one")
        recurring.controller.layout = recurring.relaid()
        XCTAssertNil(recurring.controller.floating)

        let late = Rig()
        try late.liftAndMove(Rig.a)
        late.controller.handle(.paperApplied)
        late.clock.advance(EventDragController.paperWait)
        XCTAssertNil(late.controller.floating, "1 s at most")
        late.controller.layout = late.relaid()
        XCTAssertNil(late.controller.floating)
    }

    /// §3.4 「浮かせた箱は指の下に留まる」: the auto scroll moves the paper under a still finger (the canvas's `.moved` with the
    /// paper point now under it and the same screen point); the floating box stays where the finger is on the screen while the
    /// paper (and the geometry's origin) moves, and the place it lands follows the paper. A finger's own move moves the box.
    func testTheFloatingBoxStaysUnderAStillFingerWhileThePaperScrolls() throws {
        let rig = Rig()
        let t = try XCTUnwrap(rig.target(Rig.a))
        let zoom: CGFloat = 0.5
        let origin = CGPoint(x: -40, y: -300)
        func screen(_ paper: CGPoint) -> CGPoint { CGPoint(x: origin.x + paper.x * zoom, y: origin.y + paper.y * zoom) }
        rig.controller.handle(.pressBegan(t.hit, paper: t.point, screen: screen(t.point), zoom: zoom))
        let start = try XCTUnwrap(rig.controller.floating)
        let startRect = EventDragOverlay.floatingRect(start, geometry: try XCTUnwrap(rig.controller.geometry))
        XCTAssertEqual(startRect, try XCTUnwrap(rig.controller.geometry).screenRect(paper: t.hit.paperRect), "lifted where it was")

        // The finger moves half an hour down: the box moves with it on the screen.
        let finger = CGPoint(x: t.point.x, y: t.point.y + F.hour / 2)
        let fingerScreen = screen(finger)
        rig.controller.handle(.moved(paper: finger, screen: fingerScreen))
        let moved = EventDragOverlay.floatingRect(try XCTUnwrap(rig.controller.floating), geometry: try XCTUnwrap(rig.controller.geometry))
        XCTAssertEqual(moved.minY - startRect.minY, F.hour / 2 * zoom, accuracy: 1e-9)

        // Three frames of the auto scroll: the paper moves 120 lu up under the still finger.
        for step in 1...3 {
            let paper = CGPoint(x: finger.x, y: finger.y + CGFloat(step) * 40)
            rig.controller.handle(.moved(paper: paper, screen: fingerScreen))
            let geometry = try XCTUnwrap(rig.controller.geometry)
            XCTAssertEqual(geometry.paperOrigin.y, origin.y - CGFloat(step) * 40 * zoom, accuracy: 1e-9, "the paper moved")
            let floating = try XCTUnwrap(rig.controller.floating)
            XCTAssertEqual(floating.fingerScreen, fingerScreen)
            let rect = EventDragOverlay.floatingRect(floating, geometry: geometry)
            XCTAssertEqual(rect.minX, moved.minX, accuracy: 1e-9, "frame \(step)")
            XCTAssertEqual(rect.minY, moved.minY, accuracy: 1e-9, "frame \(step): the box stays under the finger")
            XCTAssertEqual(rect.size, moved.size)
            // The canvas's own `.overlay` of the same frame agrees.
            rig.controller.handle(.overlay(EventOverlayGeometry(zoom: zoom, paperOrigin: geometry.paperOrigin, originalRect: geometry.originalRect)))
            XCTAssertEqual(EventDragOverlay.floatingRect(floating, geometry: try XCTUnwrap(rig.controller.geometry)).minY, moved.minY, accuracy: 1e-9)
        }
        // Where it lands is on the paper: half an hour and 120 lu (an hour and a half) below the start.
        rig.controller.handle(.ended(paper: CGPoint(x: finger.x, y: finger.y + 120), screen: fingerScreen, moved: true))
        XCTAssertEqual(rig.model.moves.map(\.start), [F.at(7, 600 + 30 + 90)])
    }

    /// Let go in the slop (a finger that shook 5 pt), or past it and back where it was: nothing is written (0i-54).
    func testNoWriteWithoutAMove() throws {
        let rig = Rig()
        let t = try XCTUnwrap(rig.target(Rig.a))
        rig.press(t.point, t.hit)
        let shaken = CGPoint(x: t.point.x + 3, y: t.point.y + 4)
        rig.move(shaken)
        rig.end(shaken, moved: false)
        XCTAssertTrue(rig.model.moves.isEmpty, "a finger in the slop writes nothing")
        XCTAssertEqual(rig.controller.selection?.eventId, Rig.a.layoutId, "let go in place: selected")

        let again = Rig()
        let u = try XCTUnwrap(again.target(Rig.a))
        again.press(u.point, u.hit)
        again.move(CGPoint(x: u.point.x, y: u.point.y + F.hour))
        again.move(u.point)
        again.end(u.point, moved: true)
        XCTAssertTrue(again.model.moves.isEmpty, "back where it was: the difference rounds to 0 on its own day")
        XCTAssertNil(again.controller.selection, "past the slop it is not a press in place")
        XCTAssertNil(again.controller.floating)
        XCTAssertFalse(again.controller.holdForEvent)
    }

    /// Every cancel of a floating event writes nothing and puts it back (MS6: the second finger): a second finger, an Apple
    /// Pencil, a palm, UIKit's cancel (the app went away, the bottom edge's system gesture near the auto scroll's band), a
    /// new canvas.
    func testCancelsWriteNothing() throws {
        for reason in [EventGesture.Cancel.secondFinger, .pencil, .palm, .inactive, .window] {
            let rig = Rig()
            let t = try XCTUnwrap(rig.target(Rig.a))
            rig.press(t.point, t.hit)
            let near = CGPoint(x: t.point.x, y: rig.layout.grid.maxY - 4)
            rig.move(near)
            rig.controller.handle(.cancelled(reason))
            XCTAssertTrue(rig.model.moves.isEmpty, "\(reason)")
            XCTAssertNil(rig.controller.floating, "\(reason)")
            XCTAssertFalse(rig.controller.holdForEvent, "\(reason)")
            XCTAssertEqual(rig.traces("EPx") + rig.traces("EX"), 0, "\(reason): the canvas notes its cancel (EPx), not the screen")
            // Nothing the canvas would not send, but an end after a cancel still writes nothing.
            rig.end(near, moved: true)
            XCTAssertTrue(rig.model.moves.isEmpty, "\(reason)")
        }
    }

    /// MS8: a drag of the selected box and a handle are cancelled by a second finger (nothing written, nothing held, the
    /// selection back); the same drag let go writes once and the selection goes (MS7).
    func testSelectedDragAndHandleCancelAndWrite() throws {
        for part in [EventPress.SelectionPart.box, .handle(.end)] {
            let rig = Rig()
            let point = try rig.select(Rig.a)
            XCTAssertNotNil(rig.controller.selectionRect)
            XCTAssertFalse(rig.controller.holdForEvent, "selected only: nothing held (0i-58)")
            let down = CGPoint(x: point.x, y: part == .box ? point.y : rig.controller.selectionRect!.maxY)
            let to = CGPoint(x: down.x, y: down.y + F.hour)
            func send(_ phase: EventGesture.Phase, _ p: CGPoint) {
                switch part {
                case .box: rig.controller.handle(.selectedDrag(phase: phase, paper: p, screen: p))
                case .handle(let edge): rig.controller.handle(.handle(edge, phase: phase, paper: p, screen: p))
                }
            }
            send(.began, down)
            send(.changed, to)
            XCTAssertTrue(rig.controller.holdForEvent, "\(part): a drag holds")
            rig.controller.handle(.cancelled(.secondFinger))
            XCTAssertTrue(rig.model.moves.isEmpty, "\(part)")
            XCTAssertFalse(rig.controller.holdForEvent, "\(part)")
            XCTAssertNil(rig.controller.floating, "\(part)")
            XCTAssertEqual(rig.controller.selection?.eventId, Rig.a.layoutId, "\(part): selected again")

            send(.began, down)
            send(.changed, to)
            send(.ended, to)
            XCTAssertEqual(rig.model.moves.count, 1, "\(part)")
            if part == .box {
                XCTAssertEqual(rig.model.moves.first?.start, F.at(7, 660))
                XCTAssertEqual(rig.model.moves.first?.end, F.at(7, 720))
                XCTAssertEqual(rig.toasts, [.moved])
            } else {
                XCTAssertEqual(rig.model.moves.first?.start, F.at(7, 600), "a handle keeps the other end")
                XCTAssertEqual(rig.model.moves.first?.end, F.at(7, 720))
                XCTAssertEqual(rig.toasts, [.resized])
            }
            XCTAssertNil(rig.controller.selection, "\(part): the selection goes after the save (MS7)")
            XCTAssertNil(rig.controller.selectionRect)
        }
    }

    /// A selection without the canvas's geometry (never in the app, where a selection follows a press; here a copy made from
    /// a menu without one) lifts nothing: the slop latch has no zoom to count 10 screen pt with. The gesture is dropped and the
    /// selection stays.
    func testNoLiftWithoutTheGeometry() throws {
        let rig = Rig()
        let box = try XCTUnwrap(F.box(Rig.a.layoutId, in: rig.layout))
        rig.controller.choose(.duplicate, eventId: Rig.a.layoutId, context: .timed, anchor: box.frame)
        XCTAssertNil(rig.controller.geometry)
        let copy = try XCTUnwrap(rig.controller.selection)
        let point = CGPoint(x: box.frame.midX, y: box.frame.midY)
        let to = CGPoint(x: point.x, y: point.y + F.hour)
        rig.controller.handle(.selectedDrag(phase: .began, paper: point, screen: point))
        XCTAssertFalse(rig.controller.holdForEvent, "nothing lifted")
        XCTAssertEqual(rig.controller.floating?.mode, .placed, "the copy's landed box, not a floating one")
        rig.controller.handle(.selectedDrag(phase: .changed, paper: to, screen: to))
        rig.controller.handle(.selectedDrag(phase: .ended, paper: to, screen: to))
        XCTAssertTrue(rig.model.moves.isEmpty)
        XCTAssertEqual(rig.controller.selection, copy, "still selected")
    }

    /// The screen's own cancel (「‹ 今日 ›」 and the other buttons outside the paper): one cancel, nothing written, nothing
    /// held; the canvas's `.cancelled(.window)` and a late end of the same gesture are dropped.
    func testScreenCancelIsHandledOnce() throws {
        let rig = Rig()
        let t = try XCTUnwrap(rig.target(Rig.a))
        rig.press(t.point, t.hit)
        let to = CGPoint(x: t.point.x, y: t.point.y + F.hour)
        rig.move(to)
        rig.controller.cancelForScreen()
        XCTAssertEqual(rig.traces("EX"), 1, "the screen's own cancel puts it back")
        XCTAssertFalse(rig.controller.holdForEvent)
        XCTAssertNil(rig.controller.floating)
        rig.move(to)
        rig.controller.handle(.cancelled(.window))
        rig.end(to, moved: true)
        XCTAssertEqual(rig.traces("EX"), 1, "the canvas's cancel after the screen's is dropped")
        XCTAssertEqual(rig.traces("EPx"), 0)
        XCTAssertTrue(rig.model.moves.isEmpty)
        XCTAssertNil(rig.controller.floating)
        // The next press is taken again.
        rig.liftAndMoveAgain(Rig.a)
        XCTAssertEqual(rig.model.moves.count, 1)
    }

    // MARK: - Recurring events (§3.9)

    /// MS2, MS10: a recurring event asks first (nothing written, the hold kept); 「この回だけ」 writes once; 「キャンセル」 and a
    /// close without an answer write nothing and end the hold.
    func testRecurringAsksFirst() throws {
        let rig = Rig()
        try rig.liftAndMove(Rig.r)
        XCTAssertTrue(rig.model.moves.isEmpty, "MS2: no write before the question is answered")
        XCTAssertEqual(rig.controller.question?.eventId, Rig.r.layoutId)
        XCTAssertTrue(rig.controller.holdForEvent, "the hold stays while it asks")
        XCTAssertEqual(rig.controller.floating?.mode, .placed, "the box floats where it was let go")
        rig.controller.answerRecurring(thisEvent: true)
        XCTAssertEqual(rig.model.moves.count, 1)
        XCTAssertEqual(rig.model.moves.first?.start, F.at(8, 600))
        XCTAssertFalse(rig.controller.holdForEvent)
        XCTAssertNil(rig.controller.question)

        let cancel = Rig()
        try cancel.liftAndMove(Rig.r)
        cancel.controller.answerRecurring(thisEvent: false)
        XCTAssertTrue(cancel.model.moves.isEmpty)
        XCTAssertEqual(cancel.traces("EX"), 1, "「キャンセル」 puts it back")
        XCTAssertFalse(cancel.controller.holdForEvent)
        XCTAssertNil(cancel.controller.floating)

        let closed = Rig()
        try closed.liftAndMove(Rig.r)
        closed.controller.recurringQuestionClosed()
        closed.clock.advance(0)
        XCTAssertTrue(closed.model.moves.isEmpty, "MS10: closed without an answer writes nothing")
        XCTAssertFalse(closed.controller.holdForEvent, "MS10: and holds nothing")
        XCTAssertNil(closed.controller.question)
        XCTAssertNil(closed.controller.floating)

        // The screen's own cancel and the app going away close it as a cancel too.
        for close in [{ (c: EventDragController) in c.cancelForScreen(.sheet) }, { (c: EventDragController) in c.appWentToBackground() }] {
            let other = Rig()
            try other.liftAndMove(Rig.r)
            close(other.controller)
            XCTAssertNil(other.controller.question)
            XCTAssertFalse(other.controller.holdForEvent)
            XCTAssertNil(other.controller.floating)
            other.controller.answerRecurring(thisEvent: true)
            XCTAssertTrue(other.model.moves.isEmpty, "a late answer writes nothing")
        }

        // A selected recurring event dragged: the question; a drag meanwhile is not taken; 「キャンセル」 selects it again.
        let selected = Rig()
        let point = try selected.select(Rig.r)
        let to = CGPoint(x: point.x, y: point.y + F.hour)
        selected.controller.handle(.selectedDrag(phase: .began, paper: point, screen: point))
        selected.controller.handle(.selectedDrag(phase: .changed, paper: to, screen: to))
        selected.controller.handle(.selectedDrag(phase: .ended, paper: to, screen: to))
        XCTAssertEqual(selected.controller.question?.eventId, Rig.r.layoutId)
        selected.controller.handle(.selectedDrag(phase: .began, paper: point, screen: point))
        selected.controller.handle(.selectedDrag(phase: .changed, paper: to, screen: to))
        selected.controller.handle(.selectedDrag(phase: .ended, paper: to, screen: to))
        XCTAssertTrue(selected.model.moves.isEmpty)
        XCTAssertNotNil(selected.controller.question)
        selected.controller.answerRecurring(thisEvent: false)
        XCTAssertEqual(selected.controller.selection?.eventId, Rig.r.layoutId, "selected again")
        XCTAssertEqual(selected.controller.menu?.eventId, Rig.r.layoutId, "with its menu")
        XCTAssertFalse(selected.controller.holdForEvent)
        XCTAssertTrue(selected.model.moves.isEmpty)

        // A new press while it asks (the press is off then) closes it as a cancel.
        let pressed = Rig()
        try pressed.liftAndMove(Rig.r)
        let t = try XCTUnwrap(pressed.target(Rig.a))
        pressed.press(t.point, t.hit)
        XCTAssertNil(pressed.controller.question)
        pressed.controller.answerRecurring(thisEvent: true)
        XCTAssertTrue(pressed.model.moves.isEmpty)

        // SwiftUI may set `isPresented` false before the button's action: 「この回だけ」 still writes, once.
        let order = Rig()
        try order.liftAndMove(Rig.r)
        order.controller.recurringQuestionClosed()
        order.controller.answerRecurring(thisEvent: true)
        order.clock.advance(0)
        XCTAssertEqual(order.model.moves.count, 1)
        XCTAssertFalse(order.controller.holdForEvent)
    }

    // MARK: - Events that are not moved (§3.9's table)

    /// The refusals: the haptic and the toast at the press, nothing lifted or written, the menu of `EventMoveRules.menu` on a
    /// release in place, no selection.
    func testEventsThatAreNotMoved() throws {
        let start = F.at(7, 600)
        let rows: [(String, EventFacts?, EventDragNotice, [EventMenuItem])] = [
            ("invited", F.facts("i", start: start, end: F.at(7, 660), invited: true), .cannotMove, [.open]),
            ("read-only calendar", F.facts("c", start: start, end: F.at(7, 660), writable: false), .cannotMove, [.open]),
            ("attendees", F.facts("t", start: start, end: F.at(7, 660), attendees: true), .useEditor, [.open, .duplicate]),
            ("two days", F.facts("m", start: start, end: F.at(8, 660)), .useEditor, [.open, .duplicate, .delete]),
            ("zero length", F.facts("z", start: start, end: start), .useEditor, [.open, .duplicate, .delete]),
            ("gone", nil, .failed(.eventNotFound), []),
        ]
        for (name, facts, notice, items) in rows {
            let rig = Rig()
            let id = facts?.layoutId ?? "gone@1"
            if let facts { rig.model.store[id] = facts }
            let point = CGPoint(x: 700, y: 10 * F.hour + 20)
            let hit = EventHit(eventId: id, paperRect: CGRect(x: 650, y: 10 * F.hour, width: 100, height: F.hour), kind: .timedBox)
            rig.press(point, hit)
            XCTAssertNil(rig.controller.floating, name)
            XCTAssertFalse(rig.controller.holdForEvent, name)
            XCTAssertEqual(rig.toasts, [notice], name)
            XCTAssertEqual(rig.haptics.played, [.refuse], name)
            rig.end(point, moved: false)
            XCTAssertEqual(rig.controller.menu?.items ?? [], items, name)
            XCTAssertNil(rig.controller.selection, "\(name): not selected")
            XCTAssertTrue(rig.model.moves.isEmpty, name)
        }
    }

    /// The month's and the year's items: a light haptic, never lifted, the menu on a release in place, nothing after a move.
    func testMonthAndYearShowTheMenuOnly() throws {
        for kind in [EventHit.Kind.monthItem, .yearChip] {
            let rig = Rig()
            let facts = F.facts("d", start: F.at(7, 0), end: F.at(8, 0), allDay: true)
            rig.model.store[facts.layoutId] = facts
            let hit = EventHit(eventId: facts.layoutId, paperRect: CGRect(x: 10, y: 10, width: 100, height: 20), kind: kind)
            rig.press(CGPoint(x: 20, y: 20), hit)
            XCTAssertEqual(rig.haptics.played, [.press])
            XCTAssertNil(rig.controller.floating)
            rig.end(CGPoint(x: 20, y: 20), moved: false)
            XCTAssertEqual(rig.controller.menu?.items, [.open, .duplicate, .delete])
            XCTAssertEqual(rig.controller.menu?.context, kind == .monthItem ? .month : .year)
            XCTAssertNil(rig.controller.selection)

            rig.press(CGPoint(x: 20, y: 20), hit)
            rig.move(CGPoint(x: 20, y: 80))
            rig.end(CGPoint(x: 20, y: 80), moved: true)
            XCTAssertNil(rig.controller.menu, "moved: no menu")
            XCTAssertTrue(rig.model.moves.isEmpty)
        }
    }

    // MARK: - Read only (§3.9's second table, `GatedAction`)

    /// Read only: a move asks for `.editEvent` (MS5) and lifts nothing; the draft and 「複製」 ask for `.createEvent` (MS3);
    /// 「削除」 for `.deleteEvent`; 「開く」 is never stopped; the undo frame goes when it becomes read only.
    func testReadOnlyStops() throws {
        let move = Rig()
        move.controller.readOnly = true
        let t = try XCTUnwrap(move.target(Rig.a))
        move.press(t.point, t.hit)
        XCTAssertNil(move.controller.floating, "read only lifts nothing")
        move.move(CGPoint(x: t.point.x, y: t.point.y + F.hour))
        move.move(CGPoint(x: t.point.x, y: t.point.y + 2 * F.hour))
        move.end(CGPoint(x: t.point.x, y: t.point.y + 2 * F.hour), moved: true)
        XCTAssertEqual(move.blocked, [.editEvent], "MS5: the move is stopped, once")
        XCTAssertTrue(move.model.moves.isEmpty)
        XCTAssertFalse(move.controller.holdForEvent)
        // Let go in place: the menu, the same items.
        move.press(t.point, t.hit)
        move.end(t.point, moved: false)
        XCTAssertEqual(move.controller.menu?.items, [.open, .duplicate, .delete])
        XCTAssertNil(move.controller.selection, "read only selects nothing")
        move.controller.menuChose(.duplicate)
        XCTAssertEqual(move.blocked, [.editEvent, .createEvent], "MS3: 「複製」 is stopped")
        XCTAssertTrue(move.model.duplicates.isEmpty)
        move.press(t.point, t.hit)
        move.end(t.point, moved: false)
        move.controller.menuChose(.delete)
        XCTAssertEqual(move.blocked, [.editEvent, .createEvent, .deleteEvent])
        XCTAssertNil(move.controller.deleteQuestion)
        move.press(t.point, t.hit)
        move.end(t.point, moved: false)
        move.controller.menuChose(.open)
        XCTAssertEqual(move.blocked, [.editEvent, .createEvent, .deleteEvent], "「開く」 is not stopped")
        XCTAssertEqual(move.effects.last, .openEditor(Rig.a.layoutId))

        // The draft of an empty slot.
        let draft = Rig()
        draft.controller.readOnly = true
        draft.press(CGPoint(x: 700, y: 15 * F.hour), nil)
        XCTAssertEqual(draft.blocked, [.createEvent])
        XCTAssertNil(draft.controller.draft)

        // VoiceOver's moves and 「削除」.
        let spoken = Rig()
        spoken.controller.readOnly = true
        XCTAssertTrue(spoken.controller.perform(.later, eventId: Rig.a.layoutId) || !EventFeatures.current.spokenMoves)
        XCTAssertTrue(spoken.controller.perform(.delete, eventId: Rig.a.layoutId))
        XCTAssertEqual(spoken.blocked, EventFeatures.current.spokenMoves ? [.editEvent, .deleteEvent] : [.deleteEvent])
        XCTAssertTrue(spoken.model.moves.isEmpty)

        // The undo frame goes when the app becomes read only; 「取り消す」 then writes nothing.
        let undo = Rig()
        try undo.liftAndMove(Rig.a)
        let frame = try XCTUnwrap(undo.controller.undoFrame)
        undo.controller.readOnly = true
        XCTAssertNil(undo.controller.undoFrame)
        XCTAssertFalse(undo.controller.canUndoEvent)
        undo.controller.undoFromToast(frame.id)
        XCTAssertFalse(undo.controller.undo())
        XCTAssertEqual(undo.model.moves.count, 1)
    }

    /// Read only answers first (§0.1, §3.9; the lead's decision 2 of 12/2): a press on an event a finger may not move either —
    /// an invitation, a calendar that cannot be changed, attendees, two days, zero length, gone — is read only's press: its
    /// light haptic, never the refusal's haptic or toast, nothing lifted; a move asks for `.editEvent` once (the purchase
    /// guidance's gate, MS5's meaning, as for a movable event); a release in place shows the menu with the event's own items
    /// (as without read only) and selects nothing.
    func testReadOnlyAnswersBeforeTheRefusals() throws {
        let start = F.at(7, 600)
        let rows: [(String, EventFacts?, [EventMenuItem])] = [
            ("invited", F.facts("i", start: start, end: F.at(7, 660), invited: true), [.open]),
            ("read-only calendar", F.facts("c", start: start, end: F.at(7, 660), writable: false), [.open]),
            ("attendees", F.facts("t", start: start, end: F.at(7, 660), attendees: true), [.open, .duplicate]),
            ("two days", F.facts("m", start: start, end: F.at(8, 660)), [.open, .duplicate, .delete]),
            ("zero length", F.facts("z", start: start, end: start), [.open, .duplicate, .delete]),
            ("gone", nil, []),
        ]
        for (name, facts, items) in rows {
            let rig = Rig()
            rig.controller.readOnly = true
            let id = facts?.layoutId ?? "gone@1"
            if let facts { rig.model.store[id] = facts }
            let point = CGPoint(x: 700, y: 10 * F.hour + 20)
            let hit = EventHit(eventId: id, paperRect: CGRect(x: 650, y: 10 * F.hour, width: 100, height: F.hour), kind: .timedBox)
            // A move: the gate, once; no refusal.
            rig.press(point, hit)
            XCTAssertNil(rig.controller.floating, name)
            XCTAssertEqual(rig.haptics.played, [.press], "\(name): read only's light haptic, not the refusal's")
            XCTAssertEqual(rig.toasts, [], "\(name): no refusal's toast")
            let far = CGPoint(x: point.x, y: point.y + 2 * F.hour)
            rig.move(CGPoint(x: point.x, y: point.y + F.hour))
            rig.move(far)
            rig.end(far, moved: true)
            XCTAssertEqual(rig.blocked, [.editEvent], "\(name): the purchase guidance's gate, once")
            XCTAssertNil(rig.controller.menu, "\(name): moved, no menu")
            // Let go in place: the event's own items, nothing selected, still no refusal.
            rig.press(point, hit)
            rig.end(point, moved: false)
            XCTAssertEqual(rig.controller.menu?.items ?? [], items, name)
            XCTAssertNil(rig.controller.selection, name)
            XCTAssertEqual(rig.toasts, [], name)
            XCTAssertFalse(rig.haptics.played.contains(.refuse), name)
            XCTAssertEqual(rig.blocked, [.editEvent], "\(name): a release in place asks nothing")
            XCTAssertFalse(rig.controller.holdForEvent, name)
            XCTAssertTrue(rig.model.moves.isEmpty, name)
        }
    }

    // MARK: - holdForEvent (0i-58)

    /// True while an event floats, a drag runs, the question is up; false while only selected and after the write.
    func testHoldForEvent() throws {
        let rig = Rig()
        XCTAssertFalse(rig.controller.holdForEvent)
        let point = try rig.select(Rig.a)
        XCTAssertFalse(rig.controller.holdForEvent, "selected only")
        rig.controller.handle(.selectedDrag(phase: .began, paper: point, screen: point))
        XCTAssertTrue(rig.controller.holdForEvent)
        rig.controller.handle(.selectedDrag(phase: .ended, paper: point, screen: point))
        XCTAssertFalse(rig.controller.holdForEvent, "nothing moved: selected again")
        XCTAssertNotNil(rig.controller.selection)
        rig.controller.deselect()
        try rig.liftAndMove(Rig.r)
        XCTAssertTrue(rig.controller.holdForEvent, "the question")
        rig.controller.answerRecurring(thisEvent: true)
        XCTAssertFalse(rig.controller.holdForEvent, "after the write")
    }

    // MARK: - Undo (§3.11)

    /// 「取り消す」 writes the original times back when the event is still what was written (once, `expected` the written
    /// values); when another device changed it meanwhile it writes nothing and says so (ME3).
    func testUndoFromTheToast() throws {
        let rig = Rig()
        try rig.liftAndMove(Rig.a)
        let frame = try XCTUnwrap(rig.controller.undoFrame)
        XCTAssertEqual(rig.undoButtons, [frame.id])
        XCTAssertEqual(frame.kind, .move)
        rig.controller.undoFromToast(frame.id)
        XCTAssertEqual(rig.model.moves.count, 2)
        XCTAssertEqual(rig.model.moves.last?.eventId, frame.writtenId)
        XCTAssertEqual(rig.model.moves.last?.expected, frame.written)
        XCTAssertEqual(rig.model.moves.last?.start, Rig.a.start)
        XCTAssertEqual(rig.model.moves.last?.end, Rig.a.end)
        XCTAssertEqual(rig.toasts, [.moved, .undone])
        XCTAssertNil(rig.controller.undoFrame)

        let changed = Rig()
        try changed.liftAndMove(Rig.a)
        let written = try XCTUnwrap(changed.controller.undoFrame)
        var elsewhere = try XCTUnwrap(changed.model.store[written.writtenId])
        elsewhere.end = elsewhere.end.addingTimeInterval(60)
        changed.model.store[written.writtenId] = elsewhere
        changed.controller.undoFromToast(written.id)
        XCTAssertEqual(changed.model.moves.count, 1, "ME3: changed elsewhere, nothing written back")
        XCTAssertEqual(changed.toasts, [.moved, .changedElsewhere])
        XCTAssertNil(changed.controller.undoFrame)

        let gone = Rig()
        try gone.liftAndMove(Rig.a)
        let goneFrame = try XCTUnwrap(gone.controller.undoFrame)
        gone.model.store.removeValue(forKey: goneFrame.writtenId)
        gone.controller.undoFromToast(goneFrame.id)
        XCTAssertEqual(gone.model.moves.count, 1)
        XCTAssertEqual(gone.toasts, [.moved, .changedElsewhere])
    }

    /// MS1: the toolbar's ↶ undoes the event only while no ink came after it: written then ↶ → the event; written, ink,
    /// then ↶ → the ink (the screen's). ↶ while selected clears the selection first.
    func testToolbarUndoOrder() throws {
        let rig = Rig()
        try rig.liftAndMove(Rig.a)
        XCTAssertTrue(rig.controller.canUndoEvent)
        XCTAssertTrue(rig.controller.undo(), "the event's undo")
        XCTAssertEqual(rig.model.moves.count, 2)

        let ink = Rig()
        try ink.liftAndMove(Rig.a)
        ink.controller.noteOwnInk()
        XCTAssertFalse(ink.controller.canUndoEvent)
        XCTAssertFalse(ink.controller.undo(), "MS1: ink came after the move, so ↶ is the ink's")
        XCTAssertEqual(ink.model.moves.count, 1)
        XCTAssertNotNil(ink.controller.undoFrame, "the toast's 「取り消す」 still names the event")

        let before = Rig()
        before.controller.noteOwnInk()
        try before.liftAndMove(Rig.a)
        XCTAssertTrue(before.controller.undo(), "ink before the move: ↶ undoes the move")

        let selected = Rig()
        try selected.liftAndMove(Rig.a)
        _ = try selected.select(Rig.b)
        XCTAssertNotNil(selected.controller.selection)
        XCTAssertTrue(selected.controller.undo())
        XCTAssertNil(selected.controller.selection, "↶ clears the selection first")
    }

    /// The frame goes: after 10 minutes, when the app goes to the background, when the editor saves or deletes that event
    /// (MS9); another event's edit keeps it.
    func testUndoFrameGoes() throws {
        let late = Rig()
        try late.liftAndMove(Rig.a)
        late.clock.advance(EventDragController.undoLifetime - 1)
        XCTAssertTrue(late.controller.canUndoEvent)
        late.clock.advance(2)
        XCTAssertFalse(late.controller.canUndoEvent)
        XCTAssertNil(late.controller.undoFrame)
        XCTAssertFalse(late.controller.undo())
        XCTAssertEqual(late.model.moves.count, 1)

        let away = Rig()
        try away.liftAndMove(Rig.a)
        away.controller.appWentToBackground()
        XCTAssertNil(away.controller.undoFrame)

        let edited = Rig()
        try edited.liftAndMove(Rig.a)
        let frame = try XCTUnwrap(edited.controller.undoFrame)
        edited.controller.eventEdited(eventId: Rig.b.layoutId)
        XCTAssertNotNil(edited.controller.undoFrame, "another event's edit keeps it")
        edited.controller.eventEdited(eventId: frame.writtenId)
        XCTAssertNil(edited.controller.undoFrame, "MS9: the editor saved that event")
        XCTAssertFalse(edited.controller.undo())
        XCTAssertEqual(edited.model.moves.count, 1)

        let item = Rig()
        try item.liftAndMove(Rig.a)
        item.controller.eventEdited(eventId: "a@123")
        XCTAssertNil(item.controller.undoFrame, "the same calendar item under another id")
    }

    // MARK: - The menu (§3.5)

    /// 「複製」: a copy, the toast with 「取り消す」, the copy selected (time grid); its undo removes the copy; after the copy was
    /// saved in the editor, ↶ removes nothing (0i-57). 「削除」 asks first and makes no undo frame.
    func testDuplicateAndDelete() throws {
        let rig = Rig()
        _ = try rig.select(Rig.a)
        rig.controller.menuChose(.duplicate)
        XCTAssertEqual(rig.model.duplicates, [Rig.a.layoutId])
        let frame = try XCTUnwrap(rig.controller.undoFrame)
        XCTAssertEqual(frame.kind, .duplicate)
        XCTAssertEqual(rig.toasts, [.duplicated])
        XCTAssertEqual(rig.controller.selection?.eventId, frame.writtenId, "the copy is selected")
        XCTAssertEqual(rig.controller.floating?.eventId, frame.writtenId, "shown until its paper comes")
        // The layout with the copy: its box takes over (no `.paperApplied` comes for a duplicate: nothing was held).
        let copyFacts = try XCTUnwrap(rig.model.store[frame.writtenId])
        let relaid = F.week([Rig.a, Rig.r, Rig.b, copyFacts])
        let copyBox = try XCTUnwrap(F.box(frame.writtenId, in: relaid))
        rig.controller.layout = relaid
        XCTAssertNil(rig.controller.floating, "the copy's box is on the paper now")
        XCTAssertEqual(rig.controller.selectionRect, copyBox.frame, "the selection follows the copy's box")
        rig.controller.layout = rig.layout
        XCTAssertNil(rig.controller.selection, "a layout without it: the selection goes")
        _ = try rig.select(Rig.a)
        XCTAssertTrue(rig.controller.undo())
        XCTAssertEqual(rig.model.deletes.map(\.id), [frame.writtenId], "the undo of a duplicate removes the copy")
        XCTAssertNil(rig.controller.selection)

        let edited = Rig()
        _ = try edited.select(Rig.a)
        edited.controller.menuChose(.duplicate)
        let copy = try XCTUnwrap(edited.controller.undoFrame)
        edited.controller.eventEdited(eventId: copy.writtenId)
        XCTAssertFalse(edited.controller.undo())
        XCTAssertTrue(edited.model.deletes.isEmpty, "the copy the person saved is never removed by ↶")

        let delete = Rig()
        _ = try delete.select(Rig.a)
        delete.controller.menuChose(.delete)
        XCTAssertEqual(delete.controller.deleteQuestion?.stage, .confirm)
        XCTAssertTrue(delete.model.deletes.isEmpty, "asked first")
        delete.controller.confirmDelete()
        XCTAssertEqual(delete.model.deletes.map(\.id), [Rig.a.layoutId])
        XCTAssertEqual(delete.model.deletes.first?.span, .thisEvent)
        XCTAssertEqual(delete.toasts, [.deleted])
        XCTAssertNil(delete.controller.undoFrame, "a deletion has no undo")
        XCTAssertNil(delete.controller.deleteQuestion)

        // A recurring event's deletion asks its scope after the confirmation; a close without a choice removes nothing.
        let recurring = Rig()
        _ = try recurring.select(Rig.r)
        recurring.controller.menuChose(.delete)
        recurring.controller.confirmDelete()
        XCTAssertEqual(recurring.controller.deleteQuestion?.stage, .waitingScope)
        recurring.clock.advance(EventDragController.scopeQuestionDelay)
        XCTAssertEqual(recurring.controller.deleteQuestion?.stage, .scope)
        recurring.controller.chooseDeleteScope(.futureEvents)
        XCTAssertEqual(recurring.model.deletes.map(\.span), [.futureEvents])

        let closed = Rig()
        _ = try closed.select(Rig.a)
        closed.controller.menuChose(.delete)
        closed.controller.deleteDialogClosed(.confirm)
        closed.clock.advance(0)
        XCTAssertNil(closed.controller.deleteQuestion)
        XCTAssertTrue(closed.model.deletes.isEmpty)
    }

    /// A tap elsewhere only clears the selection (true: the screen does nothing else); a tap on the selected box opens the
    /// editor as before (false); a Pencil on the paper clears it; it goes after 10 s untouched.
    func testSelectionGoes() throws {
        let rig = Rig()
        _ = try rig.select(Rig.a)
        XCTAssertTrue(rig.controller.tap(on: nil))
        XCTAssertNil(rig.controller.selection)
        XCTAssertFalse(rig.controller.tap(on: nil), "nothing selected: the tap is the screen's")
        _ = try rig.select(Rig.a)
        XCTAssertFalse(rig.controller.tap(on: Rig.a.layoutId), "the selected box: the editor opens")
        XCTAssertNil(rig.controller.selection)
        _ = try rig.select(Rig.a)
        rig.controller.handle(.cancelled(.pencil))
        XCTAssertNil(rig.controller.selection, "a Pencil clears it")
        _ = try rig.select(Rig.a)
        rig.controller.penDown()
        XCTAssertNil(rig.controller.selection)
        _ = try rig.select(Rig.a)
        rig.clock.advance(EventDragController.selectionTimeout)
        XCTAssertNil(rig.controller.selection, "10 s untouched")
        XCTAssertNil(rig.controller.menu)
    }

    // MARK: - Empty slots (§3.6)

    /// 「指でも書く」 on: let go in place → 「ここに予定を作る」 (when `EventFeatures.current.createHere`) with the dot's id; the
    /// button removes the dot and opens the sheet at the pressed minute rounded down, one hour; nothing is written. A finger
    /// that wrote (past the slop) gets no button.
    func testCreateHere() throws {
        let rig = Rig(allowFinger: true)
        let point = CGPoint(x: try rig.column(F.day(7)).midX, y: 15 * F.hour + 7 * F.hour / 60)
        rig.press(point, nil)
        XCTAssertNil(rig.controller.draft, "with 「指でも書く」 on the finger writes")
        rig.end(point, moved: false)
        guard EventFeatures.current.createHere else {
            XCTAssertNil(rig.controller.createHere)
            return
        }
        let button = try XCTUnwrap(rig.controller.createHere)
        XCTAssertEqual(button.range.start, F.at(7, 900))
        XCTAssertEqual(button.range.end, F.at(7, 960))
        rig.controller.handle(.pressStrokes(["dot"]))
        rig.controller.pressCreateHere()
        XCTAssertEqual(rig.effects.suffix(2), [.removeStrokes(["dot"]), .openCreate(button.range, pageId: rig.layout.pageId)])
        XCTAssertNil(rig.controller.createHere)
        XCTAssertTrue(rig.model.moves.isEmpty && rig.model.duplicates.isEmpty)

        // Without the dot's id yet: 0.5 s, then the sheet without taking the dot away.
        let late = Rig(allowFinger: true)
        late.press(point, nil)
        late.end(point, moved: false)
        late.controller.pressCreateHere()
        XCTAssertFalse(late.effects.contains { if case .openCreate = $0 { return true } else { return false } })
        late.clock.advance(EventDragController.strokeWait)
        XCTAssertEqual(late.effects.suffix(2), [.trace("EHx"), .openCreate(button.range, pageId: late.layout.pageId)])
        XCTAssertFalse(late.effects.contains { if case .removeStrokes = $0 { return true } else { return false } })

        // A finger that wrote: no button. Not pressed: it goes after 5 s.
        let wrote = Rig(allowFinger: true)
        wrote.press(point, nil)
        wrote.move(CGPoint(x: point.x + 40, y: point.y + 30))
        wrote.end(CGPoint(x: point.x + 40, y: point.y + 30), moved: true)
        XCTAssertNil(wrote.controller.createHere)
        let left = Rig(allowFinger: true)
        left.press(point, nil)
        left.end(point, moved: false)
        left.clock.advance(EventDragController.createHereLifetime)
        XCTAssertNil(left.controller.createHere)
        XCTAssertTrue(left.effects.allSatisfy { if case .removeStrokes = $0 { return false } else { return true } }, "the dot stays")
        // §14.34: the dot's id came after the end (the canvas found it late), and the button was left alone: the dot stays too.
        let leftWithId = Rig(allowFinger: true)
        leftWithId.press(point, nil)
        leftWithId.end(point, moved: false)
        leftWithId.clock.advance(1.3)
        leftWithId.controller.handle(.pressStrokes(["dot"]))
        leftWithId.clock.advance(EventDragController.createHereLifetime)
        XCTAssertNil(leftWithId.controller.createHere)
        XCTAssertTrue(leftWithId.effects.allSatisfy { if case .removeStrokes = $0 { return false } else { return true } },
                      "the dot's id came, the button was left: the dot stays")
    }

    /// The cut 2 of §8.5 off by hand: the press only writes, no button, the dot's id unused.
    func testCreateHereCanBeCut() throws {
        var cut = EventFeatures.current
        cut.createHere = false
        let rig = Rig(features: cut, allowFinger: true)
        let point = CGPoint(x: 700, y: 15 * F.hour)
        rig.press(point, nil)
        rig.end(point, moved: false)
        rig.controller.handle(.pressStrokes(["dot"]))
        XCTAssertNil(rig.controller.createHere)
        XCTAssertTrue(rig.effects.allSatisfy { if case .removeStrokes = $0 { return false } else { return true } })
    }

    /// 「指でも書く」 off: the draft box (the pressed minute rounded down to 15, an hour), its end follows the finger past the
    /// slop, let go → the create sheet with that range; nothing is written.
    func testDraftOfAnEmptySlot() throws {
        let rig = Rig()
        let column = try rig.column(F.day(7))
        let point = CGPoint(x: column.midX, y: 15 * F.hour + 7 * F.hour / 60)
        rig.press(point, nil)
        let draft = try XCTUnwrap(rig.controller.draft)
        XCTAssertEqual(draft.range.start, F.at(7, 900))
        XCTAssertEqual(draft.range.end, F.at(7, 960))
        XCTAssertNotNil(draft.paperRect)
        XCTAssertFalse(rig.controller.holdForEvent)
        let to = CGPoint(x: column.midX, y: 16 * F.hour + 31 * F.hour / 60)
        rig.move(to)
        XCTAssertEqual(rig.controller.draft?.range.end, F.at(7, 990), "16:31 → 16:30")
        rig.end(to, moved: true)
        XCTAssertEqual(rig.effects.last, .openCreate(EventRange(start: F.at(7, 900), end: F.at(7, 990), allDay: false), pageId: rig.layout.pageId))
        XCTAssertNil(rig.controller.draft)
        XCTAssertTrue(rig.model.moves.isEmpty && rig.model.duplicates.isEmpty)
        XCTAssertNil(rig.controller.createHere)

        // The memo below 24:00 does nothing.
        let memo = Rig()
        memo.press(CGPoint(x: column.midX, y: 24 * F.hour + 200), nil)
        XCTAssertNil(memo.controller.draft)
        memo.end(CGPoint(x: column.midX, y: 24 * F.hour + 200), moved: false)
        XCTAssertTrue(memo.effects.isEmpty)
    }

    // MARK: - VoiceOver's moves (§3.14)

    /// 「15分遅く」 and 「次の日へ」 go the finger's way (one write, the toast with 「取り消す」); a recurring event asks; the cut 3
    /// of §8.5 does nothing.
    func testSpokenMoves() throws {
        let rig = Rig()
        XCTAssertEqual(rig.controller.perform(.later, eventId: Rig.a.layoutId), EventFeatures.current.spokenMoves)
        if EventFeatures.current.spokenMoves {
            XCTAssertEqual(rig.model.moves.map(\.start), [F.at(7, 615)])
            XCTAssertEqual(rig.toasts, [.moved])
            let moved = try XCTUnwrap(rig.controller.undoFrame).writtenId
            XCTAssertTrue(rig.controller.perform(.nextDay, eventId: moved))
            XCTAssertEqual(rig.model.moves.last?.start, F.at(8, 615))
            XCTAssertTrue(rig.controller.perform(.earlier, eventId: Rig.r.layoutId))
            XCTAssertEqual(rig.controller.question?.eventId, Rig.r.layoutId, "a recurring event asks")
            XCTAssertEqual(rig.model.moves.count, 2)
        }
        XCTAssertTrue(rig.controller.perform(.open, eventId: Rig.b.layoutId))
        XCTAssertEqual(rig.effects.last, .openEditor(Rig.b.layoutId))

        var cut = EventFeatures.current
        cut.spokenMoves = false
        let off = Rig(features: cut)
        XCTAssertFalse(off.controller.perform(.later, eventId: Rig.a.layoutId))
        XCTAssertTrue(off.model.moves.isEmpty)
    }

    /// VoiceOver's failed moves are announced (§3.14; the lead's decision 3 of 12/2): a refusal, 「ほかの所で…」 and a write
    /// error — also after the recurring question the move asked — say their error toast's text through the announcer, once
    /// each, next to the same toast. A written move and 「開く」 announce nothing here (the toast with 「取り消す」 announces
    /// itself), and neither does a finger's failure (its toast only, as before). Run with VoiceOver's moves on (the cut 3 of
    /// §8.5 would only take the moves away).
    func testSpokenFailuresAreAnnounced() throws {
        var spoken = EventFeatures.current
        spoken.spokenMoves = true
        let invited = F.facts("i", start: F.at(9, 600), end: F.at(9, 660), invited: true)

        // A refusal.
        let refused = Rig(features: spoken)
        refused.model.store[invited.layoutId] = invited
        XCTAssertTrue(refused.controller.perform(.later, eventId: invited.layoutId))
        XCTAssertEqual(refused.toasts, [.cannotMove])
        XCTAssertEqual(refused.announcer.announced, [EventDragNotice.cannotMove.text])
        XCTAssertTrue(refused.model.moves.isEmpty)

        // 「ほかの所で…」 and a write error.
        let failures: [(Error, EventDragNotice)] = [(EventMoveError.changedElsewhere, .changedElsewhere),
                                                    (EventWriteError.readOnlyCalendar, .failed(.readOnlyCalendar))]
        for (error, notice) in failures {
            let rig = Rig(features: spoken)
            rig.model.moveError = error
            XCTAssertTrue(rig.controller.perform(.later, eventId: Rig.a.layoutId))
            XCTAssertEqual(rig.model.moves.count, 1, "\(notice)")
            XCTAssertEqual(rig.toasts, [notice])
            XCTAssertEqual(rig.announcer.announced, [notice.text])
            XCTAssertNil(rig.controller.undoFrame)
        }

        // After the recurring question.
        let recurring = Rig(features: spoken)
        recurring.model.moveError = EventMoveError.changedElsewhere
        XCTAssertTrue(recurring.controller.perform(.earlier, eventId: Rig.r.layoutId))
        XCTAssertEqual(recurring.announcer.announced, [], "the question comes first")
        recurring.controller.answerRecurring(thisEvent: true)
        XCTAssertEqual(recurring.toasts, [.changedElsewhere])
        XCTAssertEqual(recurring.announcer.announced, [EventDragNotice.changedElsewhere.text])

        // A written move and 「開く」.
        let written = Rig(features: spoken)
        XCTAssertTrue(written.controller.perform(.later, eventId: Rig.a.layoutId))
        XCTAssertTrue(written.controller.perform(.open, eventId: Rig.b.layoutId))
        XCTAssertEqual(written.toasts, [.moved])
        XCTAssertEqual(written.announcer.announced, [], "its toast with 「取り消す」 announces itself")

        // A finger's failures: the toast only.
        let finger = Rig(features: spoken)
        finger.model.store[invited.layoutId] = invited
        finger.model.moveError = EventMoveError.changedElsewhere
        try finger.liftAndMove(Rig.a)
        let point = CGPoint(x: 700, y: 10 * F.hour + 20)
        finger.press(point, EventHit(eventId: invited.layoutId, paperRect: CGRect(x: 650, y: 10 * F.hour, width: 100, height: F.hour),
                                     kind: .timedBox))
        finger.end(point, moved: false)
        XCTAssertEqual(finger.toasts, [.changedElsewhere, .cannotMove])
        XCTAssertEqual(finger.announcer.announced, [], "a finger's failures are not announced")
    }

    /// VoiceOver's 「削除」 through `perform` only opens the menu's confirmation (§3.14, E-1: never a deletion from one action):
    /// nothing is deleted until the confirmation's 「削除」, then exactly once; a recurring event asks its scope after the
    /// confirmation and only the scope's answer deletes; 「キャンセル」 deletes nothing. The same path as the menu's 「削除」.
    func testSpokenDeleteOnlyOpensTheConfirmation() throws {
        let rig = Rig()
        XCTAssertTrue(rig.controller.perform(.delete, eventId: Rig.a.layoutId))
        XCTAssertEqual(rig.controller.deleteQuestion, EventDragController.DeleteQuestion(eventId: Rig.a.layoutId, recurring: false, stage: .confirm))
        XCTAssertTrue(rig.model.deletes.isEmpty, "only the confirmation")
        rig.controller.confirmDelete()
        XCTAssertEqual(rig.model.deletes.map(\.id), [Rig.a.layoutId])
        XCTAssertEqual(rig.model.deletes.map(\.span), [.thisEvent])
        rig.controller.confirmDelete()
        XCTAssertEqual(rig.model.deletes.count, 1, "once")
        XCTAssertEqual(rig.toasts, [.deleted])
        XCTAssertNil(rig.controller.undoFrame, "a deletion has no undo")

        let recurring = Rig()
        XCTAssertTrue(recurring.controller.perform(.delete, eventId: Rig.r.layoutId))
        XCTAssertEqual(recurring.controller.deleteQuestion?.recurring, true)
        recurring.controller.confirmDelete()
        XCTAssertTrue(recurring.model.deletes.isEmpty, "the scope question comes first")
        recurring.clock.advance(EventDragController.scopeQuestionDelay)
        XCTAssertEqual(recurring.controller.deleteQuestion?.stage, .scope)
        recurring.controller.chooseDeleteScope(.thisEvent)
        XCTAssertEqual(recurring.model.deletes.map(\.span), [.thisEvent])

        let cancelled = Rig()
        XCTAssertTrue(cancelled.controller.perform(.delete, eventId: Rig.a.layoutId))
        cancelled.controller.cancelDelete()
        cancelled.controller.confirmDelete()
        XCTAssertTrue(cancelled.model.deletes.isEmpty, "「キャンセル」 deletes nothing")
        XCTAssertNil(cancelled.controller.deleteQuestion)
    }

    /// The one-page path: VoiceOver's 「次の日へ」 from the week page's last day leaves the page when pages are carried (as the
    /// day page's day moves do, §3.14; the frame stays, §3.11), and is refused with the cut 1 of §8.5 (question 1's B: an event
    /// moves only on its own page). 「前の日へ」 inside the page moves it either way. Read from `EventFeatures.current` and run
    /// both ways by hand.
    func testSpokenDayMovesOnOnePage() throws {
        let sunday = F.facts("s", start: F.at(11, 600), end: F.at(11, 660), title: "S")
        var carrying = EventFeatures.current
        carrying.spokenMoves = true
        carrying.carryAcrossPages = true
        var cut = carrying
        cut.carryAcrossPages = false
        for features in [EventFeatures.current, carrying, cut] {
            let name = "carry \(features.carryAcrossPages) spoken \(features.spokenMoves)"
            let rig = Rig(features: features, events: [Rig.a, sunday])
            let leaves = features.spokenMoves && features.carryAcrossPages
            XCTAssertEqual(rig.controller.perform(.nextDay, eventId: sunday.layoutId), leaves, name)
            XCTAssertEqual(rig.model.moves.map(\.start), leaves ? [F.at(12, 600)] : [], name)
            if leaves {
                rig.controller.layout = rig.relaid()
                XCTAssertNotNil(rig.controller.undoFrame, "\(name): the one-page path keeps the frame of an event that left the page")
            }
            let inside = Rig(features: features, events: [Rig.a, sunday])
            XCTAssertEqual(inside.controller.perform(.previousDay, eventId: sunday.layoutId), features.spokenMoves, name)
            XCTAssertEqual(inside.model.moves.map(\.start), features.spokenMoves ? [F.at(10, 600)] : [], name)
        }
    }

    // MARK: - The press mode and the event under a finger (§3.2)

    /// `pressMode`: off under a sheet, with the lasso or the 予定 tool, with a lasso selection, with the eraser while
    /// 「指でも書く」 is on, and with 「指でも書く」 when the cut 4 took it out; else 0.5 s or 0.7 s with the hidden insets.
    func testPressMode() {
        let hidden = UIEdgeInsets(top: 0, left: 0, bottom: 60, right: 0)
        func mode(covered: Bool = false, overlay: Bool = false, lasso: Bool = false, eraser: Bool = false, finger: Bool = false,
                  features: EventFeatures = .current) -> EventPressMode {
            EventDragController.pressMode(covered: covered, overlayTool: overlay, lassoSelection: lasso, eraser: eraser, allowFinger: finger,
                                          hidden: hidden, features: features)
        }
        XCTAssertEqual(mode(), .on(duration: 0.5, edgeInsets: hidden))
        XCTAssertEqual(mode(finger: true), EventFeatures.current.fingerDrawingPress ? .on(duration: 0.7, edgeInsets: hidden) : .off)
        XCTAssertEqual(mode(covered: true), .off)
        XCTAssertEqual(mode(overlay: true), .off)
        XCTAssertEqual(mode(lasso: true), .off)
        XCTAssertEqual(mode(eraser: true, finger: true), .off)
        XCTAssertEqual(mode(eraser: true), .on(duration: 0.5, edgeInsets: hidden), "the eraser with 「指でも書く」 off: the finger does not erase")
        var cut = EventFeatures.current
        cut.fingerDrawingPress = false
        XCTAssertEqual(mode(finger: true, features: cut), .off)
        XCTAssertEqual(mode(features: cut), .on(duration: 0.5, edgeInsets: hidden))
    }

    // MARK: - The overlay's placement, the haptics' kinds, the canvas's other notices

    /// The floating box follows the finger (the original box moved by the finger's move on the paper), sits where it landed
    /// once let go, and floats 44 pt tall when it is lower than 12 pt; the original place is covered unless a duplicate's copy
    /// lies over it; the time label is up and to the left of the finger, inside the overlay. The haptics of §3.13. A palm
    /// refused is the canvas's trace mark only; `.overlay` is the geometry.
    func testOverlayPlacementHapticsAndNotices() {
        let geometry = EventOverlayGeometry(zoom: 0.5, paperOrigin: CGPoint(x: 10, y: 20), originalRect: nil)
        var floating = EventDragController.Floating(eventId: "e", title: "T", colorHex: "#4A90D9", originalRect: CGRect(x: 100, y: 200, width: 80, height: 40),
                                                    anchorPaper: CGPoint(x: 120, y: 220), fingerPaper: CGPoint(x: 160, y: 300),
                                                    fingerScreen: CGPoint(x: 90, y: 170), landingRect: nil, timeText: "", mode: .following)
        XCTAssertEqual(EventDragOverlay.floatingRect(floating, geometry: geometry), CGRect(x: 80, y: 160, width: 40, height: 20))
        // The auto scroll moved the paper 200 pt up under the still finger: the geometry's origin and the finger's paper point
        // moved, its screen point did not, and the box stays under it (§3.4).
        var scrolled = floating
        scrolled.fingerPaper.y += 200 / geometry.zoom
        let scrolledGeometry = EventOverlayGeometry(zoom: 0.5, paperOrigin: CGPoint(x: 10, y: 20 - 200), originalRect: nil)
        XCTAssertEqual(EventDragOverlay.floatingRect(scrolled, geometry: scrolledGeometry), CGRect(x: 80, y: 160, width: 40, height: 20))
        XCTAssertTrue(EventDragOverlay.coversOriginal(floating))
        floating.mode = .placed
        floating.landingRect = CGRect(x: 100, y: 280, width: 80, height: 40)
        XCTAssertEqual(EventDragOverlay.floatingRect(floating, geometry: geometry), CGRect(x: 60, y: 160, width: 40, height: 20))
        XCTAssertTrue(EventDragOverlay.coversOriginal(floating))
        floating.landingRect = floating.originalRect
        XCTAssertFalse(EventDragOverlay.coversOriginal(floating), "a duplicate's copy over its original")
        var thin = floating
        thin.mode = .following
        thin.originalRect = CGRect(x: 100, y: 200, width: 80, height: 10)
        let lifted = EventDragOverlay.floatingRect(thin, geometry: geometry)
        XCTAssertEqual(lifted.height, EventDragController.liftedThinHeight)
        XCTAssertEqual(lifted.midY, 20 + (205 + 80) * 0.5, accuracy: 1e-9, "around its middle, moved with the finger")
        let bounds = CGRect(x: 0, y: 0, width: 400, height: 400)
        XCTAssertEqual(EventDragOverlay.labelOrigin(finger: CGPoint(x: 200, y: 200), size: CGSize(width: 100, height: 30), bounds: bounds),
                       CGPoint(x: 86, y: 156))
        XCTAssertEqual(EventDragOverlay.labelOrigin(finger: CGPoint(x: 20, y: 20), size: CGSize(width: 100, height: 30), bounds: bounds), .zero)

        XCTAssertEqual(EventHaptics.feedback(for: .lift), .impact(.medium))
        XCTAssertEqual(EventHaptics.feedback(for: .snap), .selection)
        XCTAssertEqual(EventHaptics.feedback(for: .drop), .impact(.light))
        XCTAssertEqual(EventHaptics.feedback(for: .press), .impact(.light))
        XCTAssertEqual(EventHaptics.feedback(for: .refuse), .notification(.error))
        let silent = EventHaptics(silent: true)
        XCTAssertTrue(silent.isSilent)
        silent.prepare()
        silent.play(.lift)

        let rig = Rig()
        rig.controller.handle(.palmRefused)
        XCTAssertEqual(rig.effects, [], "the canvas notes the palm (EPp); the screen adds nothing")
        XCTAssertTrue(rig.haptics.played.isEmpty, "no haptic for a palm")
        rig.controller.handle(.overlay(geometry))
        XCTAssertEqual(rig.controller.geometry, geometry)
        XCTAssertEqual(EventDragController.item(of: "abc@123"), "abc")
        XCTAssertEqual(EventDragController.item(of: "demo-24"), "demo-24")
    }

    // MARK: - The screen's wiring (D1c's second step)

    /// The lead's decision 3 (docs/R1_5.md D1b): the canvas's one `.overlay` without a box after a gesture ended (the first
    /// scroll) closes a menu that selects nothing — the month's, the year's, a refusal's, read only's — and 「ここに予定を作る」;
    /// a selected event, its menu and an overlay with a box are left alone. Fails if `.overlay` only moves the geometry.
    func testAScrollClosesAMenuThatSelectsNothing() throws {
        let geometry = EventOverlayGeometry(zoom: 1, paperOrigin: CGPoint(x: 0, y: -40), originalRect: nil)
        // The month's (and the year's) menu.
        for kind in [EventHit.Kind.monthItem, .yearChip] {
            let rig = Rig()
            let facts = F.facts("d", start: F.at(7, 0), end: F.at(8, 0), allDay: true)
            rig.model.store[facts.layoutId] = facts
            let hit = EventHit(eventId: facts.layoutId, paperRect: CGRect(x: 10, y: 10, width: 100, height: 20), kind: kind)
            rig.press(CGPoint(x: 20, y: 20), hit)
            rig.end(CGPoint(x: 20, y: 20), moved: false)
            XCTAssertNotNil(rig.controller.menu, "\(kind)")
            rig.controller.handle(.overlay(EventOverlayGeometry(zoom: 1, paperOrigin: .zero, originalRect: CGRect(x: 1, y: 2, width: 3, height: 4))))
            XCTAssertNotNil(rig.controller.menu, "\(kind): an overlay with a box is not the first scroll after an end")
            rig.controller.handle(.overlay(geometry))
            XCTAssertNil(rig.controller.menu, "\(kind): the first scroll closes it")
            XCTAssertEqual(rig.controller.geometry, geometry)
        }
        // A refusal's menu (an invitation: 「開く」 only) and read only's (the movable box, not lifted).
        let invited = Rig()
        let i = F.facts("i", start: F.at(7, 600), end: F.at(7, 660), invited: true)
        invited.model.store[i.layoutId] = i
        let point = CGPoint(x: 700, y: 10 * F.hour + 20)
        invited.press(point, EventHit(eventId: i.layoutId, paperRect: CGRect(x: 650, y: 10 * F.hour, width: 100, height: F.hour), kind: .timedBox))
        invited.end(point, moved: false)
        XCTAssertEqual(invited.controller.menu?.items, [.open])
        invited.controller.handle(.overlay(geometry))
        XCTAssertNil(invited.controller.menu)
        let reading = Rig()
        reading.controller.readOnly = true
        _ = try reading.select(Rig.a)
        XCTAssertNotNil(reading.controller.menu)
        XCTAssertNil(reading.controller.selection, "read only selects nothing")
        reading.controller.handle(.overlay(geometry))
        XCTAssertNil(reading.controller.menu)

        // A selected event keeps its frame and its menu (its own overlays come with its box; none without one is sent).
        let selected = Rig()
        _ = try selected.select(Rig.a)
        XCTAssertNotNil(selected.controller.selection)
        XCTAssertNotNil(selected.controller.menu)
        selected.controller.handle(.overlay(geometry))
        XCTAssertNotNil(selected.controller.selection)
        XCTAssertNotNil(selected.controller.menu)

        // 「ここに予定を作る」 goes with the first scroll too (§3.6: a touch of the paper).
        guard EventFeatures.current.createHere else { return }
        let finger = Rig(allowFinger: true)
        let empty = CGPoint(x: try finger.column(F.day(7)).midX, y: 15 * F.hour)
        finger.press(empty, nil)
        finger.end(empty, moved: false)
        XCTAssertNotNil(finger.controller.createHere)
        finger.controller.handle(.overlay(geometry))
        XCTAssertNil(finger.controller.createHere)
    }

    /// What the screen takes from the controller (`mirror`, handed over by `EventDragWatch`): the hold, the selected box, a
    /// question up, ↶ may undo the event. It changes at a lift, a let go and a selection, never at a move of the finger (so the
    /// screen is not drawn again at every move). `undoable` is the frame with no ink of the person's after it (not the frame
    /// alone: ↶ would be enabled and do nothing after the ink written over a move was undone).
    func testTheMirrorChangesAtALiftNotAtAMove() throws {
        let rig = Rig()
        XCTAssertEqual(rig.controller.mirror, EventDragController.Mirror())
        let t = try XCTUnwrap(rig.target(Rig.a))
        rig.press(t.point, t.hit)
        let lifted = rig.controller.mirror
        XCTAssertTrue(lifted.holdForEvent)
        for step in 1...4 {
            rig.move(CGPoint(x: t.point.x, y: t.point.y + CGFloat(step) * F.hour / 4))
            XCTAssertEqual(rig.controller.mirror, lifted, "move \(step)")
        }
        let to = CGPoint(x: t.point.x, y: t.point.y + F.hour)
        rig.end(to, moved: true)
        let written = rig.controller.mirror
        XCTAssertFalse(written.holdForEvent)
        XCTAssertNotNil(rig.controller.undoFrame)
        XCTAssertTrue(written.undoable, "↶ may undo the event")
        rig.controller.noteOwnInk()
        XCTAssertNotNil(rig.controller.undoFrame, "the toast's 「取り消す」 still names the event")
        XCTAssertFalse(rig.controller.mirror.undoable, "ink after it: ↶ is the ink's, enabled by the ink's own canUndo only")
        XCTAssertEqual(rig.controller.mirror, EventDragController.Mirror(), "nothing else changed")

        let selecting = Rig()
        _ = try selecting.select(Rig.a)
        XCTAssertEqual(selecting.controller.mirror.selectionRect, F.box(Rig.a.layoutId, in: selecting.layout)?.frame)
        XCTAssertFalse(selecting.controller.mirror.holdForEvent, "selected only: no hold (0i-58)")

        let asking = Rig()
        try asking.liftAndMove(Rig.r)
        XCTAssertNotNil(asking.controller.question)
        XCTAssertTrue(asking.controller.mirror.asking, "the recurring question: the long press is off (§3.2)")
        asking.controller.answerRecurring(thisEvent: false)
        XCTAssertFalse(asking.controller.mirror.asking)
    }

    /// `handleSubmit`'s one line (§3.11, MS9 on the screen's side): the editor saving or deleting the event drops its undo
    /// frame; a cancel, a new event and another event keep it.
    func testTheEditorsAnswerDropsTheFrame() throws {
        func request(_ mode: EventEditorMode) -> EventEditorRequest {
            EventEditorRequest(mode: mode, draft: EventDraft(range: .timed(F.day(7), startMinute: 600, endMinute: 660, calendar: F.calendar), calendarId: "cal"),
                               calendars: [], snapshot: nil, inkIds: [], pageId: "w-2026-10-05")
        }
        let draft = request(.create).draft
        for (name, mode, result, drops) in [
            ("saved", EventEditorMode.edit(eventId: "", recurring: false), EventEditorResult.save(draft, span: nil, eraseInk: false), true),
            ("deleted", .edit(eventId: "", recurring: false), .delete(span: nil), true),
            ("cancelled", .edit(eventId: "", recurring: false), .cancel, false),
            ("a new event", .create, .save(draft, span: nil, eraseInk: false), false),
            ("looked at", .readOnly(eventId: ""), .cancel, false),
        ] as [(String, EventEditorMode, EventEditorResult, Bool)] {
            let rig = Rig()
            try rig.liftAndMove(Rig.a)
            let frame = try XCTUnwrap(rig.controller.undoFrame, name)
            var shown = mode
            if case .edit = mode { shown = .edit(eventId: frame.writtenId, recurring: false) }
            if case .readOnly = mode { shown = .readOnly(eventId: frame.writtenId) }
            rig.controller.editorAnswered(request(shown), result)
            XCTAssertEqual(rig.controller.undoFrame == nil, drops, name)
        }
        let other = Rig()
        try other.liftAndMove(Rig.a)
        other.controller.editorAnswered(request(.edit(eventId: Rig.b.layoutId, recurring: false)), .delete(span: nil))
        XCTAssertNotNil(other.controller.undoFrame, "another event's delete keeps it")
    }

    /// A page opened by the screen (`show`): what floats goes back unwritten, the selection goes; the undo frame goes only
    /// when the screen says (another kind, another page of the one page).
    func testAPageOpenedPutsBackWhatFloats() throws {
        let rig = Rig()
        let t = try XCTUnwrap(rig.target(Rig.a))
        rig.press(t.point, t.hit)
        rig.move(CGPoint(x: t.point.x, y: t.point.y + F.hour))
        rig.controller.pageWillOpen(dropsUndo: false)
        XCTAssertNil(rig.controller.floating)
        XCTAssertFalse(rig.controller.holdForEvent)
        rig.end(CGPoint(x: t.point.x, y: t.point.y + F.hour), moved: true)
        XCTAssertTrue(rig.model.moves.isEmpty, "the canvas's end after the screen's cancel is dropped")

        let kept = Rig()
        try kept.liftAndMove(Rig.a)
        _ = try kept.select(Rig.b)
        kept.controller.pageWillOpen(dropsUndo: false)
        XCTAssertNil(kept.controller.selection)
        XCTAssertNotNil(kept.controller.undoFrame, "the joined path's show of the same kind keeps it")
        kept.controller.pageWillOpen(dropsUndo: true)
        XCTAssertNil(kept.controller.undoFrame)
    }

    /// The pure helpers of the wiring: the auto scroll's hidden edges (§3.4), a tap's event (§3.5), VoiceOver's refusal read
    /// once per reload (§3.14), the toasts' texts (§7.1).
    func testTheWiringsHelpers() throws {
        XCTAssertEqual(EventDragController.hiddenInsets(mode: .expanded, edge: .bottom), .zero)
        XCTAssertEqual(EventDragController.hiddenInsets(mode: .expanded, edge: .left), .zero)
        XCTAssertEqual(EventDragController.hiddenInsets(mode: .collapsed, edge: .top),
                       UIEdgeInsets(top: 0, left: 0, bottom: ToolbarLogic.paperBottomClearance(.collapsed), right: 0))
        XCTAssertEqual(EventDragController.hiddenInsets(mode: .peek, edge: .bottom).bottom, ToolbarLogic.topSlotHeight)
        XCTAssertEqual(EventDragController.hiddenInsets(mode: .peek, edge: .top).top, ToolbarLogic.topSlotHeight)
        XCTAssertEqual(EventDragController.hiddenInsets(mode: .peek, edge: .left).left, ToolbarLogic.sideSlotWidth)
        XCTAssertEqual(EventDragController.hiddenInsets(mode: .peek, edge: .right).right, ToolbarLogic.sideSlotWidth)

        XCTAssertEqual(EventDragController.eventId(of: .timedBox("a")), "a")
        XCTAssertEqual(EventDragController.eventId(of: .timedChip("c")), "c")
        XCTAssertEqual(EventDragController.eventId(of: .allDayBar("b")), "b")
        XCTAssertNil(EventDragController.eventId(of: .date(F.day(7))))
        XCTAssertNil(EventDragController.eventId(of: .moreChips(F.day(7))))
        XCTAssertNil(EventDragController.eventId(of: nil))

        let rig = Rig()
        let invited = F.facts("i", start: F.at(7, 600), end: F.at(7, 660), invited: true)
        rig.model.store[invited.layoutId] = invited
        let calls = rig.model.factsCalls
        XCTAssertNil(rig.controller.refusal(of: Rig.a.layoutId))
        XCTAssertEqual(rig.controller.refusal(of: invited.layoutId), .invited)
        XCTAssertEqual(rig.controller.refusal(of: "gone@1"), .notFound)
        XCTAssertNil(rig.controller.refusal(of: Rig.a.layoutId))
        XCTAssertEqual(rig.model.factsCalls, calls + 3, "once per event per reload")
        rig.model.revision += 1
        _ = rig.controller.refusal(of: Rig.a.layoutId)
        XCTAssertEqual(rig.model.factsCalls, calls + 4, "read again after a reload")

        for notice in [EventDragNotice.moved, .resized, .duplicated, .undone, .changedElsewhere, .cannotMove, .useEditor, .deleted] {
            XCTAssertEqual(notice.text, L.text(try XCTUnwrap(notice.key)), "\(notice)")
            XCTAssertFalse(notice.text.isEmpty)
        }
        XCTAssertEqual(EventDragNotice.failed(.eventNotFound).text, EventWriteError.eventNotFound.errorDescription)
    }

    /// `eventHit`: a box of the time grid with its rectangle; a month's chip and bar, a year's thick chip; 「+n件」, a date and
    /// nothing are nil.
    func testEventHit() throws {
        let rig = Rig()
        let t = try XCTUnwrap(rig.target(Rig.a))
        XCTAssertEqual(t.hit.eventId, Rig.a.layoutId)
        XCTAssertEqual(t.hit.paperRect, F.box(Rig.a.layoutId, in: rig.layout)?.frame)
        XCTAssertNil(EventDragController.eventHit(target: nil, layout: rig.layout, point: .zero))
        XCTAssertNil(EventDragController.eventHit(target: .date(F.day(7)), layout: rig.layout, point: .zero))
        XCTAssertNil(EventDragController.eventHit(target: .moreChips(F.day(7)), layout: rig.layout, point: .zero))

        let events = (0..<5).map { F.facts("m\($0)", start: F.at(7, 600 + 60 * $0), end: F.at(7, 630 + 60 * $0)) }
            + [F.facts("bar", start: F.at(12, 0), end: F.at(14, 0), allDay: true)]
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: events.map { F.layoutEvent($0) },
                                                              inkBottoms: [:], now: F.at(1, 540)))
        let chip = try XCTUnwrap(month.timedChips.first { $0.eventId != nil && !$0.isMore })
        let chipPoint = CGPoint(x: chip.frame.midX, y: chip.frame.midY)
        XCTAssertEqual(EventDragController.eventHit(target: month.hit(at: chipPoint), layout: month, point: chipPoint),
                       EventHit(eventId: chip.eventId!, paperRect: chip.frame, kind: .monthItem))
        let more = try XCTUnwrap(month.timedChips.first { $0.isMore })
        let morePoint = CGPoint(x: more.frame.midX, y: more.frame.midY)
        XCTAssertNil(EventDragController.eventHit(target: month.hit(at: morePoint), layout: month, point: morePoint), "「+n件」")
        let bar = try XCTUnwrap(month.allDayBars.first)
        let barPoint = CGPoint(x: bar.frame.midX, y: bar.frame.midY)
        XCTAssertEqual(EventDragController.eventHit(target: month.hit(at: barPoint), layout: month, point: barPoint)?.kind, .monthItem)
    }
    // MARK: - ↶ outside the paper (§3.2, §3.6, §3.12)

    /// ↶ is a button outside the paper: what floats goes back unwritten (`EX`; the canvas's end of that press is dropped), the
    /// selection, a menu and 「ここに予定を作る」 go — then the event's frame, or the ink's undo (the screen's). Fails if ↶
    /// restores a frame under a floating event, or leaves the button up holding the id of the dot it just undid.
    func testToolbarUndoPutsBackWhatRunsFirst() throws {
        let rig = Rig()
        try rig.liftAndMove(Rig.b)
        let t = try XCTUnwrap(rig.target(Rig.a))
        rig.press(t.point, t.hit)
        let to = CGPoint(x: t.point.x, y: t.point.y + F.hour)
        rig.move(to)
        XCTAssertTrue(rig.controller.holdForEvent)
        XCTAssertTrue(rig.controller.undo(), "the frame of the move before")
        XCTAssertNil(rig.controller.floating)
        XCTAssertFalse(rig.controller.holdForEvent)
        XCTAssertEqual(rig.traces("EX"), 1)
        XCTAssertEqual(rig.model.moves.map(\.eventId).first, Rig.b.layoutId)
        XCTAssertEqual(rig.model.moves.count, 2, "b's move and its undo, nothing of a")
        rig.end(to, moved: true)
        XCTAssertEqual(rig.model.moves.count, 2, "the canvas's end of the press put back is dropped")

        guard EventFeatures.current.createHere else { return }
        let finger = Rig(allowFinger: true)
        let empty = CGPoint(x: try finger.column(F.day(7)).midX, y: 15 * F.hour)
        finger.press(empty, nil)
        finger.end(empty, moved: false)
        finger.controller.handle(.pressStrokes(["dot"]))
        XCTAssertNotNil(finger.controller.createHere)
        XCTAssertFalse(finger.controller.undo(), "no frame: ↶ undoes the dot (the screen's)")
        XCTAssertNil(finger.controller.createHere, "the button goes with the dot it would take away")
        XCTAssertFalse(finger.effects.contains { if case .removeStrokes = $0 { return true } else { return false } })
    }

    // MARK: - Screenshot mode's photos of the finger (§6.5, `--screenshot-drag`)

    /// Without `--screenshot-drag` the screen never asks (`ScreenshotMode.Config.drag` is nil): layouts, the canvas's overlays
    /// and the paper leave the controller empty — no photo, nothing drawn, nothing handed to the canvas — so the XCUI tree and
    /// J-4's photos stay 1.4.4's.
    func testNoPhotoUnlessAsked() throws {
        let rig = Rig()
        rig.controller.layout = rig.relaid()
        rig.controller.handle(.overlay(EventOverlayGeometry(zoom: 0.5, paperOrigin: .zero, originalRect: nil)))
        rig.controller.handle(.paperApplied)
        rig.clock.advance(1)
        XCTAssertNil(rig.controller.photo)
        XCTAssertNil(rig.controller.photoAnchor)
        XCTAssertNil(rig.controller.floating)
        XCTAssertNil(rig.controller.selection)
        XCTAssertNil(rig.controller.menu)
        XCTAssertNil(rig.controller.draft)
        XCTAssertNil(rig.controller.createHere)
        XCTAssertEqual(rig.controller.mirror, EventDragController.Mirror())
        XCTAssertTrue(rig.model.moves.isEmpty)
        XCTAssertEqual(rig.effects, [])
    }

    /// `lifted` (and `day-lifted` on the day page): the place covered and the box floating two hours later on the next day
    /// (on its own day for the day page), a little off its snapped place, with the label of where it lands; nothing held or
    /// written and no timer; the canvas gets the box as its `eventSelection` so it tells the geometry, which places the finger
    /// (the label). A page of another kind builds nothing; the screen's cancel clears it until the next layout, a touch ends
    /// it for good.
    func testThePhotoOfALift() throws {
        let rig = Rig()
        let box = try XCTUnwrap(F.box(Rig.a.layoutId, in: rig.layout))
        rig.controller.showForPhoto(.dayLifted, eventId: Rig.a.layoutId)
        XCTAssertNil(rig.controller.photo, "day-lifted waits for the day page")
        XCTAssertNil(rig.controller.floating)

        rig.controller.showForPhoto(.lifted, eventId: Rig.a.layoutId)
        XCTAssertEqual(rig.controller.photo, .lifted)
        let floating = try XCTUnwrap(rig.controller.floating)
        XCTAssertEqual(floating.mode, .following)
        XCTAssertEqual(floating.eventId, Rig.a.layoutId)
        XCTAssertEqual(floating.originalRect, box.frame)
        XCTAssertEqual(floating.timeText, rig.controller.timeText(EventDragRange(start: F.at(8, 720), end: F.at(8, 780))))
        let snap = try XCTUnwrap(rig.layout.snapRect(for: EventRange(start: F.at(8, 720), end: F.at(8, 780), allDay: false), calendar: F.calendar))
        let landing = try XCTUnwrap(floating.landingRect)
        XCTAssertEqual(landing.minY, snap.minY, accuracy: 1e-9, "Thursday 12:00")
        XCTAssertTrue(try rig.column(F.day(8)).contains(CGPoint(x: landing.midX, y: landing.midY)), "Thursday's column")
        let shown = EventDragOverlay.floatingRect(floating, geometry: EventOverlayGeometry(zoom: 1, paperOrigin: .zero, originalRect: nil))
        XCTAssertNotEqual(shown.origin, landing.origin, "held a little off the snapped place")
        XCTAssertEqual(shown.minY, landing.minY, accuracy: F.hour / 16, "less than a quarter of 15 minutes off")
        XCTAssertTrue(EventDragOverlay.coversOriginal(floating))
        XCTAssertFalse(rig.controller.holdForEvent, "no paper waits for a photo")
        XCTAssertEqual(rig.controller.mirror.selectionRect, box.frame, "the canvas tells where the paper lies (.overlay)")
        XCTAssertNil(rig.controller.selection)
        XCTAssertEqual(rig.clock.waiting, 0, "no timer takes it away")
        let geometry = EventOverlayGeometry(zoom: 0.5, paperOrigin: CGPoint(x: 12, y: -300), originalRect: CGRect(x: 1, y: 2, width: 3, height: 4))
        rig.controller.handle(.overlay(geometry))
        XCTAssertEqual(rig.controller.floating?.fingerScreen, geometry.screenPoint(paper: floating.fingerPaper))
        XCTAssertEqual(rig.controller.photo, .lifted, "the canvas's overlay keeps it")

        // The launch's own page opening (`show` → `pageWillOpen`) clears it; the next layout builds it again.
        rig.controller.pageWillOpen(dropsUndo: false)
        XCTAssertNil(rig.controller.photo)
        XCTAssertNil(rig.controller.floating)
        XCTAssertNil(rig.controller.mirror.selectionRect)
        rig.controller.layout = rig.layout
        XCTAssertEqual(rig.controller.photo, .lifted)
        XCTAssertNotNil(rig.controller.floating)
        // A touch of the paper ends it for good.
        XCTAssertFalse(rig.controller.tap(on: nil))
        XCTAssertNil(rig.controller.photo)
        XCTAssertNil(rig.controller.floating)
        XCTAssertNil(rig.controller.mirror.selectionRect)
        rig.controller.layout = rig.layout
        XCTAssertNil(rig.controller.photo)
        XCTAssertTrue(rig.model.moves.isEmpty)
        XCTAssertEqual(rig.traces("EL"), 0, "nothing was lifted")

        // The day page: on its own day, two hours later.
        let day = Rig()
        let dayLayout = DayLayoutEngine.layout(DayLayoutInput(day: F.day(7), events: [F.layoutEvent(Rig.a)], inkBottoms: [:], now: F.at(1, 540)))
        day.controller.showForPhoto(.dayLifted, eventId: Rig.a.layoutId)
        XCTAssertNil(day.controller.photo, "the week builds no day-lifted")
        day.controller.layout = dayLayout
        XCTAssertEqual(day.controller.photo, .dayLifted)
        XCTAssertEqual(day.controller.floating?.timeText, day.controller.timeText(EventDragRange(start: F.at(7, 720), end: F.at(7, 780))))
        XCTAssertEqual(day.controller.floating?.landingRect?.minY,
                       dayLayout.snapRect(for: EventRange(start: F.at(7, 720), end: F.at(7, 780), allDay: false), calendar: F.calendar)?.minY)
        // A gesture of the canvas ends it.
        day.controller.handle(.pressBegan(nil, paper: .zero, screen: .zero, zoom: 1))
        XCTAssertNil(day.controller.photo)
        XCTAssertNil(day.controller.floating)
    }

    /// `selected`: the frame, the handles and the menu 「開く」「複製」「削除」, with no timer (the photo waits longer than the
    /// selection's 10 s); its own selection tells the canvas; its menu chooses as the real one.
    func testThePhotoOfASelection() throws {
        let rig = Rig()
        let box = try XCTUnwrap(F.box(Rig.a.layoutId, in: rig.layout))
        rig.controller.showForPhoto(.selected, eventId: Rig.a.layoutId)
        XCTAssertEqual(rig.controller.photo, .selected)
        XCTAssertEqual(rig.controller.selection, EventDragController.Selection(eventId: Rig.a.layoutId, paperRect: box.frame))
        XCTAssertEqual(rig.controller.menu?.items, [.open, .duplicate, .delete])
        XCTAssertEqual(rig.controller.menu?.context, .timed)
        XCTAssertEqual(rig.controller.mirror.selectionRect, box.frame)
        XCTAssertNil(rig.controller.photoAnchor, "its own selection tells the canvas")
        XCTAssertNil(rig.controller.floating)
        XCTAssertFalse(rig.controller.holdForEvent)
        rig.clock.advance(EventDragController.selectionTimeout + 1)
        XCTAssertNotNil(rig.controller.selection, "no timer")
        rig.controller.menuChose(.open)
        XCTAssertEqual(rig.effects.last, .openEditor(Rig.a.layoutId))
        XCTAssertNil(rig.controller.photo)
        XCTAssertNil(rig.controller.selection)
        XCTAssertNil(rig.controller.menu)
    }

    /// `undo`: the move written once, on the next turn, the finger's own way — two hours later on the next day, the toast
    /// 「予定を移動しました」 with 「取り消す」, and ↶ — never again at the layouts its reload brings; nothing else is shown.
    func testThePhotoOfTheUndoToast() throws {
        let rig = Rig()
        rig.controller.showForPhoto(.undo, eventId: Rig.a.layoutId)
        XCTAssertTrue(rig.model.moves.isEmpty, "on the next turn")
        rig.clock.advance(0)
        XCTAssertEqual(rig.model.moves.map(\.start), [F.at(8, 720)])
        XCTAssertEqual(rig.model.moves.map(\.end), [F.at(8, 780)])
        XCTAssertEqual(rig.model.moves.first?.expected, Rig.a)
        XCTAssertEqual(rig.toasts, [.moved])
        XCTAssertNotNil(rig.undoButtons.first, "with 「取り消す」")
        XCTAssertTrue(rig.controller.mirror.undoable, "and ↶")
        XCTAssertEqual(rig.traces("EW"), 1)
        XCTAssertNil(rig.controller.photo)
        XCTAssertNil(rig.controller.floating)
        rig.controller.layout = rig.relaid()
        rig.clock.advance(1)
        XCTAssertEqual(rig.model.moves.count, 1, "once")
    }

    /// `create` (the iPad's draft of a long press on an empty slot) and `create-here` (the iPhone's button): the next day's
    /// 17:00–18:00, nothing written and no sheet; the slot is the canvas's anchor; the button is drawn once the canvas told the
    /// geometry, stays past its 5 s and, pressed, works as the real one (no dot came: `EHx`, then the sheet).
    func testThePhotosOfAnEmptySlot() throws {
        let rig = Rig()
        let range = EventRange(start: F.at(8, 1020), end: F.at(8, 1080), allDay: false)
        let slot = try XCTUnwrap(rig.layout.snapRect(for: range, calendar: F.calendar))
        rig.controller.showForPhoto(.create, eventId: Rig.a.layoutId)
        XCTAssertEqual(rig.controller.photo, .create)
        let draft = try XCTUnwrap(rig.controller.draft)
        XCTAssertEqual(draft.range, range)
        XCTAssertEqual(draft.paperRect, slot)
        XCTAssertEqual(draft.pageId, rig.layout.pageId)
        XCTAssertEqual(rig.controller.mirror.selectionRect, slot)
        XCTAssertEqual(rig.effects, [], "no sheet, no write")
        rig.controller.penDown()
        XCTAssertNil(rig.controller.draft)
        XCTAssertNil(rig.controller.photo)

        let finger = Rig(allowFinger: true)
        finger.controller.showForPhoto(.createHere, eventId: Rig.a.layoutId)
        guard EventFeatures.current.createHere else {
            XCTAssertNil(finger.controller.photo, "the cut 2 of §8.5: no photo of the button")
            XCTAssertNil(finger.controller.createHere)
            return
        }
        XCTAssertEqual(finger.controller.photo, .createHere)
        XCTAssertNil(finger.controller.createHere, "drawn once it has its place on the screen")
        XCTAssertEqual(finger.controller.mirror.selectionRect, slot)
        let geometry = EventOverlayGeometry(zoom: 0.3, paperOrigin: CGPoint(x: 5, y: 40), originalRect: CGRect(x: 9, y: 9, width: 9, height: 9))
        finger.controller.handle(.overlay(geometry))
        let button = try XCTUnwrap(finger.controller.createHere)
        XCTAssertEqual(button.range, range)
        XCTAssertEqual(button.pageId, finger.layout.pageId)
        XCTAssertTrue(slot.contains(button.paper))
        XCTAssertEqual(button.screen, geometry.screenPoint(paper: button.paper))
        XCTAssertNil(button.strokeIds)
        finger.clock.advance(EventDragController.createHereLifetime + 1)
        XCTAssertNotNil(finger.controller.createHere, "no 5 s for the photo")
        finger.controller.pressCreateHere()
        XCTAssertNil(finger.controller.photo)
        finger.clock.advance(EventDragController.strokeWait)
        XCTAssertEqual(finger.effects.suffix(2), [.trace("EHx"), .openCreate(range, pageId: finger.layout.pageId)])
        XCTAssertNil(finger.controller.createHere)
    }

    /// `month-menu`: the menu of the event's chip on the month (no selection: the chip is the canvas's anchor), which the
    /// canvas's overlays keep (they carry the anchor's box, so the lead's decision 3 does not close it) and a tap closes.
    func testThePhotoOfTheMonthsMenu() throws {
        let rig = Rig()
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [F.layoutEvent(Rig.a)],
                                                              inkBottoms: [:], now: F.at(1, 540)))
        rig.controller.showForPhoto(.monthMenu, eventId: Rig.a.layoutId)
        XCTAssertNil(rig.controller.photo, "the week builds no month-menu")
        rig.controller.layout = month
        let chip = try XCTUnwrap(month.timedChips.first { $0.eventId == Rig.a.layoutId && !$0.isMore })
        XCTAssertEqual(rig.controller.photo, .monthMenu)
        XCTAssertEqual(rig.controller.menu, EventDragController.Menu(eventId: Rig.a.layoutId, anchor: chip.frame, items: [.open, .duplicate, .delete],
                                                                     context: .month, recurring: false))
        XCTAssertNil(rig.controller.selection)
        XCTAssertEqual(rig.controller.mirror.selectionRect, chip.frame)
        rig.controller.handle(.overlay(EventOverlayGeometry(zoom: 0.7, paperOrigin: CGPoint(x: 0, y: -20), originalRect: chip.frame)))
        XCTAssertNotNil(rig.controller.menu, "the canvas's overlay of the anchor keeps it")
        XCTAssertTrue(rig.controller.tap(on: nil), "a tap clears it, as any menu shown")
        XCTAssertNil(rig.controller.menu)
        XCTAssertNil(rig.controller.photo)
        XCTAssertNil(rig.controller.mirror.selectionRect)
    }
}

private extension Rig {
    /// `liftAndMove` without throwing (the screen-cancel test's last step).
    func liftAndMoveAgain(_ facts: EventFacts) {
        _ = try? liftAndMove(facts)
    }
}
