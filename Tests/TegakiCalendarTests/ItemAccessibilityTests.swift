import InkModel
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.13, §3.14, §5.4 ItemAccessibilityTests, §5.7 RI-18; 0q-29, 0q-30): VoiceOver's pasted
// items. The names (「写真」「PDF、（名前）、3 ページ」「文字の札、（頭 100 字）」 and 「、まだ届いていません」), a PDF's value
// 「2 ページ目を表示」, the ids `item:<id>` in the canvas's `eventSpoken` after the events and in the paper's order, the
// actions in their order (open, the four moves of 20 lu, bigger and smaller by 1.2, delete), read only the activation
// alone, and the app's wiring (RI-18: the items reach the canvas's `eventSpoken` and get their elements). The words
// are ja (the unit tests run with `-testLanguage ja`).

@MainActor
final class ItemAccessibilityTests: XCTestCase {
    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private static let sha = String(repeating: "a", count: 64)

    private func id(_ n: Int) -> String {
        String(format: "00000000-0000-4000-8000-%012d", n)
    }

    private func photo(_ n: Int, x: CGFloat = 10, y: CGFloat = 10, t: Int64 = 1) -> PaperItem {
        PaperItem(id: id(n), kind: .photo, cell: "memo", rect: CGRect(x: x, y: y, width: 100, height: 80), t: t,
                  img: Self.sha, iw: 400, ih: 320)
    }

    private func pdf(_ n: Int, name: String? = "旅程", pages: Int? = 3, page: Int? = 2) -> PaperItem {
        PaperItem(id: id(n), kind: .pdf, cell: "memo", rect: CGRect(x: 10, y: 10, width: 100, height: 140), t: 1,
                  img: Self.sha, doc: Self.sha, page: page, pages: pages, name: name)
    }

    private func label(_ n: Int, _ text: String) -> PaperItem {
        PaperItem(id: id(n), kind: .text, cell: "memo", rect: CGRect(x: 10, y: 10, width: 192, height: 40), t: 1,
                  text: text, color: "sage", size: 16)
    }

    private func entry(_ item: PaperItem, arrived: Bool = true, page: Int = 0) -> ItemSpokenEntry {
        ItemSpokenEntry(item: item, paperRect: item.rect, arrived: arrived, pageOrder: page)
    }

    private let event = EventSpokenItem(eventId: "EV-1", paperRect: CGRect(x: 0, y: 300, width: 80, height: 20),
                                        label: "10:00から11:00、会議", actions: [.open, .earlier, .later, .delete])

    // MARK: Names (§3.13)

    func testTheNames() {
        XCTAssertEqual(ItemAccessibility.label(photo(1), arrived: true), "写真")
        XCTAssertEqual(ItemAccessibility.label(pdf(2), arrived: true), "PDF、旅程、3 ページ")
        XCTAssertEqual(ItemAccessibility.label(pdf(3, pages: 1), arrived: true), "PDF、旅程、1 ページ")
        XCTAssertEqual(ItemAccessibility.label(label(4, "駅で待ち合わせ"), arrived: true), "文字の札、駅で待ち合わせ")
    }

    func testNotArrivedIsAddedToPhotosAndPDFsOnly() {
        XCTAssertEqual(ItemAccessibility.label(photo(1), arrived: false), "写真、まだ届いていません")
        XCTAssertEqual(ItemAccessibility.label(pdf(2), arrived: false), "PDF、旅程、3 ページ、まだ届いていません")
        XCTAssertEqual(ItemAccessibility.label(label(3, "メモ"), arrived: false), "文字の札、メモ",
                       "a label's words are in the record: it never waits for a body")
    }

