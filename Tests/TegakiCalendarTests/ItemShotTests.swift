import InkModel
import Layout
import PDFKit
import XCTest
@testable import TegakiCalendar

/// 1.7 (docs/R1_7_CONTRACT.md §3.15, §5.4): screenshot mode's `--screenshot-items <set>` without a screen — the argument (the
/// eight values, none, an unknown one), what each set places on the demo pages (items) and in a store (bodies), what the screen
/// is told to open, the samples drawn in code, and the demo pages without the argument byte for byte.
@MainActor
final class ItemShotTests: XCTestCase {
    private typealias Shot = ScreenshotMode.ItemShot
    private let february = YearMonth(year: 2028, month: 2)
    private let focus = DayKey(year: 2028, month: 2, day: 7)

    // MARK: - The argument

    func testTheEightSetsAreRead() {
        XCTAssertEqual(Shot.allCases.map(\.rawValue),
                       ["month", "week", "day", "selected", "label-sheet", "pdf-pages", "missing", "settings"])
        for shot in Shot.allCases {
            XCTAssertEqual(Shot.parse(["--screenshot-mode", "--screenshot-items", shot.rawValue]), shot)
            XCTAssertEqual(Shot.parse(["--screenshot-mode", "--screenshot-month", "2028-02", "--screenshot-items", shot.rawValue,
                                       "--screenshot-page", "month"]), shot, "among other arguments")
        }
    }

    func testNoValueOrAnUnknownValueIsNil() {
        XCTAssertNil(Shot.parse([]))
        XCTAssertNil(Shot.parse(["--screenshot-mode"]), "no argument")
        XCTAssertNil(Shot.parse(["--screenshot-mode", "--screenshot-items"]), "no value after it")
        for unknown in ["photos", "Month", "MONTH", "label_sheet", "labelSheet", "pdf", "", " month", "month "] {
            XCTAssertNil(Shot.parse(["--screenshot-mode", "--screenshot-items", unknown]), "'\(unknown)'")
        }
        XCTAssertNil(Shot.parse(["--screenshot-items", "month"]), "not screenshot mode")
        XCTAssertNil(ScreenshotMode.items, "the tests are not launched for photos")
    }

    /// The argument is read on its own: the config of the other arguments is the same value, and it is no sheet.
    func testTheArgumentLeavesTheConfigAndTheSheetsAlone() {
        let base = ["--screenshot-mode", "--screenshot-month", "2028-02", "--screenshot-page", "week"]
        let plain = ScreenshotMode.parse(base)
        XCTAssertNotNil(plain)
        for shot in Shot.allCases {
            XCTAssertEqual(ScreenshotMode.parse(base + ["--screenshot-items", shot.rawValue]), plain, shot.rawValue)
        }
        XCTAssertEqual(ScreenshotMode.Sheet.allCases.count, 11)
        XCTAssertNil(ScreenshotMode.parse(["--screenshot-items", "settings"])?.sheet)
        XCTAssertEqual(Shot.allCases.filter(\.opensSettings), [.settings])
    }

    // MARK: - The pages

