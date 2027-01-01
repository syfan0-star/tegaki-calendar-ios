import InkModel
import Layout
import PencilKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.10, §5.4 `CardInkPageTests`, RF-21, RF-42; role M): a card's margin as a page.
// - The pages and their cells: the day card `dc-YYYY-MM-DD` (cell `note`), an event card `ec-<32 hex>` (cell `note:YYYY-MM-DD`
//   of the event's start day, 0r-27) by the Kit's key (`CardPageKey`): no key before the event is saved (RF-42), the
//   calendar's own id when the external id is missing.
// - The margin in lu (K-4, RF-21): 1,000 lu wide whatever the card's width; a line keeps its lu at every width.
// - The page written back: through the one-page session's guard and the engine's save, `updatedAt` raised to
//   `max(updatedAt + 1, now)` at every step (約束 9), an update from iCloud taken in, 「全て消す」 throwing it away.
// - ↶ ↷ through `MarginUndoSurface` (the seam of role F's order) and what the order hears.
// - 「結び先の無い手書き」: an `ec-` page no event's key reaches (its external id changed) shows on its day.
// - The height (160〜210 pt, 80 pt steps, at most +480) and the lines dropped before the ledger (outside the margin).
// No window, no touches: the session runs over a live `SyncEngine` on a temporary store (as SpanSessionTests), the canvas's
// change is a `PKDrawing` handed to the model (CardMarginCanvasTests drives the real `PKCanvasView`).

/// A live engine over a temporary store whose waits never end within a test (the session's save is called by hand).
@MainActor
final class CardMarginBed {
    let directory: URL
    let store: InkPageStore
    let engine: SyncEngine
    nonisolated static let now = Date(timeIntervalSince1970: 1_790_000_000)
    nonisolated static let nowMs = 1_790_000_000_000

    init(_ name: String) throws {
        directory = FileManager.default.temporaryDirectory.appendingPathComponent("\(name)-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        store = InkPageStore(directory: directory)
        engine = SyncEngine(store: store, stateStore: SyncStateStore(fileURL: store.stateFileURL), database: InMemoryCloudDatabase(),
                            clock: { CardMarginBed.now }, sleep: { _ in try? await Task.sleep(for: .seconds(3600)) })
    }

    func tearDown() {
        try? FileManager.default.removeItem(at: directory)
    }

    func session(_ target: CardMarginTarget) -> CardMarginSession {
        CardMarginSession(target: target, sync: engine, sleep: { _ in try? await Task.sleep(for: .seconds(3600)) },
                          clock: { CardMarginBed.now })
    }

    func model(_ target: CardMarginTarget, nowMs: Int = CardMarginBed.nowMs) -> CardMarginModel {
        CardMarginModel(session: session(target), deviceId: "card-tests", nowMs: { nowMs })
    }

    /// A pen line of `count` points from `origin` (lu), written at `second` past `now`.
    static func pen(at origin: CGPoint, second: TimeInterval = 0, count: Int = 5) -> PKStroke {
        let points = (0..<count).map { i in
            PKStrokePoint(location: CGPoint(x: origin.x + CGFloat(i) * 4, y: origin.y + CGFloat(i)), timeOffset: TimeInterval(i) * 0.016,
                          size: CGSize(width: 3.5, height: 3.5), opacity: 1, force: 0.5, azimuth: 0, altitude: .pi / 2)
        }
        return PKStroke(ink: PKInk(.pen, color: .black),
                        path: PKStrokePath(controlPoints: points, creationDate: now.addingTimeInterval(second)), transform: .identity, mask: nil)
    }

    /// The canvas wrote one more line at `origin`.
    @discardableResult
    static func write(_ model: CardMarginModel, at origin: CGPoint, second: TimeInterval = 0) -> Bool {
        let drawing = PKDrawing(strokes: model.drawing().strokes + [pen(at: origin, second: second)])
        return model.take(model.screened(drawing, maxHeightLu: model.maxHeightLu(scale: 0.72, compact: false)) ?? drawing)
    }

    /// A stored stroke of `page`'s cell `cell` at (x, y) lu.
    static func stroke(_ id: String, cell: CellKey, x: CGFloat = 100, y: CGFloat = 40, t: Int = 1_789_000_000_000) -> InkStroke {
        let points = (0..<3).map { i in
            InkPoint(x: x + CGFloat(i) * 5, y: y + CGFloat(i), dtMs: i * 8, sizeW: 3.5, sizeH: 3.5, opacity: 1, force: 0.5, azimuth: 0, altitude: .pi / 2)
        }
        return InkStroke(id: id, cell: cell, tool: .pen, color: "#1f2937", t: t, points: points)
    }
}

@MainActor
final class CardInkPageTests: XCTestCase {
    private var bed: CardMarginBed!
    private let tokyo = TimeZone(identifier: "Asia/Tokyo")!
    private let d2 = DayKey(year: 2027, month: 3, day: 2)
    private let d5 = DayKey(year: 2027, month: 3, day: 5)

