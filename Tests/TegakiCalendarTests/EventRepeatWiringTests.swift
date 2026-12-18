import XCTest
@testable import TegakiCalendar

// 1.6 (docs/R1_6_CONTRACT.md §2.1, §3.1, §3.5, §3.6, §3.11, §3.14, §5.4 row S 3; 0m-6, 0m-56): the wiring of the repeat, read
// from the sources in code only (comments and strings blanked, `WeekMemoSpanTests.codeOnly`, every run of white space one
// space), as EventSheetCheckTests and EventFetchWiringTests do. The unit tests' host has no calendar access (0m-18), so no
// behaviour test reaches `EventKitService.update` with an event: its order of the check before writing, the way of writing
// and the save, the failure branches of plan S and the hook to the model are read here.
// Variants (§5.7): RQ15 (the rules written inside `apply`), RQ16 (no rollback), RQ19 (`.ruleOff` not red), RQ20 (the
// service writes the `open` line), RQ30 (no `onStoreReset?()`), RQ32 (the split after `apply`), RQ37 (`isFirst: true`),
// RQ38 (`m?.occurrenceDate`), RQ47 (no reading again after a failed refresh), RQ48, RQ49, RQ52 (the new event's place).

@MainActor
final class EventRepeatWiringTests: XCTestCase {
    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private static let service = "Sources/TegakiCalendar/Calendar/EventKitService.swift"
    private static let model = "Sources/TegakiCalendar/Calendar/EventStoreModel.swift"
    private static let root = "Sources/TegakiCalendar/Views/CalendarRootScreen.swift"
    private static let dialog = "Sources/TegakiCalendar/Views/RecurrenceScopeDialog.swift"
    private static let sheet = "Sources/TegakiCalendar/Views/EventEditorSheet.swift"

    private static let createHead = "func create(_ draft: EventDraft) throws -> String {"
    private static let updateHead = "func update(eventId: String, with draft: EventDraft, span: EventSpan) throws {"
    private static let splitWriteHead =
        "private func splitWrite(k: EKEvent, master: EKEvent?, draft: EventDraft, span: EventSpan, was: RepeatShown) throws {"
    private static let splitEventHead =
        "static func splitEvent(from occurrence: EKEvent, draft: EventDraft, rule: EKRecurrenceRule?, store: EKEventStore) throws -> EKEvent {"
    private static let duplicateHead = "func duplicate(eventId: String) throws -> (id: String, written: EventFacts) {"
    private static let applyHead = "static func apply(_ draft: EventDraft, to event: EKEvent, calendar: EKCalendar?) throws {"

    /// The body of `EventKitService.apply` in 1.5.1 (r151-v-28130cf), in code only: 1.6 does not change it (§5.3, 0m-6). The
    /// rules are written by `applyRepeat` after it, never inside it (RQ15).
    private static let applyBody151 = "if let calendar = calendar { event.calendar = calendar } else if event.calendar == nil { "
        + "throw EventWriteError.calendarNotFound } event.title = draft.title.trimmingCharacters(in: .whitespacesAndNewlines) "
        + "let location = draft.location.trimmingCharacters(in: .whitespacesAndNewlines) "
        + "event.location = location.isEmpty ? nil : location "
        + "let notes = EventEditorForm.trimmingTrailingWhitespace(draft.notes) event.notes = notes.isEmpty ? nil : notes "
        + "event.isAllDay = draft.allDay if draft.allDay { let first = DayKey(draft.start).startOfDay() "
        + "let lastMidnight = max(draft.end, first.addingTimeInterval(1)) event.startDate = first "
        + "event.endDate = lastMidnight.addingTimeInterval(-1) } else { event.startDate = draft.start "
        + "event.endDate = draft.end } }"

    // MARK: - Opening (§3.1 1, §3.11)

