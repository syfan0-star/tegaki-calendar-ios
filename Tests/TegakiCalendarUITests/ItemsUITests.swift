import UIKit
import XCTest

/// 1.7 (docs/R1_7_CONTRACT.md §5.5, §3.1 rows 8 and 12–15, §3.2, §3.9, §3.13, §3.15): the pasted photos, PDF and text labels on
/// the real screen, on an iPhone (the job "UI tests (iPhone)", which runs every class of this target) and on a 13-inch iPad (the
/// step "Items UI on an iPad (1.7)", `tools/ci/items-ipad.sh`). The app runs in screenshot mode with `--screenshot-items <set>`
/// (`ScreenshotMode.ItemShot`: the month of 2028-02 with two photos, a 3-page PDF and three labels; the day 2028-02-07 with a
/// photo under the 10:00 打合せ box), in Japanese, portrait. Nothing is stored and nothing touches iCloud.
///
/// The tests only press, long-press, drag, read and press 「完了」 or 「キャンセル」 (§5.5: no new kind of shaky touch in V); the
/// photo picker and the file picker are other processes and stay with the unit tests and the owner's table (§9).
/// 1. `month`: the photo's element (spoken 「写真」); a tap opens the big view (Quick Look, `item.preview`); 「完了」 closes it.
/// 2. `month`: a finger's long press on the photo (0.6 s, the iPhone's 0.8 s: the app's press is 0.5 s, 0.7 s with 「指でも書く」)
///    selects it: four handle elements (`item.handle.tl|tr|bl|br`); a tap outside it (the memo area under the month's grid, no
///    item there) clears the selection.
/// 3. `selected` (the month's first photo selected with its handles at launch): the bottom-right handle dragged 60 pt to the
///    right along the photo's diagonal → the photo's frame grows from its top left with the same ratio (±1 pt); ↶ (「元に戻す」)
///    → the first frame again.
/// 4. `day`: a tap on the event's box where it lies over the photo → no Quick Look, and the event's side opens (1.7: the event
///    editor, 「予定を編集」; 1.8: the event's card). The test does not pin which screen: what it reads is "the event's, not the
///    photo's" (§5.5) — the event editor's or detail's bar, or any element that carries the event's title 「打合せ」 (no item of
///    the day page carries it, and the paper's events have no elements in screenshot mode).
/// 5. `label-sheet` (the label sheet open with two lines of words, yellow): 「緑」 (`sage`) chosen, then 「貼る」 → a label's
///    element whose spoken name has the words (「文字の札、家族旅行 キャンプ」).
/// 6. `month`: a long press on the PDF → its menu has 「開く」, 「表示するページ」 and 「削除」 (other rows may come: 1.8 adds one);
///    「表示するページ」 → the pages (`pdf.pages.grid`) → page 2 → the PDF's element still reads 「PDF、資料提出、3 ページ」 and its
///    value becomes 「2 ページ目を表示」 (`spoken.item.pdfPage`).
/// 7. `day`: 「貼る」 → 「文字の札」 → the label sheet, 「キャンセル」, three times one after another (the walk of 1.7: once no sheet
///    came, and the next press did nothing). The sheet is a sheet of this app, no picker.
/// 8. `day`, 「指でも書く」 off: a tap on the photo, a tap on the event's box → what they open, without PencilKit's own menu over it.
///
/// The items' elements are found by their identifiers (`item.<id>`, `ScreenshotItems.ID`) and, after a change gives an item a
/// new id (a resize, an undo, a new page shown, a new label), by their spoken names and frames. Photos are attached only when a
/// test fails. The steps are the `items UI:` lines.
@MainActor
final class ItemsUITests: XCTestCase {
    /// The words (ja; docs/R1_7_CONTRACT.md §7.1 and §3.13).
    private enum Words {
        static let photo = "写真"                              // spoken.item.photo
        static let notArrived = "、まだ届いていません"              // spoken.item.notArrived
        static let pdf = "PDF、資料提出、3 ページ"                 // spoken.item.pdf.other with demo.event.report and 3
        static let pdfPrefix = "PDF、"
        static let pageOne = "1 ページ目を表示"                    // spoken.item.pdfPage with 1
        static let pageTwo = "2 ページ目を表示"                    // spoken.item.pdfPage with 2
        static let labelPrefix = "文字の札、"                      // spoken.item.label
        static let labelWords = "家族旅行"                        // the label sheet's first line (demo.event.familyTrip)
        static let open = "開く"                                 // item.menu.open
        static let pages = "表示するページ"                        // item.menu.pages
        static let delete = "削除"                               // item.menu.delete
        static let sage = "緑"                                   // label.color.sage
        static let paste = "貼る"                                // label.sheet.add
        static let undo = "元に戻す"                              // toolbar.undo
        static let collapse = "ツールバーをしまう"                   // toolbar.collapse.spoken
        static let editTitle = "予定を編集"                        // event.title.edit
        static let detailTitle = "予定の詳細"                      // event.title.detail
        static let meeting = "打合せ"                             // demo.event.meeting (the day's 10:00 box)
        static let selectAll = "すべてを選択"                       // PencilKit's own menu
        static let insertSpace = "空白を挿入"
    }

