import XCTest
@testable import TegakiCalendar

/// 1.5.1 (docs/R1_5_1_CONTRACT.md §3.5 8–11, §3.7, §5.4 SyncTimeLogRoomsTests; 0k-12, 0k-13): the time log's two rooms. The
/// calendars' lines (first word `events`, `event`, `src` or `src#i`, `ext`, `cals`) keep their own 200, every other line
/// the general 100 (T2); `text` mixes them in the order of time; the first `launch` line stays when the general room drops
/// it; empty pulls fold with the same trigger only; the poll's asks fold into one line; `return acct X pull Y` once a
/// return; `log opened`. Every test empties the log and enables it in `setUp` and empties it in `tearDown` (the log is
/// one per process). A line's time is given where the order matters (`pulled(…, at:)`, `markReturn(at:)`).
final class SyncTimeLogRoomsTests: XCTestCase {
    override func setUp() {
        super.setUp()
        SyncTimeLog.resetForTests()
        SyncTimeLog.enable(true)
    }

    override func tearDown() {
        SyncTimeLog.resetForTests()
        super.tearDown()
    }

    private var lines: [String] {
        SyncTimeLog.text.split(separator: "\n").map(String.init)
    }

    /// The lines without their time (`[12.3] ` or `[1.0..2.0] `).
    private var tokens: [String] {
        lines.map { line in
            guard let close = line.firstIndex(of: "]") else { return line }
            return String(line[line.index(after: close)...].drop { $0 == " " })
        }
    }

    /// The events room keeps its last 200 whatever the general room writes, and marks what it dropped with
    /// `events trimmed n=K`; the general room keeps its 100 (MJ7).
    func testEventLinesHaveTheirOwnTwoHundred() {
        XCTAssertEqual(SyncTimeLog.eventLimit, 200)
        XCTAssertEqual(SyncTimeLog.limit, 100)
        for index in 0..<250 {
            SyncTimeLog.noteEvent("events load changed n=\(index) +0 -0")
        }
        for index in 0..<300 {
            SyncTimeLog.note("line \(index)")
        }
        let events = tokens.filter { $0.hasPrefix("events load") }
        XCTAssertEqual(events.count, 200, "the general room's 300 lines push none of them out")
        XCTAssertEqual(events.first, "events load changed n=50 +0 -0")
        XCTAssertEqual(events.last, "events load changed n=249 +0 -0")
        XCTAssertEqual(tokens.filter { $0.hasPrefix("events trimmed") }, ["events trimmed n=50"])
        let general = tokens.filter { $0.hasPrefix("line ") }
        XCTAssertEqual(general.count, 100)
        XCTAssertEqual(general.first, "line 200")
        XCTAssertEqual(lines.count, 301)
        XCTAssertFalse(tokens.contains { $0.hasPrefix("trimmed") }, "no launch line kept: the general room marks nothing (T2)")
    }

    /// The rooms by first word, and `text` in the order written (the time, then the number); the mark of what the events
    /// room dropped where the dropped lines were.
    func testTheTextIsBothRoomsInTimeOrder() {
        for event in ["events refresh launch", "event write move kind=icloud", "src icloud=1", "src#0 caldav sub=0",
                      "ext google 0/1", "cals visible=1", "events"] {
            XCTAssertTrue(SyncTimeLog.isEventLine(event), event)
        }
        for other in ["launch", "pull n=1 via poll", "pull empty", "phase active", "tap sync", "now sync", "return acct -",
                      "log opened", "eventsy 1", "sources=1", "leave bg=0 dirty=1"] {
            XCTAssertFalse(SyncTimeLog.isEventLine(other), other)
        }
        let written = ["launch", "events refresh launch", "pull n=1 via launch", "events changed fg - refresh - active - write",
                       "phase active", "src icloud=1 caldav-other=0 exchange=0 local=0 subscribed=0 birthdays=0",
                       "cals visible=1 writable=1 hidden=0 hiddenStale=0 defaultFallback=no", "tap sync",
                       "events refresh tap"]
        for token in written {
            SyncTimeLog.note(token)
        }
        XCTAssertEqual(tokens, written)

        // The events room's mark sits where its dropped lines were: before the general line written after them.
        SyncTimeLog.resetForTests()
        SyncTimeLog.enable(true)
        let start = Date()
        SyncTimeLog.pulled(changed: [], deleted: 0, namesOnly: false, at: start)
        for index in 0..<201 {
            SyncTimeLog.noteEvent("events load active n=\(index) page")
        }
        SyncTimeLog.note("phase inactive")
        XCTAssertEqual(Array(tokens.prefix(3)), ["pull empty x1", "events trimmed n=1", "events load active n=1 page"],
                       "the first events line dropped, its mark in its place")
        XCTAssertEqual(tokens.filter { $0.hasPrefix("events load") }.count, 200)
        XCTAssertEqual(tokens.last, "phase inactive")
    }

