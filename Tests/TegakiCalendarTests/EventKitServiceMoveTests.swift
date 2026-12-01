import EventKit
import Layout
import XCTest
@testable import TegakiCalendar

/// 1.5 (docs/R1_5_CONTRACT.md §2.1, §3.10, §4.3 E-3, E-6, §5.5): the parts of the finger's writes that can be seen without
/// a calendar. An `EKEvent` can be made and filled without calendar access; **nothing is ever saved or removed here** (no
/// `EKEventStore.save` or `remove` is called, E-6), so the store's own answers (reading anew, `refresh()`, the save, the id
/// the next reading gives) run only on a device (§12.1).
/// - `setTimes` writes the start and the end and nothing else (ME1: never `apply`, which trims the title, drops an empty
///   location and the notes' trailing spaces, and rewrites all-day).
/// - `copyFields` copies the event without its people or its recurrence, the alarms as alarms of their own.
/// - `layoutId`, `facts(of:)`, `parseLayoutId` and the id after a move.
/// - Without read access every finger's write throws before it reads the store (the test host has none).
@MainActor
final class EventKitServiceMoveTests: XCTestCase {
    private let calendar = DayKey.deviceCalendar

    private func at(_ d: Int, _ h: Int, _ m: Int = 0) -> Date {
        DayKey(year: 2026, month: 10, day: d).startOfDay(in: calendar).addingTimeInterval(TimeInterval(h * 3600 + m * 60))
    }

    /// An unsaved event with every field the finger must not touch filled in.
    private func richEvent(store: EKEventStore) -> (EKEvent, EKCalendar) {
        let ekCalendar = EKCalendar(for: .event, eventStore: store)
        ekCalendar.title = "テスト"
        let event = EKEvent(eventStore: store)
        event.calendar = ekCalendar
        event.title = "  打合せ "
        event.location = "   "
        event.notes = "持ち物  \n\n"
        event.url = URL(string: "https://example.com/meeting")
        event.isAllDay = false
        event.timeZone = TimeZone(identifier: "America/New_York")
        event.startDate = at(7, 10)
        event.endDate = at(7, 11, 30)
        event.alarms = [EKAlarm(relativeOffset: -600)]
        return (event, ekCalendar)
    }

    // MARK: - setTimes (E-3)

    func testSetTimesWritesTheStartAndTheEndOnly() throws {
        let store = EKEventStore()
        let (event, ekCalendar) = richEvent(store: store)
        EventKitService.setTimes(event, start: at(8, 14, 15), end: at(8, 15, 45))
        XCTAssertEqual(event.startDate, at(8, 14, 15))
        XCTAssertEqual(event.endDate, at(8, 15, 45))
        XCTAssertEqual(event.title, "  打合せ ", "the title is not trimmed (no apply)")
        XCTAssertEqual(event.location, "   ", "an empty location stays as it was")
        XCTAssertEqual(event.notes, "持ち物  \n\n", "the notes keep their trailing spaces")
        XCTAssertEqual(event.url, URL(string: "https://example.com/meeting"))
        XCTAssertFalse(event.isAllDay)
        XCTAssertTrue(event.calendar === ekCalendar)
        XCTAssertEqual(event.timeZone, TimeZone(identifier: "America/New_York"), "the time zone stays")
        XCTAssertEqual(event.alarms?.count, 1, "the alarms stay")
        XCTAssertEqual(try XCTUnwrap(event.alarms?.first).relativeOffset, -600)
        XCTAssertFalse(event.hasRecurrenceRules)
    }

    // MARK: - copyFields (§3.10)

    func testCopyFieldsCopiesTheEventButNotItsRecurrenceOrPeople() throws {
        let store = EKEventStore()
        let (source, ekCalendar) = richEvent(store: store)
        source.addRecurrenceRule(EKRecurrenceRule(recurrenceWith: .daily, interval: 1, end: EKRecurrenceEnd(occurrenceCount: 3)))
        XCTAssertTrue(source.hasRecurrenceRules)
        let copy = EKEvent(eventStore: store)
        EventKitService.copyFields(from: source, to: copy)

        XCTAssertTrue(copy.calendar === ekCalendar, "the same calendar")
        XCTAssertEqual(copy.title, "  打合せ ")
        XCTAssertEqual(copy.location, "   ")
        XCTAssertEqual(copy.notes, "持ち物  \n\n")
        XCTAssertEqual(copy.url, source.url)
        XCTAssertFalse(copy.isAllDay)
        XCTAssertEqual(copy.startDate, at(7, 10))
        XCTAssertEqual(copy.endDate, at(7, 11, 30))
        XCTAssertEqual(copy.timeZone, TimeZone(identifier: "America/New_York"))
        let sourceAlarm = try XCTUnwrap(source.alarms?.first)
        let copyAlarm = try XCTUnwrap(copy.alarms?.first)
        XCTAssertEqual(copy.alarms?.count, 1)
        XCTAssertFalse(copyAlarm === sourceAlarm, "an alarm of its own (an EKAlarm belongs to one event)")
        XCTAssertEqual(copyAlarm.relativeOffset, sourceAlarm.relativeOffset, "the same 10 minutes before")
        XCTAssertFalse(copy.hasRecurrenceRules, "the copy of an occurrence does not recur")
        XCTAssertTrue(copy.attendees?.isEmpty ?? true, "no attendees")
        XCTAssertNil(copy.organizer, "no organiser")
        // The source is untouched.
        XCTAssertEqual(source.alarms?.count, 1)
        XCTAssertTrue(source.hasRecurrenceRules)
    }