    /// `openEdit` puts the model's `repeatNow` into the draft, once; it is the only caller. `EventRepeatLog.opened` is written
    /// by the model's `repeatNow` alone, never by the service (whose `repeatNow` is also the check before writing; RQ20).
    func testOpeningReadsTheRepeatOnceAndTheModelAloneLogsIt() throws {
        let root = try Self.flatCode(Self.root)
        let openEdit = try Self.block(after: "private func openEdit(eventId: String) {", in: root)
        XCTAssertEqual(Self.count("model.repeatNow(eventId:", in: openEdit), 1, openEdit)
        XCTAssertEqual(Self.count("model.repeatNow(eventId:", in: root), 1, "openEdit is the only caller")
        XCTAssertEqual(Self.count("draft: draft,", in: openEdit), 1, "the request carries the draft with its repeat")

        let model = try Self.flatCode(Self.model)
        XCTAssertEqual(Self.count("EventRepeatLog.opened(", in: model), 1)
        let repeatNow = try Self.block(after: "func repeatNow(eventId: String) -> RepeatNow {", in: model)
        XCTAssertEqual(Self.count("EventRepeatLog.opened(", in: repeatNow), 1, repeatNow)
        XCTAssertEqual(Self.count("service.repeatNow(eventId: eventId)", in: repeatNow), 1, repeatNow)

        let service = try Self.flatCode(Self.service)
        XCTAssertEqual(Self.count("EventRepeatLog.opened(", in: service), 0, "the service writes no open line (RQ20)")
    }

    /// `handleSubmit` and `openCreate` are 1.5.1's (F-10): no word "repeat" in their code.
    func testHandleSubmitAndOpenCreateSayNothingOfTheRepeat() throws {
        let root = try Self.flatCode(Self.root)
        let handleSubmit = try Self.block(
            after: "private func handleSubmit(_ request: EventEditorRequest, _ result: EventEditorResult) async throws {", in: root)
        let openCreate = try Self.block(
            after: "private func openCreate(range: EventRange?, snapshot: UIImage?, inkIds: [String], ownerPageId: String? = nil, spanSessionId: String? = nil) {",
            in: root)
        XCTAssertEqual(Self.count("repeat", in: handleSubmit.lowercased()), 0, handleSubmit)
        XCTAssertEqual(Self.count("repeat", in: openCreate.lowercased()), 0, openCreate)
    }

    // MARK: - The question (§3.6, RQ19)

    /// The 「以降すべて」 of `.ruleOff` is red like a deletion's; the sheet's save asks with the kind `EventRepeat.ask` gives.
    func testRuleOffIsDestructiveAndTheSheetAsksByTheKind() throws {
        let dialog = try Self.flatCode(Self.dialog)
        let role = try XCTUnwrap(dialog.range(of: "role: "), dialog)
        let question = try XCTUnwrap(dialog.range(of: "? .destructive", range: role.upperBound..<dialog.endIndex), dialog)
        let expression = String(dialog[role.upperBound..<question.lowerBound])
        XCTAssertTrue(expression.contains(".ruleOff"), expression)
        XCTAssertTrue(expression.contains(".delete"), expression)
        XCTAssertFalse(expression.contains(".rule "), "only ruleOff among the saves: \(expression)")
        XCTAssertEqual(Self.count("? .destructive", in: dialog), 1)

        let sheet = try Self.flatCode(Self.sheet)
        XCTAssertEqual(Self.count(".recurrenceScopeDialog(isPresented: $showSaveScope, kind: saveScopeKind)", in: sheet), 1)
        XCTAssertEqual(Self.count(".recurrenceScopeDialog(isPresented: $showDeleteScope, kind: .delete)", in: sheet), 1)
        let save = try Self.block(after: "private func save() {", in: sheet)
        XCTAssertEqual(Self.count("EventRepeat.ask(recurring: isRecurringEdit, edit: validated.repeatEdit)", in: save), 1, save)
        XCTAssertEqual(Self.count("RecurrenceScopeKind(ask:", in: save), 1, save)
    }

    // MARK: - create and update (§3.5, RQ15, RQ16)