    /// The accessibility identifiers (§7.1; `ScreenshotItems.ID` for the items).
    private enum Ids {
        static let monthSky = "item.17a00000-0000-4000-8000-000000000001"
        static let monthSea = "item.17a00000-0000-4000-8000-000000000002"
        static let monthPDF = "item.17a00000-0000-4000-8000-000000000003"
        static let daySky = "item.17a00000-0000-4000-8000-000000000021"
        static let preview = "item.preview"
        static let previewDone = "item.preview.done"
        static let handles = ["item.handle.tl", "item.handle.tr", "item.handle.bl", "item.handle.br"]
        static let menuPrefix = "item.menu."
        static let menuPages = "item.menu.pages"
        static let pagesGrid = "pdf.pages.grid"
        static let pageTwo = "pdf.pages.page.2"
        static let sage = "label.sheet.color.sage"
        static let paste = "label.sheet.add"
        static let cancel = "label.sheet.cancel"
        static let toolbarPaste = "toolbar.paste"
        static let toolbarPasteLabel = "toolbar.paste.label"
    }

    /// The long press's hold (s): over the app's press (0.5 s; 0.7 s with 「指でも書く」, the iPhone's default) by 0.1 s (§5.5).
    private var hold: TimeInterval {
        UIDevice.current.userInterfaceIdiom == .phone ? 0.8 : 0.6
    }

    // MARK: - 1. The photo opens Quick Look

    /// 1 (`month`): the photo's element reads 「写真」; a tap opens Quick Look; 「完了」 closes it.
    func testMonthPhotoOpensQuickLookAndCloses() {
        continueAfterFailure = true
        let name = "1 month photo"
        let app = launch("month", page: "month", name)
        defer { app.terminate() }
        guard let photo = item(app, Ids.monthSea, name) else { return }
        let label = arrivedLabel(photo, name)
        XCTAssertEqual(label, Words.photo, "\(name): the photo's element reads 「写真」")
        let photos = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'item.' AND label == %@", Words.photo))
        // By their identifiers, so one photo's two elements never pass for the two photos.
        let read = Set(photos.allElementsBoundByIndex.map(\.identifier))
        XCTAssertTrue(read.isSuperset(of: [Ids.monthSky, Ids.monthSea]), "\(name): the month's two photos are read 「写真」 (\(read.sorted()))")
        XCTAssertFalse(element(app, Ids.preview).exists, "\(name): no big view before the tap")

        let frame = photo.frame
        tap(app, at: centre(frame), name)
        let preview = element(app, Ids.preview)
        guard preview.waitForExistence(timeout: 15) else {
            return failWithTree(app, "\(name): Quick Look (\(Ids.preview)) after the tap on the photo at \(text(frame))")
        }
        let done = app.buttons[Ids.previewDone]
        guard done.waitForExistence(timeout: 10) else { return failWithTree(app, "\(name): Quick Look's 「完了」") }
        log("\(name): Quick Look open; 「完了」 reads 「\(done.label)」")
        done.tap()
        let closed = waitUntilGone(preview, timeout: 15)
        log("\(name): after 「完了」 Quick Look \(closed ? "closed" : "is STILL UP")")
        XCTAssertTrue(closed, "\(name): 「完了」 closes Quick Look")
        XCTAssertTrue(element(app, Ids.monthSea).waitForExistence(timeout: 10), "\(name): the photo is on the paper again")
    }

    // MARK: - 2. A long press selects; a tap outside clears

