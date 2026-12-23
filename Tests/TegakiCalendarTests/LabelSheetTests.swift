import CoreGraphics
import InkModel
import SwiftUI
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.1 rows 4 and 8, §3.9's 「表示するページ」, §3.13, §3.14): the label sheet's decisions — a new
// label needs words, an open one unchanged writes nothing, read only only closes, the words stop at 1,000 characters, the
// five colours in their order read by name, the three sizes — and the page chooser's: a tap on another page chooses it,
// the page shown or a page outside the PDF chooses nothing, the cells' pictures are drawn one at a time in the order asked,
// a cell that left before its turn is not drawn. The words are ja (`-testLanguage ja`).

@MainActor
final class LabelSheetTests: XCTestCase {
    private let draft = LabelDraft(text: "駅で待ち合わせ", color: .sage, size: .large)

    func testANewLabelNeedsWords() {
        XCTAssertEqual(LabelSheetLogic.commit(.new, initial: .new, mode: .new, readOnly: false), .none)
        XCTAssertEqual(LabelSheetLogic.commit(LabelDraft(text: " \n ", color: .rose, size: .small), initial: .new, mode: .new,
                                              readOnly: false), .none, "blank words: 「貼る」 is greyed")
        XCTAssertEqual(LabelSheetLogic.commit(draft, initial: .new, mode: .new, readOnly: false), .add(draft))
        XCTAssertEqual(LabelSheetLogic.commit(LabelDraft(text: "\n 札 \n", color: .sky, size: .medium), initial: .new,
                                              mode: .new, readOnly: false),
                       .add(LabelDraft(text: "札", color: .sky, size: .medium)), "the blank ends are not written")
    }

    func testAnOpenLabelWritesOnlyAChange() {
        XCTAssertEqual(LabelSheetLogic.commit(draft, initial: draft, mode: .edit, readOnly: false), .close,
                       "unchanged: no copy, no tombstone")
        var colour = draft
        colour.color = .stone
        XCTAssertEqual(LabelSheetLogic.commit(colour, initial: draft, mode: .edit, readOnly: false), .update(colour))
        var size = draft
        size.size = .small
        XCTAssertEqual(LabelSheetLogic.commit(size, initial: draft, mode: .edit, readOnly: false), .update(size))
        var words = draft
        words.text = "改札で待ち合わせ"
        XCTAssertEqual(LabelSheetLogic.commit(words, initial: draft, mode: .edit, readOnly: false), .update(words))
    }

    func testReadOnlyOnlyCloses() {
        var changed = draft
        changed.text = "書き換え"
        XCTAssertEqual(LabelSheetLogic.commit(changed, initial: draft, mode: .edit, readOnly: true), .close,
                       "§3.14: changing a label is .moveSelection")
        XCTAssertEqual(LabelSheetLogic.commit(changed, initial: .new, mode: .new, readOnly: true), .close)
        XCTAssertEqual(LabelSheetLogic.confirmTitle(.edit, readOnly: true), "完了")
        XCTAssertEqual(LabelSheetLogic.confirmTitle(.new, readOnly: true), "完了")
    }

    /// §3.1 row 23: read only, a colour or a size touched changes nothing and gives the notice (`onBlocked`).
    func testReadOnlyBlocksAChangeTried() {
        XCTAssertTrue(LabelSheetLogic.blocksChange(readOnly: true))
        XCTAssertFalse(LabelSheetLogic.blocksChange(readOnly: false))
    }

    /// §3.13: the size buttons' words are 12, 16 and 22 pt at the default text size and grow with Dynamic Type up to AX5.
    func testTheSizeButtonsFollowDynamicType() {
        for size in LabelSheetLogic.sizes {
            XCTAssertEqual(LabelSheetLogic.sizeButtonPoints(size, category: .large), CGFloat(size.lu), accuracy: 0.01, "\(size)")
            let biggest = LabelSheetLogic.sizeButtonPoints(size, category: .accessibilityExtraExtraExtraLarge)
            XCTAssertGreaterThan(biggest, CGFloat(size.lu) * 2, "\(size) at AX5")
            XCTAssertLessThan(LabelSheetLogic.sizeButtonPoints(size, category: .extraSmall), CGFloat(size.lu), "\(size)")
        }
        let small = LabelSheetLogic.sizeButtonPoints(.small, category: .accessibilityLarge)
        let large = LabelSheetLogic.sizeButtonPoints(.large, category: .accessibilityLarge)
        XCTAssertLessThan(small, large, "the steps stay apart")
    }

    func testTheWordsStopAtAThousandCharacters() {
        XCTAssertEqual(PaperItem.maxTextLength, 1000)
        let long = String(repeating: "字", count: 1_200)
        XCTAssertEqual(LabelSheetLogic.clamp(long).count, 1000)
        XCTAssertEqual(LabelSheetLogic.clamp("短い"), "短い")
        let written = LabelSheetLogic.commit(LabelDraft(text: long, color: .yellow, size: .medium), initial: .new, mode: .new,
                                             readOnly: false)
        guard case .add(let words) = written else { return XCTFail("\(written)") }
        XCTAssertEqual(words.text.count, 1000)
    }