    /// `apply` is 1.5.1's; `create` and `update` write the rules once each with `applyRepeat`, after `apply`.
    func testApplyIsUnchangedAndApplyRepeatFollowsIt() throws {
        let service = try Self.flatCode(Self.service)
        XCTAssertEqual(try Self.block(after: Self.applyHead, in: service), Self.applyBody151, "apply is 1.5.1's (RQ15)")
        for head in [Self.createHead, Self.updateHead] {
            let body = try Self.block(after: head, in: service)
            XCTAssertEqual(Self.count("Self.applyRepeat(draft.repeatEdit, to: event)", in: body), 1, body)
            XCTAssertEqual(Self.count("Self.apply(draft, to: event,", in: body), 1, body)
            XCTAssertLessThan(try Self.offset(of: "Self.apply(draft, to: event,", in: body),
                              try Self.offset(of: "Self.applyRepeat(", in: body), "\(head): applyRepeat after apply")
        }
    }

    /// `update`: the check before writing, then the way of writing, then `apply`; the save's failure rolls the event back.
    func testUpdateChecksChoosesTheWayAndRollsBack() throws {
        let update = try Self.block(after: Self.updateHead, in: try Self.flatCode(Self.service))
        let problem = try Self.offset(of: "EventRepeat.writeProblem(", in: update)
        let path = try Self.offset(of: "EventRepeat.writePath(", in: update)
        let apply = try Self.offset(of: "apply(draft, to: event", in: update)
        let applyRepeat = try Self.offset(of: "applyRepeat(", in: update)
        XCTAssertLessThan(problem, path, "writeProblem before writePath")
        XCTAssertLessThan(path, apply, "writePath before apply")
        XCTAssertLessThan(problem, applyRepeat, "writeProblem before applyRepeat")
        XCTAssertEqual(Self.count("EventRepeat.writeProblem(", in: update), 1)
        XCTAssertEqual(Self.count("EventRepeat.writePath(", in: update), 1)

        let save = "do { try store.save(event, span: span.ekSpan, commit: true) } catch {"
        let failure = try Self.block(after: save, in: update)
        XCTAssertTrue(failure.hasPrefix("event.rollback()"), "the failure rolls back first (RQ16): \(failure)")
        XCTAssertEqual(Self.count("rollback()", in: update), 1)
    }

    /// The split branch is taken before `apply` touches the fetched event and returns; `splitWrite` never applies the draft
    /// to it (only to the new event, in `splitEvent`; RQ32).
    func testTheSplitIsChosenBeforeApplyAndNeverAppliesToTheFetchedEvent() throws {
        let service = try Self.flatCode(Self.service)
        let update = try Self.block(after: Self.updateHead, in: service)
        XCTAssertEqual(Self.count("splitWrite(", in: update), 1)
        XCTAssertLessThan(try Self.offset(of: "splitWrite(", in: update), try Self.offset(of: "apply(draft, to: event", in: update))
        let branch = try Self.block(after: "if path == .split {", in: update)
        XCTAssertTrue(branch.contains("splitWrite("), branch)
        XCTAssertTrue(branch.hasSuffix("return }"), "the split branch returns: \(branch)")

        let splitWrite = try Self.block(after: Self.splitWriteHead, in: service)
        XCTAssertEqual(Self.count("apply(draft, to: event", in: splitWrite), 0, splitWrite)
        XCTAssertEqual(Self.count("apply(draft, to: k", in: splitWrite), 0, splitWrite)
        XCTAssertEqual(Self.count("applyRepeat(", in: splitWrite), 0, splitWrite)
    }