    override func setUp() async throws {
        bed = try CardMarginBed("CardInkPageTests")
    }

    override func tearDown() async throws {
        bed?.tearDown()
        bed = nil
    }

    private func event(_ external: String?, item: String = "item-1", repeats: Bool = false, saved: Bool = true,
                       start: DayKey? = nil, occurrence: Date = Date(timeIntervalSince1970: 1_803_945_600)) -> CardEventIdentity {
        CardEventIdentity(externalId: external, itemId: item, occurrenceDate: occurrence, timeZone: tokyo, allDay: false,
                          repeats: repeats, isSaved: saved, startDay: start ?? d2)
    }

    // MARK: - The pages and their cells

    func testTheDayCardWritesItsDayPageInTheNoteCell() {
        let target = CardMarginTarget.day(d2)
        XCTAssertEqual(target.pageId, "dc-2027-03-02")
        XCTAssertEqual(target.writeCell.raw, "note")
        XCTAssertEqual(target.kind, .day)
        XCTAssertEqual(CardPageKey.kind(of: target.pageId), .dayCard)
    }

    func testAnEventCardWritesItsKeyPageInTheCellOfItsStartDay() throws {
        let single = try XCTUnwrap(CardMarginTarget.event(event("ABC-123", start: d5), deviceTimeZone: tokyo))
        XCTAssertEqual(single.pageId, CardPageKey.eventCard(seriesExternalId: "ABC-123", occurrenceDay: nil), "an event that does not repeat: its id alone (0r-71)")
        XCTAssertEqual(single.writeCell.raw, "note:2027-03-05", "the cell of the event's start day (0r-27)")
        XCTAssertEqual(CardPageKey.kind(of: single.pageId), .eventCard)
        // 2027-03-02 09:00 in Tokyo is the occurrence of a repeating event: series id and day.
        let repeating = try XCTUnwrap(CardMarginTarget.event(event("SER/RID=1804032000", repeats: true), deviceTimeZone: tokyo))
        XCTAssertEqual(repeating.pageId, CardPageKey.eventCard(seriesExternalId: "SER", occurrenceDay: d2))
        XCTAssertEqual(repeating.writeCell.raw, "note:2027-03-02")
    }

    /// RF-42: an event being made has no key until it is saved; the calendar's own id stands in for a missing external id.
    func testNoKeyBeforeTheSaveAndTheItemIdWithoutAnExternalId() throws {
        XCTAssertNil(CardMarginTarget.event(event("ABC-123", saved: false), deviceTimeZone: tokyo), "not saved: no margin yet")
        XCTAssertNil(event("ABC-123", saved: false).key(deviceTimeZone: tokyo))
        let saved = try XCTUnwrap(CardMarginTarget.event(event("ABC-123"), deviceTimeZone: tokyo))
        XCTAssertEqual(saved.pageId, CardPageKey.eventCard(seriesExternalId: "ABC-123", occurrenceDay: nil))
        for missing in [nil, ""] as [String?] {
            let local = try XCTUnwrap(CardMarginTarget.event(event(missing, item: "LOCAL-9"), deviceTimeZone: tokyo))
            XCTAssertEqual(local.pageId, CardPageKey.eventCard(seriesExternalId: "LOCAL-9", occurrenceDay: nil), "\(String(describing: missing))")
        }
        XCTAssertNil(CardMarginTarget.event(event(nil, item: ""), deviceTimeZone: tokyo), "no id at all: no margin")
    }

