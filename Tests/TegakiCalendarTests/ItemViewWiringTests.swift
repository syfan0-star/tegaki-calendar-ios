import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.8, §3.9, §3.11, §3.12, §5.4 ItemWiringTests' parts that read the view files, §5.7 RI-35;
// the lead's L287 decisions 1, 2 and 12): read where it is written.
//
// - RI-35, the guard that the app never asks for the photo library: no file of `Sources` (the app's and the Kit's) holds
//   `PHPhotoLibrary`, `PHAsset`, `requestAuthorization` or `photoLibrary:`, and no Info.plist text (`project.yml`, the
//   generated Support/Info.plist when it is there, InfoPlist.xcstrings) holds `NSPhotoLibraryUsageDescription` or
//   `NSCameraUsageDescription`. A forbidding read, so every file is read (not only 1.7's).
// - The photo picker hands files, never `Data`; keeps the HEIC (`.current`); removes the place on iOS 27; the file picker
//   takes a PDF or a picture; a picked file goes in with its own origin (`PasteFile.fromPicker` → `.picker`,
//   `PasteFile.fromImporter` → `.file`). Quick Look's markup is off.
// - 「貼る」 is right after 「予定」 in the toolbar's row and in its column (1.8, the owner's request of 2026-12-27; 1.7 had it
//   at the end), and its parameter sits between `onCollapse` and `eraserReturnsTo` (the frozen ColorPanelWiringTests reads the lines
//   after it).
// - 「写真と PDF」 heads the 「データ」 section (`dataSection`), not a line of the form of its own, and not the sync section;
//   the erase's second confirmation gets its sentence only with media.
//
// This class is role G's view half of §5.4's `ItemWiringTests` (the screen half reads the core's files).

@MainActor
final class ItemViewWiringTests: XCTestCase {
    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private func source(_ path: String) throws -> String {
        try String(contentsOf: Self.repository.appendingPathComponent(path), encoding: .utf8)
    }

    private func code(_ path: String) throws -> String {
        String(WeekMemoSpanTests.codeOnly(try source(path)))
    }

