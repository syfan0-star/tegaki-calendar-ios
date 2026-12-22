import Foundation
import CoreGraphics
import InkModel
import Layout

// tools/span-compat, the part for 1.3 (commit 955fe678ec9f999ac45fac1b372f246e43c02f95, build 26, on sale since
// 2026-11-20; CI: `git archive 955fe67 TegakiKit` at v13; docs/M7D_CONTRACT.md §5.3). Its pages are laid out as its
// screen lays them out: the week with its memo below 24:00 (`WeekLayoutInput.freeMemo`: the `extra` cell 1.3 gave
// the week; without it the week is 1.2.3's), and the week's and the day's last cell with the floor of a window
// (`extraFloor` from `SpanAlign`, as `SpanSession.layoutPages` passes it on the joined path). A week page of a
// Sunday is laid out with the Sunday start, the others with the Monday start (K-11), as v123. Only this version has
// an extra check (`versionExtraChecks`): 1.3's guard of the save (1.8: and that it refuses the page ids of compat-relief).

let versionName = "1.3 (955fe67)"
let versionFolder = "v13"

/// What 1.3 draws of each fixture (the live strokes of the cells its layout has: the day's `grid` and `extra`, the
/// week's `grid` and its memo `extra`, the month's day cells and `memo`, the year's day cells), counted from the
/// files. A new fixture needs its row here (and in AppTests/Real13LedgerTests.swift's `drawnBy13`).
let expectedDrawn: [String: Int?] = [
    "d-2026-11-03.overhang-right.json": 2,    // grid and extra
    "m1-2026-11.overhang-right.json": 2,      // memo and the day cell 2026-11-08
    "w-2026-11-02.overhang-left.json": 1,
    "y-2026.overhang.json": 2,                // 01-20 and 12-20
    "w-2026-11-16.move-source.json": 1,       // the moved stroke's tombstone is not a stroke
    "w-2026-11-23.move-destination.json": 1,
    "d-2026-11-09.extra-cross.json": 1,       // extra
    "d-2026-11-10.extra-cross.json": 1,       // extra
    "w-2026-12-14.week-memo.json": 4,         // the two grid strokes and the week memo's two (extra): 1.3's week has the memo
    "w-2026-12-21.week-memo-neighbor.json": 1, // the week memo's one (extra)
    "w-2026-12-20.week-memo-sunday.json": 1,  // the Sunday start opens it; the week memo's one (extra)
    "w-2026-11-08.sunday-overhang.json": 2,   // the Sunday start opens it; both grid strokes
    "m1-2026-11.overlap-day.json": 2,         // the day cells 2026-11-30 and 2026-12-01
    "m1-2026-12.overlap-day.json": 2,
    "w-2026-11-30.photo-text.json": 1,        // the photo and the text label are not strokes
    "w-2026-12-07.photo-text-neighbor.json": 1,
]

/// 1.4.3 (docs/R1_4_3_CONTRACT.md §8.3, 0g-30): what 1.3 draws of each compat-span-143 fixture (the month and the year
/// joined sideways), written out from the files. Every file holds one live stroke in a cell 1.3's layout has:
/// its month, laid out with the Monday start here as every month, has those day cells and the memo, its year all
/// 372 cells. So it draws it, overhanging or not; a row 1.4.3 lengthened grows here from the page's own ink.
/// The Sunday-start month (fixture 11) holds a memo line only, which every week start draws. A new fixture of that folder
/// needs its row here.
let expectedDrawn143: [String: Int?] = [
    "m1-2026-11.memo-left.json": 1,           // 8: memo, x −160 … 260
    "m1-2026-10.move-source.json": 1,         // 9: the stroke left on 2026-11-01; the moved one's tombstone is not a stroke
    "m1-2026-11.move-destination.json": 1,    // 9: the copy on 2026-11-01
    "y-2026.december-right.json": 1,          // 10: 12-10, past the right edge
    "y-2027.date-column.json": 1,             // 10: 01-20, x −128 … 70
    "m1-2026-11.memo-sunday.json": 1,         // 11: memo (shape sunday)
    "y-2026.row-floor.json": 1,               // 12: 06-15, 350 lu down its row
    "m1-2026-11.last-row.json": 1,            // 13: 2026-12-03, 600 lu down row 6
]

/// 1.7 (docs/R1_7_CONTRACT.md §4.2, 0q-35): what 1.3 draws of each compat-span-17 fixture (pages with 1.7's items:
/// photos, PDFs and text labels, tools 1.3 does not know, so it keeps them and draws none), written out from the files.
/// Only strokes count. 1.3's layout has: the Monday grid's day cells and the memo, the day's grid and extra, the week's grid and its memo extra
/// (the Sunday start for a Sunday page). A new fixture of that folder needs its row here.
let expectedDrawn17: [String: Int?] = [
    "m1-2028-02.items.json": 2,          // 1: the day cell 2028-02-10 and the memo; the photo, the PDF and the 3 labels are not strokes
    "m1-2028-02.sunday-memo.json": 0,    // 2: items only (shape sunday)
    "w-2028-02-07.items.json": 0,        // 3: items only (the photo in grid, the label in the week memo, the photo over the event)
    "w-2028-02-06.items-sunday.json": 0, // 4: the Sunday start opens it; items only
    "d-2028-02-14.items.json": 3,        // 5: grid and extra
    "d-2028-02-15.moved.json": 0,        // 6: the moved copy and two tombstones, no stroke
    "d-2028-02-16.cap.json": 1,          // 7: its one stroke (the 30 items are not strokes)
    "m1-2028-03.future.json": 0,         // 8: items only
]

