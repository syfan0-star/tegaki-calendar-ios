import EventKit
import Layout
import XCTest
@testable import TegakiCalendar

/// 1.6 (docs/R1_6_CONTRACT.md §2.1, §3.11, §4 K-7, §5.4 EventRepeatLogTests; 0m-14, 0m-46, 0m-49): the repeat lines of the
/// time log. Every test empties the time log and enables it in `setUp` and opens the gate's live half
/// (`EventRepeatLog.live`: the XCTest host is never live), and puts both back in `tearDown` (the log is one per process).
/// Pure values only: no EventKit store, no clock, no screen. Catches RQ13 (a date in a line), RQ14 (a line written without
/// the gate) and RQ31 (no `split=1` on the split's way).
@MainActor
final class EventRepeatLogTests: XCTestCase {
    override func setUp() async throws {
        SyncTimeLog.resetForTests()
        SyncTimeLog.enable(true)
        EventRepeatLog.live = { true }
    }

    override func tearDown() async throws {
        EventRepeatLog.live = EventRepeatLog.appLive
        SyncTimeLog.resetForTests()
    }

    /// A day for the until ends: it must never show in a line.
    private static let day = DayKey(year: 2027, month: 1, day: 25)

    /// The frequencies and their words.
    private static let frequencies: [(RepeatFrequency, String)] = [
        (.daily, "daily"), (.weekly, "weekly"), (.biweekly, "weekly2"), (.monthly, "monthly"), (.yearly, "yearly"),
    ]

    /// The ends (the counts at the row's limits and the default) and their words.
    private static let ends: [(RepeatEnd, String)] = [
        (.never, "never"), (.until(day), "until"), (.count(2), "count2"), (.count(10), "count10"), (.count(999), "count999"),
    ]

    /// The locks and their words.
    private static let locks: [(RepeatLock, String)] = [
        (.open, "open"), (.readOnly, "readonly"), (.invitation, "invite"), (.attendees, "guests"), (.detached, "detached"),
    ]

    /// Every choice with its shape: 「しない」 (with each end: still `none`), and each frequency with each end.
    private static var choices: [(RepeatChoice, String)] {
        var all = ends.map { (RepeatChoice(frequency: nil, end: $0.0), "none") }
        for (frequency, word) in frequencies {
            for (end, endWord) in ends {
                all.append((RepeatChoice(frequency: frequency, end: end), "\(word)-\(endWord)"))
            }
        }
        return all
    }

    /// Every shown repeat with its shape.
    private static var shown: [(RepeatShown, String)] {
        [(.none, "none"), (.custom, "custom")] + choices.map { (.simple($0.0), $0.1) }
    }

    /// Every edit with its `set=` word.
    private static var edits: [(RepeatEdit, String)] {
        [(.keep, "keep")] + choices.map { (.set($0.0), $0.1) }
    }

    private var lines: [String] {
        SyncTimeLog.text.split(separator: "\n").map(String.init)
    }

    /// The lines without their time (`[12.3] `).
    private var tokens: [String] {
        lines.map { line in
            guard let close = line.firstIndex(of: "]") else { return line }
            return String(line[line.index(after: close)...].drop { $0 == " " })
        }
    }

    /// One `opened`, one `saved`, one `failed` (the split's, at a step).
    private func writeOneOfEach() {
        EventRepeatLog.opened(RepeatNow(shown: .custom, lock: .open))
        EventRepeatLog.saved(.edit, was: .custom, edit: .keep, span: .futureEvents, split: false)
        EventRepeatLog.failed("4", split: true, at: .commit)
    }

    private static let oneOfEach = [
        "event repeat open shown=custom lock=open",
        "event repeat edit was=custom set=keep span=future",
        "event repeat fail code=4 split=1 at=commit",
    ]

