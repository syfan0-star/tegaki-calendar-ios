import Access
import CoreGraphics
import CryptoKit
import DayKit
import InkModel
import Layout
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §2.1, §5.2 rows 1, 21 and 22, §5.4 ReliefWiringTests; RF-49, 0r-66, 0r-73, L295 2 and 3; role F): the
// relief's wiring. Read from the screen's source in code only (comments and strings blanked, whitespace made one space, as
// 1.7's `ItemWiringTests`): one `.withRelief(` per canvas, between the events and the items (never between the items and the
// `.id`), and none of the four R8-1 properties as an argument of the screen's calls (the frozen `ZoomFitWiringTests` counts how
// those calls end). On the value: `withRelief` sets the four properties and composes `tapLeavesPage`, `onTap`, `eventSpoken`
// and `makeEventElements` in the contract's order; hold then up is off while read only and with 「指でも書く」 on.

@MainActor
final class ReliefWiringTests: XCTestCase {
    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private static func code(_ relative: String) throws -> String {
        let text = try String(contentsOf: repository.appendingPathComponent(relative), encoding: .utf8)
        return String(WeekMemoSpanTests.codeOnly(text)).split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    private static func count(_ needle: String, in code: String) -> Int {
        code.components(separatedBy: needle).count - 1
    }

    private static let screen = "Sources/TegakiCalendar/Views/CalendarRootScreen.swift"

    func testTheScreenChainsTheReliefBetweenTheEventsAndTheItems() throws {
        let code = try Self.code(Self.screen)
        XCTAssertEqual(Self.count(".withRelief(", in: code), 2, "both canvases")
        XCTAssertEqual(Self.count(".withEvents(", in: code), 2)
        XCTAssertEqual(Self.count(".withItems(itemCanvas)", in: code), 2)
        for chain in ["makeEventElements: makeEventElements ) .withRelief(reliefCanvas(smallScreen: smallScreen, joined: false)) .withItems(itemCanvas) .id(canvasIdentity)",
                      "makeEventElements: makeEventElements ) .withRelief(reliefCanvas(smallScreen: smallScreen, joined: true)) .withItems(itemCanvas) .id(span.id)"] {
            XCTAssertTrue(code.contains(chain), chain)
        }
        XCTAssertFalse(code.contains(".withItems(itemCanvas) .withRelief("), "never after the items")
    }

    /// The two places of the calendar the relief reads beside, unchanged (§5.4; review R2): the screen's `openEdit(eventId:)`
    /// (「編集」 of a card goes through it) and what the finger's writes know of an event, `EventFacts` (the card's facts are
    /// their own type). The text in code only is pinned by its SHA-256: of 1.7's V (1f3ae653).
    func testOpenEditAndTheEventsFactsAreAsTheyWere() throws {
        let screen = try Self.code(Self.screen)
        XCTAssertEqual(try Self.sha256(Self.block("private func openEdit(eventId: String) {", in: screen)), "07796dc17968d688bdb3b7a0663f53d0b5b641bea932fb1083728c182b6b17b0")
        let rules = try Self.code("Sources/TegakiCalendar/Calendar/EventMoveRules.swift")
        XCTAssertEqual(try Self.sha256(Self.block("struct EventFacts: Equatable, Sendable {", in: rules)), "295d98b62c80168d14cb62cc92342977b22016d76e7e97a4c364e9b74e2adedb")
    }

    /// A card over the paper is to 1.7's items what a sheet is: a tap on an item that still waits for its ink opens nothing over it
    /// (docs/R1_7_CONTRACT.md §3.4), whatever opened the card.
    func testACardEndsATapThatWaitsForItsInk() throws {
        let screen = try Self.code(Self.screen)
        let observers = try Self.block("private func itemObservers() -> some View {", in: screen)
        XCTAssertTrue(observers.contains(".onChange(of: flipCard.isShown) { if flipCard.isShown { itemDrag.leaveForScreen() } }"))
        let spoken = try Self.block("private func reliefDaySpoke(_ day: DayKey, _ action: DaySpokenAction, from: CGRect?, joined: Bool) -> Bool {", in: screen)
        XCTAssertTrue(spoken.contains("eventDrag.cancelForScreen() itemDrag.leaveForScreen()"))
    }

    /// The finger's long press asks the card (0r-135) and the window's watch of the Pencil, for as long as the palm's rule counts. What opens
    /// or sinks a slab stays off until the card is gone (one card at a time).
    func testTheLongPressWaitsOnlyForACardThatStays() throws {
        let screen = try Self.code(Self.screen)
        let mode = try Self.block("private var eventPressMode: EventPressMode {", in: screen)
        XCTAssertTrue(mode.contains("let card = flipCard.state.stopsPress(pencilWrites: pencilRecency.pencilWrites(within: EventPress.palmHold))"), mode)
        XCTAssertTrue(mode.contains("covered: sheetIsUp || showAccountChange || eventMirror.asking || card, overlayTool:"), mode)
        XCTAssertFalse(mode.contains("isShown"), mode)
        let covered = try Self.block("private var reliefCovered: Bool {", in: screen)
        XCTAssertTrue(covered.contains("sheetIsUp || showAccountChange || eventMirror.asking || flipCard.isShown"), covered)
    }

    /// A day's card asks which page the finger was on (0r-137, `ReliefWindowLeakTests`). The face made in the double tap's wait while a finger
    /// writes too: with the point of that very tap, not of the one before; then the canvas's own last point stands again.
    func testTheFaceIsMadeWithThePageUnderTheFinger() throws {
        let screen = try Self.code(Self.screen)
        let values = try Self.block("private func reliefCardValues(of subject: ReliefCardSubject, step: @escaping (CardStep) -> Void) -> ReliefCardValues {", in: screen)
        XCTAssertTrue(values.contains("opener: Self.reliefOpener(subject, on: paths.path != .onePage ? paths.span?.layout : nil, tapped: flipCard.anchor?.paper, screen: (kind, pageId), weekStart: weekStart),"), values)
        let arrived = try Self.block("private func reliefWindowArrived(_ window: UIWindow) {", in: screen)
        XCTAssertTrue(arrived.contains("let last = card.anchor defer { card.anchor = last } let subject: ReliefCardSubject?"), arrived)
        let tapped = try Self.block("private func reliefTapped(at point: CGPoint, in window: UIWindow) -> ReliefCardSubject? {", in: screen)
        XCTAssertFalse(tapped.contains("anchor"), tapped)
    }

    /// The card's own motion may run at 120 Hz on an iPhone only with this key in the app's Info.plist (§3.4, 0r-61, RF-47).
    // MARK: The dot of a tap that opened a card before its ink came (§3.2)

    /// A stroke as the canvas tells it: its ink reaches the page and the items' controller hears of it (`noteOwnInk`); `ago` s old, `dx` lu long.
    private func ink(_ rig: ItemDragRig, on page: any PageLayout, at: CGPoint, dx: CGFloat = 0, ago: TimeInterval) throws -> String {
        let grid = try XCTUnwrap(page.cells[.grid])
        let points = [at.x, at.x + dx].enumerated().map { i, x in
            InkPoint(x: x - grid.minX, y: at.y - grid.minY, dtMs: i * 60, sizeW: 3.5, sizeH: 3.5, opacity: 1, force: 1, azimuth: 0, altitude: 1)
        }
        let stroke = InkStroke(cell: .grid, tool: .pen, color: "#dc2626", t: Int(InkPage.itemClock(rig.clock.now.addingTimeInterval(-ago))), dev: "rig",
                               points: points)
        rig.pages[page.pageId]?.strokes[stroke.id] = stroke
        rig.controller.noteOwnInk()
        return stroke.id
    }

    /// The day page tells of a tap before PencilKit hands its ink over, a busy device does on every page: the card is open, the dot goes when it
    /// comes (the other devices take it away too), and what the person wrote stays.
    func testADotThatComesAfterItsCardGoes() throws {
        let day = ItemHitTests.dayLayout(14), plan = SpanPlan(kind: .day, weekStart: .monday, deviceClass: .iPad11, orientation: .portrait)
        let centre = plan.index(containing: day.day)
        let window = SpanLayout(pages: (13...15).map { ItemHitTests.dayLayout($0) }, plan: plan, firstIndex: centre - 1)
        for (layout, page, x) in [(day, day, 0), (window, window.pages[2], window.origin(ofSlot: 2))] as [(any PageLayout, any PageLayout, CGFloat)] {
            for late in [0.1, 0.6, 0.9] {
                let what = "\(layout.pageId), \(late) s late"
                let rig = ItemDragRig(layout: layout, pages: (layout as? SpanLayout)?.pages.map { InkPage(pageId: $0.pageId) } ?? [InkPage(pageId: page.pageId)])
                let place = CGPoint(x: 200, y: 600)
                let old = try ink(rig, on: page, at: CGPoint(x: 206, y: 604), ago: 3), line = try ink(rig, on: page, at: CGPoint(x: 190, y: 590), dx: 60, ago: 2)
                rig.controller.penDown()
                rig.clock.advance(0.06)
                rig.controller.takeLateDot(at: CGPoint(x: place.x + x, y: place.y), zoom: 0.5)
                rig.controller.leaveForScreen() // the card is shown
                rig.clock.advance(late)
                let dot = try ink(rig, on: page, at: CGPoint(x: place.x + 2, y: place.y - 1), dx: 1, ago: late + 0.06)
                rig.clock.advance(0.4)
                XCTAssertEqual(rig.pages[page.pageId].map { Set($0.strokes.keys) }, [old, line], what)
                XCTAssertNotNil(rig.pages[page.pageId]?.deleted[dot], what)
                XCTAssertEqual(rig.writes, [page.pageId], what)
                XCTAssertNil(rig.controller.presentation, what)
                XCTAssertEqual(rig.clock.waiting, 0, what)
            }
        }
    }

    /// 1.9: on the day's page two taps in one place on an item are told as one, as the second lifts: the item opens and both dots go, an older
    /// one stays.
    func testBothDotsOfTwoTapsToldAsOneGo() throws {
        let day = ItemHitTests.dayLayout(14)
        let photo = PaperItem(id: ItemHitTests.id(1), kind: .photo, cell: "grid", rect: CGRect(x: 100, y: 200, width: 200, height: 150), t: 1_790_000_000_000,
                              dev: "tests", day: day.day.description, img: String(repeating: "a", count: 64), iw: 400, ih: 300, ib: 1_000)
        for again in [true, false] {
            let page = PaperItemEdit.add(photo.jsonValue, id: photo.id, to: InkPage(pageId: day.pageId), now: photo.t)
            let rig = ItemDragRig(layout: day, pages: [page])
            let rect = try XCTUnwrap(rig.controller.placements().last).rect, center = CGPoint(x: rect.midX, y: rect.midY)
            let old = try ink(rig, on: day, at: center, dx: 1, ago: 1.5), first = try ink(rig, on: day, at: center, dx: 1, ago: 0.6)
            _ = try ink(rig, on: day, at: CGPoint(x: center.x + 3, y: center.y), dx: 1, ago: 0.1)
            rig.controller.tappedAgain = { again }
            rig.controller.tapAfterInk(at: center, zoom: 1, wait: 0)
            XCTAssertNotNil(rig.controller.presentation)
            XCTAssertEqual(rig.pages[day.pageId].map { Set($0.strokes.keys) }, again ? [old] : [old, first])
        }
    }

    /// Nothing is taken when the tap's ink had come (the canvas has taken it), when the touch drew a line, or when no ink comes at all.
    func testOnlyTheTapsOwnLateDotGoes() throws {
        let day = ItemHitTests.dayLayout(14), place = CGPoint(x: 200, y: 600)
        func strokes(_ rig: ItemDragRig) -> Set<String> { Set(rig.pages[day.pageId]?.strokes.keys.map { $0 } ?? []) }
        let known = ItemDragRig(layout: day, pages: [InkPage(pageId: day.pageId)])
        known.controller.penDown()
        let dot = try ink(known, on: day, at: place, ago: 0)
        known.controller.takeLateDot(at: place, zoom: 0.5)
        known.clock.advance(3)
        XCTAssertEqual(strokes(known), [dot], "the ink was here: the canvas's own")
        let writing = ItemDragRig(layout: day, pages: [InkPage(pageId: day.pageId)])
        writing.controller.penDown()
        writing.controller.takeLateDot(at: place, zoom: 0.5)
        let line = try ink(writing, on: day, at: place, dx: 80, ago: 0)
        writing.clock.advance(3)
        XCTAssertEqual(strokes(writing), [line], "a line")
        let none = ItemDragRig(layout: day, pages: [InkPage(pageId: day.pageId)])
        none.controller.penDown()
        none.controller.takeLateDot(at: place, zoom: 0.5)
        for _ in 0..<PaperItemDragController.inkTapWaits { none.clock.advance(0.4) }
        XCTAssertEqual(none.clock.waiting, 0)
        let later = try ink(none, on: day, at: place, ago: 0)
        none.clock.advance(3)
        XCTAssertEqual(strokes(none), [later], "a dot of later")
        XCTAssertEqual(known.writes + writing.writes + none.writes, [])
        // The screen asks for it where a card opens under a writing finger, before the card.
        let code = try Self.code(Self.screen)
        XCTAssertTrue(code.contains("if target.opensCard, let tap = flipCard.anchor, PaperItemRouting.inkWait(tool: tool, allowFinger: allowFinger, readOnly: readOnly, doubleTap: false) != nil { itemDrag.takeLateDot(at: tap.paper, zoom: tap.zoom, marks: pencilRecency.marks(ofTapAt: tap.paper, zoom: tap.zoom)) } switch target {"))
    }

    /// 1.9 (§3.2): the day's page waits for a writing finger's next stroke by the canvas's double tap, on the one page and on the window; not
    /// with VoiceOver or Switch Control, and with no other tool.
    func testTheDaysPageWaitsForTheNextStroke() throws {
        let code = try Self.code(Self.screen)
        XCTAssertEqual(Self.count("doubleTapEnabled: kind != .day || tapWaitsForAStroke,", in: code), 2)
        XCTAssertEqual(try Self.block("var tapWaitsForAStroke: Bool {", in: code),
                       "var tapWaitsForAStroke: Bool { PaperItemRouting.inkWait(tool: tool, allowFinger: allowFinger, readOnly: readOnly, doubleTap: false) != nil && !voiceOverOn && !switchControlOn }")
        XCTAssertEqual(Self.count("onlyWaits: kind == .day && tapWaitsForAStroke)", in: code), 1)
        XCTAssertEqual(Self.count("itemDrag.tappedAgain = { [pencilRecency] in pencilRecency.tappedAgain }", in: code), 1)
        for (tool, finger, readOnly, waits) in [(CanvasTool.ink(InkPresets.defaultPen), true, false, true), (.ink(InkPresets.defaultMarker), true, false, true),
                                                (.ink(InkPresets.defaultPen), false, false, false), (.ink(InkPresets.defaultPen), true, true, false),
                                                (.eraser, true, false, false), (.lasso, true, false, false), (.eventRect, true, false, false)] {
            XCTAssertEqual(PaperItemRouting.inkWait(tool: tool, allowFinger: finger, readOnly: readOnly, doubleTap: false) != nil, waits, "\(tool)")
        }
    }

    func testThePhoneMayDrawAtItsFullRate() throws {
        let project = try String(contentsOf: Self.repository.appendingPathComponent("project.yml"), encoding: .utf8)
        let app = try XCTUnwrap(project.range(of: "\n  TegakiCalendar:\n")), info = try XCTUnwrap(project.range(of: "\n    info:\n", range: app.upperBound..<project.endIndex))
        let end = try XCTUnwrap(project.range(of: "\n    settings:\n", range: info.upperBound..<project.endIndex))
        let lines = project[info.upperBound..<end.lowerBound].components(separatedBy: "\n")
        XCTAssertEqual(lines.filter { $0.hasPrefix("        CADisableMinimumFrameDurationOnPhone:") }, ["        CADisableMinimumFrameDurationOnPhone: true"])
    }

    /// `head` and the text to its closing brace.
    private static func block(_ head: String, in code: String) throws -> String {
        let start = try XCTUnwrap(code.range(of: head), head)
        var depth = 1
        var end = start.upperBound
        while end < code.endIndex, depth > 0 {
            if code[end] == "{" { depth += 1 } else if code[end] == "}" { depth -= 1 }
            end = code.index(after: end)
        }
        return String(code[start.lowerBound..<end])
    }

    private static func sha256(_ text: String) -> String {
        SHA256.hash(data: Data(text.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    /// The four R8-1 properties are set only inside `withRelief` (RF-49): no argument of the screen's calls names them, and the
    /// two calls still end at `onZoomFitChange`.
    func testTheFourPropertiesAreNotArgumentsOfTheScreensCalls() throws {
        let code = try Self.code(Self.screen)
        let end = "zoomResetTrigger: zoomResetTrigger, initialFit: currentFit, onZoomFitChange: { fit in guard !ScreenshotMode.isActive else { return } AppSettings.setZoomFit(fit, for: kind) } )"
        XCTAssertEqual(Self.count(end, in: code), 2)
        // The two calls, from `InkCanvasView(` to their end: none of the four names.
        var calls: [Substring] = []
        var rest = code[...]
        while let start = rest.range(of: "InkCanvasView("), let stop = rest[start.upperBound...].range(of: end) {
            calls.append(rest[start.lowerBound..<stop.upperBound])
            rest = rest[stop.upperBound...]
        }
        XCTAssertEqual(calls.count, 2)
        for call in calls {
            for name in ["paperRelief", "reliefSlabAt", "reliefLiftMode", "onReliefLift"] {
                XCTAssertFalse(call.contains(name), name)
            }
        }
        for name in [".paperRelief =", ".reliefSlabAt =", ".reliefLiftMode =", ".onReliefLift ="] {
            XCTAssertEqual(Self.count(name, in: code), 0, "the screen sets none of them itself: \(name)")
        }
        let canvas = try Self.code("Sources/TegakiCalendar/Views/ReliefCanvas.swift")
        for line in ["canvas.paperRelief = wiring.paperRelief", "canvas.reliefSlabAt = wiring.slabAt",
                     "canvas.reliefLiftMode = wiring.liftMode", "canvas.onReliefLift = wiring.onLift"] {
            XCTAssertEqual(Self.count(line, in: canvas), 1, line)
        }
    }

    /// The band's bar keeps its one `onBarTap(` (the frozen `AllDayBandMenuTests`), the screen hands it the event's card, and
    /// `PaperView.init` reads no setting (the frozen pixel tests draw its default).
    func testTheBandAndThePapersInitStay() throws {
        let band = try Self.code("Sources/TegakiCalendar/Views/AllDayBandView.swift")
        XCTAssertEqual(Self.count("onBarTap(", in: band), 1)
        let screen = try Self.code(Self.screen)
        XCTAssertTrue(screen.contains("onBarTap: { reliefOpenBar($0) },"))
        let paper = try Self.code("Sources/TegakiCalendar/Paper/PaperView.swift")
        let start = try XCTUnwrap(paper.range(of: "init(content: PaperContent, zoomScale: CGFloat = 1) {"))
        var depth = 1
        var end = start.upperBound
        while end < paper.endIndex, depth > 0 {
            if paper[end] == "{" { depth += 1 } else if paper[end] == "}" { depth -= 1 }
            end = paper.index(after: end)
        }
        let body = paper[start.upperBound..<end]
        XCTAssertFalse(body.contains("ReliefChoice"))
        XCTAssertFalse(body.contains("relief"), "the paper's relief is set by the canvas only")
    }

    /// The card closes at once on another page or window (the erase-all reopen too) and on the account switch (§3.4 止める時),
    /// next to 1.5's and 1.7's watchers.
    func testTheCardClosesOnAnotherPageAndTheAccountSwitch() throws {
        let code = try Self.code(Self.screen)
        XCTAssertTrue(code.contains(".background(eventObservers()) .background(itemObservers()) .background(reliefObservers())"))
        let start = try XCTUnwrap(code.range(of: "func reliefObservers() -> some View {"))
        let body = code[start.upperBound...].prefix(400)
        XCTAssertTrue(body.contains("ReliefPageKey(path: paths.path, span: paths.span?.id, canvas: canvasIdentity)) { flipCard.closeNow() }"))
        XCTAssertTrue(body.contains(".onChange(of: showAccountChange) { if showAccountChange { flipCard.closeNow() } }"))
    }

    /// Apple's age sheet and the rating prompt never come over an open card (no sheet of ours, so `sheetIsUp` does not tell of it), and the
    /// age steps wait for the card's close as for a sheet's: asked again then, so they are not lost for this launch.
    func testAppleAgeSheetAndTheRatingPromptWaitForTheCard() throws {
        func calm(_ sheetIsUp: Bool) -> Bool {
            AgeAssurance.canAskNow(active: true, onboardingDone: true, sheetIsUp: sheetIsUp, accountQuestion: false, saveFailed: false,
                                   firstPaywallPending: false, toastShowing: false, inkRecently: false)
        }
        func reviews(_ sheetIsUp: Bool) -> Bool {
            CalendarRootScreen.reviewCanShowNow(active: true, sheetIsUp: sheetIsUp, accountQuestion: false, saveFailed: false, onboardingDone: true,
                                                toastShowing: false)
        }
        XCTAssertTrue(calm(false) && reviews(false), "nothing else holds them back while only a card is open")
        XCTAssertFalse(calm(true) || reviews(true))
        let code = try Self.code(Self.screen)
        XCTAssertFalse(try Self.block("private var sheetIsUp: Bool {", in: code).contains("flipCard"), "a card is not one of the sheets")
        let gate = try Self.block("private var canAskAgeRangeNow: Bool {", in: code)
        XCTAssertTrue(gate.contains("sheetIsUp: sheetIsUp || flipCard.isShown,"), gate)
        // Asked before the settling and after it.
        XCTAssertEqual(Self.count("guard canAskAgeRangeNow", in: try Self.block("private func askAgeRangeIfDue() {", in: code)), 2)
        let review = try Self.block("private func scheduleReviewRequest(leftPageWithInk: Bool, lastInkChangeAt: Date?) {", in: code)
        XCTAssertTrue(review.contains("sheetIsUp: sheetIsUp || flipCard.isShown,"), review)
        XCTAssertTrue(code.contains(".onChange(of: flipCard.isShown) { if !flipCard.isShown { reliefLive.cardClosed() askAgeRangeIfDue() } }"), "tried again")
    }

    /// Hold then up (L295 2): off while read only, with 「指でも書く」 on, under a card or a sheet, with an item selected; on only
    /// on a writable paper otherwise.
    func testTheLiftModeTable() {
        for readOnly in [false, true] {
            for finger in [false, true] {
                for covered in [false, true] {
                    for item in [false, true] {
                        let expected: ReliefLiftMode = (readOnly || finger || covered || item) ? .off : .on
                        XCTAssertEqual(ReliefCanvasWiring.liftMode(readOnly: readOnly, allowFinger: finger, covered: covered, itemSelected: item),
                                       expected, "\(readOnly) \(finger) \(covered) \(item)")
                    }
                }
            }
        }
        let code = try? Self.code(Self.screen)
        XCTAssertTrue(code?.contains("liftMode: ReliefCanvasWiring.liftMode(readOnly: readOnly, allowFinger: allowFinger,") == true,
                      "the screen hands read only and 「指でも書く」")
        XCTAssertTrue(code?.contains("days: reliefDays(joined: joined), event: eventAt(point, zoom), placed: itemDrag.placements())") == true,
                      "and what lies under the finger: over an item no slab turns (§3.1 row 13)")
    }

    /// §3.1 row 9 with 「指でも書く」: the canvas's target asks the days of the tap's own touch-down (the press's dot is on the paper by then).
    func testTheTapAsksTheDaysOfItsTouchDown() throws {
        let code = try Self.code(Self.screen)
        XCTAssertTrue(code.contains("days: pressDays.days(ofTapAt: pencilRecency.tapBegan) ?? reliefDays(joined: joined),"))
        XCTAssertTrue(code.contains("pressDays.receive(change) { allowFinger && !readOnly && (kind == .month || kind == .year) ?"))
    }

    /// §3.2: the dot after a writing finger's line. The watch knows where a finger writes, and the sink asks it.
    func testTheWatchKnowsAWritingFingersLine() throws {
        let code = try Self.code(Self.screen)
        XCTAssertTrue(code.contains("pencilRecency.fingerWrites = { allowFinger && !readOnly }"))
        XCTAssertTrue(code.contains("pencilRecency.writesAt = { [weak window] point in window.map { ReliefPaperPlace.takesInk(at: point, in: $0) } ?? false }"))
        XCTAssertTrue(code.contains("card.sink.dotFollowsALine = { [pencilRecency] in pencilRecency.dotFollowsALine }"))
        XCTAssertTrue(code.contains("selecting: reliefSelecting, recency: pencilRecency.snapshot(), readOnly: readOnly, onlyWaits: kind == .day && tapWaitsForAStroke)"), "read only it writes nothing")
    }

    /// Only the page's canvases take ink: the paper's and the all-day row's, whatever lies in them; not the header, a bar or a card.
    func testWhereAFingerWrites() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 600))
        window.isHidden = false
        defer { window.isHidden = true }
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [], inkBottoms: [:],
                                                              now: Date(timeIntervalSinceReferenceDate: 0)))
        let content = PaperContent.month(MonthPaperContent(layout: month, labels: month.dateLabels, bars: [], chips: [], holidayNames: [:]))
        let paper = InkCanvasContainerView(paperView: PaperView(content: content))
        paper.frame = CGRect(x: 0, y: 200, width: 300, height: 400)
        let header = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 200))
        let card = UIView(frame: CGRect(x: 50, y: 450, width: 200, height: 100))
        [header, paper, card].forEach(window.addSubview)
        XCTAssertTrue(ReliefPaperPlace.takesInk(at: CGPoint(x: 20, y: 300), in: window))
        XCTAssertFalse(ReliefPaperPlace.takesInk(at: CGPoint(x: 20, y: 100), in: window), "the header")
        XCTAssertFalse(ReliefPaperPlace.takesInk(at: CGPoint(x: 100, y: 500), in: window), "a card over the paper")
        // Where a slab goes on under the header or past the screen its picture is not round.
        paper.layoutIfNeeded()
        XCTAssertEqual(ReliefPaperPlace.cut(CGRect(x: 20, y: 300, width: 50, height: 50), in: window), [])
        XCTAssertEqual(ReliefPaperPlace.cut(CGRect(x: 0, y: 200, width: 50, height: 50), in: window), [.left, .top])
        XCTAssertEqual(ReliefPaperPlace.cut(CGRect(x: 250, y: 550, width: 50, height: 50), in: window), [.right, .bottom])
        XCTAssertEqual(ReliefPaperPlace.cut(CGRect(x: 20, y: 20, width: 50, height: 50), in: window), [], "in the header")
        let band = BandInkContainer()
        band.frame = CGRect(x: 0, y: 120, width: 300, height: 60)
        window.addSubview(band)
        XCTAssertTrue(ReliefPaperPlace.takesInk(at: CGPoint(x: 20, y: 150), in: window), "the all-day row")
    }

    /// §8.5: what a release may leave out is asked at its way in (each constant false takes it away, the rest stays).
    func testEachPartCanBeLeftOut() throws {
        let views = "Sources/TegakiCalendar/Views/"
        for (file, line) in [("ReliefCanvas.swift", "!ReliefFeatures.stopUp || readOnly"),
                             ("ReliefTip.swift", "fingerWrites || !ReliefFeatures.stopUp ? nil : L.text("),
                             ("CalendarRootScreen.swift", "paths.band.isOn = { ReliefFeatures.bandInk &&"),
                             ("Card/DayCardView.swift", "if ReliefFeatures.cardInk { VStack(alignment: .leading, spacing: 10) { CardMarginTitle(tools: marginTools)"),
                             ("Card/EventCardView.swift", "if ReliefFeatures.cardInk { section(CardMarginTitle(tools: marginTools)) { margin()"),
                             ("Card/DayCardView.swift", "groups: ReliefFeatures.gatherOtherPages ? ink.otherPages : []"),
                             ("Card/CardMapView.swift", "if sample, ReliefFeatures.map {"),
                             ("Card/CardMapView.swift", "guard ReliefFeatures.map, !sample, width > 0 else { return }")] {
            XCTAssertTrue(try Self.code(views + file).contains(line), "\(file): \(line)")
        }
    }

    private final class Log {
        var screenTaps: [CGPoint] = []
        var opened: [ReliefTarget] = []
        var lifts: [ReliefLiftEvent] = []
    }

    private func canvas(log: Log) -> InkCanvasView {
        let layout = WeekLayoutEngine.layout(WeekLayoutInput(focus: DayKey(year: 2026, month: 10, day: 14), events: [], inkBottoms: [:],
                                                             now: Date(timeIntervalSince1970: 1_792_000_000)))
        var view = InkCanvasView(
            layout: layout,
            paper: .week(WeekPaperContent(layout: layout)),
            tool: CanvasTool.ink(InkPresets.defaultPen),
            allowFinger: false,
            page: .constant(InkPage.empty(pageId: layout.pageId)),
            initialScrollY: 0,
            onTap: { point, _ in log.screenTaps.append(point) },
            onInkBoundsChanged: {},
            undoTrigger: 0,
            redoTrigger: 0
        )
        view.tapLeavesPage = { point, _ in point.x > 500 }
        view.eventSpoken = [EventSpokenItem(eventId: "e1", paperRect: .zero, label: "event", actions: [])]
        view.makeEventElements = { spoken, _, _ in spoken.map { _ in UIAccessibilityElement(accessibilityContainer: NSObject()) } }
        return view
    }

    private func wiring(log: Log, answer: @escaping (CGPoint) -> ReliefTarget) -> ReliefCanvasWiring {
        ReliefCanvasWiring(
            paperRelief: ReliefStyle(increasedContrast: true),
            slabAt: { point, _ in ReliefSlab(kind: .event("e1"), paperRect: CGRect(origin: point, size: CGSize(width: 1, height: 1))) },
            liftMode: .on,
            onLift: { log.lifts.append($0) },
            target: { point, _ in answer(point) },
            open: { target in
                log.opened.append(target)
                return target.opensCard || target == .quiet
            },
            daySpoken: [EventSpokenItem(eventId: "day:2026-10-14", paperRect: .zero, label: "day", actions: [])]
        )
    }

    /// `withRelief` sets the four properties on the value and composes the closures.
    func testWithReliefComposes() {
        let log = Log()
        let day = DayKey(year: 2026, month: 10, day: 14)
        let answers: [CGFloat: ReliefTarget] = [10: .event("e1"), 20: .daySlab(day, pressed: nil), 30: .quiet, 40: .dateLabel(day),
                                                600: .paper, 50: .item("p")]
        let view = canvas(log: log).withRelief(wiring(log: log) { answers[$0.x] ?? .paper })
        XCTAssertEqual(view.paperRelief, ReliefStyle(increasedContrast: true))
        XCTAssertEqual(view.reliefLiftMode, .on)
        XCTAssertEqual(view.reliefSlabAt(CGPoint(x: 3, y: 4), 1)?.kind, .event("e1"))
        view.onReliefLift(.cancelled(.moved))
        XCTAssertEqual(log.lifts, [.cancelled(.moved)])
        // tapLeavesPage: the relief's destinations true, quiet false, the rest the screen's closure.
        XCTAssertTrue(view.tapLeavesPage(CGPoint(x: 10, y: 0), 1))
        XCTAssertTrue(view.tapLeavesPage(CGPoint(x: 20, y: 0), 1))
        XCTAssertFalse(view.tapLeavesPage(CGPoint(x: 30, y: 0), 1))
        XCTAssertFalse(view.tapLeavesPage(CGPoint(x: 40, y: 0), 1), "the screen's closure: x ≤ 500")
        XCTAssertTrue(view.tapLeavesPage(CGPoint(x: 600, y: 0), 1), "the screen's closure: x > 500")
        // onTap: an opening or quiet ends there; anything else is the screen's tap.
        for x in [10, 20, 30, 40, 50, 600] as [CGFloat] { view.onTap(CGPoint(x: x, y: 0), 1) }
        XCTAssertEqual(log.screenTaps.map(\.x), [40, 50, 600])
        XCTAssertEqual(log.opened.count, 6)
        // eventSpoken: the days first, then the events; makeEventElements splits the days off.
        XCTAssertEqual(view.eventSpoken.map(\.eventId), ["day:2026-10-14", "e1"])
        let elements = view.makeEventElements(view.eventSpoken, 1, UIView())
        XCTAssertEqual(elements.count, 1, "the days' maker (none by default) and the screen's for the event")
    }

    /// Without days the events' list is kept as it was; a `day:` id is read back.
    func testTheDaysIds() {
        let events = [EventSpokenItem(eventId: "e", paperRect: .zero, label: "", actions: [])]
        XCTAssertEqual(ReliefRouting.spoken(days: [], events: events), events)
        XCTAssertEqual(ReliefCanvasWiring.day(of: "day:2026-10-14"), DayKey(year: 2026, month: 10, day: 14))
        XCTAssertNil(ReliefCanvasWiring.day(of: "item:2026-10-14"))
        XCTAssertNil(ReliefCanvasWiring.day(of: "day:2026-13-40"))
    }

    /// The default canvas (no `withRelief`) keeps the four defaults (1.7's canvas).
    func testWithoutReliefTheDefaultsStay() {
        let view = canvas(log: Log())
        XCTAssertNil(view.paperRelief)
        XCTAssertEqual(view.reliefLiftMode, .off)
        XCTAssertNil(view.reliefSlabAt(.zero, 1))
    }
}
