import EventKit
import Layout
import XCTest
@testable import TegakiCalendar

// 1.7 (the owner's request of 2026-12-25): the calendar of an event that is already there can be changed in the edit
// sheet. The rules, the question, the way of writing (over a writer that throws where it is told), the demo book and the
// log lines. The unit tests' host has no calendar access (0m-18), so what EventKit itself does was measured outside the
// repository with calendars of the simulator; what a unit test can hold is the order of the steps, what is undone, and
// that nothing of the old way changed (the frozen classes).
// The mutations of docs/R1_7_CONTRACT.md §5.7 it must notice: CM-1 (the calendar and the fields in one save: the series is
// torn in two), CM-2 (no reset after a refused second step), CM-3 (an invitation's calendar can be picked), CM-4 (one
// occurrence offered for the calendar alone), CM-5 (another account with other fields goes through), CM-6 (every edit moves
// the calendar), CM-7 (the calendar alone is written with the fields), CM-8 (the new calendar is never written),
// CM-9 (a new repeat from a later occurrence leaves both parts in the old calendar).

@MainActor
final class EventCalendarMoveTests: XCTestCase {
    private let tokyo: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        return calendar
    }()

    private func at(_ day: Int, _ hour: Int, _ minute: Int = 0, _ second: Int = 0) -> Date {
        tokyo.date(from: DateComponents(year: 2027, month: 1, day: day, hour: hour, minute: minute, second: second))!
    }

    private func draft(title: String = "Meeting", notes: String = "first line", start: Date? = nil) -> EventDraft {
        EventDraft(title: title, allDay: false, start: start ?? at(18, 10), end: at(18, 11), calendarId: "a",
                   location: "Room A", notes: notes)
    }

    /// The form as the edit sheet makes it.
    private func editForm(_ draft: EventDraft) -> EventEditorForm {
        var form = EventEditorForm(draft: draft, calendar: tokyo)
        form.openedForEdit(calendarId: draft.calendarId)
        return form
    }

    private func saved(_ form: EventEditorForm, _ calendarId: String, line: UInt = #line) throws -> EventDraft {
        try XCTUnwrap(try? form.draft(calendarId: calendarId).get(), line: line)
    }

    private func option(_ id: String, source: String = "S", writable: Bool = true, subscribed: Bool = false,
                        birthday: Bool = false) -> CalendarOption {
        CalendarOption(id: id, title: id.uppercased(), colorHex: "#000000", sourceTitle: source, isWritable: writable,
                       isSubscribed: subscribed, isBirthday: birthday)
    }

    // MARK: - What the save does to the calendar

    /// A new event's form, and every form made as before, never moves the calendar: it is where the event is created.
    func testAFormThatWasNotOpenedForEditNeverMoves() throws {
        let form = EventEditorForm(draft: draft(), calendar: tokyo)
        XCTAssertEqual(try saved(form, "a").calendarMove, .keep)
        XCTAssertEqual(try saved(form, "b").calendarMove, .keep)
        XCTAssertEqual(draft().calendarMove, .keep, "every draft of before")
        XCTAssertEqual(EventDraft(range: EventRange(start: at(18, 10), end: at(18, 11), allDay: false), calendarId: "a").calendarMove, .keep)
    }

    /// The same calendar: the old way, whatever else changed (CM-6).
    func testTheSameCalendarIsKept() throws {
        var form = editForm(draft())
        XCTAssertEqual(try saved(form, "a").calendarMove, .keep)
        form.title = "Another title"
        XCTAssertEqual(try saved(form, "a").calendarMove, .keep)
    }

    /// Another calendar and nothing else: `.only`. What the form itself tidies (the end of the notes, white space round the
    /// title and the place, the seconds of the start) is no change of the person's: writing it back tore a series in two.
    func testTheCalendarAloneIsTold() throws {
        XCTAssertEqual(try saved(editForm(draft()), "b").calendarMove, .only)
        XCTAssertEqual(try saved(editForm(draft(title: " Meeting ", notes: "first line\n\n")), "b").calendarMove, .only)
        XCTAssertEqual(try saved(editForm(draft(start: at(18, 10, 0, 30))), "b").calendarMove, .only)
        let kept = try saved(editForm(draft()), "b")
        XCTAssertEqual(kept.calendarId, "b")
        XCTAssertEqual(kept.repeatEdit, .keep)

        var back = editForm(draft())
        back.title = "x"
        back.title = "Meeting"
        XCTAssertEqual(try saved(back, "b").calendarMove, .only, "typed and typed back")
    }

    /// Another calendar and any one field: `.withOthers`.
    func testAnyOtherFieldIsTold() throws {
        let changes: [(String, (inout EventEditorForm) -> Void)] = [
            ("title", { $0.title = "New" }),
            ("location", { $0.location = "Room B" }),
            ("notes", { $0.notes = "second line" }),
            ("start", { $0.setStartTime(minute: 9 * 60) }),
            ("end", { $0.setEndTime(minute: 12 * 60) }),
            ("all-day", { $0.setAllDay(true) }),
            ("repeat", { $0.setRepeat(RepeatChoice(frequency: .weekly, end: .never)) }),
        ]
        for (name, change) in changes {
            var form = editForm(draft())
            change(&form)
            XCTAssertEqual(try saved(form, "b").calendarMove, .withOthers, name)
            XCTAssertEqual(form.calendarMove(to: "b"), .withOthers, name)
            XCTAssertEqual(form.calendarMove(to: "a"), .keep, name)
        }
    }

    // MARK: - The list

    /// Every calendar that takes events, in the settings' order, the event's own among them.
    func testTheChoicesOfAnOpenEvent() {
        let all = [option("a"), option("feed", writable: false, subscribed: true), option("b"),
                   option("days", writable: false, birthday: true), option("c", source: "T")]
        for lock in [RepeatLock.open, .detached] {
            XCTAssertEqual(EventCalendarRule.choices(current: option("a"), all: all, lock: lock).map(\.id), ["a", "b", "c"],
                           "\(lock): an occurrence changed on its own moves with its series")
        }
        XCTAssertEqual(EventCalendarRule.choices(current: option("x"), all: all, lock: .open).map(\.id), ["x", "a", "b", "c"],
                       "the event's own calendar is always there")
        XCTAssertEqual(EventCalendarRule.choices(current: option("a"), all: [option("a")], lock: .open).map(\.id), ["a"])
        XCTAssertEqual(EventCalendarRule.choices(current: option("a"), all: [], lock: .open).map(\.id), ["a"])
    }

    /// Where EventKit refuses, or guests would be lost, the row only shows the calendar (CM-3).
    func testALockedEventHasItsOwnCalendarOnly() {
        for lock in [RepeatLock.readOnly, .invitation, .attendees] {
            XCTAssertTrue(EventCalendarRule.isLocked(lock), "\(lock)")
            XCTAssertEqual(EventCalendarRule.choices(current: option("a"), all: [option("a"), option("b")], lock: lock).map(\.id), ["a"], "\(lock)")
        }
        XCTAssertFalse(EventCalendarRule.isLocked(.open))
        XCTAssertFalse(EventCalendarRule.isLocked(.detached))
    }

    /// The headings are the accounts, only when there are two or more; the order stays.
    func testTheListIsGroupedByAccount() {
        let one = CalendarGroup.groups([option("a"), option("b")])
        XCTAssertEqual(one.map(\.title), [nil])
        XCTAssertEqual(one.map { $0.calendars.map(\.id) }, [["a", "b"]])
        let two = CalendarGroup.groups([option("a"), option("b", source: "T"), option("c")])
        XCTAssertEqual(two.map(\.title), ["S", "T"])
        XCTAssertEqual(two.map { $0.calendars.map(\.id) }, [["a", "c"], ["b"]])
        XCTAssertEqual(CalendarGroup.groups([]), [])
        XCTAssertEqual(CalendarGroup.groups([option("a"), option("b", source: "")]).map(\.title), ["S", nil], "no empty heading")
    }

    // MARK: - The question

    /// The calendar alone: one sentence, one way on (CM-4); with other fields the two ways, which are about those fields; with
    /// the repeat its own question, the calendar's sentence before it.
    func testTheQuestionOfASeries() {
        let kinds: [(EventCalendarMove, RecurrenceScopeKind, RecurrenceScopeKind, Bool)] = [
            (.keep, .save, .save, true), (.keep, .rule, .rule, false), (.keep, .ruleOff, .ruleOff, false),
            (.only, .save, .calendar, false), (.withOthers, .save, .calendarAndMore, true),
            (.withOthers, .rule, .calendarAndRule, false), (.withOthers, .ruleOff, .calendarAndRuleOff, false),
        ]
        for (move, asked, shown, both) in kinds {
            XCTAssertEqual(asked.with(move), shown, "\(move) \(asked)")
            XCTAssertEqual(shown.offersThisEvent, both, "\(shown)")
        }
        XCTAssertEqual(RecurrenceScopeKind.delete.with(.keep), .delete)

        let calendar = L.text("recurrence.message.calendar")
        XCTAssertEqual(RecurrenceScopeKind.calendar.message, calendar)
        XCTAssertEqual(RecurrenceScopeKind.calendarAndMore.message, L.text("recurrence.message.calendarAndMore"))
        XCTAssertEqual(RecurrenceScopeKind.calendarAndRule.message, calendar + "\n" + L.text("recurrence.message.rule"))
        XCTAssertEqual(RecurrenceScopeKind.calendarAndRuleOff.message, calendar + "\n" + L.text("recurrence.message.ruleOff"))
        XCTAssertEqual(RecurrenceScopeKind.save.message, L.text("recurrence.message.save"))
        XCTAssertEqual(RecurrenceScopeKind.delete.message, L.text("recurrence.message.delete"))
        XCTAssertEqual(RecurrenceScopeKind.rule.message, L.text("recurrence.message.rule"))
        XCTAssertEqual(RecurrenceScopeKind.ruleOff.message, L.text("recurrence.message.ruleOff"))
        XCTAssertEqual(RecurrenceScopeKind.calendar.goOn, L.text("recurrence.allEvents"))
        for kind in [RecurrenceScopeKind.save, .delete, .rule, .ruleOff, .calendarAndMore, .calendarAndRule, .calendarAndRuleOff] {
            XCTAssertEqual(kind.goOn, L.text("recurrence.futureEvents"), "\(kind)")
        }
    }

    // MARK: - What is refused before anything is written

    func testTheRefusals() {
        func refusal(accepts: Bool = true, lock: RepeatLock = .open, recurring: Bool = false, same: Bool = true,
                     move: EventCalendarMove = .only) -> EventCalendarRule.Refusal? {
            EventCalendarRule.refusal(targetAccepts: accepts, lock: lock, recurring: recurring, sameAccount: same, move: move)
        }
        XCTAssertNil(refusal())
        XCTAssertNil(refusal(recurring: true, move: .withOthers))
        XCTAssertNil(refusal(lock: .detached, recurring: true))
        XCTAssertNil(refusal(same: false, move: .withOthers), "one event: one save")
        XCTAssertNil(refusal(recurring: true, same: false, move: .only), "the calendar alone: one save")
        XCTAssertEqual(refusal(recurring: true, same: false, move: .withOthers), .account)
        XCTAssertEqual(refusal(accepts: false), .target)
        for lock in [RepeatLock.readOnly, .invitation, .attendees] {
            XCTAssertEqual(refusal(lock: lock), .lock, "\(lock)")
        }
        XCTAssertEqual(EventCalendarRule.Refusal.account.error, .calendarAlone)
        XCTAssertEqual(EventCalendarRule.Refusal.target.error, .readOnlyCalendar)
        XCTAssertEqual(EventCalendarRule.Refusal.lock.error, .readOnlyCalendar)
        XCTAssertEqual(EventWriteError.calendarAlone.errorDescription, L.text("event.error.calendarAlone"))
    }

    // MARK: - The steps of the write

    /// Records the calls and throws at the n-th save.
    private final class FakeWriter: RepeatSplitWriting {
        var calls: [String] = []
        var calendars: [String?] = []
        var throwsAt: Int?
        let failure = NSError(domain: EKErrorDomain, code: 6)

        func save(_ event: EKEvent, span: EKSpan, commit: Bool) throws {
            calls.append("save \(span == .futureEvents ? "future" : "this") commit=\(commit)")
            calendars.append(event.calendar?.title)
            if throwsAt == calendars.count { throw failure }
        }

        func commit() throws { calls.append("commit") }
        func reset() { calls.append("reset") }
    }

    private func stored(_ store: EKEventStore = EKEventStore()) -> (EKEvent, EKCalendar) {
        let from = EKCalendar(for: .event, eventStore: store)
        from.title = "A"
        let target = EKCalendar(for: .event, eventStore: store)
        target.title = "B"
        let event = EKEvent(eventStore: store)
        event.calendar = from
        event.title = "Meeting"
        return (event, target)
    }

    /// A series: the calendar goes alone and first, for all; the other fields come after it, before anything is committed
    /// (CM-1: both in one save left the earlier occurrences in the old calendar and the later ones in the new one).
    func testASeriesMovesWholeBeforeTheOtherFieldsAreWritten() throws {
        let (event, target) = stored()
        let writer = FakeWriter()
        try EventKitService.runMove(event, to: target, series: true, others: {
            writer.calls.append("others in \(event.calendar?.title ?? "none")")
        }, writer: writer)
        XCTAssertEqual(writer.calls, ["save future commit=false", "others in B"])
        XCTAssertEqual(writer.calendars, ["B"])

        let (alone, there) = stored()
        let one = FakeWriter()
        try EventKitService.runMove(alone, to: there, series: true, others: nil, writer: one)
        XCTAssertEqual(one.calls, ["save future commit=true"], "the calendar alone: one save, no field written")
        XCTAssertEqual(alone.title, "Meeting")
    }

    /// One event: the calendar and the fields in one save, never two.
    func testOneEventIsSavedOnce() throws {
        let (event, target) = stored()
        let writer = FakeWriter()
        try EventKitService.runMove(event, to: target, series: false, others: nil, writer: writer)
        XCTAssertEqual(writer.calls, ["save this commit=true"])
        XCTAssertEqual(writer.calendars, ["B"])

        let (second, there) = stored()
        let none = FakeWriter()
        var wrote = 0
        try EventKitService.runMove(second, to: there, series: false, others: {
            wrote += 1
            XCTAssertEqual(second.calendar?.title, "B", "the one save writes the calendar too")
        }, writer: none)
        XCTAssertEqual(wrote, 1)
        XCTAssertEqual(none.calls, [], "the save is the others' own")
    }

    /// A refused step of a series drops the calendar that was already placed (CM-2: left in the store, the next save of any
    /// other event committed it) and nothing goes on after it.
    func testARefusedSeriesIsReset() {
        let (event, target) = stored()
        let first = FakeWriter()
        first.throwsAt = 1
        XCTAssertThrowsError(try EventKitService.runMove(event, to: target, series: true, others: { XCTFail("not after a refusal") },
                                                         writer: first)) { error in
            XCTAssertEqual((error as NSError).code, 6)
        }
        XCTAssertEqual(first.calls, ["save future commit=false", "reset"])

        let (second, there) = stored()
        let later = FakeWriter()
        XCTAssertThrowsError(try EventKitService.runMove(second, to: there, series: true, others: {
            throw EventWriteError.repeatChanged
        }, writer: later)) { error in
            XCTAssertEqual(error as? EventWriteError, .repeatChanged, "the error as it came")
        }
        XCTAssertEqual(later.calls, ["save future commit=false", "reset"])
    }

    /// A new repeat from a later occurrence (plan S) with a new calendar: the series' calendar goes alone and first here too,
    /// then the two parts, then one commit; both parts are of the new calendar (CM-9: the split reads the item anew, which
    /// dropped a calendar placed before it, and its new part is a copy of the occurrence: both stayed in the old one).
    func testASplitSeriesIsPlacedWithinItsOwnWrite() throws {
        let store = EKEventStore()
        let (series, target) = stored(store)
        let later = EKEvent(eventStore: store)
        later.calendar = series.calendar
        let writer = FakeWriter()
        try EventKitService.placeSplit(master: series, newEvent: later, in: target, writer: writer)
        XCTAssertEqual(writer.calls, ["save future commit=false"], "the series' calendar alone, not committed")
        XCTAssertEqual(later.calendar?.title, "B", "the new part")
        try EventKitService.runSplit(master: series, oldRules: [], newEvent: later, writer: writer)
        XCTAssertEqual(writer.calls, ["save future commit=false", "save future commit=false", "save this commit=false", "commit"])
        XCTAssertEqual(writer.calendars, ["B", "B", "B"])

        let (refused, there) = stored(store)
        let none = FakeWriter()
        none.throwsAt = 1
        XCTAssertThrowsError(try EventKitService.placeSplit(master: refused, newEvent: EKEvent(eventStore: store), in: there, writer: none)) { error in
            XCTAssertEqual((error as? SplitFailure)?.step, .save1)
        }
        XCTAssertEqual(none.calls, ["save future commit=false", "reset"], "a refused first step leaves nothing behind")
    }

    /// The split places the calendar after it has read the item anew and after its stops, only for a draft that moves; a
    /// move that will split is not placed before.
    func testASplitPlacesTheCalendarItself() throws {
        let split = try Self.block(after: "private func splitWrite(k: EKEvent, master: EKEvent?, draft: EventDraft, span: EventSpan, was: RepeatShown) throws {",
                                   in: try Self.flatCode("Calendar/EventKitService.swift"))
        let place = try XCTUnwrap(split.range(of: "if let target { try Self.placeSplit(master: item, newEvent: newEvent, in: target,"), split)
        for before in [".refresh()", "EventRepeat.splitProblem(", "Self.splitEvent(",
                       "draft.calendarMove == .withOthers", "throw EventWriteError.calendarNotFound"] {
            XCTAssertLessThan(try XCTUnwrap(split.range(of: before), before).upperBound, place.lowerBound, before)
        }
        XCTAssertLessThan(place.upperBound, try XCTUnwrap(split.range(of: "Self.runSplit(")).lowerBound)

        let body = try Self.block(after: "func updateMoving(eventId: String, with draft: EventDraft, span: EventSpan) throws {",
                                  in: try Self.flatCode("Calendar/EventCalendarMove.swift"))
        XCTAssertEqual(Self.count("if splits { try fields?() } else { try Self.runMove(", in: body), 1, body)
    }

    /// A refused change of one event is taken back from the event itself; the store is not reset for it.
    func testARefusedEventIsRolledBack() {
        for others in [nil, { () throws -> Void in throw EventWriteError.invalidRange }] {
            let (event, target) = stored()
            let writer = FakeWriter()
            writer.throwsAt = 1
            XCTAssertThrowsError(try EventKitService.runMove(event, to: target, series: false, others: others, writer: writer))
            XCTAssertFalse(writer.calls.contains("reset"), "\(writer.calls)")
            XCTAssertNotEqual(event.calendar?.title, "B", "the calendar is not left changed")
        }
    }

    /// Without access, or without the event, nothing is asked of the store and the words are today's.
    func testNothingIsWrittenWithoutTheEvent() {
        let service = EventKitService()
        var draft = draft()
        draft.calendarMove = .only
        let first: EventWriteError = service.accessState.canRead ? .eventNotFound : .noAccess
        XCTAssertThrowsError(try service.updateMoving(eventId: "gone@1", with: draft, span: .futureEvents)) { error in
            XCTAssertEqual(error as? EventWriteError, first)
        }
    }

    // MARK: - The log

    /// The lines hold words and numbers only: no name, no id, no date.
    func testTheLogLines() {
        XCTAssertEqual(EventCalendarLog.movedLine(series: true, move: .only, sameAccount: true),
                       "event calendar move span=all other=0 src=same")
        XCTAssertEqual(EventCalendarLog.movedLine(series: true, move: .withOthers, sameAccount: true),
                       "event calendar move span=all other=1 src=same")
        XCTAssertEqual(EventCalendarLog.movedLine(series: false, move: .only, sameAccount: false),
                       "event calendar move span=one other=0 src=other")
        XCTAssertEqual(EventCalendarLog.failedLine("lock", reset: false), "event calendar fail code=lock reset=0")
        XCTAssertEqual(EventCalendarLog.failedLine("1013", reset: true), "event calendar fail code=1013 reset=1")
        for word in ["My calendar", "2027-01-18", "id@1790000000", "", "１２"] {
            XCTAssertEqual(EventCalendarLog.failedLine(word, reset: false), "event calendar fail code=other reset=0", word)
        }
        XCTAssertEqual(EventCalendarLog.code(NSError(domain: EKErrorDomain, code: 6)), "6")
        XCTAssertEqual(EventCalendarLog.code(NSError(domain: "EKCADErrorDomain", code: 1013)), "1013")
        XCTAssertEqual(EventCalendarLog.code(NSError(domain: "NSCocoaErrorDomain", code: 4)), "other")
        XCTAssertEqual(EventCalendarLog.code(EventWriteError.failed("x")), "fields")
        XCTAssertFalse(EventCalendarLog.writes, "never under XCTest")
    }

    // MARK: - The demo book (the UI tests and the photos)

    private var october: YearMonth { YearMonth(year: 2026, month: 10) }

    func testTheDemoBookWritesTheEditSheetsSave() throws {
        var book = DemoEventBook(month: october)
        let id = ScreenshotMode.editDemoEventId
        let before = try XCTUnwrap(book.events.first { $0.id == id })
        XCTAssertEqual(before.calendarId, "demo-family")

        var only = EventDraft(title: "not written", allDay: before.allDay, start: before.start, end: before.end, calendarId: "demo-work")
        only.calendarMove = .only
        try book.update(eventId: id, with: only)
        let moved = try XCTUnwrap(book.events.first { $0.id == id })
        XCTAssertEqual(moved.calendarId, "demo-work")
        XCTAssertEqual(moved.colorHex, "#4285f4", "the new calendar's colour")
        XCTAssertEqual(moved.title, before.title, "the calendar alone writes nothing else")
        XCTAssertEqual(book.events.count, DemoEventBook(month: october).events.count, "one event, no copy")

        var fields = only
        fields.title = "Trip"
        fields.calendarId = "demo-events"
        fields.calendarMove = .keep
        try book.update(eventId: id, with: fields)
        XCTAssertEqual(book.events.first { $0.id == id }?.title, "Trip")
        XCTAssertEqual(book.events.first { $0.id == id }?.calendarId, "demo-work", "kept: the draft's calendar is not read")

        fields.calendarMove = .withOthers
        fields.start = before.start.addingTimeInterval(86_400)
        try book.update(eventId: id, with: fields)
        let later = try XCTUnwrap(book.events.first { DemoEventBook.itemId(of: $0.id) == id })
        XCTAssertEqual(later.calendarId, "demo-events")
        XCTAssertNotEqual(later.id, id, "the id follows the start, as EventKit's")
        XCTAssertThrowsError(try book.update(eventId: "nowhere", with: fields)) { error in
            XCTAssertEqual(error as? EventWriteError, .eventNotFound)
        }
    }

    /// The model in screenshot mode: with the book the sheet's save is written there, without it nothing is; no write of
    /// the service is entered, and the calendar for new events is not the moved event's.
    func testTheModelWritesTheBook() throws {
        let suite = "EventCalendarMoveTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { UserDefaults.standard.removePersistentDomain(forName: suite) }
        let id = ScreenshotMode.editDemoEventId
        let writes = EventKitService.writeEntriesForTesting
        for book in [DemoEventBook(month: october), nil] {
            let model = EventStoreModel(defaults: defaults, screenshot: true, demoBook: book)
            model.load(kind: .month, focus: DayKey(year: 2026, month: 10, day: 7), weekStart: .monday)
            let event = try XCTUnwrap(model.layoutEvent(id: id))
            var draft = EventDraft(title: event.title, allDay: event.allDay, start: event.start, end: event.end, calendarId: "demo-work")
            draft.calendarMove = .only
            try model.update(eventId: id, with: draft, span: .futureEvents)
            XCTAssertEqual(model.layoutEvent(id: id)?.calendarId, book == nil ? "demo-family" : "demo-work")
            XCTAssertEqual(model.defaultCalendarId, EventStoreModel.demoDefaultCalendarId)
        }
        XCTAssertEqual(EventKitService.writeEntriesForTesting, writes)
    }

    /// `--screenshot-calendar <state>`: what the edit sheet's event is, for the photos and the UI tests.
    func testTheScreenshotStates() {
        typealias Shot = ScreenshotMode.CalendarShot
        XCTAssertNil(Shot.parse(["--screenshot-calendar", "repeating"]), "screenshot mode only")
        XCTAssertNil(Shot.parse(["--screenshot-mode"]))
        XCTAssertNil(Shot.parse(["--screenshot-mode", "--screenshot-calendar"]))
        XCTAssertNil(Shot.parse(["--screenshot-mode", "--screenshot-calendar", "x"]))
        let words = ["repeating": Shot.repeating, "read-only": .readOnly, "invited": .invited, "accounts": .accounts]
        XCTAssertEqual(words.count, Shot.allCases.count)
        for (word, shot) in words {
            XCTAssertEqual(Shot.parse(["--screenshot-mode", "--screenshot-calendar", word]), shot)
        }
        let id = ScreenshotMode.editDemoEventId
        XCTAssertEqual(Shot.repeating.repeatNow(eventId: id), RepeatNow(shown: .simple(RepeatChoice(frequency: .weekly, end: .never)), lock: .open))
        XCTAssertEqual(Shot.invited.repeatNow(eventId: id), RepeatNow(shown: .none, lock: .invitation))
        XCTAssertNil(Shot.readOnly.repeatNow(eventId: id))
        XCTAssertNil(Shot.repeating.repeatNow(eventId: "demo-1"))
        for shot in Shot.allCases {
            XCTAssertEqual(shot.isRecurring(eventId: id), shot == .repeating, "\(shot)")
            XCTAssertEqual(shot.isEditable(eventId: id), shot != .readOnly, "\(shot)")
            XCTAssertFalse(shot.isRecurring(eventId: "demo-1"))
            XCTAssertTrue(shot.isEditable(eventId: "demo-1"))
            let sources = Set(shot.options(ScreenshotMode.calendarOptions).map(\.sourceTitle))
            XCTAssertEqual(sources.count, shot == .accounts ? 2 : 1, "\(shot)")
            XCTAssertEqual(shot.options(ScreenshotMode.calendarOptions).map(\.id), ScreenshotMode.calendarOptions.map(\.id))
        }
    }

    // MARK: - The wiring (read in code only, as EventRepeatWiringTests)

    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private static func flatCode(_ path: String) throws -> String {
        let url = repository.appendingPathComponent("Sources/TegakiCalendar/" + path)
        return String(WeekMemoSpanTests.codeOnly(try String(contentsOf: url, encoding: .utf8)))
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    private static func block(after head: String, in text: String) throws -> String {
        let start = try XCTUnwrap(text.range(of: head), "\(head) is in the code")
        var depth = 1
        var end = start.upperBound
        while end < text.endIndex, depth > 0 {
            if text[end] == "{" { depth += 1 } else if text[end] == "}" { depth -= 1 }
            end = text.index(after: end)
        }
        return String(text[start.upperBound..<end])
    }

    private static func count(_ needle: String, in text: String) -> Int {
        text.components(separatedBy: needle).count - 1
    }

    /// Every check comes before the first write; a reset forgets what was read and lets the model read again.
    func testTheChecksComeBeforeTheWrite() throws {
        let code = try Self.flatCode("Calendar/EventCalendarMove.swift")
        let body = try Self.block(after: "func updateMoving(eventId: String, with draft: EventDraft, span: EventSpan) throws {", in: code)
        let run = try XCTUnwrap(body.range(of: "Self.runMove("), body)
        for check in ["accessState.canRead", "event(withLayoutId: eventId)", "draft.end > draft.start", "calendar(withId: draft.calendarId)",
                      "EventCalendarRule.refusal(", "Self.acceptsNewEvents(target)", "Self.repeatNow(of:", ".sourceIdentifier"] {
            XCTAssertLessThan(try XCTUnwrap(body.range(of: check), check).upperBound, run.lowerBound, check)
        }
        XCTAssertEqual(Self.count("Self.runMove(", in: body), 1)
        XCTAssertEqual(Self.count("forgetFetched() onStoreReset?()", in: body), 1, body)
        XCTAssertEqual(Self.count("update(eventId: eventId, with: draft, span: span)", in: body), 2, "the fields go the old way: \(body)")
        XCTAssertEqual(Self.count(".save(", in: body), 0, "runMove alone writes")
        XCTAssertEqual(Self.count("store.remove", in: code) + Self.count("EKEvent(eventStore:", in: code) + Self.count("copyFields", in: code), 0,
                       "nothing is copied and nothing is removed")
    }

    /// The model takes the new way only for a draft that moves; the sheet arms the form for an edit alone; the row's list
    /// comes from the rule; the move does not touch the calendar for new events.
    func testTheNewWayIsTakenOnlyForAMove() throws {
        let model = try Self.flatCode("Calendar/EventStoreModel.swift")
        let update = try Self.block(after: "func update(eventId: String, with draft: EventDraft, span: EventSpan) throws {", in: model)
        XCTAssertEqual(Self.count("if draft.calendarMove == .keep { try service.update(eventId: eventId, with: draft, span: span) } "
                                  + "else { try service.updateMoving(eventId: eventId, with: draft, span: span) } reload()", in: update), 1, update)

        let sheet = try Self.flatCode("Views/EventEditorSheet.swift")
        XCTAssertEqual(Self.count("openedForEdit(", in: sheet), 1)
        XCTAssertEqual(Self.count("if case .edit = mode { form.openedForEdit(calendarId: draft.calendarId) }", in: sheet), 1, "an edit alone")
        XCTAssertEqual(Self.count("scopeAsked = newValue.with(pendingDraft?.calendarMove ?? .keep)", in: sheet), 1)

        let root = try Self.flatCode("Views/CalendarRootScreen.swift")
        let openEdit = try Self.block(after: "private func openEdit(eventId: String) {", in: root)
        XCTAssertEqual(Self.count("calendars: EventCalendarRule.choices(current: option, all: model.calendarOptions, lock: draft.repeatNow.lock)",
                                  in: openEdit), 1, openEdit)
        XCTAssertEqual(Self.count("setDefaultCalendarId(", in: root), 1, "a new event's calendar alone is remembered")
    }
}