    /// A line as §3.11 allows it: ASCII, the events room's, `event repeat <kind>` and then `key=value` words of small
    /// letters, digits and `-` only (no `@`, `/`, `:`, `.` or space inside a value), and no digit but a count's, `weekly2`'s,
    /// a code's, `split=1` and `save1`/`save2` (so no date and no id).
    private func assertClean(_ line: String, file: StaticString = #filePath, lineNumber: UInt = #line) {
        XCTAssertTrue(line.unicodeScalars.allSatisfy(\.isASCII), "ASCII only: \(line)", file: file, line: lineNumber)
        XCTAssertFalse(line.contains("@"), "no @: \(line)", file: file, line: lineNumber)
        XCTAssertTrue(SyncTimeLog.isEventLine(line), "the events room's: \(line)", file: file, line: lineNumber)
        XCTAssertNotNil(line.range(of: #"^event repeat (open|create|edit|fail)( [a-z]+=[a-z0-9-]+)+$"#,
                                   options: .regularExpression), "the form: \(line)", file: file, line: lineNumber)
        let rest = line.replacingOccurrences(of: #"count[0-9]+|weekly2|code=[0-9]+|split=1|save[12]"#, with: "",
                                             options: .regularExpression)
        XCTAssertNil(rest.rangeOfCharacter(from: .decimalDigits), "no date, no id: \(line)", file: file, line: lineNumber)
        for part in ["2027", "25", "01-", "-1-"] {
            XCTAssertFalse(line.contains(part), "the until's day is not written: \(line)", file: file, line: lineNumber)
        }
    }

    // MARK: - The lines

    /// `event repeat open shown=<shape> lock=<lock>` for every shown repeat and every lock; `RepeatNow()` (a create's, a
    /// demo event's) is `none` and `open`.
    func testOpenLineForEveryShapeAndLock() {
        XCTAssertEqual(RepeatFrequency.allCases.count, Self.frequencies.count, "the table has every frequency")
        for (shown, shape) in Self.shown {
            for (lock, word) in Self.locks {
                let line = EventRepeatLog.openLine(RepeatNow(shown: shown, lock: lock))
                XCTAssertEqual(line, "event repeat open shown=\(shape) lock=\(word)")
                assertClean(line)
            }
        }
        XCTAssertEqual(EventRepeatLog.openLine(RepeatNow()), "event repeat open shown=none lock=open")
        XCTAssertEqual(EventRepeatLog.openLine(RepeatNow(shown: .simple(RepeatChoice(frequency: .weekly, end: .until(Self.day))),
                                                         lock: .open)),
                       "event repeat open shown=weekly-until lock=open")
        XCTAssertEqual(EventRepeatLog.openLine(RepeatNow(shown: .simple(RepeatChoice(frequency: .daily, end: .count(10))),
                                                         lock: .detached)),
                       "event repeat open shown=daily-count10 lock=detached")

        EventRepeatLog.opened(RepeatNow(shown: .custom, lock: .invitation))
        XCTAssertEqual(tokens, ["event repeat open shown=custom lock=invite"])
    }

    /// `event repeat <create|edit> was=<shape> set=<keep|shape> span=<this|future>` for every shown repeat, every edit and
    /// both spans; the contract's lines (§5.4, §9's rows 1–8) word for word.
    func testSavedLineForEveryShapeEditAndSpan() {
        let spans: [(EventSpan, String)] = [(.thisEvent, "this"), (.futureEvents, "future")]
        let ops: [(EventWrites.Sheet, String)] = [(.create, "create"), (.edit, "edit")]
        for (op, opWord) in ops {
            for (was, wasShape) in Self.shown {
                for (edit, setShape) in Self.edits {
                    for (span, spanWord) in spans {
                        let line = EventRepeatLog.savedLine(op, was: was, edit: edit, span: span, split: false)
                        XCTAssertEqual(line, "event repeat \(opWord) was=\(wasShape) set=\(setShape) span=\(spanWord)")
                        assertClean(line)
                    }
                }
            }
        }

        let weekly = RepeatChoice(frequency: .weekly, end: .until(Self.day))
        let rows: [(String, String)] = [
            (EventRepeatLog.savedLine(.create, was: .none, edit: .keep, span: .thisEvent, split: false),
             "event repeat create was=none set=keep span=this"),
            (EventRepeatLog.savedLine(.create, was: .none, edit: .set(RepeatChoice(frequency: .weekly, end: .count(3))),
                                      span: .thisEvent, split: false),
             "event repeat create was=none set=weekly-count3 span=this"),
            (EventRepeatLog.savedLine(.edit, was: .none, edit: .set(RepeatChoice(frequency: .monthly, end: .count(3))),
                                      span: .thisEvent, split: false),
             "event repeat edit was=none set=monthly-count3 span=this"),
            (EventRepeatLog.savedLine(.edit, was: .simple(weekly),
                                      edit: .set(RepeatChoice(frequency: .biweekly, end: .until(DayKey(year: 2027, month: 10,
                                                                                                         day: 31)))),
                                      span: .futureEvents, split: true),
             "event repeat edit was=weekly-until set=weekly2-until span=future split=1"),
            (EventRepeatLog.savedLine(.edit, was: .simple(RepeatChoice(frequency: .daily, end: .count(10))),
                                      edit: .set(RepeatChoice(frequency: .weekly, end: .count(10))), span: .futureEvents,
                                      split: false),
             "event repeat edit was=daily-count10 set=weekly-count10 span=future"),
            (EventRepeatLog.savedLine(.edit, was: .simple(RepeatChoice(frequency: .daily, end: .never)),
                                      edit: .set(RepeatChoice(frequency: nil, end: .never)), span: .futureEvents, split: true),
             "event repeat edit was=daily-never set=none span=future split=1"),
            (EventRepeatLog.savedLine(.edit, was: .custom, edit: .keep, span: .futureEvents, split: false),
             "event repeat edit was=custom set=keep span=future"),
        ]
        for (line, expected) in rows {
            XCTAssertEqual(line, expected)
            assertClean(line)
        }

        EventRepeatLog.saved(.create, was: .none, edit: .keep, span: .thisEvent, split: false)
        XCTAssertEqual(tokens, ["event repeat create was=none set=keep span=this"])
    }