    func testMonthPlacesTwoPhotosAPDFAndThreeLabelColours() throws {
        let samples = try XCTUnwrap(ScreenshotItems.samples)
        let page = ScreenshotMode.demoPage(kind: .month, focus: focus, items: .month)
        let items = PaperItems.items(in: page)
        XCTAssertEqual(items.filter { $0.kind == .photo }.map(\.img), [samples.sky.sha, samples.sea.sha])
        let pdfs = items.filter { $0.kind == .pdf }
        XCTAssertEqual(pdfs.count, 1)
        let pdf = try XCTUnwrap(pdfs.first)
        XCTAssertEqual(pdf.img, samples.page.sha)
        XCTAssertEqual(pdf.doc, samples.document.sha)
        XCTAssertEqual(pdf.page, 1)
        XCTAssertEqual(pdf.pages, 3)
        XCTAssertEqual(pdf.db, samples.document.data.count)
        XCTAssertFalse(pdf.name?.isEmpty ?? true)
        let labels = items.filter { $0.kind == .text }
        XCTAssertEqual(labels.count, 3)
        XCTAssertEqual(Set(labels.map(\.labelColor)).count, 3, "three colours")
        XCTAssertEqual(Set(labels.map(\.labelSize)), Set(LabelSize.allCases), "the three sizes")
        XCTAssertTrue(labels.contains { $0.text?.contains("\n") == true }, "a label of two lines")

        let layout = MonthLayoutEngine.layout(MonthLayoutInput(month: february, events: demoEvents(), inkBottoms: [:],
                                                               now: ScreenshotMode.todayInstant(for: february)))
        try assertPlaced(items, on: page, layout: layout)
        for item in items {
            XCTAssertEqual(item.day, item.cell, "a month's item is on its cell's day")
            XCTAssertEqual(DayKey(ymd: item.cell).map { YearMonth(year: $0.year, month: $0.month) }, february)
        }
        // The first photo lies under a timed event's chip (the event is drawn over it, on its underlay).
        let sky = try XCTUnwrap(PaperItems.paperRect(of: try XCTUnwrap(items.first), layout: layout))
        XCTAssertTrue(layout.timedChips.contains { $0.frame.intersects(sky) }, "a chip over the photo")
    }

    func testWeekPlacesAPhotoAPDFAndALabelOnTheGrid() throws {
        let samples = try XCTUnwrap(ScreenshotItems.samples)
        for start in WeekStart.allCases {
            let page = ScreenshotMode.demoPage(kind: .week, focus: focus, weekStart: start, items: .week)
            XCTAssertEqual(page.pageId, PageNavigation.pageId(.week, focus: focus, weekStart: start))
            let items = PaperItems.items(in: page)
            XCTAssertEqual(items.map(\.kind), [.photo, .pdf, .text], start.rawValue)
            XCTAssertEqual(items.first?.img, samples.grid.sha)
            XCTAssertTrue(items.allSatisfy { $0.cell == CellKey.grid.raw })
            let paper = CGRect(x: 0, y: 0, width: PaperSpec.weekWidth, height: PaperSpec.weekGridHeight)
            for item in items {
                XCTAssertTrue(paper.contains(item.rect), "\(item.id) inside the grid")
                XCTAssertEqual(item.day, PaperItems.day(pageId: page.pageId, cell: item.cell, rect: item.rect))
                XCTAssertNotNil(item.day)
            }
            XCTAssertEqual(Set(items.compactMap(\.day)).count, 3, "three columns")
        }
    }

    func testDayPlacesAPhotoUnderOneEventAndALabelInTheFreeMemo() throws {
        let samples = try XCTUnwrap(ScreenshotItems.samples)
        let page = ScreenshotMode.demoPage(kind: .day, focus: focus, items: .day)
        let items = PaperItems.items(in: page)
        XCTAssertEqual(items.map(\.kind), [.photo, .pdf, .text, .text])
        XCTAssertEqual(items.first?.img, samples.sky.sha)
        XCTAssertEqual(items.filter { $0.cell == CellKey.extra.raw }.map(\.kind), [.text], "the label below 24:00")
        XCTAssertTrue(items.allSatisfy { $0.day == focus.description })

        let layout = DayLayoutEngine.layout(DayLayoutInput(day: focus, events: demoEvents(), inkBottoms: [:],
                                                           now: ScreenshotMode.todayInstant(for: february)))
        try assertPlaced(items, on: page, layout: layout)
        let photo = try XCTUnwrap(PaperItems.paperRect(of: try XCTUnwrap(items.first), layout: layout))
        let boxes = layout.timedBoxes.filter { $0.frame.intersects(photo) }
        XCTAssertEqual(boxes.count, 1, "one event over the photo: \(boxes.map(\.title))")
        let overlap = try XCTUnwrap(boxes.first).frame.intersection(photo)
        XCTAssertGreaterThanOrEqual(overlap.width, 44, "room for a finger on the box over the photo")
        XCTAssertGreaterThanOrEqual(overlap.height, 44, "room for a finger on the box over the photo")
        XCTAssertGreaterThan(photo.maxY, photo.minY)
        XCTAssertTrue(layout.timedBoxes.contains { !$0.frame.intersects(photo) }, "the other events are clear of it")
    }