    /// The day card's margin keeps no key of an event: moving the event changes neither page (K-2).
    func testMovingAnEventThatDoesNotRepeatKeepsItsMarginPage() throws {
        let before = try XCTUnwrap(CardMarginTarget.event(event("MOVE-1", start: d2), deviceTimeZone: tokyo))
        let after = try XCTUnwrap(CardMarginTarget.event(event("MOVE-1", start: d5, occurrence: Date(timeIntervalSince1970: 1_804_291_200)),
                                                         deviceTimeZone: tokyo))
        XCTAssertEqual(before.pageId, after.pageId, "the margin follows the event")
        XCTAssertNotEqual(before.writeCell, after.writeCell, "a new line goes into the new start day's cell")
    }

    // MARK: - The margin in lu (K-4, RF-21)

    func testTheLayoutIsOneThousandLuWideFromTheTopLeft() throws {
        let day = CardMarginLayout(target: .day(d2), page: InkPage.empty(pageId: "dc-2027-03-02"))
        XCTAssertEqual(day.cells.count, 1)
        let rect = try XCTUnwrap(day.cells[CardPageKey.dayNoteCell])
        XCTAssertEqual(rect.origin, .zero)
        XCTAssertEqual(rect.width, 1000)
        XCTAssertEqual(rect.width, CardPageKey.marginWidth)
        XCTAssertEqual(day.inkCell(forCenter: CGPoint(x: 999, y: 5000)), CardPageKey.dayNoteCell)
        XCTAssertFalse(day.growsWithInk(CardPageKey.dayNoteCell), "the margin grows by its own rule")
        // An event margin shows its lines of the other days too, at the same origin, and writes into today's start day.
        let target = try XCTUnwrap(CardMarginTarget.event(event("ABC-123", start: d5), deviceTimeZone: tokyo))
        var page = InkPage.empty(pageId: target.pageId)
        page.add(CardMarginBed.stroke("s-old", cell: CardPageKey.eventNoteCell(d2)))
        page.add(CardMarginBed.stroke("s-band", cell: CardPageKey.bandDayCell))
        let event = CardMarginLayout(target: target, page: page)
        XCTAssertEqual(Set(event.cells.keys), [CardPageKey.eventNoteCell(d5), CardPageKey.eventNoteCell(d2)], "not the band's cell")
        XCTAssertEqual(event.cells[CardPageKey.eventNoteCell(d2)]?.origin, .zero)
        XCTAssertEqual(event.inkCell(forCenter: CGPoint(x: 10, y: 10)), CardPageKey.eventNoteCell(d5))
    }

    /// RF-21: what the canvas draws (its drawing's coordinates are lu: the zoom is the card's scale) is kept in lu, the same at
    /// every card width, and drawn back at the same lu.
    func testALineIsKeptInLuWhateverTheCardsWidth() throws {
        let model = bed.model(.day(d2))
        XCTAssertTrue(CardMarginBed.write(model, at: CGPoint(x: 500, y: 100)))
        let stroke = try XCTUnwrap(model.session.page.liveStrokes.first)
        XCTAssertEqual(stroke.cell, CardPageKey.dayNoteCell)
        XCTAssertEqual(stroke.points.first?.x, 500, "lu, not points of a 720 pt card (360)")
        XCTAssertEqual(stroke.points.first?.y, 100)
        model.session.saveNow()
        for width in [720, 382] as [CGFloat] {
            let reopened = bed.model(.day(d2))
            let shown = try XCTUnwrap(reopened.drawing().strokes.first)
            XCTAssertEqual(shown.path.first.map { $0.location.applying(shown.transform).x }, 500, "width \(width): the same lu")
            XCTAssertEqual(CardPageKey.marginScale(cardWidth: width) * 1000, width, "only the scale changes")
        }
    }

