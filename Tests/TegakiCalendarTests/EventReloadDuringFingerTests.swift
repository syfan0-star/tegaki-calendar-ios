import Layout
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.5.1 (docs/R1_5_1_CONTRACT.md §5.3, §5.4 the U rows): the asks bring more `.EKEventStoreChanged` (an ask of iOS, then what
// it fetched), and each one is the model's 1 s reload and a new layout for the finger's controller (`layout`'s `didSet`,
// `layoutChanged`, EventDragController.swift:1797-1820) while a finger may hold an event. The controller is wired as the
// screen wires it in 1.5.1 (`eventAppear`: its model is `EventWriteWatch` over the model), over 1.5's fakes (a model that
// counts the writes, a clock the test moves; EventDragControllerTests.swift) and a real week page.

/// The watch's own steps, counted: `expectLoad(.write)` before a write, the report after one that returned.
@MainActor
private final class WatchCounts {
    var expected = 0
    var reported = 0
}

@MainActor
private final class ReloadRig {
    let model = EventDragFakeModel()
    let clock = EventDragFakeClock()
    let counts = WatchCounts()
    var effects: [EventDragEffect] = []
    let controller: EventDragController
    let layout: WeekPageLayout

    init(_ events: [EventFacts]) {
        layout = EventDragFixture.week(events)
        let counts = counts
        let watch = EventWriteWatch(inner: model, kindOfCalendar: { _ in .unknown }, kindOfEvent: { _ in .unknown },
                                    expect: { counts.expected += 1 }, report: { _ in counts.reported += 1 })
        controller = EventDragController(model: watch, clock: clock, haptics: EventDragFakeHaptics(), announcer: EventDragFakeAnnouncer(),
                                         calendar: EventDragFixture.calendar, words: LayoutWords.of(.ja), features: .current)
        for facts in events {
            model.store[facts.layoutId] = facts
        }
        controller.layout = layout
        controller.allowFinger = false
        controller.onEffect = { [weak self] in self?.effects.append($0) }
    }

    var toasts: [EventDragNotice] {
        effects.compactMap { if case .toast(let notice, _) = $0 { return notice } else { return nil } }
    }

    /// Nothing was written, through the watch or around it.
    var wroteNothing: Bool {
        model.moves.isEmpty && model.duplicates.isEmpty && model.deletes.isEmpty && counts.expected == 0 && counts.reported == 0
    }

    /// The centre of `facts`' box and the canvas's hit there.
    func target(_ facts: EventFacts) throws -> (point: CGPoint, hit: EventHit) {
        let box = try XCTUnwrap(EventDragFixture.box(facts.layoutId, in: layout))
        let point = CGPoint(x: box.frame.midX, y: box.frame.midY)
        let hit = try XCTUnwrap(EventDragController.eventHit(target: layout.hit(at: point), layout: layout, point: point))
        return (point, hit)
    }

    /// A press on `facts`' box let go in place: it is selected, with its menu.
    func select(_ facts: EventFacts) throws {
        let t = try target(facts)
        controller.handle(.pressBegan(t.hit, paper: t.point, screen: t.point, zoom: 1))
        controller.handle(.ended(paper: t.point, screen: t.point, moved: false))
    }

    /// The model's reload after a change came: the week page of `events` laid out again (a new value).
    func reload(_ events: [EventFacts]) {
        for id in model.store.keys where !events.contains(where: { $0.layoutId == id }) {
            model.store.removeValue(forKey: id)
        }
        model.revision += 1
        controller.layout = EventDragFixture.week(events)
    }
}

@MainActor
final class EventReloadDuringFingerTests: XCTestCase {
    private typealias F = EventDragFixture

    /// Wed 7th 10:00–11:00 (`a`) and Fri 9th 14:00–15:00 (`b`), as EventDragControllerTests' rig.
    private static let a = F.facts("a", start: F.at(7, 600), end: F.at(7, 660), title: "A")
    private static let b = F.facts("b", start: F.at(9, 840), end: F.at(9, 900), title: "B")

    /// A reload that brings the same events (an ask whose fetch changed nothing here, or a change of another week) lays the
    /// same page out again: a selection keeps its box and its menu, a lifted event keeps floating where the finger holds it
    /// and the paper stays held; nothing is written, no effect is sent. The lift then lets go as it would have: one write,
    /// through the watch (its `expectLoad(.write)` and its report once).
    func testTheSameLayoutAgainChangesNothing() throws {
        let selected = ReloadRig([Self.a, Self.b])
        try selected.select(Self.a)
        let selection = try XCTUnwrap(selected.controller.selection)
        XCTAssertEqual(selection.eventId, Self.a.layoutId)
        let menu = try XCTUnwrap(selected.controller.menu)
        let mirror = selected.controller.mirror
        let effects = selected.effects
        selected.reload([Self.a, Self.b])
        XCTAssertEqual(selected.controller.selection, selection, "the selection and its box")
        XCTAssertEqual(selected.controller.menu, menu, "its menu")
        XCTAssertEqual(selected.controller.mirror, mirror, "what the canvas and the toolbar are told")
        XCTAssertEqual(selected.effects, effects, "no effect")
        XCTAssertTrue(selected.wroteNothing)

        let lifted = ReloadRig([Self.a, Self.b])
        let t = try lifted.target(Self.a)
        lifted.controller.handle(.pressBegan(t.hit, paper: t.point, screen: t.point, zoom: 1))
        let half = CGPoint(x: t.point.x, y: t.point.y + F.hour / 2)
        let to = CGPoint(x: t.point.x, y: t.point.y + F.hour)
        lifted.controller.handle(.moved(paper: half, screen: half))
        lifted.controller.handle(.moved(paper: to, screen: to))
        let floating = try XCTUnwrap(lifted.controller.floating)
        XCTAssertTrue(lifted.controller.holdForEvent, "a floating event holds the paper")
        let liftEffects = lifted.effects
        lifted.reload([Self.a, Self.b])
        XCTAssertEqual(lifted.controller.floating, floating, "the box floats on, where it was")
        XCTAssertTrue(lifted.controller.holdForEvent, "the paper stays held")
        XCTAssertNil(lifted.controller.selection)
        XCTAssertEqual(lifted.effects, liftEffects, "no effect")
        XCTAssertTrue(lifted.wroteNothing, "nothing before the finger lifts")

        lifted.controller.handle(.ended(paper: to, screen: to, moved: true))
        XCTAssertEqual(lifted.model.moves.count, 1, "one write at the let-go")
        XCTAssertEqual(lifted.model.moves.first?.expected, Self.a, "with the facts read at the lift")
        XCTAssertEqual(lifted.model.moves.first?.start, F.at(7, 660))
        XCTAssertEqual(lifted.model.moves.first?.end, F.at(7, 720))
        XCTAssertEqual(lifted.counts.expected, 1, "the watch tagged the next reload a write")
        XCTAssertEqual(lifted.counts.reported, 1, "and reported the write that returned")
        XCTAssertEqual(lifted.toasts, [.moved])
    }

    /// Another device deleted the selected event: the reload's layout has no box of its id, so the selection and its menu
    /// go (`layoutChanged`'s `deselect`), nothing is written, no toast shows, and its 10 s timer does nothing later. A reload
    /// that takes away another event keeps the selection where it is.
    func testASelectedEventGoneFromTheLayoutIsDeselectedWithoutAWrite() throws {
        let gone = ReloadRig([Self.a, Self.b])
        try gone.select(Self.a)
        XCTAssertNotNil(gone.controller.selection)
        XCTAssertEqual(gone.controller.menu?.eventId, Self.a.layoutId)
        gone.reload([Self.b])
        XCTAssertNil(gone.controller.selection, "the selection of a gone event goes")
        XCTAssertNil(gone.controller.selectionRect)
        XCTAssertNil(gone.controller.menu, "and its menu")
        XCTAssertFalse(gone.controller.holdForEvent)
        XCTAssertTrue(gone.wroteNothing)
        XCTAssertTrue(gone.toasts.isEmpty)
        gone.clock.advance(EventDragController.selectionTimeout)
        XCTAssertNil(gone.controller.selection)
        XCTAssertNil(gone.controller.menu)
        XCTAssertTrue(gone.wroteNothing)
        XCTAssertTrue(gone.toasts.isEmpty)

        let other = ReloadRig([Self.a, Self.b])
        try other.select(Self.b)
        let selection = try XCTUnwrap(other.controller.selection)
        let menu = other.controller.menu
        other.reload([Self.b])
        XCTAssertEqual(other.controller.selection, selection, "another event gone: the selection stays")
        XCTAssertEqual(other.controller.menu, menu)
        XCTAssertTrue(other.wroteNothing)
    }
}