    /// `copyFields` (F-7) is called twice: by `duplicate` and by `splitEvent`. `splitEvent` copies the occurrence's
    /// availability once (§3.14 2 2, 0m-53, P0-37): read here, since an unsaved event of the tests' sourceless calendar reads
    /// `.notSupported` whatever is set, so `EventRepeatSplitTests` cannot tell a copy from none (the D1 review).
    /// `store.reset()` is called once, by the store's writer of plan S.
    func testCopyFieldsAndResetAreCalledWhereTheContractSays() throws {
        let service = try Self.flatCode(Self.service)
        XCTAssertEqual(Self.count("Self.copyFields(from:", in: service), 2)
        XCTAssertEqual(Self.count("Self.copyFields(from:", in: try Self.block(after: Self.duplicateHead, in: service)), 1)
        let splitEvent = try Self.block(after: Self.splitEventHead, in: service)
        XCTAssertEqual(Self.count("Self.copyFields(from:", in: splitEvent), 1)
        XCTAssertEqual(Self.count("newEvent.availability = occurrence.availability", in: splitEvent), 1, splitEvent)
        XCTAssertEqual(Self.count(".availability = ", in: splitEvent), 1, "one write of the availability: \(splitEvent)")

        XCTAssertEqual(Self.count("store.reset()", in: service), 1)
        let writer = try Self.block(after: "final class StoreSplitWriter: RepeatSplitWriting {", in: service)
        XCTAssertEqual(try Self.block(after: "func reset() {", in: writer), "store.reset() }")
    }

    /// A failure in plan S's writes forgets the fetched events, then asks the model to reload, once each and in this order
    /// (RQ30); the model's `init` hooks `onStoreReset` up once.
    func testAFailedSplitForgetsAndReloads() throws {
        let splitWrite = try Self.block(after: Self.splitWriteHead, in: try Self.flatCode(Self.service))
        XCTAssertEqual(Self.count("fetched = [:]", in: splitWrite), 1, splitWrite)
        XCTAssertEqual(Self.count("onStoreReset?()", in: splitWrite), 1, splitWrite)
        XCTAssertLessThan(try Self.offset(of: "fetched = [:]", in: splitWrite), try Self.offset(of: "onStoreReset?()", in: splitWrite))
        XCTAssertLessThan(try Self.offset(of: "runSplit(", in: splitWrite), try Self.offset(of: "fetched = [:]", in: splitWrite),
                          "in the failure branch of the writes")

        let model = try Self.flatCode(Self.model)
        XCTAssertEqual(Self.count("service.onStoreReset = ", in: model), 1)
        let initBody = try Self.block(
            after: "init(service: EventKitService? = nil, defaults: UserDefaults = .standard, screenshot: Bool = ScreenshotMode.isActive, demoBook: DemoEventBook? = nil) {",
            in: model)
        XCTAssertEqual(Self.count("service.onStoreReset = { [weak self] in self?.reload() }", in: initBody), 1, initBody)
        XCTAssertTrue(initBody.hasSuffix("service.onStoreReset = { [weak self] in self?.reload() } }"),
                      "the last line of init, after the store's notification: \(initBody)")
        XCTAssertEqual(Self.count("readAgainBeforeWrite(", in: initBody), 0)
    }

    // MARK: - The first occurrence and the way of writing (0m-56, RQ37, RQ38)

    /// `update` reads the item once by the occurrence's `calendarItemIdentifier`, decides the first occurrence from its
    /// start (never its `occurrenceDate`), and hands that result and the event's repeat to `writePath`.
    func testTheFirstOccurrenceIsReadAndHandedOn() throws {
        let service = try Self.flatCode(Self.service)
        let update = try Self.block(after: Self.updateHead, in: service)
        XCTAssertEqual(Self.count("store.calendarItem(withIdentifier: event.calendarItemIdentifier)", in: update), 1, update)
        XCTAssertEqual(Self.count("store.calendarItem(withIdentifier: event.calendarItemIdentifier)", in: service), 1)
        let isFirstCall = "EventRepeat.isFirst(occurrence: event.occurrenceDate, masterStart: m?.startDate, "
            + "masterHasRules: m?.hasRecurrenceRules ?? false)"
        XCTAssertEqual(Self.count(isFirstCall, in: update), 1, update)
        XCTAssertEqual(Self.count("m?.occurrenceDate", in: update), 0, "masterStart is the item's start (RQ38)")

        // The variable that holds isFirst's answer is what writePath gets.
        let assignment = try XCTUnwrap(update.range(of: " = " + isFirstCall), update)
        let before = update[update.startIndex..<assignment.lowerBound]
        let name = try XCTUnwrap(before.split(separator: " ").last.map(String.init), String(before))
        XCTAssertTrue(before.hasSuffix("let " + name), "let \(name) = EventRepeat.isFirst(…)")
        let pathCall = try Self.call("EventRepeat.writePath(", in: update)
        XCTAssertTrue(pathCall.contains("isFirst: \(name))"), pathCall)
        XCTAssertTrue(pathCall.contains("recurringNow: event.hasRecurrenceRules || event.isDetached,"), pathCall)
        XCTAssertEqual(Self.count("isFirst: true", in: update), 0, "RQ37")
        XCTAssertEqual(Self.count("isFirst: false", in: update), 0)
    }