    /// 2 (`month`): a long press on the photo shows its four handles; a tap outside the photo takes them away.
    func testLongPressSelectsAPhotoAndATapOutsideClearsIt() {
        continueAfterFailure = true
        let name = "2 month long press"
        let app = launch("month", page: "month", name)
        defer { app.terminate() }
        guard let photo = item(app, Ids.monthSea, name) else { return }
        _ = arrivedLabel(photo, name)
        XCTAssertEqual(handles(app)?.count, 0, "\(name): no handle before the press")

        // Where to tap is read before the press: the selection goes by itself 10 s after it.
        let frame = photo.frame
        guard let outside = outsidePoint(app, avoiding: frame, name) else { return }
        press(app, at: centre(frame), for: hold, name)
        let pressed = Date()
        let shown = waitForHandles(app, count: 4, timeout: 8)
        log("\(name): handles after the press: \(shown.map { "\($0.identifier) \(text($0.frame))" }.joined(separator: ", "))")
        XCTAssertEqual(Set(shown.map(\.identifier)), Set(Ids.handles), "\(name): the four handles after the long press")
        if let corners = corners(shown) {
            XCTAssertEqual(corners.minX, frame.minX, accuracy: 2, "\(name): the handles stand on the photo's corners (left)")
            XCTAssertEqual(corners.minY, frame.minY, accuracy: 2, "\(name): the handles stand on the photo's corners (top)")
            XCTAssertEqual(corners.maxX, frame.maxX, accuracy: 2, "\(name): the handles stand on the photo's corners (right)")
            XCTAssertEqual(corners.maxY, frame.maxY, accuracy: 2, "\(name): the handles stand on the photo's corners (bottom)")
        }
        guard shown.count == 4 else { return keepScreenshot(app, "\(name) — after the press") }

        tap(app, at: outside, name)
        let tapped = seconds(Date().timeIntervalSince(pressed))
        let gone = waitUntil(timeout: 8) { self.handles(app)?.isEmpty == true }
        log("\(name): \(tapped) after the press the tap outside had been made; the handles are \(gone ? "gone" : "STILL THERE") \(seconds(Date().timeIntervalSince(pressed))) after it")
        if !gone { keepScreenshot(app, "\(name) — after the tap outside") }
        XCTAssertTrue(gone, "\(name): a tap outside the photo clears the selection")
    }

    // MARK: - 3. A corner keeps the ratio; ↶ puts it back

    /// 3 (`selected`): the bottom-right handle dragged 60 pt → the photo grows from its top left with the same ratio (±1 pt);
    /// ↶ → the first frame.
    func testDraggingTheBottomRightHandleKeepsTheRatioAndUndoPutsItBack() {
        continueAfterFailure = true
        let name = "3 selected resize"
        let app = launch("selected", page: "month", name)
        defer { app.terminate() }
        guard let photo = item(app, Ids.monthSky, name) else { return }
        _ = arrivedLabel(photo, name)
        let shown = waitForHandles(app, count: 4, timeout: 10)
        guard shown.count == 4, let br = shown.first(where: { $0.identifier == "item.handle.br" }) else {
            return failWithTree(app, "\(name): the four handles of the selected photo (\(shown.map(\.identifier)))")
        }
        let before = photo.frame
        log("\(name): the photo at \(text(before)); handles \(shown.map { "\($0.identifier) \(text($0.frame))" }.joined(separator: ", "))")
        guard before.width > 0, before.height > 0 else { return XCTFail("\(name): the photo's frame \(text(before))") }

        // 60 pt to the right, and down along the photo's diagonal (both axes ask the same scale).
        let from = centre(br.frame)
        let to = CGPoint(x: from.x + 60, y: from.y + 60 * before.height / before.width)
        drag(app, from: from, to: to, name)
        guard let after = waitForPhoto(app, timeout: 10, where: { abs($0.minX - before.minX) <= 1 && abs($0.minY - before.minY) <= 1
            && $0.width > before.width + 20 }) else {
            return failWithTree(app, "\(name): a photo grown from \(text(before)) after the drag")
        }
        log("\(name): after the drag the photo is at \(text(after))")
        XCTAssertEqual(after.minX, before.minX, accuracy: 1, "\(name): the top left stays (x)")
        XCTAssertEqual(after.minY, before.minY, accuracy: 1, "\(name): the top left stays (y)")
        XCTAssertEqual(after.width, before.width + 60, accuracy: 6, "\(name): the photo is about 60 pt wider")
        XCTAssertEqual(after.height, after.width * before.height / before.width, accuracy: 1, "\(name): the same ratio (±1 pt)")

        guard let undo = enabledButton(app, label: Words.undo, timeout: 8, name) else {
            return failWithTree(app, "\(name): 「\(Words.undo)」 (↶) that can be pressed after the resize")
        }
        log("\(name): ↶ at \(text(undo.frame))")
        undo.tap()
        guard let back = waitForPhoto(app, timeout: 10, where: { abs($0.minX - before.minX) <= 1 && abs($0.minY - before.minY) <= 1
            && abs($0.width - before.width) <= 1 && abs($0.height - before.height) <= 1 }) else {
            return failWithTree(app, "\(name): ↶ did not put the photo back at \(text(before))")
        }
        log("\(name): after ↶ the photo is at \(text(back))")
    }

    // MARK: - 4. The event wins over the photo