    func testTheMonthsVariantsPlaceTheMonthsItems() throws {
        let month = PaperItems.items(in: ScreenshotMode.demoPage(kind: .month, focus: focus, items: .month))
        XCTAssertEqual(month.count, 6)
        for shot in [Shot.selected, .labelSheet, .pdfPages, .missing, .settings] {
            XCTAssertEqual(shot.pageKind, .month)
            XCTAssertEqual(PaperItems.items(in: ScreenshotMode.demoPage(kind: .month, focus: focus, items: shot)), month, shot.rawValue)
        }
        XCTAssertEqual(Shot.week.pageKind, .week)
        XCTAssertEqual(Shot.day.pageKind, .day)

        // What the screen opens: only in its own set.
        let selected = try XCTUnwrap(ScreenshotItems.selectedItemId(.selected))
        XCTAssertEqual(month.first { $0.id == selected }?.kind, .photo)
        let chooser = try XCTUnwrap(ScreenshotItems.chooserItemId(.pdfPages))
        XCTAssertGreaterThanOrEqual(month.first { $0.id == chooser && $0.kind == .pdf }?.pages ?? 0, 2, "a PDF with pages to choose")
        let draft = try XCTUnwrap(ScreenshotItems.labelDraft(.labelSheet, language: .ja))
        XCTAssertFalse(draft.text.isEmpty)
        XCTAssertLessThanOrEqual(draft.text.count, PaperItem.maxTextLength)
        XCTAssertEqual(draft.color, .yellow, "the sheet's first colour, for UI test 5 to change")
        for shot in Shot.allCases {
            XCTAssertEqual(ScreenshotItems.selectedItemId(shot) != nil, shot == .selected, shot.rawValue)
            XCTAssertEqual(ScreenshotItems.chooserItemId(shot) != nil, shot == .pdfPages, shot.rawValue)
            XCTAssertEqual(ScreenshotItems.labelDraft(shot) != nil, shot == .labelSheet, shot.rawValue)
        }
        XCTAssertNil(ScreenshotItems.selectedItemId(nil))
    }

    /// Without the argument (and with a set of another kind) every demo page is the page of 1.6.1, byte for byte.
    func testWithoutTheArgumentTheDemoPagesAreUnchanged() {
        for kind in PageKind.allCases {
            let plain = ScreenshotMode.demoPage(kind: kind, focus: focus)
            XCTAssertEqual(ScreenshotMode.demoPage(kind: kind, focus: focus, items: nil), plain, "\(kind)")
            XCTAssertTrue(plain.unknownStrokes.isEmpty, "\(kind)")
            for shot in Shot.allCases where shot.pageKind != kind {
                XCTAssertEqual(ScreenshotMode.demoPage(kind: kind, focus: focus, items: shot), plain, "\(kind) \(shot.rawValue)")
            }
        }
        for kind in [PageKind.month, .week, .day] {
            let plain = ScreenshotMode.demoPage(kind: kind, focus: focus)
            let shot = Shot.allCases.first { $0.pageKind == kind }!
            let with = ScreenshotMode.demoPage(kind: kind, focus: focus, items: shot)
            XCTAssertEqual(with.strokes, plain.strokes, "\(kind): the strokes are untouched")
            XCTAssertEqual(with.deleted, plain.deleted)
            XCTAssertGreaterThan(with.updatedAt, plain.updatedAt, "\(kind): the page changed")
            XCTAssertEqual(PaperItems.count(in: with), with.unknownStrokes.count, "\(kind): every entry is an item")
        }
    }

    /// `adding` on a page of another kind, or on a page id that is no page's, changes nothing.
    func testAddingLeavesOtherPagesAlone() {
        for shot in Shot.allCases {
            for pageId in ["y-2028", "not-a-page", PageNavigation.pageId(shot.pageKind == .month ? .day : .month, focus: focus)] {
                let page = InkPage.empty(pageId: pageId)
                XCTAssertEqual(ScreenshotItems.adding(shot, to: page), page, "\(shot.rawValue) \(pageId)")
            }
        }
    }

    // MARK: - The bodies

