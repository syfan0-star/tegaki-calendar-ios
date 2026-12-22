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
        XCTAssertTrue(choose.contains("MediaSync.shared.accountAnswered(keep: choice == .keepInk)"), choose)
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