    /// 4 (`day`): a tap on the event's box over the photo opens the event's side, never Quick Look.
    func testATapOnAnEventOverAPhotoOpensTheEventNotQuickLook() {
        continueAfterFailure = true
        let name = "4 day event over photo"
        let app = launch("day", page: "day", name)
        defer { app.terminate() }
        guard let photo = item(app, Ids.daySky, name) else { return }
        _ = arrivedLabel(photo, name)
        let frame = photo.frame
        // The photo begins at 9:30 and the 打合せ box at 10:00: the box lies on the photo's lower part (its lower 95 lu of 165),
        // in the left of the box's two columns; the point is in the photo's lowest fifth, a quarter of its width from the left.
        let point = CGPoint(x: frame.minX + frame.width * 0.25, y: frame.maxY - frame.height * 0.2)
        log("\(name): the photo at \(text(frame)); the tap at \(text(point))")
        if let early = eventSideShown(app) {
            keepScreenshot(app, "\(name) — before the tap")
            return XCTFail("\(name): the event's side is read before the tap (\(early)); the test cannot tell what the tap opens")
        }
        tap(app, at: point, name)

        let deadline = Date().addingTimeInterval(12)
        var eventSide: String?
        var previewSeen = false
        while Date() < deadline {
            if element(app, Ids.preview).exists {
                previewSeen = true
                break
            }
            if let seen = eventSideShown(app) {
                eventSide = seen
                // A moment more: Quick Look must not come after it either.
                Thread.sleep(forTimeInterval: 1)
                previewSeen = element(app, Ids.preview).exists
                break
            }
            Thread.sleep(forTimeInterval: 0.3)
        }
        log("\(name): Quick Look \(previewSeen ? "SHOWN" : "not shown"); the event's side: \(eventSide ?? "NOT SEEN")")
        if previewSeen || eventSide == nil { keepScreenshot(app, "\(name) — after the tap") }
        XCTAssertFalse(previewSeen, "\(name): the tap on the event's box over the photo does not open Quick Look")
        XCTAssertNotNil(eventSide, "\(name): the tap opens the event's side (1.7: the event editor)")
    }

    // MARK: - 5. A new label in sage

    /// 5 (`label-sheet`): 「緑」, then 「貼る」 → the new label's element reads its words.
    func testALabelPastedInSageReadsItsWords() {
        continueAfterFailure = true
        let name = "5 label sheet"
        let app = launch("label-sheet", page: "month", name)
        defer { app.terminate() }
        let paste = app.buttons[Ids.paste]
        guard paste.waitForExistence(timeout: 30) else { return failWithTree(app, "\(name): the label sheet's 「貼る」") }
        waitUntilResponsive(paste)
        XCTAssertEqual(paste.label, Words.paste, "\(name): the button reads 「貼る」")
        let sage = element(app, Ids.sage)
        guard sage.waitForExistence(timeout: 10) else { return failWithTree(app, "\(name): the colour 「緑」") }
        XCTAssertEqual(sage.label, Words.sage, "\(name): the colour sage reads 「緑」")
        sage.tap()
        let chosen = waitUntil(timeout: 5) { sage.isSelected }
        log("\(name): 「緑」 \(chosen ? "chosen" : "NOT chosen")")
        XCTAssertTrue(chosen, "\(name): 「緑」 is chosen")
        XCTAssertTrue(paste.isEnabled, "\(name): 「貼る」 can be pressed (the sheet has words)")
        paste.tap()
        XCTAssertTrue(waitUntilGone(paste, timeout: 15), "\(name): 「貼る」 closes the sheet")

        let labels = app.descendants(matching: .any).matching(NSPredicate(
            format: "identifier BEGINSWITH 'item.' AND label BEGINSWITH %@ AND label CONTAINS %@", Words.labelPrefix, Words.labelWords))
        guard labels.firstMatch.waitForExistence(timeout: 15) else {
            return failWithTree(app, "\(name): a label's element reading 「\(Words.labelPrefix)\(Words.labelWords)…」")
        }
        let spoken = labels.firstMatch.label
        let words = String(spoken.dropFirst(Words.labelPrefix.count)).trimmingCharacters(in: .whitespaces)
        log("\(name): the new label reads 「\(spoken)」 (\(labels.firstMatch.identifier))")
        XCTAssertFalse(words.isEmpty, "\(name): the label's spoken name has its words")
        XCTAssertTrue(words.hasPrefix(Words.labelWords), "\(name): the words are the sheet's (「\(words)」)")
    }

    // MARK: - 6. The PDF's page

