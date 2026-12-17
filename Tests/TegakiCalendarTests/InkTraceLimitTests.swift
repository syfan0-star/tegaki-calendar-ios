import XCTest
@testable import TegakiCalendar

/// 1.5.1 (docs/R1_5_1_CONTRACT.md §3.8, §5.4 the Z row; 0k-15): TestFlight's 「記録」 keeps the canvas's last 256 marks
/// (`InkTrace.limit`, 64 up to 1.5: a 71 s visit was pushed out of the record whole). Only the number changed in the
/// frozen `Ink/InkTrace.swift` (row 7 of tools/compat10/DATA_1_1.sha256 re-based in the same commit).
///
/// `InkTrace.entries` lives for the whole process and has no reset, so earlier tests may have left marks in it. Writing
/// more than the limit pushes all of them out: what stays is this test's own marks alone, whatever came before.
///
/// The mutations of §5.7 this catches: MI1 (the limit back to 64: 64 marks stay) and MI2 (the newer marks dropped instead
/// of the older: the first marks stay, or the marks left by earlier tests).
@MainActor
final class InkTraceLimitTests: XCTestCase {
    /// 300 marks written: the last 256 stay, oldest first, so the first is the 45th written and the last the 300th.
    func testTheRecordKeepsTheLast256() {
        XCTAssertEqual(InkTrace.limit, 256)
        for index in 1...300 {
            InkTrace.note("ITL\(index)")
        }
        XCTAssertEqual(InkTrace.entries.count, 256)
        // Every mark is `<token>@<ms>`; the token's number tells which write it was.
        let written = InkTrace.entries.map { entry -> Int? in
            guard let token = entry.split(separator: "@", maxSplits: 1).first, token.hasPrefix("ITL") else { return nil }
            return Int(token.dropFirst(3))
        }
        XCTAssertEqual(written, Array(45...300).map { Optional($0) })
        XCTAssertTrue(InkTrace.entries.first?.hasPrefix("ITL45@") ?? false, "the first: \(InkTrace.entries.first ?? "-")")
        XCTAssertTrue(InkTrace.entries.last?.hasPrefix("ITL300@") ?? false, "the last: \(InkTrace.entries.last ?? "-")")
    }
}