    /// The general room drops its first `launch` line last: `launch`, `trimmed n=30` and the last 100 lines (MJ8).
    func testTheFirstLaunchLineStaysWhenTrimmed() {
        SyncTimeLog.trigger(.launch, note: "launch")
        for index in 0..<130 {
            SyncTimeLog.note("line \(index)")
        }
        XCTAssertEqual(lines.count, 102)
        XCTAssertEqual(tokens[0], "launch")
        XCTAssertEqual(tokens[1], "trimmed n=30")
        XCTAssertEqual(tokens[2], "line 30")
        XCTAssertEqual(tokens.last, "line 129")
        for index in 130..<140 {
            SyncTimeLog.note("line \(index)")
        }
        XCTAssertEqual(lines.count, 102)
        XCTAssertEqual(Array(tokens.prefix(3)), ["launch", "trimmed n=40", "line 40"])
    }

    /// An empty pull keeps its trigger and folds only with the same one, with its first and last time; without a trigger
    /// 1.4.5's `pull empty xN` (T4) (MJ6).
    func testEmptyPullsFoldOnlyWithTheSameTriggerAndShowFirstAndLast() {
        XCTAssertEqual(SyncTimeLog.pullLine(changed: [], sent: [], now: Date(), namesOnly: false, via: .poll), "pull empty")
        let start = Date()
        func pull(_ trigger: SyncTimeLog.Trigger?, at seconds: TimeInterval) {
            if let trigger { SyncTimeLog.setTrigger(trigger) }
            SyncTimeLog.pulled(changed: [], deleted: 0, namesOnly: false, at: start.addingTimeInterval(seconds))
        }
        pull(.poll, at: 0)
        pull(.poll, at: 45.5)
        pull(.active, at: 50)
        pull(.poll, at: 60)
        pull(nil, at: 70)
        pull(nil, at: 80)
        pull(nil, at: 90)
        XCTAssertEqual(lines, [
            "[0.0..45.5] pull empty x2 via poll",
            "[50.0] pull empty x1 via active",
            "[60.0] pull empty x1 via poll",
            "[70.0..90.0] pull empty x3",
        ])
    }

    /// A run of the poll's asks is one line `[a..b] events refresh poll xN`; a general line does not cut it, another line
    /// of the events room does.
    func testPollAsksFoldIntoOneLine() {
        let first = SyncTimeLog.noteEvent("events refresh poll")
        XCTAssertEqual(SyncTimeLog.noteEvent("events refresh poll"), first, "folded into the same line")
        SyncTimeLog.note("phase inactive")
        SyncTimeLog.note("events refresh poll")
        SyncTimeLog.noteEvent("events refresh write")
        SyncTimeLog.noteEvent("events refresh poll")
        XCTAssertEqual(tokens, ["events refresh poll x3", "phase inactive", "events refresh write", "events refresh poll"])
        XCTAssertTrue(lines[0].hasPrefix("[") && lines[0].contains(".."), lines[0])
        XCTAssertFalse(lines[3].contains(".."), lines[3])
    }

