import CryptoKit
import InkModel
import Layout
import SwiftUI
import UIKit

// 1.8 (docs/R1_8_CONTRACT.md §3.11 P-7, §4 K-2 and K-8, 0r-31, RF-20; role B): the handwriting of the former all-day band. From M3a to
// M4 the band was part of the paper; since M4b `BandMigration` keeps those lines on the grid at 0:00 (same ids, same y; on the week
// page the x moved by 64 + column × 190.857… lu). Here they go back to a band: into the writable row's page (`wa-…`, `da-…`).
//
// The order is the safety (K-2, RF-20): copies are written to the band's page first; only when that save succeeded do the originals get
// their tombstones. A band save that fails leaves everything as it was. Nothing puts them back afterwards.
//
// A copy's id is made from its original's (`copyId`), so putting one line back twice makes one line: on two devices before they hear of
// each other, and on one whose app ended between the two writes.

/// The rules (pure).
enum BandRestore {
    /// The band's page of a grid page: "w-<first day>" → "wa-<first day>", "d-…" → "da-…"; nil for months, years and the rest.
    static func bandPageId(of gridPageId: String) -> String? {
        if gridPageId.hasPrefix("w-"), let day = DayKey(ymd: String(gridPageId.dropFirst(2))) { return CardPageKey.bandWeek(firstDay: day) }
        if gridPageId.hasPrefix("d-"), let day = DayKey(ymd: String(gridPageId.dropFirst(2))) { return CardPageKey.bandDay(day) }
        return nil
    }

    /// The former band's height (lu), as M3a to M4 laid it out: `min(800, max(60, lanes × 25 (day: 24) + 30))`. Their third term, the
    /// lowest line of the band + 12, is left out: on the grid a band's line and a line written at 0:00 in the same days cannot be
    /// told apart by it, so the smaller height is taken (a line that is not offered stays where it is).
    static func oldBandHeight(week: Bool, laneCount: Int) -> CGFloat {
        min(800, max(60, CGFloat(max(0, laneCount)) * (week ? PaperSpec.allDayLane + PaperSpec.allDayGap : PaperSpec.allDayLane + PaperSpec.dayLaneGap) + 30))
    }

    /// When the all-day area lay on the app's paper (ms since 1970): from the day of the first week and day pages (M3a, 2026-10-12) up
    /// to the day it left the paper (M4b, 2026-10-16), both 0:00 in Japan. No version of these days was public (1.0: 2026-10-30).
    static let bandDays = 1_791_730_800_000..<1_792_076_400_000

    /// Whether `stroke` can be a line of the former band, from what it holds itself: a line of the same place written since is the
    /// grid's (1.0 to 1.7 had no band to write in), and nothing else tells the two apart. Only the offer hangs on it: a line that is
    /// not offered stays on the grid as it was, so what cannot be told is not offered:
    /// - `t` 0: the line had no readable time (`InkStroke`); a `t` before or after the days: written with a wrong clock, or moved or
    ///   put back since (the canvas gives such a line the time of the move);
    /// - a line of the web version (`WebImport`), whatever its `t`: its all-day area never was on the paper.
    static func isOfTheOldBand(_ stroke: InkStroke) -> Bool {
        stroke.dev != WebImport.deviceId && bandDays.contains(stroke.t)
    }

    /// The live grid lines of `page` from the days of the former band (`isOfTheOldBand`) that lie wholly inside its height, oldest first.
    static func candidates(in page: InkPage, laneCount: Int) -> [InkStroke] {
        guard bandPageId(of: page.pageId) != nil else { return [] }
        let height = oldBandHeight(week: page.pageId.hasPrefix("w-"), laneCount: laneCount)
        return page.liveStrokes.filter { stroke in
            guard stroke.cell == .grid, isOfTheOldBand(stroke), let box = stroke.paperBounds(cellOrigin: .zero) else { return false }
            return box.minY >= 0 && box.maxY <= height
        }.sorted { ($0.t, $0.id) < ($1.t, $1.id) }
    }