    /// RQ31 (0m-46): ` split=1` ends the line of a write that went the split's way (§3.14), and only that one: never on the
    /// plain or the native way.
    func testSplitMarkOnlyOnTheSplitWay() {
        for (was, _) in Self.shown {
            for (edit, _) in Self.edits {
                let split = EventRepeatLog.savedLine(.edit, was: was, edit: edit, span: .futureEvents, split: true)
                let plain = EventRepeatLog.savedLine(.edit, was: was, edit: edit, span: .futureEvents, split: false)
                XCTAssertTrue(split.hasSuffix(" span=future split=1"), split)
                XCTAssertEqual(split, plain + " split=1")
                XCTAssertFalse(plain.contains("split"), plain)
                assertClean(split)
            }
        }
        let set = RepeatEdit.set(RepeatChoice(frequency: .weekly, end: .count(5)))
        EventRepeatLog.saved(.edit, was: .simple(RepeatChoice(frequency: .weekly, end: .never)), edit: set,
                             span: .futureEvents, split: true)
        EventRepeatLog.saved(.edit, was: .simple(RepeatChoice(frequency: .weekly, end: .never)), edit: set,
                             span: .futureEvents, split: false)
        XCTAssertEqual(tokens, ["event repeat edit was=weekly-never set=weekly-count5 span=future split=1",
                                "event repeat edit was=weekly-never set=weekly-count5 span=future"])
    }

    /// `failed(_:split:at:)` (0m-46, 0m-49): (a) a stop on the split's way has ` split=1` and no `at`; (b) a throw at a step
    /// ends with ` at=<step>`; (c) off the split's way neither, even with a step handed. The same for every code.
    func testFailLineForEveryCodeSplitAndStep() {
        XCTAssertEqual(EventRepeatLog.failedLine("stale", split: true, at: nil), "event repeat fail code=stale split=1")
        XCTAssertTrue(EventRepeatLog.failedLine("4", split: true, at: .commit).hasSuffix(" at=commit"))
        XCTAssertEqual(EventRepeatLog.failedLine("4", split: true, at: .commit), "event repeat fail code=4 split=1 at=commit")
        XCTAssertEqual(EventRepeatLog.failedLine("4", split: true, at: .save1), "event repeat fail code=4 split=1 at=save1")
        XCTAssertEqual(EventRepeatLog.failedLine("4", split: true, at: .save2), "event repeat fail code=4 split=1 at=save2")
        XCTAssertEqual(EventRepeatLog.failedLine("4", split: false, at: .save2), "event repeat fail code=4")
        XCTAssertEqual(EventRepeatLog.failedLine("lock", split: false, at: nil), "event repeat fail code=lock")
        XCTAssertEqual(EventRepeatLog.failedLine("stale", split: false, at: nil), "event repeat fail code=stale")
        XCTAssertEqual(EventRepeatLog.failedLine("other", split: true, at: nil), "event repeat fail code=other split=1")

        let steps: [(SplitStep?, String)] = [(nil, ""), (.save1, " at=save1"), (.save2, " at=save2"), (.commit, " at=commit")]
        for code in ["0", "4", "1010", "lock", "stale", "gone", "blocked", "monthend", "other"] {
            for (step, at) in steps {
                let split = EventRepeatLog.failedLine(code, split: true, at: step)
                let plain = EventRepeatLog.failedLine(code, split: false, at: step)
                XCTAssertEqual(split, "event repeat fail code=\(code) split=1\(at)")
                XCTAssertEqual(plain, "event repeat fail code=\(code)")
                assertClean(split)
                assertClean(plain)
            }
        }

        // The split's stops write `SplitStop`'s raw values (§2.1).
        let stops: [(SplitStop, String)] = [(.gone, "gone"), (.stale, "stale"), (.blocked, "blocked"), (.monthEnd, "monthend")]
        for (stop, code) in stops {
            XCTAssertEqual(EventRepeatLog.failedLine(stop.rawValue, split: true, at: nil),
                           "event repeat fail code=\(code) split=1")
        }

        EventRepeatLog.failed("gone", split: true, at: nil)
        EventRepeatLog.failed("4", split: true, at: .save2)
        EventRepeatLog.failed("stale", split: false, at: nil)
        XCTAssertEqual(tokens, ["event repeat fail code=gone split=1", "event repeat fail code=4 split=1 at=save2",
                                "event repeat fail code=stale"])
    }

