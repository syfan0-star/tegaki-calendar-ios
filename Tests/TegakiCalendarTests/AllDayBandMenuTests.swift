import Layout
import XCTest
@testable import TegakiCalendar

/// 1.5 (docs/R1_5_CONTRACT.md §5.5 (the S row `AllDayBandMenuTests`), §3.8, §3.9, 0i-11, 0i-12, 0i-48): the week's and the
/// day's all-day band gets a long-press menu on its bars (SwiftUI's `.contextMenu`), and nothing else of the band changes.
/// - The items (`EventDragController.bandMenu`): an event of the person's own writable calendar has 「開く」「複製」「削除」, an
///   invitation and a calendar that cannot be changed 「開く」 only, an event with attendees 「開く」「複製」 (the all-day rule
///   never takes an item away). The facts are read once per reload of the events, not on every scroll.
/// - Read only: 「複製」 stops with `.createEvent`, 「削除」 with `.deleteEvent`, 「開く」 is never stopped; the band's
///   「複製」 selects nothing (the band has no selection).
/// - The tap is today's `onBarTap` and the spoken words today's `barLabel`; without `barMenu` (the default) no menu at all.
@MainActor
final class AllDayBandMenuTests: XCTestCase {
    private typealias F = EventDragFixture

    private func rig(_ facts: [EventFacts], readOnly: Bool = false) -> (EventDragController, EventDragFakeModel, () -> [EventDragEffect]) {
        let model = EventDragFakeModel()
        for item in facts { model.store[item.layoutId] = item }
        let controller = EventDragController(model: model, clock: EventDragFakeClock(), haptics: EventDragFakeHaptics(), calendar: F.calendar,
                                             words: LayoutWords.of(.ja))
        controller.readOnly = readOnly
        var effects: [EventDragEffect] = []
        controller.onEffect = { effects.append($0) }
        return (controller, model, { effects })
    }

    private let own = F.facts("own", start: F.at(7, 0), end: F.at(8, 0), allDay: true)
    private let invited = F.facts("inv", start: F.at(7, 0), end: F.at(8, 0), allDay: true, invited: true)
    private let readOnlyCalendar = F.facts("ro", start: F.at(7, 0), end: F.at(8, 0), allDay: true, writable: false)
    private let attendees = F.facts("att", start: F.at(7, 0), end: F.at(9, 0), allDay: true, attendees: true)

    func testTheItems() {
        let (controller, _, _) = rig([own, invited, readOnlyCalendar, attendees])
        XCTAssertEqual(controller.bandMenu(for: own.layoutId), [.open, .duplicate, .delete])
        XCTAssertEqual(controller.bandMenu(for: invited.layoutId), [.open], "an invitation: 「開く」 only (removing it may tell the organiser)")
        XCTAssertEqual(controller.bandMenu(for: readOnlyCalendar.layoutId), [.open])
        XCTAssertEqual(controller.bandMenu(for: attendees.layoutId), [.open, .duplicate])
        XCTAssertEqual(controller.bandMenu(for: "gone@1"), [], "gone: no menu")
        // The same answer as the finger's menu and VoiceOver's (`EventMoveRules.menu`).
        for facts in [own, invited, readOnlyCalendar, attendees] {
            XCTAssertEqual(controller.bandMenu(for: facts.layoutId),
                           EventMoveRules.menu(for: EventMoveRules.canDrag(facts, calendar: F.calendar), readOnly: false))
        }
    }

    func testTheFactsAreReadOncePerReload() {
        let (controller, model, _) = rig([own])
        _ = controller.bandMenu(for: own.layoutId)
        _ = controller.bandMenu(for: own.layoutId)
        _ = controller.bandMenu(for: own.layoutId)
        XCTAssertEqual(model.factsCalls, 1, "the band is drawn again on every scroll")
        model.revision += 1
        _ = controller.bandMenu(for: own.layoutId)
        XCTAssertEqual(model.factsCalls, 2, "read again after a reload")
    }