    func testALabelReadsItsFirstHundredCharactersOnOneLine() {
        let long = String(repeating: "あ", count: 60) + "\n" + String(repeating: "い", count: 80)
        let head = ItemAccessibility.labelHead(long)
        XCTAssertEqual(head.count, 100)
        XCTAssertEqual(head, String(repeating: "あ", count: 60) + " " + String(repeating: "い", count: 39))
        XCTAssertFalse(head.contains("\n"))
        XCTAssertEqual(ItemAccessibility.labelHead("  短い  "), "短い")
    }

    func testAPDFWithoutANameOrCountsStillReads() {
        XCTAssertEqual(ItemAccessibility.label(pdf(1, name: nil, pages: nil), arrived: true), "PDF、PDF、1 ページ")
        XCTAssertEqual(ItemAccessibility.label(pdf(2, name: "", pages: 5), arrived: true), "PDF、PDF、5 ページ")
    }

    func testAPDFsValueIsThePageItShows() {
        XCTAssertEqual(ItemAccessibility.value(pdf(1, page: 2)), "2 ページ目を表示")
        XCTAssertEqual(ItemAccessibility.value(pdf(2, page: nil)), "1 ページ目を表示")
        XCTAssertNil(ItemAccessibility.value(photo(3)))
        XCTAssertNil(ItemAccessibility.value(label(4, "x")))
        let values = ItemAccessibility.values([entry(pdf(5, page: 4)), entry(photo(6))])
        XCTAssertEqual(values, ["item:\(id(5))": "4 ページ目を表示"])
    }

    // MARK: Into eventSpoken (RI-18's half that is pure)

    func testItemsGoAfterTheEventsWithTheirOwnIds() {
        let items = [entry(photo(1)), entry(label(2, "札"))]
        let merged = ItemAccessibility.merged(events: [event], items: items, readOnly: false)
        XCTAssertEqual(merged.count, 3)
        XCTAssertEqual(merged[0], event, "the events first, as they were")
        XCTAssertEqual(merged.dropFirst().map(\.eventId).sorted(), ["item:\(id(1))", "item:\(id(2))"])
        XCTAssertEqual(ItemAccessibility.itemId(spokenId: "item:\(id(1))"), id(1))
        XCTAssertNil(ItemAccessibility.itemId(spokenId: "EV-1"), "an event's id is no item's")
        XCTAssertEqual(merged[1].paperRect, photo(1).rect)
        XCTAssertEqual(merged[1].label, "写真")
    }

    func testTheOrderIsThePapersTopToBottomLeftToRightThenT() {
        let a = photo(1, x: 300, y: 50, t: 5)
        let b = photo(2, x: 10, y: 50, t: 9)
        let c = photo(3, x: 10, y: 50, t: 2)   // the same place as b: by t
        let d = photo(4, x: 500, y: 10, t: 1)  // higher: first
        let e = photo(5, x: 0, y: 0, t: 1)     // the next page: after all of page 0
        let spoken = ItemAccessibility.spoken([entry(a), entry(b), entry(e, page: 1), entry(c), entry(d)], readOnly: false)
        XCTAssertEqual(spoken.map(\.eventId), [4, 3, 2, 1, 5].map { "item:\(id($0))" })
        // The input's order does not matter.
        let again = ItemAccessibility.spoken([entry(d), entry(e, page: 1), entry(c), entry(b), entry(a)], readOnly: false)
        XCTAssertEqual(again, spoken)
    }

    func testTheCanvasSeesReadOnlyAndArrivalChange() {
        let can = ItemAccessibility.spoken([entry(photo(1), arrived: false)], readOnly: false)
        let readOnly = ItemAccessibility.spoken([entry(photo(1), arrived: false)], readOnly: true)
        let arrived = ItemAccessibility.spoken([entry(photo(1), arrived: true)], readOnly: false)
        XCTAssertEqual(can[0].actions, [.open, .delete])
        XCTAssertEqual(readOnly[0].actions, [.open])
        XCTAssertNotEqual(can, readOnly, "read only beginning makes the canvas build its elements again")
        XCTAssertNotEqual(can, arrived, "the body arriving makes the canvas build its elements again")
    }