/// 1.8 (docs/R1_8_CONTRACT.md §4, §5.4): what 1.3 draws of each compat-relief fixture (one page of each id 1.8 adds: the week's
/// and the day's all-day band, the day card's and an event card's margin). 1.3 has no page of these ids (its navigation makes
/// only "d-", "w-", "m1-" and "y-"), so it never opens them: every row is nil. It carries them unchanged (the sync, the export,
/// the import), which the Probe checks for every file. A new fixture of that folder needs its row here.
let expectedDrawnRelief: [String: Int?] = [
    "wa-2027-03-01.band.json": nil,                       // 1: the week band (3 columns, a tombstone, a label)
    "da-2027-03-02.band.json": nil,                       // 2: the day band (a photo)
    "dc-2027-03-02.note.json": nil,                       // 3: the day card's margin (a PDF)
    "ec-5385a18d531e690c00d8aa77fabbc1e7.note.json": nil, // 4: an event card's margin (a label)
]

/// 1.3's layout of the page, as its screen makes it (no event, the page's ink bottoms, Japan's holidays). The floor
/// of the last cell is the one a window whose tallest page is this one gives (`SpanAlign.dayFloors` /
/// `weekFloors` of its `extra` bottom, `.redecide` as at an opening); the one-page path passes none (0). Neither is
/// ever above what the page's own ink needs, so both give the same cells.
func versionLayout(_ ref: PageRef, page: InkPage) -> (pageId: String, cells: [CellKey: CGRect]) {
    let ink = page.inkBottoms()
    let extraBottoms = [ink[.extra] ?? 0]
    switch ref {
    case .day(let d):
        let floor = SpanAlign.dayFloors(previous: .none, extraInkBottoms: extraBottoms, change: .redecide).dayExtra
        let l = DayLayoutEngine.layout(DayLayoutInput(day: d, events: [], inkBottoms: ink, now: probeNow, calendar: tokyo, extraFloor: floor))
        return (l.pageId, l.cells)
    case .week(let d):
        let start: WeekStart = d.weekday == 0 ? .sunday : .monday
        let floor = SpanAlign.weekFloors(previous: .none, extraInkBottoms: extraBottoms, change: .redecide).weekExtra
        let l = WeekLayoutEngine.layout(WeekLayoutInput(focus: d, events: [], inkBottoms: ink, now: probeNow, calendar: tokyo, weekStart: start,
                                                        extraFloor: floor, freeMemo: true))
        return (l.pageId, l.cells)
    case .month(let ym):
        let l = MonthLayoutEngine.layout(MonthLayoutInput(month: ym, events: [], inkBottoms: ink, now: probeNow, calendar: tokyo))
        return (l.pageId, l.cells)
    case .year(let y):
        let l = YearLayoutEngine.layout(YearLayoutInput(year: y, events: [], inkBottoms: ink, now: probeNow, calendar: tokyo))
        return (l.pageId, l.cells)
    }
}

/// 1.3 only (docs/M7D_CONTRACT.md §5.3 2): every fixture page through 1.3's guard of the save
/// (`SpanGuard.checkForSave`, what `PageSlot.persist` runs before every save on both paths) must come out `.ok`:
/// nothing stripped, nothing dropped, the page id of the form 1.3 writes, so a 1.3 device that saves the page again
/// loses nothing. And through its guard of the ways out (`checkForTransfer`: its import, export and the page of a
/// PDF): no window name. A fixture that holds a window name ("<pageId>|…", "span~…") fails here.
func versionExtraChecks(pages: [InkPage]) {
    var repaired = 0
    var notOwn = 0
    for (index, page) in pages.enumerated() {
        let label = "\(page.pageId) (fixture page \(index + 1) of \(pages.count))"
        if pageRef(page.pageId) == nil {
            // 1.8 (docs/R1_8_CONTRACT.md §4, F2; compat-relief): a page id that is not of 1.3's write form ("wa-", "da-",
            // "dc-", "ec-"). 1.3 has no screen for it and never saves it (its sync only carries it), and its save door
            // refuses it, so 1.3 cannot write over it; its transfer door passes it (the export and the import keep it).
            notOwn += 1
            if case .refused = SpanGuard.checkForSave(page) {
                check(true, "\(label): 1.3's SpanGuard.checkForSave refuses a page id that is not its own (it never saves it)")
            } else {
                check(false, "\(label): 1.3's SpanGuard.checkForSave refuses a page id that is not its own (it never saves it)")
            }
            check(SpanGuard.checkForTransfer(page), "\(label): 1.3's SpanGuard.checkForTransfer passes it (no window name)")
            check(PageNavigation.parse(pageId: page.pageId) == nil, "\(label): 1.3's PageNavigation.parse reads no page of it (1.3 never opens it)")
            continue
        }
        switch SpanGuard.checkForSave(page) {
        case .ok:
            check(true, "\(label): 1.3's SpanGuard.checkForSave saves it as it is")
        case .repaired(_, let stripped, let dropped):
            repaired += 1
            check(false, "\(label): 1.3's SpanGuard.checkForSave repairs it (stripped \(stripped), dropped \(dropped)): a 1.3 device saving it again changes it")
        case .refused:
            repaired += 1
            check(false, "\(label): 1.3's SpanGuard.checkForSave refuses its page id")
        }
        check(SpanGuard.checkForTransfer(page), "\(label): 1.3's SpanGuard.checkForTransfer passes it (no window name)")
    }
    print("SpanGuard of \(versionName): \(pages.count) pages through checkForSave and checkForTransfer, \(repaired) repaired or refused"
          + (notOwn > 0 ? ", \(notOwn) not of its write form (refused as expected)" : ""))
}