    /// `return acct X pull Y` once a return: the account checks' seconds added and the first pull's (a failed one too),
    /// `-` for what was not measured; not when the pull comes more than 60 s later; a second return before the pull
    /// replaces the first (MJ12). `start` is 300 s before the clock: `pullFailed` takes no time and writes its lines at
    /// the clock's, which then come after the first return's line (the log's first line, at `start + 2`) and after the
    /// first return of the second pair (`start + 100`). With `start` at the clock they would be 2 s before the log's
    /// first line, and `text`, in the order of time, would show the second return's line first.
    func testReturnLineOncePerReturn() {
        XCTAssertEqual(SyncTimeLog.returnLine(account: 0.4, pull: 1.2), "return acct 0.4s pull 1.2s")
        XCTAssertEqual(SyncTimeLog.returnLine(account: nil, pull: nil), "return acct - pull -")
        XCTAssertEqual(SyncTimeLog.returnLimit, 60)

        SyncTimeLog.accountChecked(seconds: 9) // no return waiting: nothing
        let start = Date().addingTimeInterval(-300)
        SyncTimeLog.markReturn(at: start)
        SyncTimeLog.accountChecked(seconds: 0.3)
        SyncTimeLog.accountChecked(seconds: 0.1)
        SyncTimeLog.pulled(changed: [], deleted: 0, namesOnly: false, seconds: 1.2, at: start.addingTimeInterval(2))
        SyncTimeLog.pulled(changed: [], deleted: 0, namesOnly: false, seconds: 0.7, at: start.addingTimeInterval(32))
        XCTAssertEqual(tokens.filter { $0.hasPrefix("return") }, ["return acct 0.4s pull 1.2s"], "once a return")

        SyncTimeLog.markReturn(at: start.addingTimeInterval(100))
        SyncTimeLog.accountChecked(seconds: 5)
        SyncTimeLog.markReturn(at: Date()) // a second return before the pull: the first is dropped
        SyncTimeLog.pullFailed(CloudError.networkUnavailable, namesOnly: false, seconds: 0.8)
        SyncTimeLog.markReturn(at: start.addingTimeInterval(200))
        SyncTimeLog.pulled(changed: [], deleted: 0, namesOnly: false, seconds: 0.5, at: start.addingTimeInterval(270))
        SyncTimeLog.pulled(changed: [], deleted: 0, namesOnly: false, seconds: 0.5, at: start.addingTimeInterval(275))
        XCTAssertEqual(tokens.filter { $0.hasPrefix("return") }, ["return acct 0.4s pull 1.2s", "return acct - pull 0.8s"],
                       "the pull 70 s after its return writes none, and the return is used up")
    }

    /// `log opened` when the 「記録」 sheet opens, in the general room; nothing while the log is off (MJ9).
    func testLogOpenedLine() {
        SyncTimeLog.noteLogOpened()
        XCTAssertEqual(tokens, ["log opened"])
        XCTAssertFalse(SyncTimeLog.isEventLine("log opened"))
        SyncTimeLog.resetForTests()
        SyncTimeLog.noteLogOpened()
        XCTAssertEqual(SyncTimeLog.text, "")
    }

    /// `resetForTests` empties both rooms, the kept `launch` line, the marks, the trigger and the return waiting for its
    /// pull, and turns the log off.
    func testResetEmptiesBothRooms() {
        SyncTimeLog.trigger(.launch, note: "launch")
        for index in 0..<130 {
            SyncTimeLog.note("line \(index)")
        }
        for index in 0..<210 {
            SyncTimeLog.noteEvent("events load changed n=\(index) +0 -0")
        }
        SyncTimeLog.markReturn()
        SyncTimeLog.setTrigger(.poll)
        XCTAssertGreaterThan(lines.count, 300)

        SyncTimeLog.resetForTests()
        XCTAssertFalse(SyncTimeLog.isEnabled)
        XCTAssertEqual(SyncTimeLog.text, "")
        SyncTimeLog.enable(true)
        XCTAssertEqual(SyncTimeLog.text, "")
        SyncTimeLog.pulled(changed: [], deleted: 0, namesOnly: false, seconds: 1)
        XCTAssertEqual(lines, ["[0.0] pull empty x1"], "no trigger, no return, no kept launch, no marks; the time from 0")
    }
}
