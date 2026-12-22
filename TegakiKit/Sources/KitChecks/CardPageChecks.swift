// KitChecks: the page ids of 1.8 (docs/R1_8_CONTRACT.md §3.10, §3.11, §5.1, §5.4, §8.3; K-1, K-10, K-11, F2, 0r-48; role K),
// section "card pages (1.8)": the four new forms `wa-`, `da-`, `dc-`, `ec-` (made and read by `CardPageKey`, strict), the
// `ec-` key of RP-8's form, the cells `band:`, `band`, `note`, `note:`, that `wb-` and `db-` stay what the frozen KitChecks
// say (never made, never read, not of the write form), and F2: a page of each new form, with its cells, goes through import
// and export (`SpanGuard.checkForTransfer`), as a later version's page does. The frozen SpanInkChecks.swift and its expected
// regex are not touched. The write form of the new ids and `SpanName`'s band prefixes come with the one re-attachment of the
// frozen `SpanGuard` (G8, role G) and are checked there. main.swift calls `runCardPageChecks()` after `runPaperItemChecks()`.
import Foundation
import CoreGraphics
import Layout
import InkModel

func runCardPageChecks() {
    section("card pages (1.8)")
    let before = passed + failures.count
    cardPageFormChecks()
    cardPageEventKeyChecks()
    cardPageCellChecks()
    cardPageTransferChecks()
    print("   \(passed + failures.count - before) checks in this section")
}

// MARK: - The forms

private func cardPageFormChecks() {
    typealias K = CardPageKey
    // Every day of 2026-12 … 2029-01 as each form: made, read back, the same day.
    var day = DayKey(year: 2026, month: 12, day: 1)
    var made = Set<String>()
    while day < DayKey(year: 2029, month: 2, day: 1) {
        for id in [K.bandDay(day), K.dayCard(day)] {
            checkEqual(K.day(of: id), day, "card pages: \(id) reads back its day")
            check(made.insert(id).inserted, "card pages: \(id) is made once")
        }
        checkEqual(K.kind(of: K.bandDay(day)), .bandDay, "card pages: da- of \(day)")
        checkEqual(K.kind(of: K.dayCard(day)), .dayCard, "card pages: dc- of \(day)")
        for ws in [WeekStart.monday, .sunday] {
            let id = K.bandWeek(containing: day, weekStart: ws)
            checkEqual(K.bandWeekStart(id), ws, "card pages: \(id) is of the \(ws) form (K-11)")
            check(day.dayNumber - K.day(of: id)!.dayNumber >= 0 && day.dayNumber - K.day(of: id)!.dayNumber < 7,
                  "card pages: \(id) is the week of \(day)")
        }
        // A wa- id of any other weekday is no page.
        let wd = day.weekday
        checkEqual(K.kind(of: "wa-" + day.description), wd == 0 || wd == 1 ? .bandWeek : nil, "card pages: wa-\(day) (weekday \(wd))")
        day = day.adding(days: 1)
    }
    // The table of §5.4: right forms, no date, a wrong weekday, upper-case hex, 31 and 33 characters, proto- + the new
    // forms, prefixed names.
    let hex32 = String(repeating: "0123456789abcdef", count: 2)
    let rows: [(String, CardPageKey.Kind?)] = [
        ("wa-2027-03-01", .bandWeek), ("wa-2027-02-28", .bandWeek), ("da-2027-03-02", .bandDay), ("dc-2027-03-02", .dayCard),
        ("ec-" + hex32, .eventCard),
        ("wa-", nil), ("da-", nil), ("dc-", nil), ("ec-", nil), ("wa-2027-03-03", nil), ("da-2027-02-29", nil), ("dc-2027-00-10", nil),
        ("ec-" + hex32.uppercased(), nil), ("ec-" + String(hex32.dropLast()), nil), ("ec-" + hex32 + "0", nil),
        ("proto-wa-2027-03-01", nil), ("proto-da-2027-03-02", nil), ("proto-dc-2027-03-02", nil), ("proto-ec-" + hex32, nil),
        ("dc-2027-03-02|note", nil), ("ec-\(hex32)|note:2027-03-02", nil), ("wa-2027-03-01|band:2027-03-02", nil), ("span~card~0", nil),
        ("wb-2026-11-02", nil), ("db-2026-11-02", nil), ("WA-2027-03-01", nil), ("dc-2027-3-2", nil), ("dc-\u{0662}\u{0660}\u{0662}\u{0667}-03-02", nil),
        ("d-2027-03-02", nil), ("w-2027-03-01", nil), ("m1-2027-03", nil), ("y-2027", nil), ("", nil), (" dc-2027-03-02", nil),
    ]
    for (id, kind) in rows {
        checkEqual(K.kind(of: id), kind, "card pages: the kind of \(id.debugDescription)")
    }
    // K-1, K-10: no id made starts with "allday", holds "|" or "~", or holds anything but ASCII lower case, digits and "-".
    for id in made {
        check(!id.hasPrefix("allday") && id.allSatisfy { ("a"..."z").contains($0) || ("0"..."9").contains($0) || $0 == "-" },
              "card pages: \(id) is ASCII lower case, digits and hyphens (K-1, K-10)")
    }
    // wb- and db- stay as the frozen checks say: never made, never read, not of the write form (0r-48).
    for id in ["wb-2026-11-02", "db-2026-11-02", "wb-2027-03-01", "db-2027-03-02"] {
        check(K.kind(of: id) == nil && !SpanGuard.isWriteForm(id), "card pages: \(id) is no 1.8 page and not of the write form")
    }
    check(!made.contains { $0.hasPrefix("wb-") || $0.hasPrefix("db-") }, "card pages: wb- and db- are never made")
    // The four new forms are no page of 1.0〜1.7's navigation (an older version opens none of them).
    for id in ["wa-2027-03-01", "da-2027-03-02", "dc-2027-03-02", "ec-" + hex32] {
        check(PageNavigation.parse(pageId: id) == nil, "card pages: \(id) is no page of the old navigation")
    }
}