    func testEachSetPutsItsBodiesInTheStore() throws {
        let samples = try XCTUnwrap(ScreenshotItems.samples)
        for shot in Shot.allCases {
            let store = MediaStore(folders: .temporary("item-shot-tests-" + UUID().uuidString.lowercased()))
            defer { try? FileManager.default.removeItem(at: store.folders.media.deletingLastPathComponent()) }
            let done = ScreenshotItems.install(shot, into: store, samples: samples)
            let page = ScreenshotMode.demoPage(kind: shot.pageKind, focus: focus, items: shot)
            let shas = Set(PaperItems.items(in: page).flatMap { [$0.img, $0.doc].compactMap { $0 } })
            XCTAssertEqual(Set(done.written + done.missing), shas, "\(shot.rawValue): every body its items point at")
            for sha in done.written {
                XCTAssertTrue(store.hasBody(sha), "\(shot.rawValue) \(sha.prefix(8))")
                XCTAssertTrue(store.hasThumb(sha), "\(shot.rawValue) \(sha.prefix(8))")
                XCTAssertEqual(store.phase(sha), .synced, "\(shot.rawValue): sent, as the demo sync says")
            }
            for sha in done.missing {
                XCTAssertFalse(store.hasBody(sha))
                XCTAssertFalse(store.hasThumb(sha))
                XCTAssertEqual(store.phase(sha), .missing, "\(shot.rawValue): known not to be here")
            }
            if shot == .missing {
                XCTAssertEqual(Set(done.missing), [samples.sea.sha, samples.page.sha, samples.document.sha])
                XCTAssertEqual(done.written, [samples.sky.sha])
            } else {
                XCTAssertTrue(done.missing.isEmpty, shot.rawValue)
            }
        }
    }

    func testSettingsShowsThePhotosAndThePDF() throws {
        let store = MediaStore(folders: .temporary("item-shot-tests-" + UUID().uuidString.lowercased()))
        defer { try? FileManager.default.removeItem(at: store.folders.media.deletingLastPathComponent()) }
        ScreenshotItems.install(.settings, into: store)
        let summary = store.summary()
        XCTAssertEqual(summary.photos, 2)
        XCTAssertEqual(summary.pdfs, 1)
        XCTAssertEqual(summary.unsent, 0)
        XCTAssertGreaterThan(summary.bytes, 0)
        XCTAssertTrue(MediaSettingsModel(summary: summary, usesICloud: true).isShown)
    }

    /// The screenshot folder outlives a launch: a launch starts from an empty store, and a store outside the temporary
    /// folder (a person's) is never touched.
    func testInstallEmptiesOnlyAScratchStore() throws {
        let folders = MediaFolders.temporary("item-shot-tests-" + UUID().uuidString.lowercased())
        defer { try? FileManager.default.removeItem(at: folders.media.deletingLastPathComponent()) }
        let stray = String(repeating: "ab", count: 32)
        try FileManager.default.createDirectory(at: folders.media, withIntermediateDirectories: true)
        try Data("stray".utf8).write(to: folders.bodyURL(sha: stray, ext: "jpg"))
        let store = MediaStore(folders: folders)
        store.adopt(MediaImported(sha: stray, use: .photo, ext: "jpg", bytes: 5, w: 1, h: 1, pages: 0))
        ScreenshotItems.install(.month, into: store)
        XCTAssertFalse(store.hasBody(stray))
        XCTAssertNil(store.row(stray))

        let elsewhere = URL(fileURLWithPath: "/item-shot-tests-not-a-scratch-folder", isDirectory: true)
        let person = MediaStore(folders: MediaFolders(media: elsewhere.appendingPathComponent("media"),
                                                      thumbs: elsewhere.appendingPathComponent("thumbs")))
        XCTAssertFalse(ScreenshotItems.isScratch(person.folders))
        XCTAssertTrue(ScreenshotItems.isScratch(folders))
        XCTAssertEqual(ScreenshotItems.install(.month, into: person), ScreenshotItems.Installed(written: [], missing: []))
        XCTAssertFalse(FileManager.default.fileExists(atPath: elsewhere.path))
        XCTAssertTrue(person.table.rows.isEmpty)
    }

