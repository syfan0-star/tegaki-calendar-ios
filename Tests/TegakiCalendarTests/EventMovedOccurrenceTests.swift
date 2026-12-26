import EventKit
import Layout
import XCTest
@testable import TegakiCalendar

// 1.7: the finger's move of one occurrence of a repeating event. EventKit makes it an item of its own then (measured, iOS 27.2 and
// 27.3): its layout id has another `calendarItemIdentifier` and the same occurrence. The id a move returned was the old one,
// so no reading found it, and 「取り消す」 answered 「ほかの所で予定が変わっていたため、変更しませんでした」.
// The mutations it must notice: MO-1 (`move` answers the old item's id), MO-2 (the undo frame's facts keep the old item),
// MO-3 (an edit of the same series leaves the slot).
// And the calendar of the series, changed from such an occurrence (`EventKitService.seriesItem`): MO-4 (it is saved on the
// occurrence's own item: EventKit gives its length, or its being all-day, to all the others).

/// The store as EventKit keeps it: a moved occurrence is found under its own item's id alone.
@MainActor
private final class DetachingModel: EventDragModel {
    var revision = 0
    var store: [String: EventFacts] = [:]
    private(set) var moves: [(id: String, start: Date, end: Date)] = []

    func facts(eventId: String) -> EventFacts? { store[eventId] }
    func find(id: String, near: Date) -> EventFacts? { store[id] }
    func duplicate(eventId: String) throws -> (id: String, written: EventFacts) { throw EventWriteError.eventNotFound }
    func delete(eventId: String, span: EventSpan) throws { store.removeValue(forKey: eventId) }

    func move(eventId: String, expected: EventFacts, start: Date, end: Date) throws -> String {
        moves.append((eventId, start, end))
        guard var facts = store[eventId] else { throw EventWriteError.eventNotFound }
        guard EventMoveRules.mayWrite(current: facts, expected: expected) else { throw EventMoveError.changedElsewhere }
        store.removeValue(forKey: eventId)
        if !facts.calendarItemIdentifier.hasPrefix("own-") { facts.calendarItemIdentifier = "own-" + facts.calendarItemIdentifier }
        facts.layoutId = EventDragFixture.id(facts.calendarItemIdentifier, facts.occurrence ?? start)
        (facts.start, facts.end) = (start, end)
        store[facts.layoutId] = facts
        return facts.layoutId
    }
}

@MainActor
final class EventMovedOccurrenceTests: XCTestCase {
    private let lifted = EventDragFixture.facts("weekly", start: EventDragFixture.at(8, 540), end: EventDragFixture.at(8, 600), recurring: true)

    /// The facts kept for the undo are the new item's (MO-2); an id that is not a layout id changes nothing.
    func testTheWrittenFactsAreTheNewItems() {
        let start = EventDragFixture.at(8, 555), end = EventDragFixture.at(8, 615)
        let written = lifted.moving(id: EventDragFixture.id("own", lifted.start), start: start, end: end)
        XCTAssertEqual(written.calendarItemIdentifier, "own")
        XCTAssertEqual(written.occurrence, lifted.occurrence)
        XCTAssertEqual(lifted.moving(id: "own", start: start, end: end).calendarItemIdentifier, "weekly")

        var read = written
        for kind in [EventMoveRules.UndoKind.move, .resize] {
            XCTAssertTrue(EventMoveRules.mayRestore(current: read, written: written, kind: kind), "read again as it was written")
        }
        read.calendarItemIdentifier = "weekly"
        XCTAssertFalse(EventMoveRules.mayRestore(current: read, written: written, kind: .move), "another occurrence of the series")
    }

    /// The id a move answers is what the next reading gives (MO-1): the saved object's for an occurrence, whose item is a new
    /// one; the lifted item's at the written start for any other event, whose object may still say the old start.
    func testTheIdAfterAMoveIsTheSavedItems() {
        let saved = EKEvent(eventStore: EKEventStore())
        saved.startDate = lifted.start
        saved.endDate = lifted.end
        let start = EventDragFixture.at(9, 540)
        XCTAssertEqual(EventKitService.idAfterSave(of: saved, before: lifted, start: start), EventKitService.layoutId(for: saved))
        XCTAssertNotEqual(EventKitService.idAfterSave(of: saved, before: lifted, start: start), EventMoveRules.idAfterMove(lifted, writtenStart: start))

        let single = EventDragFixture.facts("single", start: lifted.start, end: lifted.end)
        XCTAssertEqual(EventKitService.idAfterSave(of: saved, before: single, start: start), EventDragFixture.id("single", start))
    }