    /// The id on the band's page of the grid's line `id`: the same on every device and at every try (a long one is told by its SHA-256, an
    /// id holds 128 bytes). `isErased`: a copy that was put back once and erased there does not come again, so the line, still on the
    /// grid, gets the next id.
    static func copyId(of id: String, isErased: (String) -> Bool = { _ in false }) -> String {
        let name = id.utf8.count <= 100 ? id : SHA256.hash(data: Data(id.utf8)).map { String(format: "%02x", $0) }.joined()
        var round = 1
        while true {
            let copy = MUT("RF-68") ? UUID().uuidString : (round == 1 ? "band-" : "band\(round)-") + name
            if !isErased(copy) { return copy }
            round += 1
        }
    }

    /// `strokes` as lines of the band's page, with ids of their own (`copyId`), at the place they had in the band: on the week the column
    /// under a line's middle, its x from that column's left edge (the inverse of `BandMigration`); on the day the band's one cell,
    /// whose left edge is the time column's (72 lu, K-4), so the line stays where it is on the paper.
    static func copies(of strokes: [InkStroke], gridPageId: String, at ms: Int, isErased: (String) -> Bool = { _ in false }) -> [InkStroke] {
        guard let band = band(of: gridPageId) else { return [] }
        return strokes.enumerated().compactMap { index, stroke in
            guard let box = stroke.paperBounds(cellOrigin: .zero), let cell = BandInkLayout.inkCell(forCenterX: box.midX, band: band) else { return nil }
            // A millisecond apart: which line lies over which stays, and no two are written at one time.
            return stroke.translated(by: .zero, from: .zero, to: cell.key, newCellOrigin: cell.origin, id: copyId(of: stroke.id, isErased: isErased), at: ms + index)
        }
    }

    private static func band(of gridPageId: String) -> AllDayBandLayout? {
        guard let day = DayKey(ymd: String(gridPageId.dropFirst(2))) else { return nil }
        if gridPageId.hasPrefix("w-") { return .empty(kind: .week, days: (0..<PaperSpec.weekColumns).map { day.adding(days: $0) }) }
        if gridPageId.hasPrefix("d-") { return .empty(kind: .day, days: [day]) }
        return nil
    }

    enum Outcome: Equatable {
        /// This many lines are in the band now, their originals gone from the grid.
        case restored(Int)
        /// The band's page could not be written (or is full): nothing changed.
        case failed
        /// None of the lines is on the page any more.
        case nothing
    }

    /// Puts `ids` (what the person was shown) of the grid page back into the band. The copies are written first (`bandSave`: all of
    /// them on disk, or false and none anywhere); then the originals are tombstoned (`eraseOriginals`). Should that find no page (it
    /// cannot while the page is shown), the copies stay: the line is offered again and the next try makes no second one (`copyId`).
    /// They are not erased, for that would erase the same line where another device put it back.
    static func restore(ids: Set<String>, in page: InkPage, laneCount: Int, at ms: Int, isErased: (String, String) -> Bool = { _, _ in false },
                        bandSave: ([InkStroke], String) -> Bool, eraseOriginals: ([String]) -> Bool) -> Outcome {
        let originals = candidates(in: page, laneCount: laneCount).filter { ids.contains($0.id) }
        guard !originals.isEmpty, let bandId = bandPageId(of: page.pageId) else { return .nothing }
        let copies = Self.copies(of: originals, gridPageId: page.pageId, at: ms, isErased: { isErased($0, bandId) })
        guard copies.count == originals.count, MUT("RF-20") ? eraseOriginals(originals.map(\.id)) && bandSave(copies, bandId) : bandSave(copies, bandId) && eraseOriginals(originals.map(\.id)) else { return .failed }
        return .restored(originals.count)
    }

    // MARK: The pages where the row was closed

    static let dismissedKey = "relief.bandRestore.dismissed"
    /// The newest pages kept (a page id is short; the list never grows without end).
    static let dismissedLimit = 400

    static func isDismissed(_ gridPageId: String, _ defaults: UserDefaults) -> Bool {
        (defaults.stringArray(forKey: dismissedKey) ?? []).contains(gridPageId)
    }