    // MARK: - Plan S's stops and log lines (§3.14 2-1, §3.11)

    func testTheStopsComeBeforeTheWritesAndTheLogLinesSayWhichWay() throws {
        let service = try Self.flatCode(Self.service)
        let splitWrite = try Self.block(after: Self.splitWriteHead, in: service)
        XCTAssertEqual(Self.count("EventRepeat.splitProblem(", in: splitWrite), 1, splitWrite)
        XCTAssertLessThan(try Self.offset(of: "EventRepeat.splitProblem(", in: splitWrite), try Self.offset(of: "runSplit(", in: splitWrite))
        XCTAssertEqual(Self.count("EventRepeat.splitBlocked(", in: splitWrite), 1)
        XCTAssertEqual(Self.count("EventRepeat.splitMonthEnd(", in: splitWrite), 1)
        XCTAssertEqual(Self.count(".repeatMonthEndBlocked", in: splitWrite), 1)

        XCTAssertEqual(Self.count("EventRepeatLog.saved(", in: splitWrite), 1)
        XCTAssertEqual(Self.count("split: true)", in: try Self.call("EventRepeatLog.saved(", in: splitWrite)), 1)
        XCTAssertEqual(Self.count("split: true", in: splitWrite), 1)
        let update = try Self.block(after: Self.updateHead, in: service)
        XCTAssertEqual(Self.count("EventRepeatLog.saved(", in: update), 1)
        XCTAssertEqual(Self.count("split: false)", in: try Self.call("EventRepeatLog.saved(", in: update)), 1)
        XCTAssertEqual(Self.count("split: true", in: update), 0)
    }

    /// When the item no longer refreshes, `splitWrite` reads it again by the occurrence's identifier (it is not gone yet:
    /// `splitProblem` decides that from what it reads; RQ47).
    func testAFailedRefreshReadsTheItemAgain() throws {
        let service = try Self.flatCode(Self.service)
        let splitWrite = try Self.block(after: Self.splitWriteHead, in: service)
        let again = "store.calendarItem(withIdentifier: k.calendarItemIdentifier)"
        XCTAssertEqual(Self.count(again, in: splitWrite), 1, splitWrite)
        XCTAssertEqual(Self.count(again, in: service), 1)
        let refresh = try Self.offset(of: ".refresh()", in: splitWrite)
        XCTAssertLessThan(refresh, try Self.offset(of: again, in: splitWrite), "read again after the refresh")
        let branch = try Self.block(after: ".refresh() {", in: splitWrite)
        XCTAssertTrue(branch.contains(again), branch)
        for word in ["throw", "gone", "noteSplitFailure", "return", "= nil"] {
            XCTAssertFalse(branch.contains(word), "the branch of a failed refresh: no \(word): \(branch)")
        }
        XCTAssertLessThan(refresh, try Self.offset(of: "EventRepeat.splitProblem(", in: splitWrite))
    }