    /// RF-21: a point of the card is lu × scale — the margin's canvas zooms by the card's width over 1,000 lu, so what a pen
    /// writes 360 pt from the left of a 720 pt card (190 pt of a 380 pt card) is kept at 500 lu.
    func testAPointOfTheCardIsItsLuTimesTheScale() throws {
        for width in [720, 380] as [CGFloat] {
            let model = bed.model(.day(d2))
            let scale = CardPageKey.marginScale(cardWidth: width)
            let coordinator = CardMarginCoordinator(model: model)
            let canvas = PKCanvasView(frame: CGRect(x: 0, y: 0, width: width, height: 210))
            coordinator.attach(canvas, settings: .init(scale: scale, height: 210, maxHeightLu: 690 / scale,
                                                       tool: .ink(InkPresets.defaultPen), allowFinger: false, readOnly: false))
            XCTAssertEqual(canvas.zoomScale, scale, accuracy: 1e-6, "width \(width)")
            XCTAssertEqual(canvas.contentSize.width, width, accuracy: 1e-6, "the margin is as wide as the card")
            let luX = (width / 2) / canvas.zoomScale
            canvas.drawing = PKDrawing(strokes: [CardMarginBed.pen(at: CGPoint(x: luX, y: 100))])
            coordinator.canvasViewDrawingDidChange(canvas)
            let stroke = try XCTUnwrap(model.session.page.liveStrokes.first)
            XCTAssertEqual(stroke.points.first?.x ?? 0, 500, accuracy: 0.01, "width \(width): lu, never points")
            coordinator.detach()
        }
    }

    func testAnEventMarginWritesIntoTheNoteCellOfTheStartDay() throws {
        let target = try XCTUnwrap(CardMarginTarget.event(event("ABC-123", start: d5), deviceTimeZone: tokyo))
        let model = bed.model(target)
        XCTAssertTrue(CardMarginBed.write(model, at: CGPoint(x: 200, y: 60)))
        XCTAssertEqual(model.session.page.liveStrokes.map(\.cell.raw), ["note:2027-03-05"])
        XCTAssertEqual(model.session.page.pageId, target.pageId)
    }

    // MARK: - Saving and `updatedAt` (約束 9)

    func testAStepIsSavedThroughTheGuardAndTheEngine() throws {
        let target = try XCTUnwrap(CardMarginTarget.event(event("SAVE-1"), deviceTimeZone: tokyo))
        let model = bed.model(target)
        XCTAssertTrue(CardMarginBed.write(model, at: CGPoint(x: 120, y: 40)))
        XCTAssertTrue(model.session.isDirty)
        model.session.saveNow()
        XCTAssertFalse(model.session.isDirty, "the guard passed the ec- page (G8) and the engine wrote it")
        XCTAssertEqual(bed.store.load(target.pageId).liveStrokeCount, 1)
        XCTAssertTrue(bed.store.allPageIds().contains(target.pageId))
    }

    /// 約束 9: `updatedAt` = max(updatedAt + 1, now) at every step — a page an hour ahead goes up by one, a page behind to now.
    func testEveryStepRaisesUpdatedAt() throws {
        let ahead = CardMarginBed.nowMs + 3_600_000
        var page = InkPage.empty(pageId: "dc-2027-03-02")
        page.add(CardMarginBed.stroke("s-1", cell: CardPageKey.dayNoteCell), at: ahead)
        try bed.store.save(page)
        let model = bed.model(.day(d2))
        XCTAssertEqual(model.session.page.updatedAt, ahead)
        XCTAssertTrue(CardMarginBed.write(model, at: CGPoint(x: 300, y: 200)))
        XCTAssertEqual(model.session.page.updatedAt, ahead + 1, "+ 1 past a clock that was ahead")
        XCTAssertTrue(model.undoStep())
        XCTAssertEqual(model.session.page.updatedAt, ahead + 2, "↶ is a step too")
        XCTAssertEqual(model.ledger.page.updatedAt, ahead + 2, "the ledger holds the same page")

        var behind = InkPage.empty(pageId: "dc-2027-03-05")
        behind.add(CardMarginBed.stroke("s-2", cell: CardPageKey.dayNoteCell), at: 1_789_000_000_000)
        try bed.store.save(behind)
        let later = CardMarginBed.nowMs + 500_000
        let second = bed.model(.day(d5), nowMs: later)
        XCTAssertTrue(CardMarginBed.write(second, at: CGPoint(x: 300, y: 200)))
        XCTAssertEqual(second.session.page.updatedAt, later, "now, past a page that was behind")
    }