// MARK: - The event key (RP-8)

private func cardPageEventKeyChecks() {
    typealias K = CardPageKey
    let series = "8F0C2C1E-5B7A-4C11-9E1D-3A2B6C4D5E6F"
    // sha256("<series>\n<YYYY-MM-DD>"), first 32 hex, worked out apart from the code.
    let known: [(String, String, String)] = [
        (series, "2027-03-15", "ec-f77d1edca00f0d6b7603a801e4f9fc9d"),
        (series, "2027-03-29", "ec-9175967186bf58611de562cd0d7a1b41"),
        ("local-only-id", "2027-03-02", "ec-9dc598b00f8502b57bc0a7de5319caad"),
        ("", "2027-03-02", "ec-bb8ce2bb2bc7e7aece77f54dea70eaba"),
    ]
    for (s, d, key) in known {
        checkEqual(K.eventCard(seriesExternalId: s, occurrenceDay: DayKey(ymd: d)!), key, "card pages: the ec- key of \(s.debugDescription) on \(d)")
    }
    // A weekly series over two years: one key per occurrence, each 35 characters of the strict form, each read as ec-.
    var keys = Set<String>()
    var day = DayKey(year: 2027, month: 1, day: 4)
    for _ in 0..<104 {
        let key = K.eventCard(seriesExternalId: series, occurrenceDay: day)
        check(key.count == 35 && K.kind(of: key) == .eventCard, "card pages: \(key) is of the strict ec- form")
        keys.insert(key)
        day = day.adding(days: 7)
    }
    checkEqual(keys.count, 104, "card pages: every occurrence has its own key (RF-10)")
    // The detached occurrence's id ends in /RID=<seconds of the original start since 2001>: the same key (RF-40).
    var tokyoZone = Calendar(identifier: .gregorian)
    tokyoZone.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    day = DayKey(year: 2027, month: 3, day: 15)
    for week in 0..<20 {
        let start = tokyoZone.date(from: DateComponents(year: day.year, month: day.month, day: day.day, hour: 9))!
        let rid = Int(start.timeIntervalSinceReferenceDate)
        let plain = K.eventCard(externalId: series, occurrenceDate: start, timeZone: tokyoZone.timeZone, allDay: false, repeats: true, isSaved: true,
                                deviceTimeZone: tokyoZone.timeZone)
        let detached = K.eventCard(externalId: "\(series)/RID=\(rid)", occurrenceDate: start, timeZone: tokyoZone.timeZone, allDay: false, repeats: true,
                                   isSaved: true, deviceTimeZone: tokyoZone.timeZone)
        checkEqual(detached, plain, "card pages: week \(week): the detached occurrence keeps its key (RF-40)")
        // The series moved by 30 minutes keeps the day (RF-41).
        let moved = K.eventCard(externalId: series, occurrenceDate: start.addingTimeInterval(1800), timeZone: tokyoZone.timeZone, allDay: false,
                                repeats: true, isSaved: true, deviceTimeZone: tokyoZone.timeZone)
        checkEqual(moved, plain, "card pages: week \(week): the series moved by 30 minutes keeps its key (RF-41)")
        // An event that does not repeat keeps one key on every day it is moved to (0r-71, RF-54), and it is not an
        // occurrence's key.
        let single = K.eventCard(externalId: series, occurrenceDate: start, timeZone: tokyoZone.timeZone, allDay: week % 2 == 0, repeats: false,
                                 isSaved: true, deviceTimeZone: tokyoZone.timeZone)
        checkEqual(single, K.eventCard(seriesExternalId: series, occurrenceDay: nil), "card pages: week \(week): a one-off event's key has no day (0r-71)")
        check(single != plain, "card pages: week \(week): a one-off event's key is not an occurrence's")
        day = day.adding(days: 7)
    }
    // Only a trailing "/RID=<ASCII digits>" is cut.
    let cuts: [(String, String)] = [
        ("a/RID=1", "a"), ("a/RID=", "a/RID="), ("a/RID=1x", "a/RID=1x"), ("a/RID=1/b", "a/RID=1/b"), ("a/rid=1", "a/rid=1"),
        ("a/RID=1/RID=2", "a/RID=1"), ("/RID=0", ""), ("a/RID=\u{0661}", "a/RID=\u{0661}"), ("", ""),
    ]
    for (id, series) in cuts {
        checkEqual(K.seriesId(id), series, "card pages: the series of \(id.debugDescription)")
    }
    // Not saved, or no id: no key.
    let now = Date(timeIntervalSinceReferenceDate: 827_971_200)
    let utc = TimeZone(identifier: "UTC")!
    for repeats in [false, true] {
        check(K.eventCard(externalId: series, occurrenceDate: now, timeZone: nil, allDay: false, repeats: repeats, isSaved: false, deviceTimeZone: utc) == nil
              && K.eventCard(externalId: "", occurrenceDate: now, timeZone: nil, allDay: false, repeats: repeats, isSaved: true, deviceTimeZone: utc) == nil,
              "card pages: no ec- key before the save or without an id (repeats \(repeats))")
    }
    // sha256(<id>) without a day, worked out apart from the code.
    checkEqual(K.eventCard(seriesExternalId: series, occurrenceDay: nil), "ec-4453f93a85ffc35cfa3a3edfe8c1b992", "card pages: the ec- key of a one-off event")
}