    /// Every Swift file under `folder` (relative to the repository), by path.
    private func swiftFiles(under folder: String) throws -> [String: String] {
        let root = Self.repository.appendingPathComponent(folder)
        let walker = try XCTUnwrap(FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil))
        var out: [String: String] = [:]
        for case let url as URL in walker where url.pathExtension == "swift" {
            out[url.path.replacingOccurrences(of: Self.repository.path + "/", with: "")] =
                try String(contentsOf: url, encoding: .utf8)
        }
        return out
    }

    /// The code from `opening` to its closing brace (braces counted on code only).
    private func block(_ opening: String, in code: String) throws -> String {
        let start = try XCTUnwrap(code.range(of: opening), "\(opening) is there")
        let tail = code[start.lowerBound...]
        var depth = 0
        var opened = false
        for index in tail.indices {
            switch tail[index] {
            case "{":
                depth += 1
                opened = true
            case "}":
                depth -= 1
                if opened, depth == 0 { return String(tail[...index]) }
            default:
                break
            }
        }
        XCTFail("\(opening) is not closed")
        return String(tail)
    }

    /// The code with every run of spaces and line breaks made one space.
    private func flat(_ text: String) -> String {
        text.split(whereSeparator: { $0 == " " || $0 == "\n" || $0 == "\t" }).joined(separator: " ")
    }

    private func count(_ needle: String, in text: String) -> Int {
        text.components(separatedBy: needle).count - 1
    }

    // MARK: RI-35

    func testTheAppNeverAsksForThePhotoLibrary() throws {
        let forbidden = ["PHPhotoLibrary", "PHAsset", "requestAuthorization", "photoLibrary:"]
        var files = try swiftFiles(under: "Sources")
        files.merge(try swiftFiles(under: "TegakiKit/Sources")) { a, _ in a }
        XCTAssertGreaterThan(files.count, 100, "the sources were found")
        XCTAssertNotNil(files["Sources/TegakiCalendar/Views/PasteMenuButton.swift"])
        for (path, text) in files.sorted(by: { $0.key < $1.key }) {
            for word in forbidden {
                XCTAssertFalse(text.contains(word), "\(path) holds \(word) (RI-35: PhotosPicker needs no access)")
            }
        }
        var plists = [try source("project.yml"), try source("Sources/TegakiCalendar/Resources/InfoPlist.xcstrings")]
        if let generated = try? source("Support/Info.plist") { plists.append(generated) }
        for text in plists {
            for key in ["NSPhotoLibraryUsageDescription", "NSPhotoLibraryAddUsageDescription", "NSCameraUsageDescription"] {
                XCTAssertFalse(text.contains(key), "no \(key): the app asks for no photo or camera access")
            }
        }
    }

    // MARK: The pickers (§3.8, L287 decision 12)

    func testThePhotoPickerHandsFilesAndTheOriginIsTheFilesOwn() throws {
        let paste = flat(try code("Sources/TegakiCalendar/Views/PasteMenuButton.swift"))
        XCTAssertTrue(paste.contains(".photosPicker(isPresented:"))
        XCTAssertTrue(paste.contains("maxSelectionCount: PasteMenuLogic.maxPhotos"))
        XCTAssertTrue(paste.contains("preferredItemEncoding: .current"), "the HEIC as it is (MP-5)")
        XCTAssertTrue(paste.contains("if #available(iOS 27, *) { view.photosPickerMetadataOptions([.removeLocation])"))
        XCTAssertTrue(paste.contains("FileRepresentation(importedContentType: .image)"), "a file, never the whole photo in memory")
        XCTAssertFalse(paste.contains("DataRepresentation"))
        XCTAssertFalse(paste.contains("Data.self"))
        XCTAssertTrue(paste.contains("loadTransferable(type: PickedPhotoFile.self)"))
        XCTAssertTrue(paste.contains(".fileImporter(isPresented:"))
        XCTAssertTrue(paste.contains("allowedContentTypes: PasteMenuLogic.fileTypes"))
        XCTAssertEqual(count("PasteFile.fromPicker(", in: paste), 1, "the photo picker's files")
        XCTAssertEqual(count("PasteFile.fromImporter(", in: paste), 1, "the file picker's file")
        XCTAssertTrue(paste.contains("PhotoImport.importPicture(at: file.url, store: store, copy: file.copy, origin: file.origin)"),
                      "the origin comes from the file, never from the caller")
        XCTAssertTrue(paste.contains("PDFImport.importPDF(at: file.url, store: store)"))
        // The two kinds of file and their origins (decision 12).
        let fromPicker = try block("static func fromPicker(", in: paste)
        XCTAssertTrue(fromPicker.contains("origin: .picker"))
        let fromImporter = try block("static func fromImporter(", in: paste)
        XCTAssertTrue(fromImporter.contains("origin: .file"))
    }

    func testQuickLookHasNoMarkup() throws {
        let preview = flat(try code("Sources/TegakiCalendar/Views/ItemPreview.swift"))
        let editing = try block("func previewController(_ controller: QLPreviewController, editingModeFor", in: preview)
        XCTAssertTrue(editing.contains(".disabled"))
        XCTAssertFalse(editing.contains(".updateContents"))
        XCTAssertFalse(editing.contains(".createCopy"))
    }

    // MARK: The toolbar (§3.12; 1.8: the owner's request of 2026-12-27)

    func testPasteIsRightAfterTheEventToolInTheRowAndTheColumn() throws {
        let toolbar = try code("Sources/TegakiCalendar/Views/ToolbarView.swift")
        let row = flat(try block("private var scrollingRow: some View {", in: toolbar))
        let rowStack = try block("HStack(", in: row)
        XCTAssertTrue(rowStack.contains("{ HStack(spacing: 0) { toolButtons if let paste { pasteButton(paste, width: rowToolWidth) } } Divider().frame(height: 24) colorSwatches"),
                      "the row begins with the tools and 「貼る」: \(rowStack.prefix(200))")
        XCTAssertTrue(rowStack.hasSuffix("fingerToggle }"), "and ends with 「指でも書く」: \(rowStack.suffix(120))")
        let column = flat(try block("private var scrollingColumn: some View {", in: toolbar))
        let columnStack = try block("VStack(", in: column)
        XCTAssertTrue(columnStack.contains("{ VStack(spacing: 0) { verticalToolButtons if let paste { pasteButton(paste) } } if kind == .pen"),
                      "the column begins with the tools and 「貼る」: \(columnStack.prefix(200))")
        XCTAssertTrue(columnStack.hasSuffix("verticalFingerToggle }"), "and ends with 「指でも書く」: \(columnStack.suffix(140))")
        for tools in ["private var toolButtons: some View {", "private var verticalToolButtons: some View {"] {
            let last = try XCTUnwrap(flat(try block(tools, in: toolbar)).components(separatedBy: "toolButton(").last)
            XCTAssertTrue(last.hasPrefix(".eventRect"), "「予定」 is the last tool, so 「貼る」 is beside it: \(last.prefix(40))")
        }
        let all = flat(toolbar)
        // The row's is as wide as the row's tools (0r-123, 0r-128); the column's keeps the full width.
        XCTAssertEqual(count("pasteButton(paste, width: rowToolWidth)", in: all), 1, "「貼る」 once in the row")
        XCTAssertEqual(count("pasteButton(paste)", in: all), 1, "and once in the column")
        XCTAssertEqual(count("pasteButton(paste", in: all), 2, "「貼る」 nowhere else")
        XCTAssertTrue(all.contains("var onCollapse: () -> Void = {} var paste: PasteMenuButton? = nil var eraserReturnsTo:"),
                      "the parameter between onCollapse and eraserReturnsTo")
        XCTAssertTrue(all.contains("buttonFace(symbol: PasteMenuButton.symbol, label: PasteMenuButton.title, width: width)"),
                      "the face of a tool button")
    }

    // MARK: The settings (§3.11, L287 decision 1)

    func testTheMediaSectionHeadsTheDataSection() throws {
        let settings = try code("Sources/TegakiCalendar/Views/SettingsScreen.swift")
        let all = flat(settings)
        XCTAssertEqual(count("MediaSettingsSection(", in: all), 1)
        let data = flat(try block("private var dataSection: some View {", in: settings))
        XCTAssertTrue(all.contains("@ViewBuilder private var dataSection: some View {"))
        XCTAssertTrue(data.hasPrefix(
            "private var dataSection: some View { if let media, media.isShown { MediaSettingsSection(model: media, onExport: onExportMedia) } Section {"),
                      "「写真と PDF」 first, then 「データ」: \(data.prefix(160))")
        let sync = flat(try block("private var syncSection: some View {", in: settings))
        XCTAssertFalse(sync.contains("MediaSettingsSection"), "not in the sync section")
        let body = flat(try block("var body: some View {", in: settings))
        XCTAssertFalse(body.contains("MediaSettingsSection"), "not a line of the form of its own")
        XCTAssertTrue(all.contains(
            "return Self.eraseWarning(warning, hasMedia: media?.hasMedia == true, erasesCloud: Self.erasesCloud(status))"),
                      "the media sentence follows the ink's words: iCloud only when the erase reaches it (D2's X2)")
    }

    func testTheEraseSentenceOnlyWithMedia() {
        XCTAssertEqual(SettingsScreen.eraseWarning("今の文", hasMedia: false, erasesCloud: true), "今の文", "today's words stay")
        XCTAssertEqual(SettingsScreen.eraseWarning("今の文", hasMedia: true, erasesCloud: true),
                       "今の文\n貼った写真・PDF・文字の札も、この端末と iCloud から消えます。")
        XCTAssertEqual(SettingsScreen.eraseWarning("今の文", hasMedia: false, erasesCloud: false), "今の文")
        XCTAssertEqual(SettingsScreen.eraseWarning("今の文", hasMedia: true, erasesCloud: false),
                       "今の文\n貼った写真・PDF・文字の札も、この端末から消えます。", "D2's X2: no iCloud on 「この端末のみ」")
        XCTAssertFalse(SettingsScreen.erasesCloud(.localOnly(.noAccount)), "「この端末のみ」: this device only")
        XCTAssertFalse(SettingsScreen.erasesCloud(.accountMismatch), "another account: this device only")
        XCTAssertTrue(SettingsScreen.erasesCloud(.synced))
    }

    /// D2's X2: the big view is told the item's kind, so a PDF's words name the PDF (`ItemPreview.message(_:kind:)`).
    func testTheBigViewKnowsTheKind() throws {
        let hooks = flat(try code("Sources/TegakiCalendar/Views/PaperItemHooks.swift"))
        XCTAssertTrue(hooks.contains("ItemPreview(state: state, kind: item.kind,"), "the sheet passes the item's kind")
        let preview = flat(try code("Sources/TegakiCalendar/Views/ItemPreview.swift"))
        XCTAssertTrue(preview.contains("let words = Self.message(state, kind: kind) ??"), "the view's words by kind")
    }
}