    /// 「取り消す」 and ↶ write the times back, after one move and after a second one; the frame names the event it wrote.
    func testTheMoveOfOneOccurrenceIsUndone() throws {
        for (arrow, twice) in [(false, false), (true, false), (false, true), (true, true)] {
            let model = DetachingModel(), clock = EventDragFakeClock()
            var toasts: [(notice: EventDragNotice, undo: UUID?)] = []
            let controller = EventDragController(model: model, clock: clock, haptics: EventDragFakeHaptics(), announcer: EventDragFakeAnnouncer(),
                                                 calendar: EventDragFixture.calendar, words: LayoutWords.of(.ja))
            controller.onEffect = { if case .toast(let notice, let undo) = $0 { toasts.append((notice, undo)) } }
            model.store[lifted.layoutId] = lifted

            var before = lifted
            for _ in 0..<(twice ? 2 : 1) {
                let id = try XCTUnwrap(model.store.keys.first)
                before = try XCTUnwrap(model.store[id])
                XCTAssertTrue(controller.perform(.later, eventId: id))
                controller.answerRecurring(thisEvent: true)
            }
            let frame = try XCTUnwrap(controller.undoFrame), id = try XCTUnwrap(model.store.keys.first)
            XCTAssertEqual(frame.writtenId, id)
            XCTAssertNotEqual(model.store[id]?.start, before.start)

            if arrow { XCTAssertTrue(controller.undo()) } else { controller.undoFromToast(try XCTUnwrap(toasts.last?.undo)) }
            XCTAssertEqual(toasts.last?.notice, .undone, "arrow \(arrow), twice \(twice)")
            XCTAssertEqual(model.moves.count, twice ? 3 : 2)
            XCTAssertEqual(model.store[id]?.start, before.start)
            XCTAssertEqual(model.store[id]?.end, before.end)
            XCTAssertNil(controller.undoFrame)
        }
    }

    /// Another occurrence of the same series saved or deleted in the sheet drops the slot, as in 1.6.1 (MO-3): 「以降すべて」 may
    /// have changed the moved one too. An event of another series keeps it.
    func testAnEditOfTheSameSeriesDropsTheSlot() throws {
        for (edited, dropped) in [("weekly", true), ("own-weekly", true), ("other", false)] {
            let model = DetachingModel()
            let controller = EventDragController(model: model, clock: EventDragFakeClock(), haptics: EventDragFakeHaptics(),
                                                 announcer: EventDragFakeAnnouncer(), calendar: EventDragFixture.calendar, words: LayoutWords.of(.ja))
            model.store[lifted.layoutId] = lifted
            XCTAssertTrue(controller.perform(.later, eventId: lifted.layoutId))
            controller.answerRecurring(thisEvent: true)
            XCTAssertEqual(try XCTUnwrap(controller.undoFrame).written.calendarItemIdentifier, "own-weekly")
            controller.eventEdited(eventId: EventDragFixture.id(edited, EventDragFixture.at(15, 540)))
            XCTAssertEqual(controller.undoFrame == nil, dropped, edited)
        }
    }

    /// `move` answers `idAfterSave`, after the save, and keeps the object under it.
    func testMoveAnswersTheSavedItem() throws {
        let code = try Self.flatCode("EventKitService.swift")
        let head = "func move(eventId: String, expected: EventFacts, start: Date, end: Date) throws -> String {"
        let body = try XCTUnwrap(code.components(separatedBy: head).last?.components(separatedBy: " func ").first)
        let save = try XCTUnwrap(body.range(of: "try store.save(event, span: .thisEvent, commit: true)"), body)
        let answer = "let id = Self.idAfterSave(of: event, before: current, start: start) fetched[eventId] = nil fetched[id] = event return id }"
        XCTAssertLessThan(save.upperBound, try XCTUnwrap(body.range(of: answer), body).lowerBound)
        XCTAssertFalse(body.contains("idAfterMove"), body)
    }

    /// `updateMoving` saves the calendar on the item that has the series' rule, also when the opened occurrence is an item of its own (MO-4).
    func testTheCalendarGoesOnTheSeriesItem() throws {
        let code = try Self.flatCode("EventCalendarMove.swift")
        XCTAssertTrue(code.contains("guard let item = recurring ? seriesItem(of: opened) : opened else {"))
        let item = try XCTUnwrap(code.components(separatedBy: "func seriesItem(of opened: EKEvent) -> EKEvent? {").last?.components(separatedBy: " func placeSplit").first)
        XCTAssertTrue(item.contains("guard opened.isDetached else { return item(opened.calendarItemIdentifier) }"), item)
        XCTAssertTrue(item.contains("store.calendarItems(withExternalIdentifier: Self.seriesName(of: opened))"), item)
        XCTAssertTrue(item.contains("$0.hasRecurrenceRules"), item)
        XCTAssertTrue(try Self.text("EventCalendarMove.swift").contains(#".components(separatedBy: "/RID=")[0]"#), "it is named after its series")
    }

    private static func text(_ file: String) throws -> String {
        let root = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent("Sources/TegakiCalendar/Calendar/" + file), encoding: .utf8)
    }

    /// The code without its comments and the text of its strings, on one line.
    private static func flatCode(_ file: String) throws -> String {
        String(WeekMemoSpanTests.codeOnly(try text(file))).split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }
}