    func testTheColoursAndSizes() {
        XCTAssertEqual(LabelSheetLogic.colors, [.yellow, .rose, .sage, .sky, .stone], "the names' order (§3.13)")
        XCTAssertEqual(LabelSheetLogic.sizes, [.small, .medium, .large])
        XCTAssertEqual(LabelSheetLogic.colors.map(LabelSheetLogic.colorName), ["黄", "ピンク", "緑", "水色", "グレー"],
                       "every colour is read as a word")
        XCTAssertEqual(LabelSheetLogic.sizes.map(LabelSheetLogic.sizeTitle), ["小", "中", "大"])
        XCTAssertEqual(LabelSheetLogic.colorIdentifier(.sage), "label.sheet.color.sage")
        XCTAssertEqual(LabelSheetLogic.sizeIdentifier(.large), "label.sheet.size.large")
        XCTAssertEqual(LabelSheetLogic.confirmIdentifier(.new), "label.sheet.add")
        XCTAssertEqual(LabelSheetLogic.confirmIdentifier(.edit), "label.sheet.done")
        XCTAssertEqual(LabelSheetLogic.confirmTitle(.new), "貼る")
        XCTAssertEqual(LabelSheetLogic.confirmTitle(.edit), "完了")
    }

    /// The sheet's preview is the paper's label: the face in the colour's face, the darker edge only below it.
    func testThePreviewShowsTheFace() throws {
        for color in LabelColor.allCases {
            let view = LabelSheetPreview(draft: LabelDraft(text: "i", color: color, size: .small)).frame(width: 260)
            let renderer = ImageRenderer(content: view)
            renderer.scale = 1
            let image = try XCTUnwrap(renderer.cgImage)
            let space = try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB))
            let context = try XCTUnwrap(CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8,
                                                  bytesPerRow: image.width * 4, space: space,
                                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
            context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
            let bytes = try XCTUnwrap(context.data).assumingMemoryBound(to: UInt8.self)
            let at = (image.height / 2 * image.width + image.width / 2 + 40) * 4
            let face = try XCTUnwrap(PaperPalette.rgba(hex: PaperItemStyle.faceHex(color)))
            for (index, channel) in [face.r, face.g, face.b].enumerated() {
                XCTAssertEqual(CGFloat(bytes[at + index]), channel * 255, accuracy: 3, "\(color) channel \(index)")
            }
        }
    }

    func testANewLabelIsYellowAndMedium() {
        XCTAssertEqual(LabelDraft.new, LabelDraft(text: "", color: .yellow, size: .medium))
    }

    func testAnOpenLabelReadsItsItem() {
        let item = PaperItem(id: "00000000-0000-4000-8000-000000000001", kind: .text, cell: "memo",
                             rect: CGRect(x: 0, y: 0, width: 192, height: 40), t: 1, text: "札", color: "purple", size: 21)
        XCTAssertEqual(LabelDraft(item: item), LabelDraft(text: "札", color: .yellow, size: .large),
                       "an unknown colour reads yellow, a size the nearest step")
    }

    // MARK: 「表示するページ」

    func testAChoiceOfPage() {
        XCTAssertEqual(PDFPageChooserLogic.choice(2, current: 1, pageCount: 3), 2)
        XCTAssertNil(PDFPageChooserLogic.choice(1, current: 1, pageCount: 3), "the page shown: nothing changes")
        XCTAssertNil(PDFPageChooserLogic.choice(4, current: 1, pageCount: 3))
        XCTAssertNil(PDFPageChooserLogic.choice(0, current: 1, pageCount: 3))
        XCTAssertEqual(PDFPageChooserLogic.caption(2), "2 ページ")
        XCTAssertEqual(PDFPageChooserLogic.pageIdentifier(2), "pdf.pages.page.2")
    }

    func testThePicturesAreDrawnOneAtATimeInTheOrderAsked() async throws {
        let log = DrawLog()
        let thumbnails = PDFPageThumbnails(load: { page in
            await log.started(page)
            return Self.picture()
        })
        thumbnails.request(3)
        thumbnails.request(1)
        thumbnails.request(2)
        thumbnails.request(1)
        thumbnails.cancel(2)
        await waitUntil { thumbnails.images.count == 2 && thumbnails.running == nil }
        XCTAssertEqual(Set(thumbnails.images.keys), [1, 3])
        let order = await log.order
        XCTAssertEqual(order, [3, 1], "in the order asked; a cell that left (2) is not drawn; 1 once")
        let most = await log.most
        XCTAssertEqual(most, 1, "one at a time")
        XCTAssertEqual(thumbnails.loads, 2)
        thumbnails.request(3)
        XCTAssertEqual(thumbnails.loads, 2, "a picture made is not made again")
    }

    func testAPageThatCannotBeDrawnShowsItsNumberOnly() async {
        let thumbnails = PDFPageThumbnails(load: { _ in nil })
        thumbnails.request(1)
        await waitUntil { !thumbnails.failed.isEmpty && thumbnails.running == nil }
        XCTAssertEqual(thumbnails.failed, [1])
        thumbnails.request(1)
        XCTAssertEqual(thumbnails.loads, 1)
    }

    /// Until `condition` holds, at most 5 seconds (the pictures are drawn off the main actor).
    private func waitUntil(_ condition: () -> Bool) async {
        let deadline = Date().addingTimeInterval(5)
        while !condition(), Date() < deadline {
            try? await Task.sleep(nanoseconds: 5_000_000)
        }
    }

    private actor DrawLog {
        private(set) var order: [Int] = []
        private(set) var most = 0
        private var running = 0

        func started(_ page: Int) async {
            order.append(page)
            running += 1
            most = max(most, running)
            await Task.yield()
            running -= 1
        }
    }

    nonisolated private static func picture() -> CGImage? {
        let context = CGContext(data: nil, width: 4, height: 4, bitsPerComponent: 8, bytesPerRow: 0,
                                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
        return context?.makeImage()
    }
}