    func testReadOnlyAndTheChoices() {
        let (stopped, stoppedModel, stoppedEffects) = rig([own], readOnly: true)
        XCTAssertEqual(stopped.bandMenu(for: own.layoutId), [.open, .duplicate, .delete], "read only shows the same items")
        stopped.bandChose(.duplicate, eventId: own.layoutId)
        stopped.bandChose(.delete, eventId: own.layoutId)
        stopped.bandChose(.open, eventId: own.layoutId)
        XCTAssertEqual(stoppedEffects(), [.blocked(.createEvent), .blocked(.deleteEvent), .openEditor(own.layoutId)])
        XCTAssertTrue(stoppedModel.duplicates.isEmpty)
        XCTAssertNil(stopped.deleteQuestion)

        let (controller, model, effects) = rig([own])
        controller.bandChose(.duplicate, eventId: own.layoutId)
        XCTAssertEqual(model.duplicates, [own.layoutId])
        XCTAssertNil(controller.selection, "the band has no selection")
        XCTAssertEqual(controller.undoFrame?.kind, .duplicate)
        let toasts: [EventDragNotice] = effects().compactMap { effect -> EventDragNotice? in
            if case .toast(let notice, _) = effect { return notice }
            return nil
        }
        XCTAssertEqual(toasts, [.duplicated])
        controller.bandChose(.delete, eventId: own.layoutId)
        XCTAssertEqual(controller.deleteQuestion, EventDragController.DeleteQuestion(eventId: own.layoutId, recurring: false, stage: .confirm),
                       "「削除」 asks first")
        XCTAssertTrue(model.deletes.isEmpty)
    }

    /// The tap and the spoken words are 1.4.4's; the menu is one modifier on the bar's button; without `barMenu` none.
    func testTheTapAndTheSpokenWordsStay() throws {
        let bar = AllDayBandBar(eventId: "e", title: "Trip", colorHex: "#2563eb", lane: 0, startCol: 0, endCol: 1, continuesLeft: false,
                                continuesRight: false, minX: 64, maxX: 400)
        XCTAssertEqual(AllDayBandView.barLabel(bar), L.format("allday.bar.spoken", "Trip"))
        let band = AllDayBandLayout(kind: .week, days: (5...11).map { F.day($0) }, tones: Array(repeating: .normal, count: 7), paperWidth: 1_400,
                                    gutter: 64, columnMinX: (0..<7).map { 64 + CGFloat($0) * 190 }, columnWidth: 190, laneCount: 1, bars: [bar],
                                    todayColumn: nil)
        let plain = AllDayBandView(band: band, viewport: PaperViewport(offsetX: 0, zoom: 0.5, width: 700), pageHeight: 400,
                                   onBarTap: { _ in }, onColumnTap: { _ in })
        XCTAssertNil(plain.barMenu, "no menu unless the screen gives the items")

        let repository = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let source = try String(contentsOf: repository.appendingPathComponent("Sources/TegakiCalendar/Views/AllDayBandView.swift"), encoding: .utf8)
        let flat = source.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }.joined(separator: " ")
        func count(_ text: String) -> Int { flat.components(separatedBy: text).count - 1 }
        let barView = try XCTUnwrap(flat.components(separatedBy: "private func barView(").dropFirst().first?
            .components(separatedBy: "// MARK: - Helpers").first, "the bar's view")
        XCTAssertEqual(barView.components(separatedBy: "return Button { onBarTap(bar.eventId) } label: {").count - 1, 1, "the tap is 1.4.4's")
        XCTAssertEqual(barView.components(separatedBy: ".buttonStyle(.plain) .modifier(BandBarMenu(eventId: bar.eventId, items: barMenu, title: menuTitle, onChoose: onBarMenu)) .accessibilityLabel(Self.barLabel(bar))").count - 1, 1,
                       "one menu, then 1.4.4's spoken words")
        XCTAssertEqual(count(".contextMenu {"), 1, "the only menu of the band")
        XCTAssertEqual(count("onBarTap("), 1)
    }
}