    /// A screenshot set without items after an items set on the same device: the scratch store is emptied, so 設定 shows no
    /// 「写真と PDF」; a store outside the temporary folder is never touched.
    func testASetWithoutItemsStartsFromAnEmptyScratchStore() throws {
        let store = MediaStore(folders: .temporary("item-shot-tests-" + UUID().uuidString.lowercased()))
        defer { try? FileManager.default.removeItem(at: store.folders.media.deletingLastPathComponent()) }
        ScreenshotItems.install(.settings, into: store)
        XCTAssertTrue(MediaSettingsModel(summary: store.summary(), usesICloud: true).isShown, "the items set left its bodies")
        ScreenshotItems.clearLeftovers(in: store)
        XCTAssertEqual(store.summary().photos, 0)
        XCTAssertEqual(store.summary().pdfs, 0)
        XCTAssertFalse(MediaSettingsModel(summary: store.summary(), usesICloud: true).isShown)

        let elsewhere = URL(fileURLWithPath: "/item-shot-tests-not-a-scratch-folder", isDirectory: true)
        let person = MediaStore(folders: MediaFolders(media: elsewhere.appendingPathComponent("media"),
                                                      thumbs: elsewhere.appendingPathComponent("thumbs")))
        XCTAssertFalse(ScreenshotItems.isScratch(person.folders))
        ScreenshotItems.clearLeftovers(in: person)
        XCTAssertFalse(FileManager.default.fileExists(atPath: elsewhere.path), "a person's store is left alone")
    }

    func testPrepareFillsTheBoardWithTheFocusPage() throws {
        let cases: [(Shot, [String], String)] = [
            (.month, [], "m1-2028-02"),
            (.week, [], "w-2028-02-07"),
            (.week, ["--screenshot-week-start", "sunday"], "w-2028-02-06"),
            (.day, [], "d-2028-02-07"),
            (.missing, [], "m1-2028-02"),
        ]
        for (shot, extra, pageId) in cases {
            let config = try XCTUnwrap(ScreenshotMode.parse(["--screenshot-mode", "--screenshot-month", "2028-02"] + extra))
            let board = PaperItemsBoard()
            let store = MediaStore(folders: .temporary("item-shot-tests-" + UUID().uuidString.lowercased()))
            defer { try? FileManager.default.removeItem(at: store.folders.media.deletingLastPathComponent()) }
            ScreenshotItems.prepare(shot, config: config, store: store, board: board)
            XCTAssertEqual(board.pageIds, [pageId], shot.rawValue)
            let expected = PaperItems.items(in: ScreenshotMode.demoPage(kind: shot.pageKind, focus: config.focus,
                                                                        weekStart: config.weekStart, items: shot))
            XCTAssertEqual(board.items(pageId: pageId), expected, shot.rawValue)
            XCTAssertFalse(expected.isEmpty)
            XCTAssertFalse(store.table.rows.isEmpty, shot.rawValue)
        }
    }

    // MARK: - The samples

    func testTheSamplesAreDrawnHere() throws {
        let samples = try XCTUnwrap(ScreenshotItems.samples)
        XCTAssertGreaterThan(samples.sky.width, samples.sky.height, "the sky is landscape")
        XCTAssertGreaterThan(samples.sea.height, samples.sea.width, "the sea is portrait")
        let pictures = [samples.sky, samples.sea, samples.grid, samples.page]
        for body in pictures {
            XCTAssertEqual(body.ext, "jpg")
            XCTAssertEqual(Array(body.data.prefix(2)), [0xff, 0xd8], "a JPEG")
            XCTAssertEqual(body.sha, PhotoImport.sha256(body.data))
            XCTAssertTrue(PaperItem.isSha256(body.sha))
            XCTAssertEqual(body.picture.width, body.width)
        }
        // A blank picture has 1 colour here; the samples have 6 (the cloth) to 23 (the sky).
        for (name, body) in [("sky", samples.sky), ("sea", samples.sea), ("grid", samples.grid), ("page 1", samples.page)] {
            let count = colours(of: body.picture)
            XCTAssertGreaterThanOrEqual(count, 4, "\(name): a picture, not a blank (\(count) colours)")
        }
        XCTAssertEqual(Set((pictures + [samples.document]).map(\.sha)).count, 5, "five bodies")
        XCTAssertEqual(max(samples.page.width, samples.page.height), Int(PDFImport.pictureSide))
        XCTAssertEqual(samples.page.use, .pdfPage)

        let document = try XCTUnwrap(PDFDocument(data: samples.document.data))
        XCTAssertEqual(document.pageCount, 3)
        XCTAssertFalse(document.isLocked)
        XCTAssertEqual(samples.document.pages, 3)
        XCTAssertEqual(samples.document.ext, "pdf")
        XCTAssertEqual(samples.document.use, .pdf)
        XCTAssertEqual(samples.document.sha, PhotoImport.sha256(samples.document.data))
        XCTAssertTrue(String(decoding: samples.document.data.prefix(5), as: UTF8.self).hasPrefix("%PDF"))
    }

