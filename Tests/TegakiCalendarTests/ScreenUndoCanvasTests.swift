import InkModel
import Layout
import PencilKit
import SwiftUI
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.10, §18.3 S8): `ScreenUndoLine` with the paper's real canvas, on the window and on the one page: in which
// order the canvas tells of its ink and of its history after ↶, and what the line makes of a ↶ that changed nothing (the step's line
// was deleted on another device meanwhile).

@MainActor
final class ScreenUndoCanvasTests: XCTestCase {
    private var bed: SessionTestBed!
    private var line: ScreenUndoLine!
    private var log: [String] = []
    private var undos = 0
    private var strokeClock: TimeInterval = 0
    private var onePage = InkPage.empty(pageId: "w-2026-11-16")
    private let nov16 = DayKey(year: 2026, month: 11, day: 16)
    private let w1116 = "w-2026-11-16"

    private struct Rig {
        let coordinator: InkCanvasView.Coordinator
        let container: InkCanvasContainerView
        let session: SpanSession?
    }

    override func setUp() async throws {
        bed = try SessionTestBed("ScreenUndoCanvasTests")
        line = ScreenUndoLine(uptime: { 50 })
        log = []
        undos = 0
        onePage = InkPage.empty(pageId: w1116)
    }

    override func tearDown() async throws {
        line = nil
        bed?.tearDown()
        bed = nil
    }

    private func settle() async {
        for _ in 0..<24 { await Task.yield() }
    }

    private func week() -> WeekPageLayout {
        WeekLayoutEngine.layout(WeekLayoutInput(focus: nov16, events: [], inkBottoms: [:], now: bed.now))
    }

    private func view(_ session: SpanSession?) -> InkCanvasView {
        let layout: any PageLayout = session?.layout ?? week()
        let paper = session.flatMap { $0.layout.pages[$0.focusSlot] as? WeekPageLayout } ?? week()
        var view = InkCanvasView(
            layout: layout, paper: .week(WeekPaperContent(layout: paper)), tool: .ink(InkPresets.defaultPen), allowFinger: false,
            page: session == nil ? Binding(get: { self.onePage }, set: { page in
                self.onePage = page
                self.log.append("ink")
                self.line.paperInk()
            }) : .constant(InkPage(pageId: layout.pageId)),
            initialScrollY: 0, onTap: { _, _ in }, onInkBoundsChanged: {}, undoTrigger: undos, redoTrigger: 0, onViewportChange: { _ in },
            span: session, sleep: { _ in })
        view.onHistoryChanged = { [weak self] canUndo, canRedo in
            self?.log.append("history")
            self?.line.paperHistory(canUndo: canUndo, canRedo: canRedo)
        }
        return view
    }

    private func start(joined: Bool) async throws -> Rig {
        var session: SpanSession?
        if joined {
            try bed.store.save(bed.page(w1116, ["stored"]))
            let made = bed.session(focus: nov16)
            await made.prefetch()
            made.onOwnInk = { [weak self] _ in
                self?.log.append("ink")
                self?.line.paperInk()
            }
            session = made
        }
        let view = view(session)
        let coordinator = InkCanvasView.Coordinator(parent: view)
        let container = joined ? InkCanvasContainerView(paperView: PaperView(content: view.paper), canvasView: InkBandCanvasView())
            : InkCanvasContainerView(paperView: PaperView(content: view.paper))
        coordinator.attach(container)
        container.frame = CGRect(x: 0, y: 0, width: 834, height: 955)
        container.layoutSubviews()
        await settle()
        return Rig(coordinator: coordinator, container: container, session: session)
    }

    /// The person's line, told by PencilKit.
    private func write(_ rig: Rig) {
        strokeClock += 1
        let layout = rig.coordinator.ledger.layout
        let origin = rig.session.map { $0.origin(ofPage: w1116) ?? 0 } ?? 0
        let at = CGPoint(x: origin + 300 + CGFloat(strokeClock) * 40, y: 400)
        XCTAssertTrue(CGRect(origin: .zero, size: layout.size).contains(at))
        let points = (0..<5).map { i in
            PKStrokePoint(location: CGPoint(x: at.x + CGFloat(i) * 6, y: at.y), timeOffset: TimeInterval(i) * 0.01, size: CGSize(width: 3.5, height: 3.5),
                          opacity: 1, force: 0.5, azimuth: 0, altitude: .pi / 2)
        }
        let stroke = PKStroke(ink: PKInk(.pen, color: .black),
                              path: PKStrokePath(controlPoints: points, creationDate: Date(timeIntervalSince1970: 1_790_000_000 + strokeClock)))
        let canvas = rig.container.canvasView
        canvas.drawing = PKDrawing(strokes: canvas.drawing.strokes + [stroke])
        rig.coordinator.canvasViewDrawingDidChange(canvas)
    }