    /// 6 (`month`): the PDF's menu has 「開く」「表示するページ」「削除」; page 2 chosen → the same name, the value of page 2.
    func testPDFMenuChoosesPageTwoAndTheValueFollows() {
        continueAfterFailure = true
        let name = "6 month PDF"
        let app = launch("month", page: "month", name)
        defer { app.terminate() }
        guard let pdf = item(app, Ids.monthPDF, name) else { return }
        _ = arrivedLabel(pdf, name)
        XCTAssertEqual(pdf.label, Words.pdf, "\(name): the PDF reads 「\(Words.pdf)」")
        XCTAssertEqual(pdf.value as? String, Words.pageOne, "\(name): the PDF shows page 1")

        let frame = pdf.frame
        press(app, at: centre(frame), for: hold, name)
        // The menu goes with the selection, 10 s after the press: its rows are read in the look that saw them.
        var rows: [Seen] = []
        let shown = waitUntil(timeout: 8) {
            rows = self.look(app) { $0.hasPrefix(Ids.menuPrefix) } ?? rows
            return rows.count >= 3
        }
        let words = rows.map(\.label)
        log("\(name): the menu: \(rows.map { "\($0.identifier) 「\($0.label)」" }.joined(separator: ", "))")
        guard shown else { return failWithTree(app, "\(name): the PDF's menu after the long press") }
        for word in [Words.open, Words.pages, Words.delete] {
            XCTAssertTrue(words.contains(word), "\(name): the menu has 「\(word)」")
        }

        guard let pages = rows.first(where: { $0.identifier == Ids.menuPages }) else { return failWithTree(app, "\(name): 「\(Words.pages)」 in the menu") }
        tap(app, at: centre(pages.frame), name)
        let grid = element(app, Ids.pagesGrid)
        guard grid.waitForExistence(timeout: 10) else { return failWithTree(app, "\(name): the pages (\(Ids.pagesGrid))") }
        let two = element(app, Ids.pageTwo)
        guard two.waitForExistence(timeout: 10) else { return failWithTree(app, "\(name): page 2 in the pages") }
        log("\(name): the pages open; page 2 reads 「\(two.label)」")
        two.tap()
        XCTAssertTrue(waitUntilGone(grid, timeout: 15), "\(name): choosing page 2 closes the pages")

        let paged = app.descendants(matching: .any).matching(NSPredicate(
            format: "identifier BEGINSWITH 'item.' AND label BEGINSWITH %@ AND value == %@", Words.pdfPrefix, Words.pageTwo))
        guard paged.firstMatch.waitForExistence(timeout: 20) else {
            return failWithTree(app, "\(name): the PDF's element with the value 「\(Words.pageTwo)」")
        }
        let after = paged.firstMatch
        log("\(name): the PDF now reads 「\(after.label)」, value 「\((after.value as? String) ?? "none")」 (\(after.identifier))")
        XCTAssertEqual(after.label, Words.pdf, "\(name): the PDF's name is still 「\(Words.pdf)」")
        XCTAssertEqual(after.value as? String, Words.pageTwo, "\(name): the value is 「\(Words.pageTwo)」")
    }

    // MARK: - 7. The label sheet from the menu

    /// 7 (`day`): 「貼る」 → 「文字の札」 brings the label sheet every time.
    func testTheMenuBringsTheLabelSheetEveryTime() {
        continueAfterFailure = false
        let name = "7 the menu's label"
        let app = launch("day", page: "day", name)
        defer { app.terminate() }
        let button = app.buttons.matching(identifier: Ids.toolbarPaste).firstMatch
        guard button.waitForExistence(timeout: 30) else { return failWithTree(app, "\(name): 「貼る」 on the bar") }
        waitUntilResponsive(button)
        for round in 1...3 {
            button.tap()
            let row = app.buttons.matching(identifier: Ids.toolbarPasteLabel).firstMatch
            guard row.waitForExistence(timeout: 10) else { return failWithTree(app, "\(name): 「文字の札」 in the menu, round \(round)") }
            row.tap()
            let cancel = app.buttons.matching(identifier: Ids.cancel).firstMatch
            guard cancel.waitForExistence(timeout: 10) else { return failWithTree(app, "\(name): the label sheet, round \(round)") }
            log("\(name): round \(round), the sheet is up")
            cancel.tap()
            XCTAssertTrue(waitUntilGone(cancel, timeout: 15), "\(name): 「キャンセル」 closes the sheet, round \(round)")
        }
    }

    // MARK: - 8. PencilKit's own menu stays away from what a tap opens

