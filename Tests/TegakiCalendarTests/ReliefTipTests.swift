import Layout
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §3.16 11, 0r-38, RF-25; int3): the one-time tip: what it says, when it comes and that it comes once.
@MainActor
final class ReliefTipTests: XCTestCase {
    private let slab = (rect: CGRect(x: 10, y: 20, width: 60, height: 40), level: ReliefLevel.two)

    func testNeverInThePhotosAndTheTests() {
        XCTAssertTrue(ReliefTip.mayShow(drawn: true, screenshot: false, testHost: false))
        XCTAssertFalse(ReliefTip.mayShow(drawn: false, screenshot: false, testHost: false), "no slab on the paper")
        XCTAssertFalse(ReliefTip.mayShow(drawn: true, screenshot: true, testHost: false))
        XCTAssertFalse(ReliefTip.mayShow(drawn: true, screenshot: false, testHost: true))
    }

    /// The pull is told only where a finger pulled up does not write.
    func testTheWords() {
        XCTAssertNotNil(ReliefTip(fingerWrites: false).message)
        XCTAssertNil(ReliefTip(fingerWrites: true).message)
        XCTAssertNil(ReliefTip.pullWords(fingerWrites: true))
        XCTAssertEqual(ReliefTip.pressWords, L.text("relief.tip.press"))
        XCTAssertEqual(ReliefTip.pullWords(fingerWrites: false), L.text("relief.tip.pull"))
        XCTAssertEqual(ReliefTip(fingerWrites: true).id, ReliefTip(fingerWrites: false).id, "one tip whatever its words")
    }

    private func guide(new: Bool = true, waits: @escaping (TimeInterval) -> Void = { _ in }) -> (ReliefTipGuide, () -> Int) {
        let guide = ReliefTipGuide()
        var forgotten = 0
        guide.sleep = { waits($0); await Task.yield() }
        guide.isNew = { _ in new }
        guide.forget = { _ in forgotten += 1 }
        return (guide, { forgotten })
    }

    func testItComesOnceOnACalmPaperAndTheSlabNods() async {
        var seen: [Bool] = []
        var nods: [CGRect] = []
        var waits: [TimeInterval] = []
        var tip: ReliefTip?
        weak var shown: ReliefTipGuide?
        let (guide, forgotten) = guide { waits.append($0); if $0 == ReliefTipGuide.shown { tip = shown?.tip } }
        shown = guide
        await guide.offer(fingerWrites: false, calm: { seen.append(true); return seen.count > 2 }, place: { self.slab }, nod: { rect, _ in nods.append(rect) })
        XCTAssertEqual(waits, [ReliefTipGuide.wait, ReliefTipGuide.wait, ReliefTipGuide.wait, ReliefTipGuide.shown], "it waits while something is in the way")
        XCTAssertEqual(tip?.fingerWrites, false)
        XCTAssertEqual(nods, [slab.rect])
        XCTAssertNil(guide.tip, "its time is over")
        XCTAssertEqual(forgotten(), 1)
        await guide.offer(fingerWrites: false, calm: { true }, place: { self.slab }, nod: { rect, _ in nods.append(rect) })
        XCTAssertEqual(nods.count, 1, "never again")
    }

    func testNoTipWithoutASlabNorASecondTime() async {
        var nods = 0
        let (empty, _) = guide()
        await empty.offer(fingerWrites: false, calm: { true }, place: { nil }, nod: { _, _ in nods += 1 })
        XCTAssertNil(empty.tip)
        await empty.offer(fingerWrites: false, calm: { true }, place: { self.slab }, nod: { _, _ in nods += 1 })
        XCTAssertEqual(nods, 1, "the next page has one")
        let (old, _) = guide(new: false)
        await old.offer(fingerWrites: false, calm: { true }, place: { self.slab }, nod: { _, _ in nods += 1 })
        XCTAssertEqual(nods, 1, "seen on an earlier launch")
        let (opened, forgotten) = guide()
        opened.cardOpened()
        XCTAssertEqual(forgotten(), 1)
        await opened.offer(fingerWrites: false, calm: { true }, place: { self.slab }, nod: { _, _ in nods += 1 })
        XCTAssertEqual(nods, 1, "who opened a card needs none")
    }

    func testTheScreenWiresIt() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let raw = try String(contentsOf: root.appendingPathComponent("Sources/TegakiCalendar/Views/CalendarRootScreen.swift"), encoding: .utf8)
        let code = raw.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        for line in ["ReliefTipCard(guide: reliefTip)", "{ await reliefOfferTip() }", "guard reliefTipMayShow else { return }",
                     "if flipCard.isShown, reliefTipMayShow { reliefTip.cardOpened() }", "screenshot: ScreenshotMode.isActive, testHost: SyncEngine.isTestHost)"] {
            XCTAssertTrue(code.contains(line), line)
        }
    }
}