    func testCopyFieldsOfAnAllDayEventWithoutAlarms() {
        let store = EKEventStore()
        let ekCalendar = EKCalendar(for: .event, eventStore: store)
        let source = EKEvent(eventStore: store)
        source.calendar = ekCalendar
        source.title = "家族旅行"
        source.isAllDay = true
        source.startDate = at(9, 0)
        source.endDate = at(12, 0).addingTimeInterval(-1)
        let copy = EKEvent(eventStore: store)
        EventKitService.copyFields(from: source, to: copy)
        XCTAssertTrue(copy.isAllDay)
        XCTAssertEqual(copy.startDate, source.startDate)
        XCTAssertEqual(copy.endDate, source.endDate)
        XCTAssertEqual(copy.title, "家族旅行")
        XCTAssertNil(copy.location)
        XCTAssertNil(copy.notes)
        XCTAssertNil(copy.url)
        XCTAssertTrue(copy.alarms?.isEmpty ?? true, "no alarms")
    }

    // MARK: - Ids

    /// `calendarItemIdentifier@<occurrence or start, whole seconds>`. An unsaved event's `occurrenceDate` is nil or its first
    /// start (EKEvent.h); the start here moves by less than a second, so the id is the same either way.
    func testLayoutIdIsTheItemAndTheOccurrence() {
        let store = EKEventStore()
        let (event, _) = richEvent(store: store)
        XCTAssertEqual(EventKitService.layoutId(for: event), "\(event.calendarItemIdentifier)@\(Int(at(7, 10).timeIntervalSince1970))")
        event.startDate = at(7, 10).addingTimeInterval(0.75)
        XCTAssertEqual(EventKitService.layoutId(for: event), "\(event.calendarItemIdentifier)@\(Int(at(7, 10).timeIntervalSince1970))",
                       "whole seconds")
    }

    /// The id a move returns (§3.10 7, `idAfterMove`, pure): an event that does not recur gets the id of its written start
    /// (the next reading's id); an occurrence keeps its occurrence's.
    func testTheIdAfterAMove() throws {
        let store = EKEventStore()
        let (event, _) = richEvent(store: store)
        let lifted = try XCTUnwrap(EventKitService.facts(of: event))
        XCTAssertNil(lifted.occurrence, "it does not recur")
        let id = EventMoveRules.idAfterMove(lifted, writtenStart: at(8, 14, 15))
        XCTAssertEqual(id, "\(event.calendarItemIdentifier)@\(Int(at(8, 14, 15).timeIntervalSince1970))")
        EventKitService.setTimes(event, start: at(8, 14, 15), end: at(8, 15, 45))
        // Unverified: whether an unsaved EKEvent's `occurrenceDate` follows a new start: EKEvent.h says it may stay at the first
        // start, which is why `idAfterMove` does not ask `layoutId(for:)` (§3.10 7). So the event's own id is compared only
        // when it follows; the id after a real save is checked on a device (§12.1 5).
        if event.occurrenceDate == nil || event.occurrenceDate == event.startDate {
            XCTAssertEqual(EventKitService.layoutId(for: event), id, "the next reading's id")
        }

        var occurrence = lifted
        occurrence.occurrence = at(7, 10)
        occurrence.recurring = true
        XCTAssertEqual(EventMoveRules.idAfterMove(occurrence, writtenStart: at(8, 14, 15)),
                       "\(event.calendarItemIdentifier)@\(Int(at(7, 10).timeIntervalSince1970))", "the occurrence's date stays")
    }