    /// A code is a word of the list or an `EKErrorCode`'s number: a message, a title, an id or a date handed by mistake is
    /// written `other`. An error's code is its `EKErrorCode` only when it is EventKit's.
    func testTheCodeIsAWordOrAnEventKitNumber() {
        XCTAssertEqual(EventRepeatLog.codeWords, ["lock", "stale", "gone", "blocked", "monthend", "other"])
        for code in ["0", "4", "29", "1010", "lock", "stale", "gone", "blocked", "monthend", "other"] {
            XCTAssertEqual(EventRepeatLog.code(code), code)
        }
        for code in ["", "Calendar is read only", "Team lunch", "6A1F-77@1798761600", "20270125", "2027-01-25", "-4", "4 ",
                     "Stale", "four", "\u{0664}"] {
            XCTAssertEqual(EventRepeatLog.code(code), "other", code)
            XCTAssertEqual(EventRepeatLog.failedLine(code, split: true, at: .save1),
                           "event repeat fail code=other split=1 at=save1", code)
        }
        XCTAssertEqual(EventRepeatLog.code(for: NSError(domain: EKError.errorDomain, code: 4)), "4")
        XCTAssertEqual(EventRepeatLog.code(for: NSError(domain: EKError.errorDomain, code: 0)), "0")
        XCTAssertEqual(EventRepeatLog.code(for: NSError(domain: "EKCADErrorDomain", code: 1010)), "other")
        XCTAssertEqual(EventRepeatLog.code(for: EventWriteError.calendarNotFound), "other")
        XCTAssertEqual(EventRepeatLog.code(for: EventWriteError.failed("Team lunch")), "other")
    }

    // MARK: - The gate and the room

    /// RQ14: nothing is written while the gate is closed: under the host's own gate (an XCTest host is never live), live
    /// with the time log off (an App Store build), and not live with the time log on (screenshot mode, a test host). Both
    /// open: the lines.
    func testNothingIsWrittenWhileTheGateIsClosed() {
        EventRepeatLog.live = EventRepeatLog.appLive
        XCTAssertFalse(EventFetchPacer.isLive, "the XCTest host is not live")
        XCTAssertFalse(EventRepeatLog.writes)
        writeOneOfEach()
        XCTAssertEqual(tokens, [], "the host's gate")

        EventRepeatLog.live = { true }
        SyncTimeLog.enable(false)
        XCTAssertFalse(EventRepeatLog.writes)
        writeOneOfEach()
        SyncTimeLog.enable(true)
        XCTAssertEqual(tokens, [], "the time log off")

        EventRepeatLog.live = { false }
        XCTAssertFalse(EventRepeatLog.writes)
        writeOneOfEach()
        XCTAssertEqual(tokens, [], "not live")

        EventRepeatLog.live = { true }
        XCTAssertTrue(EventRepeatLog.writes)
        writeOneOfEach()
        XCTAssertEqual(tokens, Self.oneOfEach)
    }