    func testAnUpdateFromICloudIsTakenInAndShown() throws {
        let model = bed.model(.day(d2))
        XCTAssertTrue(CardMarginBed.write(model, at: CGPoint(x: 100, y: 50)))
        var shown: [Int] = []
        model.showDrawing = { shown.append($0.strokes.count) }
        var remote = InkPage.empty(pageId: "dc-2027-03-02")
        remote.add(CardMarginBed.stroke("from-ipad", cell: CardPageKey.dayNoteCell, y: 300))
        XCTAssertTrue(model.session.applyRemote(remote))
        model.refreshFromSession()
        XCTAssertEqual(shown, [2], "the canvas shows both lines")
        XCTAssertEqual(model.ledger.page.liveStrokeCount, 2)
        XCTAssertTrue(model.canUndo, "the history is kept")
        XCTAssertNotNil(model.inkBottom)
        XCTAssertGreaterThan(model.inkBottom ?? 0, 300)
    }

    func testAnUpdateWaitsWhileThePenIsDown() throws {
        let model = bed.model(.day(d2))
        var shown = 0
        model.showDrawing = { _ in shown += 1 }
        var remote = InkPage.empty(pageId: "dc-2027-03-02")
        remote.add(CardMarginBed.stroke("from-ipad", cell: CardPageKey.dayNoteCell))
        model.penTouched()
        XCTAssertTrue(model.session.applyRemote(remote))
        model.refreshFromSession()
        XCTAssertEqual(shown, 0, "never while the pen is down")
        model.penLifted()
        XCTAssertEqual(shown, 1)
        XCTAssertEqual(model.ledger.page.liveStrokeCount, 1)
    }

    /// 「全て消す」 and the account's switch throw the margin away unsaved and close it.
    func testClosingWithoutSavingWritesNothing() throws {
        let model = bed.model(.day(d2))
        var notes: [MarginUndoNote] = []
        model.onUndoNote = { notes.append($0) }
        XCTAssertTrue(CardMarginBed.write(model, at: CGPoint(x: 100, y: 50)))
        let epoch = model.session.one.epoch
        model.closeWithoutSaving()
        XCTAssertEqual(model.session.one.epoch, epoch + 1)
        XCTAssertFalse(bed.store.exists("dc-2027-03-02"), "nothing written")
        XCTAssertEqual(notes, [.stepped("dc-2027-03-02"), .closed("dc-2027-03-02")])
        XCTAssertFalse(CardMarginBed.write(model, at: CGPoint(x: 100, y: 90)), "a closed margin takes nothing")
        XCTAssertFalse(model.undoStep())
    }

    func testClosingSavesWhatChanged() throws {
        let model = bed.model(.day(d2))
        XCTAssertTrue(CardMarginBed.write(model, at: CGPoint(x: 100, y: 50)))
        model.close()
        XCTAssertEqual(bed.store.load("dc-2027-03-02").liveStrokeCount, 1)
        XCTAssertTrue(model.session.isClosed)
        XCTAssertNil(model.showDrawing)
    }

    // MARK: - ↶ ↷ (the seam of `SurfaceUndoOrder`)

    func testUndoAndRedoThroughTheSurface() throws {
        let model = bed.model(.day(d2))
        var notes: [MarginUndoNote] = []
        model.onUndoNote = { notes.append($0) }
        var shown: [Int] = []
        model.showDrawing = { shown.append($0.strokes.count) }
        let surface: any MarginUndoSurface = model
        XCTAssertEqual(surface.undoSurfaceId, "dc-2027-03-02")
        XCTAssertFalse(surface.canUndo)
        XCTAssertTrue(CardMarginBed.write(model, at: CGPoint(x: 100, y: 50)))
        XCTAssertTrue(CardMarginBed.write(model, at: CGPoint(x: 100, y: 150), second: 1))
        XCTAssertEqual(notes, [.stepped("dc-2027-03-02"), .stepped("dc-2027-03-02")], "one note per step")
        XCTAssertTrue(surface.undoStep())
        XCTAssertEqual(model.session.page.liveStrokeCount, 1)
        XCTAssertTrue(surface.canRedo)
        XCTAssertTrue(surface.redoStep())
        XCTAssertEqual(model.session.page.liveStrokeCount, 2)
        XCTAssertEqual(shown, [1, 2])
        XCTAssertEqual(notes.count, 2, "↶ ↷ are the order's own: no new note")
        model.close()
        XCTAssertEqual(notes.last, .closed("dc-2027-03-02"))
        XCTAssertFalse(surface.canUndo, "a closed margin is never undone unseen")
        XCTAssertFalse(surface.undoStep())
    }