    func testParseLayoutId() throws {
        let parsed = try XCTUnwrap(EventKitService.parseLayoutId("ABC-123@1791360000"))
        XCTAssertEqual(parsed.calendarItemIdentifier, "ABC-123")
        XCTAssertEqual(parsed.occurrence, Date(timeIntervalSince1970: 1_791_360_000))
        XCTAssertEqual(EventKitService.parseLayoutId("a@b@1791360000")?.calendarItemIdentifier, "a@b", "the last @")
        XCTAssertEqual(EventKitService.parseLayoutId("x@-60")?.occurrence, Date(timeIntervalSince1970: -60))
        XCTAssertNil(EventKitService.parseLayoutId("demo-24"), "no @")
        XCTAssertNil(EventKitService.parseLayoutId("@1791360000"), "no item")
        XCTAssertNil(EventKitService.parseLayoutId("x@"), "no seconds")
        XCTAssertNil(EventKitService.parseLayoutId("x@1.5"), "not whole seconds")
        let roundTrip = try XCTUnwrap(EventKitService.parseLayoutId("item-7@\(Int(at(7, 10).timeIntervalSince1970))"))
        XCTAssertEqual(roundTrip.calendarItemIdentifier, "item-7")
        XCTAssertEqual(roundTrip.occurrence, at(7, 10))
    }

    // MARK: - facts(of:)

    func testFactsOfAnEvent() throws {
        let store = EKEventStore()
        let (event, ekCalendar) = richEvent(store: store)
        let facts = try XCTUnwrap(EventKitService.facts(of: event))
        XCTAssertEqual(facts.layoutId, EventKitService.layoutId(for: event))
        XCTAssertEqual(facts.calendarItemIdentifier, event.calendarItemIdentifier)
        XCTAssertNil(facts.occurrence)
        XCTAssertEqual(facts.start, at(7, 10))
        XCTAssertEqual(facts.end, at(7, 11, 30))
        XCTAssertFalse(facts.allDay)
        XCTAssertEqual(facts.writable, ekCalendar.allowsContentModifications)
        XCTAssertFalse(facts.organizerIsSomeoneElse, "no organiser")
        XCTAssertFalse(facts.hasAttendees, "no attendees")
        XCTAssertFalse(facts.recurring)
        XCTAssertEqual(facts.title, "  打合せ ", "as stored")
        XCTAssertEqual(facts.location, "   ")
        XCTAssertEqual(facts.notes, "持ち物  \n\n")
        XCTAssertEqual(facts.url, URL(string: "https://example.com/meeting"))
        XCTAssertEqual(facts.calendarId, ekCalendar.calendarIdentifier)

        event.addRecurrenceRule(EKRecurrenceRule(recurrenceWith: .weekly, interval: 1, end: nil))
        XCTAssertTrue(try XCTUnwrap(EventKitService.facts(of: event)).recurring, "hasRecurrenceRules")

        let bare = EKEvent(eventStore: store)
        XCTAssertNil(EventKitService.facts(of: bare), "no start")
    }

    // MARK: - Without read access (the test host)

    /// Every finger's write and reading answers before it reads the store when the calendar cannot be read; `move` and
    /// `duplicate` count their entry in a Debug build (`writeEntriesForTesting`, the count `EventStoreModelMoveTests` reads).
    ///
    /// E-6: this is the only test that enters a write door of the service. It cannot reach `store.save`: the skip below and
    /// the `.noAccess` guards of `move` and `duplicate` read the same stored `accessState`, which only `refreshAccessState()`
    /// and `requestAccess()` change, and neither is called in between; on a host that can read the calendar the test is
    /// skipped before either door is entered.
    func testWithoutAccessNothingIsRead() throws {
        let service = EventKitService()
        try XCTSkipIf(service.accessState.canRead, "this host can read the calendar; the test needs one that cannot (CI's simulators)")
        let store = EKEventStore()
        let (event, _) = richEvent(store: store)
        let expected = try XCTUnwrap(EventKitService.facts(of: event))
        let before = EventKitService.writeEntriesForTesting
        XCTAssertThrowsError(try service.move(eventId: expected.layoutId, expected: expected, start: at(7, 11), end: at(7, 12))) { error in
            XCTAssertEqual(error as? EventWriteError, .noAccess)
        }
        XCTAssertThrowsError(try service.duplicate(eventId: expected.layoutId)) { error in
            XCTAssertEqual(error as? EventWriteError, .noAccess)
        }
        XCTAssertNil(service.facts(eventId: expected.layoutId))
        XCTAssertNil(service.find(id: expected.layoutId, near: at(7, 10)))
        #if DEBUG
        XCTAssertEqual(EventKitService.writeEntriesForTesting, before + 2, "move and duplicate count their entry")
        #else
        XCTAssertEqual(EventKitService.writeEntriesForTesting, 0)
        _ = before
        #endif
    }
}