    /// K-7: the lines go to the events room (200; its size is not changed): the general room's lines push none of them
    /// out, and the 201st pushes out the first.
    func testTheLinesGoToTheEventsRoom() {
        XCTAssertEqual(SyncTimeLog.eventLimit, 200)
        XCTAssertEqual(SyncTimeLog.limit, 100)
        for line in Self.oneOfEach {
            XCTAssertTrue(SyncTimeLog.isEventLine(line), line)
        }
        EventRepeatLog.opened(RepeatNow(shown: .custom, lock: .open))
        for index in 0..<150 {
            SyncTimeLog.note("line \(index)")
        }
        XCTAssertEqual(tokens.filter { $0.hasPrefix("event repeat") }, ["event repeat open shown=custom lock=open"],
                       "the general room's 150 lines push it out not")
        XCTAssertEqual(tokens.filter { $0.hasPrefix("line ") }.count, 100)

        for _ in 0..<200 {
            EventRepeatLog.failed("stale", split: false, at: nil)
        }
        let repeats = tokens.filter { $0.hasPrefix("event repeat") }
        XCTAssertEqual(repeats.count, 200)
        XCTAssertEqual(Set(repeats), ["event repeat fail code=stale"], "the open line was the first out")
        XCTAssertEqual(tokens.filter { $0.hasPrefix("events trimmed") }, ["events trimmed n=1"])
    }

    // MARK: - With the sheet's write

    /// F-12: `event write <op> kind=<kind>` and its seven operations are as 1.5.1 made them, and a repeat line is not one.
    func testTheEventWriteLineIsAsBefore() {
        XCTAssertEqual(EventFetchLog.WriteOp.allCases.map(\.rawValue),
                       ["create", "edit", "move", "resize", "duplicate", "delete", "undo"])
        XCTAssertEqual(EventFetchLog.writeLine(.create, kind: .icloud), "event write create kind=icloud")
        XCTAssertEqual(EventFetchLog.writeLine(.edit, kind: .icloud), "event write edit kind=icloud")
        XCTAssertEqual(EventFetchLog.writeLine(.edit, kind: .caldavOther), "event write edit kind=caldav-other")
        for (edit, _) in Self.edits {
            XCTAssertFalse(EventRepeatLog.savedLine(.edit, was: .custom, edit: edit, span: .futureEvents, split: true)
                .hasPrefix("event write"))
        }
    }

    /// §3.11's order inside the sheet's write (`EventWrites.run`, `EventFetchPacer.swift:413-422`): a write that came back
    /// reads `event repeat create|edit …` → `event write create|edit …` (the model's `events load write` between them is
    /// its `reload`'s, not here); a write that threw reads its `event repeat fail …` and no `event write` line.
    func testTheSheetWriteReadsRepeatThenWrite() throws {
        let log = EventFetchLog(live: true, enabled: { SyncTimeLog.isEnabled }, clock: { EngineRig.start },
                                budget: { 29.94 }, census: { _ in [] })
        let pacer = EventFetchPacer(live: false, power: PowerStandIn().state, clock: { EngineRig.start }, sleep: { _ in },
                                    log: log)
        try EventWrites.run(.create, kind: .icloud, log: log, pacer: pacer) {
            EventRepeatLog.saved(.create, was: .none, edit: .set(RepeatChoice(frequency: .weekly, end: .count(3))),
                                 span: .thisEvent, split: false)
        }
        try EventWrites.run(.edit, kind: .icloud, log: log, pacer: pacer) {
            EventRepeatLog.saved(.edit, was: .simple(RepeatChoice(frequency: .weekly, end: .until(Self.day))),
                                 edit: .set(RepeatChoice(frequency: .biweekly, end: .until(Self.day))), span: .futureEvents,
                                 split: true)
        }
        XCTAssertThrowsError(try EventWrites.run(.edit, kind: .icloud, log: log, pacer: pacer) {
            EventRepeatLog.failed("4", split: true, at: .save2)
            throw EventWriteError.failed("stand-in")
        }) { error in
            XCTAssertEqual(error as? EventWriteError, .failed("stand-in"))
        }
        XCTAssertEqual(tokens, [
            "event repeat create was=none set=weekly-count3 span=this",
            "event write create kind=icloud",
            "event repeat edit was=weekly-until set=weekly2-until span=future split=1",
            "event write edit kind=icloud",
            "event repeat fail code=4 split=1 at=save2",
        ])
        for token in tokens where token.hasPrefix("event repeat") {
            assertClean(token)
        }
    }
}