    func testAnUndoWhileThePenIsDownWaitsForTheLift() throws {
        let model = bed.model(.day(d2))
        XCTAssertTrue(CardMarginBed.write(model, at: CGPoint(x: 100, y: 50)))
        model.penTouched()
        XCTAssertTrue(model.undoStep(), "taken, done at the lift")
        XCTAssertEqual(model.session.page.liveStrokeCount, 1)
        model.penLifted()
        XCTAssertEqual(model.session.page.liveStrokeCount, 0)
    }

    // MARK: - 「結び先の無い手書き」

    /// The external id changed (the calendar made the event anew): the old key's page is no event's any more and shows on its
    /// day; the new key's margin starts empty.
    func testAPageWhoseKeyNoEventHasShowsOnItsDay() throws {
        let old = event("OLD-ID", start: d2)
        let oldTarget = try XCTUnwrap(CardMarginTarget.event(old, deviceTimeZone: tokyo))
        let model = bed.model(oldTarget)
        XCTAssertTrue(CardMarginBed.write(model, at: CGPoint(x: 100, y: 50)))
        model.close()
        var dayPage = InkPage.empty(pageId: "dc-2027-03-02")
        dayPage.add(CardMarginBed.stroke("day-1", cell: CardPageKey.dayNoteCell))
        let pages = [bed.store.load(oldTarget.pageId), dayPage]
        XCTAssertTrue(CardInkPages.ids(forDay: d2, weekStart: .monday, table: ReliefDayTable(reading: pages)).contains(oldTarget.pageId),
                      "the day table finds it")
        XCTAssertEqual(margins(d2, pages).map(\.pageId), [oldTarget.pageId], "only ec- pages")
        XCTAssertEqual(margins(d5, pages), [])
        XCTAssertEqual(CardMarginOrphans.unlinked(margins(d2, pages), liveKeys: keys([old])), [], "bound")
        let renewed = event("NEW-ID", start: d2)
        XCTAssertEqual(CardMarginOrphans.unlinked(margins(d2, pages), liveKeys: keys([renewed])).map(\.pageId), [oldTarget.pageId],
                       "its key is no event's: 結び先の無い手書き")
        let newTarget = try XCTUnwrap(CardMarginTarget.event(renewed, deviceTimeZone: tokyo))
        XCTAssertNotEqual(newTarget.pageId, oldTarget.pageId)
        XCTAssertEqual(bed.model(newTarget).session.page.liveStrokeCount, 0, "the new key's margin starts empty")
        XCTAssertEqual(bed.store.load(oldTarget.pageId).liveStrokeCount, 1, "never erased nor moved (K-2)")
        let day = CardInkGroup(pageId: "dc-2027-03-02", source: .margin, strokes: [])
        XCTAssertEqual(CardMarginOrphans.unlinked([day] + margins(d2, pages), liveKeys: []).map(\.pageId), [oldTarget.pageId], "only events' margins")
        XCTAssertEqual(CardMarginOrphans.unlinked(margins(d2, pages), liveKeys: [], moved: [oldTarget.pageId]), [], "its event is on another day")
        XCTAssertEqual(CardMarginOrphans.unlinked(margins(d2, pages), liveKeys: [], moved: ["ec-else"]).map(\.pageId), [oldTarget.pageId])
    }

    /// The events' margins of `day` as the day card gathers them.
    private func margins(_ day: DayKey, _ pages: [InkPage]) -> [CardInkGroup] {
        CardInk.dayCard(day, pages: pages, opener: .none, weekStart: .monday).eventMargins
    }

    private func keys(_ events: [CardEventIdentity]) -> Set<String> {
        Set(events.compactMap { $0.key(deviceTimeZone: tokyo) })
    }