// MARK: - The cells

private func cardPageCellChecks() {
    typealias K = CardPageKey
    var day = DayKey(year: 2027, month: 1, day: 1)
    for _ in 0..<400 {
        checkEqual(K.bandCellDay(K.bandCell(day)), day, "card pages: band:\(day) reads back")
        checkEqual(K.noteCellDay(K.eventNoteCell(day)), day, "card pages: note:\(day) reads back")
        check(!K.bandCell(day).raw.hasPrefix("allday") && !K.eventNoteCell(day).raw.contains("|"), "card pages: the cells of \(day) (K-1, K-10)")
        day = day.adding(days: 1)
    }
    checkEqual([K.bandDayCell.raw, K.dayNoteCell.raw], ["band", "note"], "card pages: the day band's and the day card's cell")
    for raw in ["band", "note", "band:2027-02-30", "note:2027-3-2", "allday:2027-03-02", "band:", "note:", "grid", "2027-03-02"] {
        check(K.bandCellDay(CellKey(raw: raw)) == nil, "card pages: \(raw) is no band day")
        check(K.noteCellDay(CellKey(raw: raw)) == nil, "card pages: \(raw) is no note day")
    }
}

// MARK: - F2: through import and export

private func cardPageTransferChecks() {
    let hex32 = String(repeating: "c0ffee", count: 6).prefix(32)
    let rows: [(String, [String])] = [
        ("wa-2027-03-01", ["band:2027-03-01", "band:2027-03-07"]),
        ("wa-2027-02-28", ["band:2027-02-28"]),
        ("da-2027-03-02", ["band"]),
        ("dc-2027-03-02", ["note"]),
        ("ec-" + hex32, ["note:2027-03-02", "note:2027-03-09"]),
    ]
    for (id, cells) in rows {
        var page = InkPage(pageId: id)
        for (i, cell) in cells.enumerated() {
            page.add(InkStroke(id: String(format: "0f0e0d0c-0b0a-4000-9000-%012x", i + 1), cell: CellKey(raw: cell), tool: .pen, color: "#1f2937",
                               t: 1_800_000_000_000, dev: "kitchecks",
                               points: [InkPoint(x: 10, y: 10, dtMs: 0, sizeW: 2, sizeH: 2, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.5)]))
        }
        check(SpanGuard.checkForTransfer(page), "card pages: \(id) with its cells goes through import and export (F2)")
        check(!SpanGuard.isWindowName(id) && cells.allSatisfy { !SpanGuard.isWindowName($0) }, "card pages: \(id) and its cells are no window names")
        // The page's JSON round trip keeps the id and the cells.
        let back = InkPage(json: page.jsonValue)
        check(back.pageId == id && Set(back.liveStrokes.map(\.cell.raw)) == Set(cells), "card pages: \(id) keeps its id and cells through JSON")
    }
}
