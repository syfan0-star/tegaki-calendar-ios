import InkModel
import SwiftUI
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.1, §3.2, §3.7, §3.11, §5.4 ItemWiringTests; RI-35): role G's parts of the wiring, read from the
// sources in code only (`WeekMemoSpanTests.codeOnly`: comments and strings blanked, whitespace made one space). The canvases
// take the items after the events; `tapLeavesPage` gets `ItemHit.leavesPage(` (read with `contains` only: 1.8 adds the slabs'
// line before it); `EventDragController` hands `.item` to the items; `manualSync(fromTap:)`, `scenePhaseChanged()` and
// `appear()` have their `MediaSync` line and `syncTapped()` none; `eraseAllInk` erases the media after (outside) the
// handwriting's `do`; nothing in Sources asks for the photo library. Counts are taken only over the files 1.7 makes or
// changes (1.8 adds files); the bans read every file.

@MainActor
final class ItemWiringTests: XCTestCase {
    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private static func code(_ relative: String) throws -> String {
        let text = try String(contentsOf: repository.appendingPathComponent(relative), encoding: .utf8)
        return String(WeekMemoSpanTests.codeOnly(text)).split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    private static func body(of head: String, in code: String) throws -> String {
        let start = try XCTUnwrap(code.range(of: head), "\(head) is in the file")
        var depth = 1
        var end = start.upperBound
        while end < code.endIndex, depth > 0 {
            if code[end] == "{" { depth += 1 } else if code[end] == "}" { depth -= 1 }
            end = code.index(after: end)
        }
        return String(code[start.upperBound..<end])
    }

    private static func count(_ needle: String, in code: String) -> Int {
        code.components(separatedBy: needle).count - 1
    }

    private static let screen = "Sources/TegakiCalendar/Views/CalendarRootScreen.swift"

    func testTheCanvasesTakeTheItemsAfterTheEvents() throws {
        let code = try Self.code(Self.screen)
        XCTAssertEqual(Self.count(".withEvents(", in: code), 2)
        XCTAssertEqual(Self.count(".withItems(itemCanvas)", in: code), 2, "both canvases")
        for chain in [".withItems(itemCanvas) .id(canvasIdentity)", ".withItems(itemCanvas) .id(span.id)"] {
            XCTAssertTrue(code.contains(chain), chain)
        }
        XCTAssertEqual(Self.count(".overlay(alignment: .topLeading) { PaperItemOverlayHook(controller: itemDrag) } .overlay(alignment: .topLeading) { eventOverlay }", in: code), 2,
                       "the item's handles under the events' overlay, on both canvases")
        XCTAssertTrue(code.contains(".background(eventObservers()) .background(itemObservers())"))
        XCTAssertTrue(code.contains(".modifier(PaperItemSheetsHook(controller: itemDrag))"))
        XCTAssertFalse(code.contains("\\.itemPaste"), "「貼る」 goes through the bar's `paste:` (no environment value)")
    }

    /// The views half wired into the screen (the integration, §3.1 rows 2–6, 11 and 15, §3.11): 「貼る」 is the bar's `paste:`
    /// argument (a new line between `onCollapse:` and `eraserReturnsTo:`), its pickers sit on the observers' view, ↶ is also
    /// enabled by the item's last write on both bars (a new modifier, the frozen `canUndo:` lines kept), and the settings get
    /// 「写真と PDF」 and its export before the last argument (whose line is kept).
    func testTheViewsHalfIsWiredIntoTheScreen() throws {
        let code = try Self.code(Self.screen)
        XCTAssertEqual(Self.count("paste: pasteMenuButton,", in: code), 1)
        XCTAssertTrue(code.contains("onCollapse: { toolbarEvent(.collapseTapped) }, paste: pasteMenuButton, eraserReturnsTo:"))
        XCTAssertEqual(Self.count(".pastePickers(shown: $pasteShown,", in: code), 1)
        let observers = try Self.body(of: "private func itemObservers() -> some View {", in: code)
        XCTAssertTrue(observers.contains(".pastePickers(shown: $pasteShown,"), observers)
        XCTAssertEqual(Self.count(".undoing(alsoItem: itemMirror.undoable)", in: code), 2, "the bar and the folded bar")
        XCTAssertTrue(code.contains("onPageSpanChange: pageSpanChanged, media: mediaSettings, onExportMedia: openMediaExport, scrollToPageOnAppear:"))
        let picked = try Self.body(of: "private func pastePicked(_ pick: PastePick) {", in: code)
        XCTAssertTrue(picked.contains("origin: .picker"), picked)
        XCTAssertFalse(picked.contains("origin: .file"), "a photo of the photo picker has no 50 MB limit (L287 12)")
    }

    /// The handwriting is multiplied with the paper (the container, a frozen file), but not while a photo or a PDF is shown: over
    /// a dark picture the ink would be almost black. A page without one keeps the container's blend, a label alone too.
    func testTheInkIsNotMultipliedOverAPhotoOrAPDF() throws {
        let layout = ItemHitTests.dayLayout(14)
        let paper = PaperView(content: .day(DayPaperContent(layout: layout)))
        let board = PaperItemsBoard()
        paper.itemsBoard = board
        let container = InkCanvasContainerView(paperView: paper)
        container.frame = CGRect(x: 0, y: 0, width: 400, height: 600)
        func blend() -> String? { container.canvasView.layer.compositingFilter.map { "\($0)" } }
        func show(_ kind: PaperItemKind?) {
            var page = InkPage(pageId: layout.pageId)
            if let kind {
                let item = PaperItem(id: ItemHitTests.id(1), kind: kind, cell: "grid", rect: CGRect(x: 100, y: 200, width: 200, height: 150),
                                     t: 1, dev: "tests", day: "2028-02-14", img: kind == .text ? nil : String(repeating: "ab", count: 32),
                                     text: kind == .text ? "a label" : nil)
                page = PaperItemEdit.add(item.jsonValue, id: item.id, to: page, now: 1)
            }
            board.set(page: page)
        }
        let multiplied = try XCTUnwrap(blend(), "the container's blend")
        XCTAssertTrue(multiplied.contains(PaperView.inkBlend) || multiplied.contains("multiply"), multiplied)
        show(.text)
        XCTAssertEqual(blend(), multiplied, "a label alone")
        for kind in [PaperItemKind.photo, .pdf] {
            show(kind)
            XCTAssertNil(blend(), "\(kind)")
            show(nil)
            XCTAssertEqual(blend(), multiplied, "\(kind) gone")
        }
        // Already there when the canvas is made: the first layout takes the blend away.
        show(.photo)
        let anew = InkCanvasContainerView(paperView: { () -> PaperView in
            let paper = PaperView(content: .day(DayPaperContent(layout: layout)))
            paper.itemsBoard = board
            return paper
        }())
        XCTAssertNotNil(anew.canvasView.layer.compositingFilter)
        anew.paperView.setNeedsLayout()
        anew.paperView.layoutIfNeeded()
        XCTAssertNil(anew.canvasView.layer.compositingFilter)
    }

    /// A tap on an item that still waits for its ink opens nothing over what the person did next, and its dot goes before the save
    /// of an app that leaves.
    func testTheScreenEndsATapThatWaitsForItsInk() throws {
        let code = try Self.code(Self.screen)
        let observers = try Self.body(of: "private func itemObservers() -> some View {", in: code)
        for line in [".onChange(of: allowFinger) { itemDrag.leaveForScreen() }", ".onChange(of: tool) { itemDrag.leaveForScreen() }",
                     ".onChange(of: sheetIsUp) { if sheetIsUp { itemDrag.leaveForScreen() } }",
                     ".onChange(of: showAccountChange) { if showAccountChange { itemDrag.leaveForScreen() } }"] {
            XCTAssertTrue(observers.contains(line), line)
        }
        for head in ["private func move(by delta: Int) {", "private func goToday() {", "private func resetZoom() {"] {
            XCTAssertTrue(try Self.body(of: head, in: code).contains("eventDrag.cancelForScreen() itemDrag.leaveForScreen()"), head)
        }
        let phase = try Self.body(of: "private func scenePhaseChanged() {", in: code)
        let drop = try XCTUnwrap(phase.range(of: "if scenePhase == .background { itemDrag.dropInkTap() }"))
        XCTAssertLessThan(drop.lowerBound, try XCTUnwrap(phase.range(of: "paths.sceneLeft(")).lowerBound)
    }

    /// The big view alone is the page sheet (iOS 18: an iPad's plain sheet is the small form sheet), and the lifted item's old
    /// place is covered under the raised copy.
    func testTheBigViewsSizeAndTheCover() throws {
        let hooks = try Self.code("Sources/TegakiCalendar/Views/PaperItemHooks.swift")
        XCTAssertTrue(hooks.contains("PaperItemPreviewSheet(item: item) { controller.dismissPresentation() } .modifier(PaperItemPreviewSizing())"))
        XCTAssertEqual(Self.count("PaperItemPreviewSizing()", in: hooks), 1, "the label's and the pages' sheets stay")
        XCTAssertTrue(hooks.contains("if #available(iOS 18.0, *) { content.presentationSizing(.page) } else { content }"))
        let cover = try XCTUnwrap(hooks.range(of: "if let from = controller.liftedFrom {"))
        let copy = try XCTUnwrap(hooks.range(of: "PaperItemLiftedCopy(item: selection.item, zoom: geometry.zoom)"))
        XCTAssertLessThan(cover.lowerBound, copy.lowerBound, "the cover lies under the copy")
    }

    /// The export sheet's words are whole at the largest text size: what is taller than the sheet scrolls.
    func testTheExportSheetScrollsWhenItsWordsAreTall() throws {
        let done = MediaExportPhase.done(MediaExport.Outcome(url: URL(fileURLWithPath: "/x.zip"), included: 3, missing: 2))
        func scrolls(_ size: DynamicTypeSize) -> Bool {
            let host = UIHostingController(rootView: MediaExportSheet(phase: done, onClose: {}).environment(\.dynamicTypeSize, size))
            let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 560))
            window.rootViewController = host
            window.isHidden = false
            window.layoutIfNeeded()
            RunLoop.main.run(until: Date().addingTimeInterval(0.2))
            defer { window.isHidden = true; window.rootViewController = nil }
            var stack: [UIView] = [host.view]
            while let view = stack.popLast() {
                if view is UIScrollView { return true }
                stack.append(contentsOf: view.subviews)
            }
            return false
        }
        XCTAssertFalse(scrolls(.large), "in the middle of the sheet, as before")
        XCTAssertTrue(scrolls(.accessibility5))
    }

    /// `tapLeavesPage`'s item answer: the canvas's closure is composed by `withItems` (`PaperItemRouting.tapLeavesPage`), which
    /// contains `ItemHit.leavesPage(`.
    func testTapLeavesPageAsksItemHit() throws {
        let canvas = try Self.code("Sources/TegakiCalendar/Views/PaperItemCanvas.swift")
        let route = try Self.body(of: "static func tapLeavesPage(", in: canvas)
        XCTAssertTrue(route.contains("ItemHit.leavesPage("), route)
        let with = try Self.body(of: "func withItems(_ wiring: PaperItemCanvasWiring) -> InkCanvasView {", in: canvas)
        XCTAssertTrue(with.contains("canvas.tapLeavesPage = PaperItemRouting.tapLeavesPage("), with)
    }

    func testTheEventControllerHandsAnItemOn() throws {
        let code = try Self.code("Sources/TegakiCalendar/Views/EventDragController.swift")
        XCTAssertTrue(code.contains("case .item: PaperItemDragController.handOff(hit, paper: paper, screen: screen, zoom: zoom)"))
        XCTAssertEqual(Self.count("PaperItemDragController.", in: code), 1, "one line")
    }

    func testMediaSyncLinesAreInTheirPlacesOnly() throws {
        let code = try Self.code(Self.screen)
        let manual = try Self.body(of: "private func manualSync(fromTap: Bool) async {", in: code)
        XCTAssertTrue(manual.contains("MediaSync.shared.syncNow(.tap)"), manual)
        let phase = try Self.body(of: "private func scenePhaseChanged() {", in: code)
        XCTAssertTrue(phase.contains("MediaSync.shared.syncNow(.foreground)"), phase)
        let appear = try Self.body(of: "private func appear() {", in: code)
        XCTAssertTrue(appear.contains("MediaSync.shared.syncNow(.launch)"), appear)
        XCTAssertTrue(appear.contains("mediaAppear()"), appear)
        let tapped = try Self.body(of: "private func syncTapped() {", in: code)
        XCTAssertFalse(tapped.contains("MediaSync"), tapped)
        let media = try Self.body(of: "private func mediaAppear() {", in: code)
        XCTAssertTrue(media.contains("PaperItemImages.source = MediaStore.shared"), media)
        XCTAssertTrue(media.contains("MediaSync.shared.pageArrived(page)"), media)
        XCTAssertTrue(media.contains("MediaSync.shared.pageDeleted(pageId)"), media)
        let choose = try Self.body(of: "private func chooseAccount(_ choice: AccountChangeChoice) {", in: code)
        XCTAssertTrue(choose.contains("if let keep = MediaAccountAnswer.keep(for: choice) { Task { await MediaSync.shared.accountAnswered(keep: keep) } }"),
                      choose)
        XCTAssertFalse(choose.contains("choice == .keepInk"), "「あとで」 must not read as 「消して始める」")
        let effect = try Self.body(of: "private func itemEffect(_ effect: PaperItemEffect) {", in: code)
        XCTAssertTrue(effect.contains("MediaSync.shared.pageEdited(page)"), effect)
    }

    func testEraseAllErasesTheMediaOutsideTheHandwritingsDo() throws {
        let code = try Self.code(Self.screen)
        let erase = try Self.body(of: "private func eraseAllInk() {", in: code)
        let ink = try XCTUnwrap(erase.range(of: "try await sync.eraseEverything()"))
        let media = try XCTUnwrap(erase.range(of: "try await MediaSync.shared.eraseEverything()"))
        XCTAssertLessThan(ink.upperBound, media.lowerBound, "after the handwriting")
        // The handwriting's `do { … } catch { … }` closes before the media's `do`.
        let between = String(erase[ink.upperBound..<media.lowerBound])
        let caught = try XCTUnwrap(between.range(of: "} catch {", options: .backwards), "the handwriting's catch: \(between)")
        XCTAssertTrue(between[caught.upperBound...].contains("}"), "the catch closes before the media's erase: \(between)")
        XCTAssertTrue(erase.contains("PaperItemsBoard.shared.removeAll()"))
        XCTAssertTrue(erase.contains("itemDrag.discardUndo()"))
        // The media's erase is its own task: the windows' `eraseDidFinish` does not wait for iCloud.
        XCTAssertTrue(erase.contains("PaperItemsBoard.shared.removeAll() Task { @MainActor in do { try await MediaSync.shared.eraseEverything() }"),
                      erase)
    }

    /// §3.7: 「残す」 keeps the media, 「消して始める」 clears them here, 「あとで」 (and the dialog's cancel) leaves them alone.
    func testOnlyTwoAccountAnswersReachTheMedia() {
        XCTAssertEqual(MediaAccountAnswer.keep(for: .keepInk), true)
        XCTAssertEqual(MediaAccountAnswer.keep(for: .eraseInk), false)
        XCTAssertNil(MediaAccountAnswer.keep(for: .later))
    }

    /// §3.3: the week's and the day's free memo is as deep as its items on the screen too — both paths hand the layouts the
    /// items' bottoms (`PaperItemsGrowth.screenBottoms`), and the one page lays out again when they change.
    func testTheLayoutsTakeTheItemsBottoms() throws {
        let code = try Self.code(Self.screen)
        XCTAssertEqual(Self.count("inkBottoms: PaperItemsGrowth.screenBottoms(of: startPage, kind: startKind)", in: code), 1)
        let relayout = try Self.body(of: "private func relayout() {", in: code)
        XCTAssertTrue(relayout.contains("inkBottoms: PaperItemsGrowth.screenBottoms(of: onePage.page, kind: kind)"), relayout)
        XCTAssertFalse(code.contains(".inkBottoms(), now:"), "no layout of the screen takes the ink's bottoms alone")
        let observers = try Self.body(of: "private func itemObservers() -> some View {", in: code)
        XCTAssertTrue(observers.contains("itemsBottom: PaperItemsGrowth.extraItemsBottom(of: onePage.page, kind: kind)"), observers)
        XCTAssertTrue(observers.contains("old.itemsBottom != new.itemsBottom { relayout() }"), observers)
        let span = try Self.code("Sources/TegakiCalendar/Span/SpanSession.swift")
        XCTAssertEqual(Self.count("PaperItemsGrowth.screenBottoms(of: $0.page, kind: kind)", in: span), 2, "layoutPages and relayoutPages")
        XCTAssertFalse(span.contains("page.inkBottoms()"), "the window's layouts take the items' bottoms too")
    }

    /// A paste goes to the middle of the paper seen, its y read from the canvas on the screen (the viewport has none).
    func testThePasteReadsThePaperSeenFromTheCanvas() throws {
        let code = try Self.code(Self.screen)
        let target = try Self.body(of: "private func itemPasteTarget() -> PaperItemPasteTarget? {", in: code)
        XCTAssertTrue(target.contains("if let seen = PaperSeen.onScreen() { return PaperItemPasteTarget(pageId: pageId, visible: seen.visible, zoom: seen.zoom) }"),
                      target)
        XCTAssertEqual(PaperSeen.visible(bounds: CGRect(x: 200, y: 900, width: 800, height: 600), zoom: 2),
                       CGRect(x: 100, y: 450, width: 400, height: 300), "a scrolled canvas: its offset and size over its zoom")
        XCTAssertNil(PaperSeen.visible(bounds: CGRect(x: 0, y: 0, width: 800, height: 600), zoom: 0))
        XCTAssertNil(PaperSeen.visible(bounds: .zero, zoom: 1))
    }

    /// The items' elements (§3.13, §3.15, §5.5): with VoiceOver outside the screenshot mode, and always in the items'
    /// screenshot sets (the UI tests read them); made again when a picture arrives.
    func testTheItemsSpeakInTheirScreenshotSetsAndAfterAnArrival() throws {
        let rows: [(Bool, Bool, Bool, Bool)] = [
            (false, false, false, false), (true, false, false, true), (true, true, false, false), (false, true, true, true),
            (true, true, true, true), (false, false, true, true),
        ]
        for (voiceOver, screenshot, itemShot, expected) in rows {
            XCTAssertEqual(PaperItemCanvasWiring.speaks(voiceOver: voiceOver, screenshot: screenshot, itemShot: itemShot), expected,
                           "voiceOver \(voiceOver) screenshot \(screenshot) itemShot \(itemShot)")
        }
        let code = try Self.code(Self.screen)
        let speak = try Self.body(of: "private var itemsSpeak: Bool {", in: code)
        XCTAssertTrue(speak.contains("PaperItemCanvasWiring.speaks(voiceOver: voiceOverOn, screenshot: ScreenshotMode.isActive, itemShot: ScreenshotMode.items != nil)"),
                      speak)
        XCTAssertTrue(code.contains("speaks: itemsSpeak, readOnly: readOnly, arrivals: itemArrivals)"))
        let observers = try Self.body(of: "private func itemObservers() -> some View {", in: code)
        XCTAssertTrue(observers.contains(".onReceive(NotificationCenter.default.publisher(for: PaperItemImages.didArrive)) { _ in if itemsSpeak { itemArrivals &+= 1 } }"),
                      observers)
    }

    /// §3.13's sixth edition: the mirror over the paper stands by whenever the items' elements are made (as `itemsSpeak`), and
    /// gives them only while the paper's canvas does not hand back its own items' elements (no item read twice).
    func testTheMirrorStandsInOnlyWhereTheCanvasLosesTheItems() throws {
        for voiceOver in [false, true] {
            XCTAssertEqual(PaperItemSpokenMirror.shown(voiceOver: voiceOver),
                           PaperItemCanvasWiring.speaks(voiceOver: voiceOver, screenshot: ScreenshotMode.isActive, itemShot: ScreenshotMode.items != nil),
                           "voiceOver \(voiceOver)")
        }
        let container = UIView(frame: CGRect(x: 0, y: 0, width: 400, height: 400))
        let stroke = UIAccessibilityElement(accessibilityContainer: container)
        let entry = EventSpokenItem(eventId: "item:x", paperRect: CGRect(x: 10, y: 10, width: 40, height: 30), label: "写真", actions: [])
        let item = ItemSpokenElement(item: entry, itemId: "x", zoom: 1, container: container, value: nil, perform: { _, _ in true })
        XCTAssertFalse(PaperItemSpokenMirror.canvasCarriesItems(nil), "no elements: the mirror gives them")
        XCTAssertFalse(PaperItemSpokenMirror.canvasCarriesItems([stroke]), "the strokes' elements only: the mirror gives them")
        XCTAssertTrue(PaperItemSpokenMirror.canvasCarriesItems([stroke, item]), "the canvas carries the items: the mirror gives none")
        let hooks = try Self.code("Sources/TegakiCalendar/Views/PaperItemHooks.swift")
        XCTAssertTrue(hooks.contains("if PaperItemSpokenMirror.shown(voiceOver: voiceOverOn) {"), "the overlay's mirror")
        XCTAssertTrue(hooks.contains("@Environment(\\.accessibilityVoiceOverEnabled) private var voiceOverOn"), "VoiceOver's switch")
        XCTAssertTrue(hooks.contains("if PaperItemSpokenMirror.canvasCarriesItems(canvas.accessibilityElements) {"), "no item twice")
    }

    /// R1 and R0 in the views' half: the canvas's `eventAt` goes through `ItemHit`'s order; a corner's drag is ended when the
    /// controller puts it back (`handleCancel`).
    func testTheCanvasHitAndTheCornersCancelGoThroughTheController() throws {
        let canvas = try Self.code("Sources/TegakiCalendar/Views/PaperItemCanvas.swift")
        let route = try Self.body(of: "static func eventAt(", in: canvas)
        XCTAssertTrue(route.contains("ItemHit.canvasHit(point: point, event: event,"), route)
        let hooks = try Self.code("Sources/TegakiCalendar/Views/PaperItemHooks.swift")
        XCTAssertTrue(hooks.contains("cancelTrigger: controller.handleCancel"))
        XCTAssertFalse(hooks.contains("cancelTrigger: 0"))
        XCTAssertEqual(Self.count("onBlocked: { controller.labelChangeBlocked() }", in: hooks), 2, "both label sheets")
    }

    /// §5.4: the paper, the page's PDF and the big view take their pictures from the one source (`MediaStore`: `image` and
    /// `loadImage`), and `Media/` bakes every decode (`CGImageSourceCreateThumbnailAtIndex` → `CGContext` → `makeImage()`).
    func testThePicturesComeFromTheOneSourceAndAreBaked() throws {
        let layer = try Self.code("Sources/TegakiCalendar/Paper/PaperItemsLayer.swift")
        XCTAssertTrue(layer.contains("PaperItemImages.image(sha: sha, pixels: pixels, source: source)"), "the paper")
        let load = try Self.body(of: "static func load(page: InkPage, layout: any PageLayout, source: (any PaperItemImageSource)?, fetchBody: Bool = true) async -> PDFPageItems {",
                                 in: layer)
        XCTAssertTrue(load.contains("await source.loadImage(sha: sha, pixels: pixels, fetchBody: fetchBody)"), load)
        XCTAssertTrue(load.contains("PDFPageItems(page: page, layout: layout)"), load)
        let export = try Self.code("Sources/TegakiCalendar/Export/ExportBuilder.swift")
        XCTAssertTrue(export.contains("await PDFPageItems.load(page: page, layout: layout, source: source)"), "the page's PDF")
        let hooks = try Self.code("Sources/TegakiCalendar/Views/PaperItemHooks.swift")
        XCTAssertTrue(hooks.contains("PaperItemImages.image(sha: $0, pixels: PaperImageBudget.thumbnailPixels, source: PaperItemImages.source)"),
                      "the big view's thumbnail")
        let store = try Self.code("Sources/TegakiCalendar/Media/MediaStore.swift")
        XCTAssertTrue(store.contains("extension MediaStore: PaperItemImageSource {}"))
        let decode = try Self.body(of: "nonisolated static func decode(url: URL, longSide: CGFloat) -> CGImage? {", in: store)
        XCTAssertTrue(decode.contains("CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)"), decode)
        XCTAssertTrue(decode.contains("return bake(thumbnail)"), decode)
        let bake = try Self.body(of: "nonisolated static func bake(_ image: CGImage, size: CGSize? = nil) -> CGImage? {", in: store)
        XCTAssertTrue(bake.contains("context.draw(image, in: rect) return context.makeImage()"), bake)
        let media = try Self.code(Self.screen)
        XCTAssertTrue(media.contains("PaperItemImages.source = MediaStore.shared"))
    }

    func testUndoAndTheToastReachTheItems() throws {
        let code = try Self.code(Self.screen)
        let undo = try Self.body(of: "private func undo() {", in: code)
        XCTAssertTrue(undo.contains("if itemDrag.undo() { return } if eventDrag.undo() { return }"), undo)
        let toast = try Self.body(of: "private func eventToastAction(_ message: ToastMessage) {", in: code)
        XCTAssertTrue(toast.contains("eventDrag.undoFromToast(frameId) itemDrag.undoFromToast(frameId)"), toast)
        XCTAssertEqual(Self.count("itemDrag.noteOwnInk()", in: code), 2, "both paths' own ink")
        let export = try Self.body(of: "private func loadExportItems(into builder: ExportBuilder) async {", in: code)
        XCTAssertEqual(Self.count("await builder.loadItems(", in: export), 2)
        XCTAssertTrue(code.contains("try Task.checkCancellation() await loadExportItems(into: builder)"))
    }

    /// RI-35: no photo library permission is ever asked for (the picker and the file importer need none).
    func testNothingAsksForThePhotoLibrary() throws {
        let root = Self.repository.appendingPathComponent("Sources/TegakiCalendar", isDirectory: true)
        let files = try XCTUnwrap(FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil)?.allObjects as? [URL])
            .filter { $0.pathExtension == "swift" }
        XCTAssertGreaterThan(files.count, 50)
        for url in files {
            let text = try String(contentsOf: url, encoding: .utf8)
            for banned in ["PHPhotoLibrary", "PHAsset", "requestAuthorization", "photoLibrary:"] {
                XCTAssertFalse(text.contains(banned), "\(url.lastPathComponent): \(banned)")
            }
        }
    }

    /// RI-35: nor does the project carry the texts that would ask for the photo library or the camera.
    func testTheProjectHasNoPhotoOrCameraUsageText() throws {
        var texts = [try String(contentsOf: Self.repository.appendingPathComponent("project.yml"), encoding: .utf8)]
        let plist = Self.repository.appendingPathComponent("Support/Info.plist")
        if FileManager.default.fileExists(atPath: plist.path) { texts.append(try String(contentsOf: plist, encoding: .utf8)) }
        for text in texts {
            for banned in ["NSPhotoLibraryUsageDescription", "NSPhotoLibraryAddUsageDescription", "NSCameraUsageDescription"] {
                XCTAssertFalse(text.contains(banned), banned)
            }
        }
    }

    /// Pictures are decoded in `Media/` only (the one cache: `MediaStore`); nothing else opens an image source.
    func testPicturesAreDecodedInMediaOnly() throws {
        let root = Self.repository.appendingPathComponent("Sources/TegakiCalendar", isDirectory: true)
        let files = try XCTUnwrap(FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil)?.allObjects as? [URL])
            .filter { $0.pathExtension == "swift" }
        XCTAssertGreaterThan(files.count, 50)
        for url in files where url.deletingLastPathComponent().lastPathComponent != "Media" {
            let code = String(WeekMemoSpanTests.codeOnly(try String(contentsOf: url, encoding: .utf8)))
            XCTAssertFalse(code.contains("CGImageSourceCreate"), url.lastPathComponent)
        }
    }
}
