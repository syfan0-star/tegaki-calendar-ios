import Layout
import XCTest
@testable import TegakiCalendar

// 1.5.1 (docs/R1_5_1_CONTRACT.md §3.10, §5.4 EventSheetCheckTests; 0k-18; O6 of L41): the sheet's update and delete read the
// event again before they write (`EventStoreModel.readAgainBeforeWrite(eventId:)`, Calendar/EventSheetCheck.swift). The test
// host has no calendar access, so the model's O6 gate (`status.canRead`) is false there and no behaviour test reaches the
// reading again on the way of a write: the first test checks the answer (`requireFresh`), the reading itself and that the
// order of the errors is 1.5's; the second reads the order of the lines of `update` and `delete` from the source, in code only
// (comments and strings blanked, `WeekMemoSpanTests.codeOnly`), as SyncWiringTests does. Variants MO1 and MO2 (§5.7) fail the
// second.

@MainActor
final class EventSheetCheckTests: XCTestCase {
    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    private var suiteName = ""
    private var scratch: UserDefaults!

    override func setUp() async throws {
        suiteName = "EventSheetCheckTests-\(UUID().uuidString)"
        scratch = UserDefaults(suiteName: suiteName) ?? .standard
    }

    override func tearDown() async throws {
        UserDefaults.standard.removePersistentDomain(forName: suiteName)
    }

    /// `requireFresh(nil)` throws today's `EventWriteError.eventNotFound`, with today's words (the ones the sheet shows); an
    /// event read anew passes. `readAgainBeforeWrite` throws the same for an id no event has (the service's `facts` is nil:
    /// the host cannot read, and no event has the id either). Without read access `update` and `delete` never come to the
    /// reading again: the service's `.noAccess` comes first, as in 1.5 (with access the reading again answers first).
    func testAGoneEventThrowsTodaysNotFound() throws {
        XCTAssertThrowsError(try EventStoreModel.requireFresh(nil)) { error in
            XCTAssertEqual(error as? EventWriteError, .eventNotFound)
            XCTAssertEqual((error as? LocalizedError)?.errorDescription, "予定が見つかりません（別の端末で削除されたかもしれません）")
        }
        let demo = try XCTUnwrap(ScreenshotMode.demoEvents(for: YearMonth(year: 2026, month: 10)).first, "the demo month has events")
        XCTAssertNoThrow(try EventStoreModel.requireFresh(DemoEventBook.facts(of: demo)), "an event read anew passes")

        let model = EventStoreModel(defaults: scratch, screenshot: false)
        let gone = "gone-\(UUID().uuidString)@1790000000"
        XCTAssertNil(model.service.facts(eventId: gone), "no event has the id")
        XCTAssertThrowsError(try model.readAgainBeforeWrite(eventId: gone)) { error in
            XCTAssertEqual(error as? EventWriteError, .eventNotFound)
        }
        let start = Date(timeIntervalSince1970: 1_790_000_000)
        let draft = EventDraft(title: "x", allDay: false, start: start, end: start.addingTimeInterval(3600), calendarId: "x")
        let first: EventWriteError = model.status.canRead ? .eventNotFound : .noAccess
        XCTAssertThrowsError(try model.update(eventId: gone, with: draft, span: .thisEvent)) { error in
            XCTAssertEqual(error as? EventWriteError, first, "the order of the errors")
        }
        XCTAssertThrowsError(try model.delete(eventId: gone, span: .thisEvent)) { error in
            XCTAssertEqual(error as? EventWriteError, first, "the order of the errors")
        }
    }

    /// The order of the lines (the contract's MO1, MO2): in `update` and in `delete` the screenshot guard comes first; after its
    /// block, `if status.canRead { try readAgainBeforeWrite(eventId: eventId) }` once, then `EventKitService.noteWriteEntry()`,
    /// then the service's write; nothing of it inside the guard's block (screenshot mode writes the demo and never reads
    /// EventKit, and its status is `.fullAccess`). Only these two functions read again (not `create`: a new event has nothing
    /// to read). The reading is the service's `facts(eventId:)`, which reads the store anew (never the model's `facts`, which
    /// reads the demo in screenshot mode).
    func testUpdateAndDeleteReadAgainAfterTheScreenshotGuard() throws {
        let code = try Self.flatCode("Sources/TegakiCalendar/Calendar/EventStoreModel.swift")
        XCTAssertEqual(Self.count("readAgainBeforeWrite(", in: code), 2, "update and delete, nothing else")
        XCTAssertEqual(Self.count("if status.canRead { try readAgainBeforeWrite(eventId: eventId) }", in: code), 2)

        let writes = [
            ("func update(eventId: String, with draft: EventDraft, span: EventSpan) throws {",
             "try service.update(eventId: eventId, with: draft, span: span)"),
            ("func delete(eventId: String, span: EventSpan) throws {",
             "try service.delete(eventId: eventId, span: span)"),
        ]
        for (head, write) in writes {
            let body = try Self.block(after: head, in: code)
            let guardHead = "guard !screenshot else {"
            XCTAssertTrue(body.hasPrefix(guardHead), "the screenshot guard comes first: \(body)")
            let guardBlock = try Self.block(after: guardHead, in: body)
            let rest = String(body.dropFirst(guardHead.count + 1 + guardBlock.count))
            XCTAssertEqual(guardHead + " " + guardBlock + rest, body, "the guard's block and what follows it")
            XCTAssertEqual(Self.count("readAgainBeforeWrite(", in: guardBlock), 0, "not in screenshot mode: \(guardBlock)")
            XCTAssertEqual(Self.count("status.canRead", in: guardBlock), 0, guardBlock)

            XCTAssertEqual(Self.count("status.canRead", in: rest), 1, rest)
            XCTAssertEqual(Self.count("readAgainBeforeWrite(", in: rest), 1, rest)
            XCTAssertEqual(Self.count("EventKitService.noteWriteEntry()", in: rest), 1, rest)
            XCTAssertEqual(Self.count(write, in: rest), 1, rest)
            let gate = try XCTUnwrap(rest.range(of: "if status.canRead {"), rest)
            let read = try XCTUnwrap(rest.range(of: "readAgainBeforeWrite("), rest)
            let entry = try XCTUnwrap(rest.range(of: "EventKitService.noteWriteEntry()"), rest)
            let written = try XCTUnwrap(rest.range(of: write), rest)
            XCTAssertLessThan(gate.upperBound, read.lowerBound, "the reading again only with read access: \(rest)")
            XCTAssertLessThan(read.upperBound, entry.lowerBound, "read again before the write is entered: \(rest)")
            XCTAssertLessThan(entry.upperBound, written.lowerBound, rest)
            XCTAssertTrue(rest.hasPrefix(" if status.canRead { try readAgainBeforeWrite(eventId: eventId) } EventKitService.noteWriteEntry() "),
                          "right after the guard: \(rest)")
        }

        let check = try Self.flatCode("Sources/TegakiCalendar/Calendar/EventSheetCheck.swift")
        XCTAssertEqual(Self.count("func readAgainBeforeWrite(eventId: String) throws { try Self.requireFresh(service.facts(eventId: eventId)) }",
                                  in: check), 1, check)
        XCTAssertEqual(Self.count("nonisolated static func requireFresh(_ fresh: EventFacts?) throws {", in: check), 1, check)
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

    /// How often `needle` occurs in `text`.
    private static func count(_ needle: String, in text: String) -> Int {
        text.components(separatedBy: needle).count - 1
    }
}