    /// A repeating event's occurrence keeps its margin through 「この回だけ」 (its id gets "/RID=…") on the same day.
    func testADetachedOccurrenceStaysBound() throws {
        let series = event("SERIES-7", repeats: true, start: d2)
        let detached = event("SERIES-7/RID=1804032000", repeats: true, start: d2)
        let target = try XCTUnwrap(CardMarginTarget.event(series, deviceTimeZone: tokyo))
        var page = InkPage.empty(pageId: target.pageId)
        page.add(CardMarginBed.stroke("r-1", cell: CardPageKey.eventNoteCell(d2)))
        XCTAssertEqual(margins(d2, [page]).count, 1)
        XCTAssertEqual(CardMarginOrphans.unlinked(margins(d2, [page]), liveKeys: keys([detached])), [])
    }

    // MARK: - The height and the lines dropped

    func testTheHeightGrowsInStepsOfEightyToFourHundredEightyMore() {
        XCTAssertEqual(CardMarginMetrics.base(.day, compact: false), 210)
        XCTAssertEqual(CardMarginMetrics.base(.day, compact: true), 160)
        XCTAssertEqual(CardMarginMetrics.base(.event, compact: false), 160)
        XCTAssertEqual(CardMarginMetrics.height(base: 160, inkBottom: nil), 160)
        XCTAssertEqual(CardMarginMetrics.height(base: 160, inkBottom: 148), 160, "12 pt left")
        XCTAssertEqual(CardMarginMetrics.height(base: 160, inkBottom: 148.5), 240, "closer: one step")
        XCTAssertEqual(CardMarginMetrics.height(base: 160, inkBottom: 228), 240)
        XCTAssertEqual(CardMarginMetrics.height(base: 160, inkBottom: 229), 320)
        XCTAssertEqual(CardMarginMetrics.height(base: 160, inkBottom: 5000), 640, "at most +480")
        XCTAssertEqual(CardMarginMetrics.height(base: 210, inkBottom: .nan), 210)
    }

    func testTheModelsHeightFollowsItsLinesAtTheCardsScale() throws {
        var page = InkPage.empty(pageId: "dc-2027-03-02")
        page.add(CardMarginBed.stroke("deep", cell: CardPageKey.dayNoteCell, y: 300))
        try bed.store.save(page)
        let model = bed.model(.day(d2))
        let bottom = try XCTUnwrap(model.inkBottom)
        XCTAssertEqual(model.height(scale: 0.72, compact: false), CardMarginMetrics.height(base: 210, inkBottom: bottom * 0.72))
        XCTAssertEqual(model.height(scale: 0.382, compact: true), CardMarginMetrics.height(base: 160, inkBottom: bottom * 0.382))
        XCTAssertEqual(model.maxHeightLu(scale: 0.5, compact: true), 1280, accuracy: 1e-9)
    }

    func testALineCentredOutsideTheMarginIsDroppedBeforeTheLedger() throws {
        let model = bed.model(.day(d2))
        let inside = CardMarginBed.pen(at: CGPoint(x: 100, y: 100))
        let right = CardMarginBed.pen(at: CGPoint(x: 1100, y: 100), second: 1)
        let below = CardMarginBed.pen(at: CGPoint(x: 100, y: 2000), second: 2)
        let drawing = PKDrawing(strokes: [inside, right, below])
        let kept = try XCTUnwrap(model.screened(drawing, maxHeightLu: 900))
        XCTAssertEqual(kept.strokes.count, 1)
        XCTAssertTrue(model.take(kept))
        XCTAssertEqual(model.session.page.liveStrokeCount, 1)
        XCTAssertNil(model.screened(model.drawing(), maxHeightLu: 900), "the ledger's own lines always stay")
    }

    func testAnItemEditOfTheOpenMarginGoesThroughItsSession() throws {
        let model = bed.model(.day(d2))
        let edited = model.session.applyLocalItemEdit(pageId: "dc-2027-03-02") { page in
            var out = page
            out.updatedAt += 7
            return out
        }
        XCTAssertNotNil(edited, "K-3: the margin's session takes the card's item edit")
        XCTAssertNil(model.session.applyLocalItemEdit(pageId: "dc-2027-03-05") { $0 }, "not its page")
        model.close()
        XCTAssertNil(model.session.applyLocalItemEdit(pageId: "dc-2027-03-02") { $0 }, "closed")
    }
}
