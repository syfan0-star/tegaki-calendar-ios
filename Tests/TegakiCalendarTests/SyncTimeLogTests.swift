import XCTest
@testable import TegakiCalendar

/// 1.4.5 (docs/R1_4_5_CONTRACT.md §3.6, §5.4 SyncTimeLogTests; 0j-15): the device-only time log — written only when enabled
/// (a TestFlight or review build), the last 100 lines, ASCII, never a page's name; its lines made by pure functions (the
/// pull's echo and the erase's listings, the leaving send's seconds). Tests 130–135 (T1–T4, T6, T7; T5 over the live engine
/// is SyncTimeLogEngineTests). Every test empties the log and enables it in `setUp` (T1 disables it itself) and empties it
/// in `tearDown`, so no `enable(false)` or line is left for later tests (第 4 版).
final class SyncTimeLogTests: XCTestCase {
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

    /// 130 (T1): not enabled (an App Store build): nothing is written, nothing remembered.
    func testNothingIsWrittenWhenNotEnabled() {
        SyncTimeLog.enable(false)
        XCTAssertFalse(SyncTimeLog.isEnabled)
        SyncTimeLog.note("leave bg=1 dirty=1")
        SyncTimeLog.setTrigger(.poll)
        SyncTimeLog.pulled(changed: [(changeTag: "t1", modified: Date())], deleted: 0, namesOnly: false)
        SyncTimeLog.pushed(changeTag: "t2", seconds: 0.4)
        SyncTimeLog.pushFailed(CloudError.networkUnavailable, seconds: 0.1)
        XCTAssertEqual(SyncTimeLog.text, "")
        XCTAssertEqual(SyncTimeLog.sentTags(), [])
        XCTAssertNil(SyncTimeLog.lastEnds().pull)
        XCTAssertNil(SyncTimeLog.lastEnds().push)
    }

    /// 131 (T2): over 100 lines the oldest go.
    func testOnlyTheLastHundredLinesStay() {
        for index in 0..<130 {
            SyncTimeLog.note("line \(index)")
        }
        XCTAssertEqual(lines.count, SyncTimeLog.limit)
        XCTAssertEqual(SyncTimeLog.limit, 100)
        XCTAssertTrue(lines.first?.hasSuffix(" line 30") ?? false, "\(lines.first ?? "")")
        XCTAssertTrue(lines.last?.hasSuffix(" line 129") ?? false, "\(lines.last ?? "")")
    }

    /// 132 (T3): the names of the pages handed in never reach the text (the leaving send's line counts them); the text is
    /// ASCII.
    func testPageNamesNeverReachTheText() {
        let names = ["m1-2026-10", "w-2026-10-05", "d-2026-10-07"]
        let line = SyncTimeLog.leaveLine(background: true, dirty: names, erase: true)
        XCTAssertEqual(line, "leave bg=1 dirty=3 erase=1")
        SyncTimeLog.note(line)
        SyncTimeLog.note("同期 leave")
        for name in names {
            XCTAssertFalse(SyncTimeLog.text.contains(name), name)
        }
        XCTAssertFalse(SyncTimeLog.text.contains("2026"))
        XCTAssertTrue(SyncTimeLog.text.unicodeScalars.allSatisfy(\.isASCII))
        XCTAssertTrue(SyncTimeLog.text.hasSuffix("?? leave"))
    }

    /// 133 (T4): a run of empty pulls is one line whose count grows.
    func testEmptyPullsAreFoldedIntoOneLine() {
        XCTAssertEqual(SyncTimeLog.pullLine(changed: [], sent: [], now: Date(), namesOnly: false, via: .poll), "pull empty")
        for _ in 0..<12 {
            SyncTimeLog.pulled(changed: [], deleted: 0, namesOnly: false)
        }
        XCTAssertEqual(lines.count, 1)
        XCTAssertTrue(lines[0].hasSuffix("pull empty x12"), lines[0])
        SyncTimeLog.note("active")
        SyncTimeLog.pulled(changed: [], deleted: 0, namesOnly: false)
        XCTAssertEqual(lines.count, 3)
        XCTAssertTrue(lines[2].hasSuffix("pull empty x1"), lines[2])
    }

    /// 134 (T6): this device's own save coming back (a tag in `sent`) is an echo, never in `n` or `age`; the erase's
    /// listings (`namesOnly`) make no line.
    func testEchoIsNotCountedAndNamesOnlyMakesNoLine() {
        let now = Date(timeIntervalSince1970: 1_790_000_100)
        let changed: [(changeTag: String?, modified: Date?)] = [
            (changeTag: "t7", modified: now.addingTimeInterval(-1)),       // this device's save
            (changeTag: "t9", modified: now.addingTimeInterval(-4.2)),     // the other device's
        ]
        XCTAssertEqual(SyncTimeLog.pullLine(changed: changed, sent: ["t7"], now: now, namesOnly: false, via: .poll),
                       "pull n=1 age=4.2s echo=1 via poll")
        XCTAssertEqual(SyncTimeLog.pullLine(changed: changed, sent: [], now: now, namesOnly: false, via: nil),
                       "pull n=2 age=1.0s-4.2s")
        XCTAssertEqual(SyncTimeLog.pullLine(changed: [changed[0]], sent: ["t7"], now: now, namesOnly: false, via: .push),
                       "pull n=0 echo=1 via push")
        XCTAssertNil(SyncTimeLog.pullLine(changed: changed, sent: [], now: now, namesOnly: true, via: .poll))

        SyncTimeLog.pushed(changeTag: "t7", seconds: 0.6)
        XCTAssertEqual(SyncTimeLog.sentTags(), ["t7"])
        SyncTimeLog.setTrigger(.follow)
        SyncTimeLog.pulled(changed: changed, deleted: 0, namesOnly: true)
        SyncTimeLog.pulled(changed: changed, deleted: 0, namesOnly: false)
        XCTAssertEqual(lines.count, 2)
        XCTAssertTrue(lines[0].hasSuffix("push ok 0.6s"), lines[0])
        XCTAssertTrue(lines[1].contains("pull n=1 "), lines[1])
        XCTAssertTrue(lines[1].hasSuffix("echo=1 via follow"), lines[1])
        SyncTimeLog.pulled(changed: changed, deleted: 0, namesOnly: false)
        XCTAssertFalse(lines[2].contains("via"), "the trigger is used up by one pull")
    }

    /// 135 (T7): the leaving send's line carries the pull's and the push's seconds.
    func testLeaveSentLineCarriesThePullAndThePush() {
        XCTAssertEqual(SyncTimeLog.leaveSentLine(total: 2.4, pull: 0.6, push: 1.4), "leave sent 2.4s (pull 0.6s push 1.4s)")
        XCTAssertEqual(SyncTimeLog.leaveSentLine(total: 0.8, pull: 0.8, push: nil), "leave sent 0.8s (pull 0.8s)")
        XCTAssertEqual(SyncTimeLog.leaveSentLine(total: 0.1, pull: nil, push: nil), "leave sent 0.1s")
        XCTAssertEqual(SyncTimeLog.pushLine(error: CloudError.networkUnavailable, seconds: 0.3), "push err net 0.3s")
        XCTAssertEqual(SyncTimeLog.budget(29.94), "29.9s")
        XCTAssertEqual(SyncTimeLog.budget(.greatestFiniteMagnitude), "max")
        XCTAssertEqual(SyncTimeLog.budget(nil), "?")
    }
}