    static func dismiss(_ gridPageId: String, _ defaults: UserDefaults) {
        var pages = (defaults.stringArray(forKey: dismissedKey) ?? []).filter { $0 != gridPageId }
        pages.append(gridPageId)
        defaults.set(Array(pages.suffix(dismissedLimit)), forKey: dismissedKey)
    }

    /// 設定 › 表示 「以前の終日欄の手書きを戻す」: the row shows again on this page.
    static func showAgain(_ gridPageId: String, _ defaults: UserDefaults) {
        let pages = (defaults.stringArray(forKey: dismissedKey) ?? []).filter { $0 != gridPageId }
        defaults.set(pages, forKey: dismissedKey)
    }
}

/// What the screen keeps for the row: the lines of the shown page (looked for again only when the page or its lanes changed: the screen
/// asks at every scroll), the pages where it was closed, and whether the question is open.
@MainActor
final class BandRestoreBook: ObservableObject {
    @Published var asking = false
    @Published private var closed: Set<String>
    /// While someone writes the row stays as it is (its coming or going would move the paper under the pen).
    var hold: WritingHold?
    private let defaults: UserDefaults
    private var key: Key?
    private var found: [InkStroke] = []
    /// How often the lines were looked for (the tests).
    private(set) var searches = 0

    private struct Key: Equatable {
        var pageId: String
        var updatedAt: Int
        var strokes: Int
        var tombstones: Int
        var laneCount: Int
    }

    init(defaults: UserDefaults = AppSettings.defaults) {
        self.defaults = defaults
        closed = Set(defaults.stringArray(forKey: BandRestore.dismissedKey) ?? [])
    }

    /// The page has such lines, whether the row is closed there or not (the settings' row).
    func has(on page: InkPage?, laneCount: Int) -> Bool {
        page.map { MUT("RF-65") || !lines(on: $0, laneCount: laneCount).isEmpty } ?? false
    }

    /// The lines the row offers on `page`; empty: no row (none there, or closed on this page).
    func offered(on page: InkPage?, laneCount: Int) -> [InkStroke] {
        guard let page, !closed.contains(page.pageId) else { return [] }
        return lines(on: page, laneCount: laneCount)
    }

    private func lines(on page: InkPage, laneCount: Int) -> [InkStroke] {
        let now = Key(pageId: page.pageId, updatedAt: page.updatedAt, strokes: page.strokes.count, tombstones: page.deleted.count, laneCount: laneCount)
        if now != key {
            if let hold, hold.isHeld, key?.pageId == now.pageId {
                hold.wait()
                return found
            }
            key = now
            found = BandRestore.candidates(in: page, laneCount: laneCount)
            searches += 1
        }
        return found
    }

    /// No row any more (its lines are gone, or one may only look): its question goes with it, and does not come back by itself.
    func rowGone() {
        if asking { asking = false }
    }

    /// The row's ×: not again on this page (until the settings ask).
    func close(_ pageId: String) {
        asking = false
        BandRestore.dismiss(pageId, defaults)
        closed.insert(pageId)
    }

    /// 設定 › 表示 「以前の終日欄の手書きを戻す」: the row and its question on the shown page, closed there or not. False: the page has no
    /// such lines.
    func ask(on page: InkPage?, laneCount: Int) -> Bool {
        guard let page, has(on: page, laneCount: laneCount) else { return false }
        BandRestore.showAgain(page.pageId, defaults)
        closed.remove(page.pageId)
        asking = true
        return true
    }
}

extension ScreenPaths {
    /// The pages open on the screen as their sessions hold them, the unsaved lines included: the paper's, then the all-day area's.
    var openPages: [InkPage] {
        let paper = path != .onePage ? span.map { span in span.layout.pages.compactMap { span.page($0.pageId) } } : nil
        return (paper ?? [onePage.page]) + (MUT("RF-66") ? [] : band.window.pageIds.compactMap(band.page))
    }

    /// The grid page the band's row is about: the page in the middle of the window, or the one page.
    var bandGridPage: InkPage? {
        switch path {
        case .onePage: return itemPage(onePage.page.pageId)
        case .joined: return span.flatMap { itemPage($0.focusPageId) }
        case .erasing: return nil
        }
    }