    /// Nothing of the samples comes from outside: no file, bundle, network or photo library is read in the file that draws
    /// them, and no picture is decoded there.
    func testTheSamplesReadNothingFromOutside() throws {
        let repository = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent()
        let code = try String(contentsOf: repository.appendingPathComponent("Sources/TegakiCalendar/Support/ScreenshotItems.swift"),
                              encoding: .utf8)
        for needle in ["contentsOf", "Bundle.", "forResource", "URLSession", "UIImage(named", "CGImageSource", "import Photos",
                       "PHPicker", "import CloudKit", "fileImporter"] {
            XCTAssertFalse(code.contains(needle), needle)
        }
        XCTAssertTrue(code.contains("UIGraphicsPDFRenderer"))
    }

    // MARK: - Helpers

    private func demoEvents() -> [LayoutEvent] {
        ScreenshotMode.demoEvents(for: february, empty: false, language: .ja, storeInk: false, monthTall: false)
    }

    /// Every item is a writable item (K-10, K-1), centred in its cell, inside the paper and of its picture's ratio, and a
    /// label is as tall as its words.
    private func assertPlaced(_ items: [PaperItem], on page: InkPage, layout: any PageLayout,
                              file: StaticString = #filePath, line: UInt = #line) throws {
        XCTAssertEqual(page.pageId, layout.pageId, file: file, line: line)
        XCTAssertEqual(Set(items.map(\.id)).count, items.count, "distinct ids", file: file, line: line)
        for item in items {
            XCTAssertTrue(PaperItem.isWritableId(item.id), item.id, file: file, line: line)
            XCTAssertTrue(PaperItem.isWritableCell(item.cell), item.cell, file: file, line: line)
            let rect = try XCTUnwrap(PaperItems.paperRect(of: item, layout: layout), file: file, line: line)
            XCTAssertEqual(layout.inkCell(forCenter: CGPoint(x: rect.midX, y: rect.midY)).raw, item.cell, item.id, file: file, line: line)
            XCTAssertTrue(CGRect(origin: .zero, size: layout.size).contains(rect), "\(item.id) inside the paper", file: file, line: line)
            if let iw = item.iw, let ih = item.ih {
                XCTAssertEqual(item.rect.width / item.rect.height, CGFloat(iw) / CGFloat(ih), accuracy: 0.01, item.id, file: file, line: line)
            }
            if item.kind == .text, let text = item.text {
                XCTAssertGreaterThanOrEqual(item.rect.height + 0.1,
                                            PaperLabelText.height(text: text, width: item.rect.width, size: item.labelSize),
                                            item.id, file: file, line: line)
            }
        }
        XCTAssertEqual(items.map(\.t), items.map(\.t).sorted(), "drawn in the order they were placed", file: file, line: line)
    }

    /// Distinct colours of the picture drawn 64 × 48 px (each channel rounded to 32 steps).
    private func colours(of image: CGImage) -> Int {
        let width = 64, height = 48
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let ctx = CGContext(data: &pixels, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                  space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return 0 }
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        var seen = Set<Int>()
        for i in stride(from: 0, to: pixels.count, by: 4) {
            seen.insert(Int(pixels[i] / 32) << 6 | Int(pixels[i + 1] / 32) << 3 | Int(pixels[i + 2] / 32))
        }
        return seen.count
    }
}