    /// 8 (`day`, 「指でも書く」 off on both devices): a tap on the photo opens it and a tap on the event's box opens the event's side, and
    /// PencilKit's menu 「すべてを選択」「空白を挿入」 does not come over them. Before 0q-154 it came half a second to two seconds later.
    func testPencilKitsMenuDoesNotComeOverWhatATapOpened() {
        continueAfterFailure = false
        for box in [false, true] {
            let name = "8 no menu over the \(box ? "event" : "photo")"
            let app = launch("day", page: "day", name, finger: false)
            guard let photo = item(app, Ids.daySky, name) else { return }
            _ = arrivedLabel(photo, name)
            // The box lies on the photo's lower part (test 4).
            tap(app, at: CGPoint(x: photo.frame.minX + photo.frame.width * 0.25, y: photo.frame.minY + photo.frame.height * (box ? 0.8 : 0.15)), name)
            // Quiet: a question to the screen holds the app's main thread, and the menu with it.
            Thread.sleep(forTimeInterval: 3)
            XCTAssertTrue(box ? eventSideShown(app) != nil : element(app, Ids.preview).exists, "\(name): the tap opened it")
            let menu = app.descendants(matching: .any).matching(NSPredicate(format: "label IN %@", [Words.selectAll, Words.insertSpace]))
            if menu.count > 0 { keepScreenshot(app, name) }
            XCTAssertEqual(menu.count, 0, "\(name): PencilKit's menu")
            app.terminate()
        }
    }

    // MARK: - Launching and finding

    /// Screenshot mode on 2028-02 with the items' set `set` on the page `page`, in Japanese, portrait. 「指でも書く」 is given
    /// as `hold` takes it (on the iPhone, off on the iPad, chosen: each device's default), whatever an earlier test stored, as
    /// the other touching tests do.
    private func launch(_ set: String, page: String, _ name: String, finger: Bool? = nil) -> XCUIApplication {
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchArguments = [
            "--screenshot-mode", "--screenshot-month", "2028-02", "--screenshot-page", page, "--screenshot-items", set,
            "-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP",
            "-allowFingerDrawing", finger ?? (UIDevice.current.userInterfaceIdiom == .phone) ? "YES" : "NO", "-allowFingerDrawingChosen", "YES",
        ]
        app.launch()
        log("\(name): launched --screenshot-items \(set) on the \(page) page (\(UIDevice.current.userInterfaceIdiom == .pad ? "iPad" : "iPhone"))")
        return app
    }