    /// The screen's `revealRect` that takes the paper to 0:00, where the old lines are: y alone (`InkCanvasView.nowLineRevealRect` on
    /// the window; on the one page a rect of no width at `midX`, the middle of what shows).
    func bandTopRect(midX: CGFloat) -> CGRect {
        revealOnWindow(InkCanvasView.nowLineRevealRect(top: 0, nowLine: 1)) ?? CGRect(x: midX, y: 0, width: 0, height: 60)
    }

    /// `BandRestore.restore` on the page the path on the screen holds: the band's page written at once (`BandInkSession.addAndSave`), the
    /// originals tombstoned on the grid's page the way an item's edit reaches it (`applyLocalItemEdit`), and the grid written too.
    func restoreBand(ids: Set<String>, gridPageId: String, laneCount: Int) -> BandRestore.Outcome {
        saveCurrent()
        guard let page = itemPage(gridPageId) else { return .nothing }
        let ms = InkLedger.wallClockMs()
        let outcome = BandRestore.restore(
            ids: ids, in: page, laneCount: laneCount, at: ms, isErased: { [band] in band.isErased($0, on: $1) },
            bandSave: { [band] strokes, id in band.addAndSave(strokes, to: id) },
            eraseOriginals: { ids in
                applyLocalItemEdit(pageId: gridPageId) { page in
                    var out = page
                    out.remove(ids: ids, at: ms)
                    out.updatedAt = BandInkSession.raised(out.updatedAt, over: page.updatedAt, now: Int64(ms))
                    return out
                } != nil
            })
        saveCurrent()
        return outcome
    }
}

// MARK: - The row and the question

/// The small row at the band's bottom, and the question it opens under itself: the lines on a soft light, what will happen, 「戻す」 and
/// 「やめる」.
///
/// The words lie on a slip of the slabs' paper, light in Dark Mode too; its ground is the band's (`BandRestoreGround`), so with the relief
/// on it ends where the paper ends.
struct BandRestoreRow: View {
    static let height: CGFloat = 32
    /// The slip's and the question's margin from the window's side, and their greatest width (pt)【仮】.
    static let margin: CGFloat = 8
    static let widest: CGFloat = 420
    static let largestType = DynamicTypeSize.xLarge

    /// The candidates on the shown page and the picture of them.
    var strokes: [InkStroke]
    @Binding var asking: Bool
    var onOpen: () -> Void
    var onClose: () -> Void
    var onRestore: () -> Void
    /// The band it lies in (`AllDayInkBand`).
    var ground = BandRestoreGround()

    var body: some View {
        slip
            .padding(.vertical, 3)
            .frame(maxWidth: Self.widest, alignment: .leading)
            .padding(.horizontal, Self.margin)
            .frame(maxWidth: .infinity, minHeight: Self.height, maxHeight: Self.height, alignment: .leading)
            .background { ground }
            .overlay(alignment: .topLeading) {
                if asking {
                    BandRestoreQuestion(strokes: strokes, onRestore: { asking = false; onRestore() }, onCancel: { asking = false })
                        .padding(Self.margin)
                        .offset(y: Self.height)
                }
            }
    }

    private var slip: some View {
        HStack(spacing: 0) {
            Button {
                onOpen()
                asking = true
            } label: {
                Label {
                    Text(L.text("band.restore.row")).foregroundStyle(CardLook.ink1)
                } icon: {
                    Image(systemName: "arrow.uturn.up").foregroundStyle(CardLook.accent)
                }
                .font(.footnote)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.leading, 12)
                .frame(maxHeight: .infinity)
                .contentShape(Rectangle())
            }
            .accessibilityShowsLargeContentViewer { Label(L.text("band.restore.row"), systemImage: "arrow.uturn.up") }
            .accessibilityIdentifier("band.restore.row")
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(CardLook.ink2)
                    .frame(width: 44)
                    .frame(maxHeight: .infinity)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(L.text("band.restore.close"))
            .accessibilityShowsLargeContentViewer { Label(L.text("band.restore.close"), systemImage: "xmark") }
            .accessibilityIdentifier("band.restore.close")
        }
        .buttonStyle(.plain)
        // The row is 32 pt tall: its words grow as far as it does; held, they are shown large as a bar's are.
        .dynamicTypeSize(...Self.largestType)
        .background { BandRestorePaper(shape: Capsule(), shadow: 2) }
    }
}