    /// The screen's ↶ and the update that brings it to the canvas.
    private func undo(_ rig: Rig) {
        if line.takesUndo() { return }
        undos += 1
        rig.coordinator.update(from: view(rig.session))
    }

    private func live(_ rig: Rig) -> [String] {
        rig.session?.page(w1116)?.liveStrokeIds.filter { $0 != "stored" } ?? onePage.liveStrokeIds
    }

    /// The page's own lines `ids` deleted on another device.
    private func deleteElsewhere(_ ids: [String], _ rig: Rig) async throws {
        XCTAssertFalse(ids.isEmpty)
        let left = live(rig).filter { !ids.contains($0) }
        if let session = rig.session {
            var page = try XCTUnwrap(session.page(w1116))
            page.remove(ids: ids, at: 1_790_000_900_000)
            page.updatedAt = 1_790_000_900_000
            session.remoteUpdated(page)
        } else {
            onePage.remove(ids: ids, at: 1_790_000_900_000)
            onePage.updatedAt = 1_790_000_900_000
        }
        await settle()
        rig.coordinator.update(from: view(rig.session))
        await settle()
        XCTAssertEqual(live(rig), left)
    }

    /// ↶ takes the line back, and its ink is the answer: not something new, so ↷ of the line keeps it.
    func testTheCanvasAnswersAnUndoWithItsInk() async throws {
        for joined in [true, false] {
            line = ScreenUndoLine(uptime: { 50 })
            let rig = try await start(joined: joined)
            write(rig)
            await settle()
            write(rig)
            await settle()
            XCTAssertEqual(live(rig).count, 2, "joined \(joined)")
            XCTAssertEqual(line.book.order.done, [.paper, .paper])
            log = []
            undo(rig)
            await settle()
            XCTAssertEqual(live(rig).count, 1, "joined \(joined)")
            XCTAssertEqual(log, ["ink", "history"], "joined \(joined)")
            XCTAssertEqual(line.book.order.done, [.paper])
            XCTAssertEqual(line.book.order.undone, [.paper], "joined \(joined)")
            write(rig)
            await settle()
            XCTAssertEqual(line.book.order.done, [.paper, .paper], "joined \(joined): a new line")
            XCTAssertEqual(line.book.order.undone, [])
        }
    }

    /// The step's line was deleted on another device: ↶ changes nothing, and the next line the person writes, at once after it, is the
    /// newest of the line all the same. An older step is there, so the history is not empty (then every ask goes with it).
    func testAnUndoThatChangedNothingIsNotKeptForTheNextLine() async throws {
        for joined in [true, false] {
            line = ScreenUndoLine(uptime: { 50 })
            onePage = InkPage.empty(pageId: w1116)
            let rig = try await start(joined: joined)
            write(rig)
            await settle()
            let first = live(rig)
            write(rig)
            await settle()
            XCTAssertEqual(line.book.order.done, [.paper, .paper], "joined \(joined)")
            try await deleteElsewhere(live(rig).filter { !first.contains($0) }, rig)
            XCTAssertTrue(rig.coordinator.ledger.canUndo, "the step of the deleted line stays")
            log = []
            undo(rig)
            await settle()
            XCTAssertEqual(live(rig), first, "joined \(joined): nothing changed")
            // The one page is handed on after every ↶, so it answers itself; the window tells its ink only when there is some.
            XCTAssertEqual(log, joined ? ["history"] : ["ink", "history"], "joined \(joined)")
            XCTAssertTrue(rig.coordinator.ledger.canUndo, "the older line's step")
            write(rig)
            await settle()
            XCTAssertEqual(live(rig).count, 2)
            XCTAssertEqual(line.book.order.done, [.paper, .paper], "joined \(joined)")
            XCTAssertEqual(line.book.order.undone, [], "joined \(joined)")
        }
    }
}