    /// The new event's structured place is made anew in `splitEvent`, never the other event's object (RQ48) nor a copy (RQ52).
    func testTheNewEventsPlaceIsMadeAnew() throws {
        let service = try Self.flatCode(Self.service)
        let handedOver = try NSRegularExpression(pattern: #"structuredLocation = [A-Za-z_][A-Za-z0-9_]*[?!]?\.structuredLocation"#)
        XCTAssertEqual(handedOver.numberOfMatches(in: service, range: NSRange(service.startIndex..., in: service)), 0)

        let splitEvent = try Self.block(after: Self.splitEventHead, in: service)
        XCTAssertEqual(Self.count("EKStructuredLocation(title:", in: splitEvent), 1, splitEvent)
        // Its title is `placeTitle` of the occurrence's text (RQ49: the place's own title made `apply` replace the place
        // with a place of text only, P0-39 P3), and no copy of a place is put in (RQ52: a copy removed the place of both
        // parts, P0-39 P7).
        XCTAssertEqual(Self.count("EKStructuredLocation(title: Self.placeTitle(text: occurrence.location, title: place.title))",
                                  in: splitEvent), 1, "the new place's title is the occurrence's text (RQ49): \(splitEvent)")
        XCTAssertEqual(Self.count(".copy()", in: splitEvent), 0, "no copy of a place (RQ52): \(splitEvent)")
        let assigned = try NSRegularExpression(pattern: #"structuredLocation = ([A-Za-z_][A-Za-z0-9_]*) "#)
        let matches = assigned.matches(in: splitEvent, range: NSRange(splitEvent.startIndex..., in: splitEvent))
        XCTAssertFalse(matches.isEmpty, splitEvent)
        for match in matches {
            let name = try XCTUnwrap(Range(match.range(at: 1), in: splitEvent).map { String(splitEvent[$0]) })
            XCTAssertEqual(Self.count("let \(name) = EKStructuredLocation(title:", in: splitEvent), 1,
                           "\(name) is a place made anew: \(splitEvent)")
        }
    }

    // MARK: - The sources

    /// The file in code only (comments and strings blanked), every run of white space one space.
    private static func flatCode(_ path: String) throws -> String {
        let url = repository.appendingPathComponent(path)
        return String(WeekMemoSpanTests.codeOnly(try String(contentsOf: url, encoding: .utf8)))
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// What follows the first `head` (which ends with its "{") in the flat `text`, to the matching "}" (included), with
    /// the space after the head dropped.
    private static func block(after head: String, in text: String) throws -> String {
        let start = try XCTUnwrap(text.range(of: head), "\(head) is in the code")
        var depth = 1
        var end = start.upperBound
        while end < text.endIndex, depth > 0 {
            if text[end] == "{" { depth += 1 } else if text[end] == "}" { depth -= 1 }
            end = text.index(after: end)
        }
        XCTAssertEqual(depth, 0, "the block of \(head) closes")
        return String(text[start.upperBound..<end].dropFirst(text[start.upperBound...].hasPrefix(" ") ? 1 : 0))
    }

    /// The first call that starts with `head` (which ends with its "("), to its matching ")" (included).
    private static func call(_ head: String, in text: String) throws -> String {
        let start = try XCTUnwrap(text.range(of: head), "\(head) is in the code")
        var depth = 1
        var end = start.upperBound
        while end < text.endIndex, depth > 0 {
            if text[end] == "(" { depth += 1 } else if text[end] == ")" { depth -= 1 }
            end = text.index(after: end)
        }
        XCTAssertEqual(depth, 0, "the call \(head) closes")
        return String(text[start.lowerBound..<end])
    }

    /// Where `needle` first occurs in `text` (in characters from the start).
    private static func offset(of needle: String, in text: String) throws -> Int {
        let range = try XCTUnwrap(text.range(of: needle), "\(needle) is in the code")
        return text.distance(from: text.startIndex, to: range.lowerBound)
    }

    /// How often `needle` occurs in `text`.
    private static func count(_ needle: String, in text: String) -> Int {
        text.components(separatedBy: needle).count - 1
    }
}