    /// Any element whose identifier is `identifier`.
    private func element(_ app: XCUIApplication, _ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "identifier == %@", identifier)).firstMatch
    }

    /// The item's element once it is there and the app answers (nil: failed, with the tree).
    private func item(_ app: XCUIApplication, _ identifier: String, _ name: String) -> XCUIElement? {
        let found = element(app, identifier)
        guard found.waitForExistence(timeout: 30) else {
            failWithTree(app, "\(name): the item's element \(identifier)")
            return nil
        }
        waitUntilResponsive(found)
        return found
    }

    /// The element's label once its picture has arrived (no 「、まだ届いていません」), at most 15 s; the last label read.
    @discardableResult
    private func arrivedLabel(_ element: XCUIElement, _ name: String) -> String {
        var label = element.label
        let deadline = Date().addingTimeInterval(15)
        while label.hasSuffix(Words.notArrived), Date() < deadline {
            Thread.sleep(forTimeInterval: 0.5)
            label = element.label
        }
        log("\(name): \(element.identifier) reads 「\(label)」 at \(text(element.frame))")
        return label
    }

    /// An element as one look at the screen found it.
    private struct Seen {
        var identifier: String
        var label: String
        var frame: CGRect
    }

    /// The elements whose identifiers `wanted` takes, each once, from ONE look at the whole app (a `snapshot()`; as
    /// `ItemsJoinedUITests.shown`): a selection and its menu go 10 s after the press (`PaperItemDragController.selectionTimeout`), and
    /// asked one by one the four handles alone took longer than that on a slow machine. nil when the app did not answer the look
    /// (that says nothing about the elements).
    private func look(_ app: XCUIApplication, _ wanted: (String) -> Bool) -> [Seen]? {
        guard let root = try? app.snapshot() else { return nil }
        var found: [Seen] = [], left: [XCUIElementSnapshot] = [root]
        while let next = left.popLast() {
            if wanted(next.identifier), !found.contains(where: { $0.identifier == next.identifier }) {
                found.append(Seen(identifier: next.identifier, label: next.label, frame: next.frame))
            }
            left += next.children.reversed()
        }
        return found
    }

    /// The handles shown now (nil: the app did not answer).
    private func handles(_ app: XCUIApplication) -> [Seen]? {
        look(app) { Ids.handles.contains($0) }
    }

    /// The handles once `count` of them are there (at most `timeout` s), as the look that saw them did; those of the last look at the end.
    private func waitForHandles(_ app: XCUIApplication, count: Int, timeout: TimeInterval) -> [Seen] {
        var shown: [Seen] = []
        _ = waitUntil(timeout: timeout) {
            shown = self.handles(app) ?? shown
            return shown.count >= count
        }
        return shown
    }

    /// The rectangle through the handles' centres (the selected item's corners); nil without the four.
    private func corners(_ handles: [Seen]) -> CGRect? {
        let centres = Dictionary(uniqueKeysWithValues: handles.map { ($0.identifier, centre($0.frame)) })
        guard let tl = centres["item.handle.tl"], let br = centres["item.handle.br"] else { return nil }
        return CGRect(x: tl.x, y: tl.y, width: br.x - tl.x, height: br.y - tl.y)
    }

    /// The frame of a photo's element for which `test` holds, within `timeout` s (a resize and an undo give the photo a new id).
    private func waitForPhoto(_ app: XCUIApplication, timeout: TimeInterval, where test: @escaping (CGRect) -> Bool) -> CGRect? {
        let photos = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'item.' AND label BEGINSWITH %@", Words.photo))
        var found: CGRect?
        _ = waitUntil(timeout: timeout) {
            for index in 0..<photos.count {
                let photo = photos.element(boundBy: index)
                guard photo.exists else { continue }
                let frame = photo.frame
                if test(frame) {
                    found = frame
                    return true
                }
            }
            return false
        }
        if found == nil {
            let frames = (0..<photos.count).map { text(photos.element(boundBy: $0).frame) }
            log("photos now: \(frames.joined(separator: ", "))")
        }
        return found
    }

    /// A point of the paper outside every item: in the memo area under the month's grid (the canvas's lowest part), checked
    /// against every item's frame (nil: failed).
    private func outsidePoint(_ app: XCUIApplication, avoiding frame: CGRect, _ name: String) -> CGPoint? {
        let scrolls = app.scrollViews.allElementsBoundByIndex.filter(\.exists).map(\.frame)
        guard let paper = scrolls.max(by: { $0.width * $0.height < $1.width * $1.height }) else {
            failWithTree(app, "\(name): the paper (the largest scroll view)")
            return nil
        }
        let items = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'item.'"))
        let taken = (0..<items.count).map { items.element(boundBy: $0) }.filter(\.exists).map { $0.frame.insetBy(dx: -24, dy: -24) }
        for fraction in [0.92, 0.86, 0.8] as [CGFloat] {
            let point = CGPoint(x: paper.midX, y: paper.minY + paper.height * fraction)
            if !taken.contains(where: { $0.contains(point) }), !frame.insetBy(dx: -24, dy: -24).contains(point) {
                log("\(name): the paper at \(text(paper)); the point outside every item \(text(point))")
                return point
            }
        }
        failWithTree(app, "\(name): a point of the paper \(text(paper)) outside every item")
        return nil
    }

    /// The event's side, if it is up: the event editor's or detail's bar, or an element that carries the event's title (not an
    /// item's, not the paper's); nil while none is.
    private func eventSideShown(_ app: XCUIApplication) -> String? {
        for title in [Words.editTitle, Words.detailTitle] {
            let bar = app.descendants(matching: .any).matching(NSPredicate(
                format: "identifier == %@ OR (label == %@ AND elementType == %@)", title, title,
                NSNumber(value: XCUIElement.ElementType.staticText.rawValue))).firstMatch
            if bar.exists { return "「\(title)」" }
        }
        let titled = app.descendants(matching: .any).matching(NSPredicate(
            format: "NOT (identifier BEGINSWITH 'item.') AND (label CONTAINS %@ OR value CONTAINS %@)", Words.meeting, Words.meeting)).firstMatch
        if titled.exists { return "an element with 「\(Words.meeting)」 (\(titled.elementType.rawValue) 「\(titled.label)」)" }
        return nil
    }

    /// An enabled 「元に戻す」 that can be pressed within `timeout` s; the bar's row is moved sideways when it lies outside its
    /// visible part (the iPhone's row, as EventDragUITests' `reveal`).
    private func enabledButton(_ app: XCUIApplication, label: String, timeout: TimeInterval, _ name: String) -> XCUIElement? {
        let query = app.buttons.matching(NSPredicate(format: "label == %@ AND enabled == true", label))
        let deadline = Date().addingTimeInterval(timeout)
        repeat {
            for index in 0..<query.count {
                let button = query.element(boundBy: index)
                guard button.exists else { continue }
                if !button.isHittable { reveal(button, in: app, name) }
                if button.isHittable { return button }
            }
            Thread.sleep(forTimeInterval: 0.3)
        } while Date() < deadline
        return nil
    }

    /// Drags the bar's row sideways (held before the lift so it does not coast) until `button` lies in its visible part, left
    /// of 「しまう」, at most 4 times. The drag is on the bar, below the paper: no touch of the canvas.
    private func reveal(_ button: XCUIElement, in app: XCUIApplication, _ name: String) {
        let screen = app.windows.firstMatch.frame
        let collapse = app.buttons[Words.collapse]
        for attempt in 1...4 {
            guard button.exists else { return }
            let right = collapse.exists ? collapse.frame.minX - 18 : screen.maxX - 28
            let left = screen.minX + 16
            let frame = button.frame
            if frame.minX >= left, frame.maxX <= right { return }
            let dx = frame.maxX > right ? -min(frame.maxX - right + 24, screen.width * 0.5) : min(left - frame.minX + 24, screen.width * 0.5)
            let startX = dx < 0 ? screen.minX + screen.width * 0.6 : screen.minX + screen.width * 0.2
            coordinate(app, CGPoint(x: startX, y: frame.midY))
                .press(forDuration: 0.05, thenDragTo: coordinate(app, CGPoint(x: startX + dx, y: frame.midY)),
                       withVelocity: XCUIGestureVelocity(rawValue: 300), thenHoldForDuration: 0.3)
            log("\(name): moved the bar's row by \(number(dx)) pt for 「\(button.label)」 (attempt \(attempt), it was at \(text(frame)))")
        }
    }

    // MARK: - Touches

    /// One finger's tap at `point` (screen pt).
    private func tap(_ app: XCUIApplication, at point: CGPoint, _ name: String) {
        coordinate(app, point).tap()
        log("\(name): tapped \(text(point))")
    }

    /// One finger: down at `point`, still for `hold` s, up.
    private func press(_ app: XCUIApplication, at point: CGPoint, for hold: TimeInterval, _ name: String) {
        let started = Date()
        coordinate(app, point).press(forDuration: hold)
        log("\(name): pressed \(text(point)) for \(seconds(hold)) (\(seconds(Date().timeIntervalSince(started))))")
    }

    /// One finger without a long press: down at `from`, 0.05 s, to `to` at 150 pt/s, 0.3 s still, up (a handle's drag).
    private func drag(_ app: XCUIApplication, from: CGPoint, to: CGPoint, _ name: String) {
        let started = Date()
        coordinate(app, from).press(forDuration: 0.05, thenDragTo: coordinate(app, to), withVelocity: XCUIGestureVelocity(rawValue: 150),
                                    thenHoldForDuration: 0.3)
        log("\(name): dragged \(text(from)) → \(text(to)) (\(seconds(Date().timeIntervalSince(started))))")
    }

    private func coordinate(_ app: XCUIApplication, _ point: CGPoint) -> XCUICoordinate {
        app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0)).withOffset(CGVector(dx: point.x, dy: point.y))
    }

    private func centre(_ frame: CGRect) -> CGPoint {
        CGPoint(x: frame.midX, y: frame.midY)
    }

    // MARK: - Waiting, logs, attachments

    /// true once `condition` holds (polled every 0.3 s), false when it still does not after `timeout` seconds.
    private func waitUntil(timeout: TimeInterval, _ condition: () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() {
            if Date() >= deadline { return false }
            Thread.sleep(forTimeInterval: 0.3)
        }
        return true
    }

    /// Waits (at most `timeout` seconds) until a query of `element` answers within 1 s: a freshly booted simulator can be
    /// busy for a minute or two (YearTapUITests, run 41172398011).
    private func waitUntilResponsive(_ element: XCUIElement, timeout: TimeInterval = 60) {
        let start = Date()
        while Date().timeIntervalSince(start) < timeout {
            let queried = Date()
            _ = element.frame
            if Date().timeIntervalSince(queried) < 1 { break }
            Thread.sleep(forTimeInterval: 1)
        }
    }

    /// true once `element` is gone (polled every 0.5 s), false when it is still there after `timeout` seconds.
    private func waitUntilGone(_ element: XCUIElement, timeout: TimeInterval) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while element.exists {
            if Date() >= deadline { return false }
            Thread.sleep(forTimeInterval: 0.5)
        }
        return true
    }

    private func failWithTree(_ app: XCUIApplication, _ what: String) {
        keepScreenshot(app, what)
        log("\(what): not found. Elements:\n\(app.debugDescription)")
        XCTFail("\(what) was not found")
    }

    /// A photo of the screen, kept only when the test fails (so a passing run adds no photo to any count).
    private func keepScreenshot(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "items " + name
        attachment.lifetime = .deleteOnSuccess
        add(attachment)
    }

    private func text(_ rect: CGRect) -> String {
        "(\(number(rect.minX)), \(number(rect.minY)), \(number(rect.width)) × \(number(rect.height)))"
    }

    private func text(_ point: CGPoint) -> String {
        "(\(number(point.x)), \(number(point.y)))"
    }

    private func number(_ value: CGFloat) -> String {
        String(format: "%.1f", Double(value))
    }

    private func seconds(_ value: TimeInterval) -> String {
        String(format: "%.2f s", value)
    }

    private func log(_ line: String) {
        print("items UI: \(line)")
        NSLog("items UI: %@", line)
    }
}