    // MARK: Actions (§3.13, §3.14)

    func testTheActionsInTheirOrder() {
        XCTAssertEqual(ItemAccessibility.actions(readOnly: false),
                       [.open, .up, .down, .left, .right, .bigger, .smaller, .delete])
        XCTAssertEqual(ItemAccessibility.actions(readOnly: true), [.open], "read only: open only")
        XCTAssertEqual(ItemSpokenAction.up.offset, CGVector(dx: 0, dy: -20))
        XCTAssertEqual(ItemSpokenAction.down.offset, CGVector(dx: 0, dy: 20))
        XCTAssertEqual(ItemSpokenAction.left.offset, CGVector(dx: -20, dy: 0))
        XCTAssertEqual(ItemSpokenAction.right.offset, CGVector(dx: 20, dy: 0))
        XCTAssertEqual(ItemSpokenAction.bigger.scale ?? 0, 1.2, accuracy: 1e-12)
        XCTAssertEqual(ItemSpokenAction.smaller.scale ?? 0, 1 / 1.2, accuracy: 1e-12)
        XCTAssertNil(ItemSpokenAction.open.offset)
        XCTAssertNil(ItemSpokenAction.delete.scale)
        XCTAssertNil(ItemSpokenAction.open.gatedAction, "opening and viewing are never stopped")
        XCTAssertEqual(ItemSpokenAction.up.gatedAction, .moveSelection)
        XCTAssertEqual(ItemSpokenAction.bigger.gatedAction, .moveSelection)
        XCTAssertEqual(ItemSpokenAction.delete.gatedAction, .deleteSelection)
    }

    func testTheElements() throws {
        let container = UIView(frame: CGRect(x: 0, y: 0, width: 800, height: 800))
        let items = [entry(pdf(1, page: 2), arrived: true)]
        let merged = ItemAccessibility.merged(events: [event], items: items, readOnly: false)
        var itemCalls: [(String, ItemSpokenAction)] = []
        var eventCalls: [(String, EventSpokenAction)] = []
        let elements = ItemAccessibility.elements(merged, zoom: 2, container: container,
                                                  values: ItemAccessibility.values(items), openName: "開く",
                                                  performEvent: { eventCalls.append(($0, $1)); return true },
                                                  performItem: { itemCalls.append(($0, $1)); return true })
        XCTAssertEqual(elements.count, 2)
        let eventElement = try XCTUnwrap(elements[0] as? EventSpokenElement, "an event keeps its own element")
        XCTAssertEqual(eventElement.eventId, "EV-1")
        let element = try XCTUnwrap(elements[1] as? ItemSpokenElement)
        XCTAssertEqual(element.itemId, id(1))
        XCTAssertEqual(element.accessibilityLabel, "PDF、旅程、3 ページ")
        XCTAssertEqual(element.accessibilityValue, "2 ページ目を表示")
        XCTAssertEqual(element.accessibilityIdentifier, "item.\(id(1))")
        XCTAssertEqual(element.accessibilityFrameInContainerSpace, CGRect(x: 20, y: 20, width: 200, height: 280))
        XCTAssertTrue(element.accessibilityTraits.contains(.button))
        let names = (element.accessibilityCustomActions ?? []).map(\.name)
        XCTAssertEqual(names, ["上へ動かす", "下へ動かす", "左へ動かす", "右へ動かす", "大きくする", "小さくする", "削除"])
        // Each custom action calls the screen once with the item's own id.
        for action in element.accessibilityCustomActions ?? [] {
            XCTAssertTrue(action.actionHandler?(action) ?? false)
        }
        XCTAssertEqual(itemCalls.map(\.1), [.up, .down, .left, .right, .bigger, .smaller, .delete])
        XCTAssertTrue(itemCalls.allSatisfy { $0.0 == id(1) })
        itemCalls = []
        XCTAssertTrue(element.accessibilityActivate())
        XCTAssertEqual(itemCalls.map(\.1), [.open], "the activation opens it")
        XCTAssertTrue(eventCalls.isEmpty, "an item's action never goes the events' way")
    }