/// What the row lies on: the band's own ground and the line under it (`paperGround`, `bandLine`).
struct BandRestoreGround: View {
    var relief = false
    /// The width of the paper under the band (lu).
    var paperWidth: CGFloat = 0
    var viewport = PaperViewport.zero

    var body: some View {
        Group {
            if relief {
                ReliefStrip(color: ReliefInk.paper, paperWidth: paperWidth, viewport: viewport)
            } else {
                Color(uiColor: PaperPalette.paper)
            }
        }
        .overlay(alignment: .bottom) {
            Group {
                if relief {
                    ReliefStrip(color: ReliefInk.lineStrong, beside: .clear, paperWidth: paperWidth, viewport: viewport)
                } else {
                    Color(uiColor: PaperPalette.lineStrong)
                }
            }
            .frame(height: 1)
        }
    }
}

/// The slip's and the question's own paper: the face of a slab with its hairline and its warm shadow.
private struct BandRestorePaper<S: InsettableShape>: View {
    var shape: S
    /// How far the shadow reaches (pt).
    var shadow: CGFloat

    var body: some View {
        shape.fill(CardLook.face)
            .shadow(color: Color(uiColor: ReliefInk.shadowBrown).opacity(0.22), radius: shadow, y: shadow / 2)
            .overlay(shape.strokeBorder(CardLook.line, lineWidth: CardLook.edge))
    }
}

/// The question under the row. It is paper too: the picture's dark ink is read on it in Dark Mode as in the light one.
struct BandRestoreQuestion: View {
    static let largestType = DynamicTypeSize.accessibility1

    var strokes: [InkStroke]
    var onRestore: () -> Void
    var onCancel: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let picture = Self.picture(of: strokes) {
                ScrollView(.horizontal, showsIndicators: false) {
                    Image(uiImage: picture)
                        .padding(8)
                        .background(CardLook.accent.opacity(0.10), in: RoundedRectangle(cornerRadius: CardLook.smallCorner, style: .continuous))
                }
                .frame(maxHeight: 88)
                .accessibilityHidden(true)
            }
            Text(L.text("band.restore.question")).font(.subheadline.weight(.semibold))
            Text(L.text("band.restore.otherDevice")).font(.footnote).foregroundStyle(CardLook.ink2)
            HStack {
                Button(L.text("band.restore.cancel"), role: .cancel, action: onCancel)
                    .cardButton()
                    .accessibilityIdentifier("band.restore.cancel")
                Spacer()
                Button(L.text("band.restore.restore"), action: onRestore)
                    .buttonStyle(.borderedProminent)
                    .foregroundStyle(.white)
                    .accessibilityIdentifier("band.restore.restore")
            }
            .padding(.top, 2)
        }
        // The panel hangs under a row of 32 pt: its words are never cut to what the row has (the other device's warning is among them).
        .fixedSize(horizontal: false, vertical: true)
        .padding(16)
        .frame(maxWidth: BandRestoreRow.widest, alignment: .leading)
        .cardInk()
        .background { BandRestorePaper(shape: RoundedRectangle(cornerRadius: 16, style: .continuous), shadow: 14) }
        // Larger, the two buttons would lie under an iPhone's tools: neither answer could be given.
        .dynamicTypeSize(...Self.largestType)
        .environment(\.colorScheme, .light)
    }

    /// The lines as they lie on the grid.
    static func picture(of strokes: [InkStroke]) -> UIImage? {
        let boxes = strokes.compactMap { $0.paperBounds(cellOrigin: .zero) }
        guard let first = boxes.first else { return nil }
        let bounds = boxes.dropFirst().reduce(first) { $0.union($1) }.insetBy(dx: -4, dy: -4)
        let cells: [CellKey: CGRect] = [.grid: CGRect(x: 0, y: 0, width: bounds.maxX, height: bounds.maxY)]
        let zoom = min(1, 72 / max(1, bounds.height))
        return InkSnapshot.image(strokes: strokes, cells: cells, bounds: bounds, zoom: zoom, scale: 2)
    }
}