    func testReadOnlyOpensOnly() throws {
        let container = UIView(frame: CGRect(x: 0, y: 0, width: 400, height: 400))
        let merged = ItemAccessibility.merged(events: [], items: [entry(photo(1))], readOnly: true)
        var calls: [ItemSpokenAction] = []
        let elements = ItemAccessibility.elements(merged, zoom: 1, container: container,
                                                  performEvent: { _, _ in XCTFail("no event"); return false },
                                                  performItem: { calls.append($1); return true })
        let element = try XCTUnwrap(elements.first as? ItemSpokenElement)
        XCTAssertEqual(element.actions, [.open])
        XCTAssertTrue((element.accessibilityCustomActions ?? []).isEmpty, "no move, no size, no delete")
        XCTAssertTrue(element.accessibilityActivate())
        XCTAssertEqual(calls, [.open], "opening and viewing stay")
    }

    // MARK: The screen (RI-18)

    /// RI-18: the app hands the items to the canvas through `eventSpoken` and gives them their own elements. Read where it is
    /// written, wherever the screen's half put it (the screen's `eventSpoken(…)`, or a hook of the canvas's wiring): some
    /// function of the app makes the items' entries with `ItemAccessibility.spoken(` or `.merged(` (ids `item:<id>`, the
    /// names, the order), a line that sets or passes the canvas's `eventSpoken` calls that function, and some code makes the
    /// elements with `ItemAccessibility.elements(`. Comments and strings do not count.
    func testTheScreenPutsTheItemsIntoEventSpoken() throws {
        let files = try appCode()
        var makers: Set<String> = []
        for code in files.values {
            for marker in ["ItemAccessibility.spoken(", "ItemAccessibility.merged("] {
                var from = code.startIndex
                while let found = code.range(of: marker, range: from..<code.endIndex) {
                    if let name = enclosingFunction(in: code, before: found.lowerBound) { makers.insert(name) }
                    from = found.upperBound
                }
            }
        }
        XCTAssertFalse(makers.isEmpty, "the items' entries are made with ItemAccessibility (item:<id>, names, order)")
        let reaches = files.values.contains { code in
            code.split(separator: "\n").contains { line in
                line.contains("eventSpoken") && makers.contains { line.contains($0 + "(") && !line.contains("func " + $0 + "(") }
            }
        }
        XCTAssertTrue(reaches, "the canvas's eventSpoken gets the items' entries (\(makers.sorted()))")
        XCTAssertTrue(files.values.contains { $0.contains("ItemAccessibility.elements(") },
                      "makeEventElements gives the items their names, value and actions")
    }

    /// The app's Swift files but this one's subject, as code only (comments and strings blanked), by path.
    private func appCode() throws -> [String: String] {
        let root = Self.repository.appendingPathComponent("Sources/TegakiCalendar")
        let walker = try XCTUnwrap(FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil))
        var out: [String: String] = [:]
        for case let url as URL in walker where url.pathExtension == "swift" && url.lastPathComponent != "ItemAccessibility.swift" {
            out[url.path] = String(WeekMemoSpanTests.codeOnly(try String(contentsOf: url, encoding: .utf8)))
        }
        XCTAssertGreaterThan(out.count, 50, "the app's sources were found")
        return out
    }

    /// The name of the last `func` declared before `index` (the function the code at `index` is in).
    private func enclosingFunction(in code: String, before index: String.Index) -> String? {
        guard let declared = code.range(of: "func ", options: .backwards, range: code.startIndex..<index) else { return nil }
        let name = code[declared.upperBound...].prefix { $0.isLetter || $0.isNumber || $0 == "_" }
        return name.isEmpty ? nil : String(name)
    }
}
