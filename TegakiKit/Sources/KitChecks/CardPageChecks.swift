// KitChecks: the page ids of 1.8 (docs/R1_8_CONTRACT.md §3.10, §3.11, §5.1, §5.4, §8.3; K-1, K-10, K-11, F2, 0r-48; role K),
// section "card pages (1.8)": the four new forms `wa-`, `da-`, `dc-`, `ec-` (made and read by `CardPageKey`, strict), the
// `ec-` key of RP-8's form, the cells `band:`, `band`, `note`, `note:`, that `wb-` and `db-` stay what the frozen KitChecks
// say (never made, never read, not of the write form), and F2: a page of each new form, with its cells, goes through import
// and export (`SpanGuard.checkForTransfer`), as a later version's page does. The frozen SpanInkChecks.swift and its expected
// regex are not touched. The write form of the new ids and `SpanName`'s band prefixes come with the one re-attachment of the
// frozen `SpanGuard` (G8, role G) and are checked there. main.swift calls `runCardPageChecks()` after `runPaperItemChecks()`.
//
// Role G (D1a, §5.1 G8, §5.4, RF-8, RF-9): the guard's half, `cardPageGuardChecks()`. The write form of the four new ids
// (`SpanGuard.isWriteForm`, `savesPageId`, `checkForSave` in both modes) and `SpanName`'s band prefixes "wa-…|" and "da-…|"
// (`isPrefixed`, `split`, `strip`, aliases, `SpanGuard.isWindowName`), each against expectations worked out apart from the
// code (NSRegularExpression with ASCII classes and Foundation's calendar, as SpanInkChecks.swift does for the 1.3 forms); the
// 1.3 forms keep the answers of the frozen regex; a band window's names round trip through the save's repair.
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
    cardPageGuardChecks()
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

// MARK: - The guard: the write form, the band prefixes, the save (G8, role G)

/// The expectations of the guard's half, worked out apart from `SpanGuard`, `SpanName` and `CardPageKey`.
private enum CardGuardExpect {
    /// "wa-" / "da-" / "dc-" + YYYY-MM-DD with ASCII digits, the whole id.
    static let dayForm = try! NSRegularExpression(pattern: "^(wa|da|dc)-([0-9]{4})-([0-9]{2})-([0-9]{2})\\z")
    /// "ec-" + 32 lower-case hex, the whole id.
    static let eventForm = try! NSRegularExpression(pattern: "^ec-[0-9a-f]{32}\\z")
    /// §6.1's prefix form widened by 1.8's band pages: "wa-…|" and "da-…|" (dc- and ec- make no window).
    static let prefixForm = try! NSRegularExpression(pattern: "^(?:[dw]-[0-9]{4}-[0-9]{2}-[0-9]{2}|m1-[0-9]{4}-[0-9]{2}|y-[0-9]{4}|(?:wa|da)-[0-9]{4}-[0-9]{2}-[0-9]{2})\\|")

    /// Is the id one of the four new forms: an existing day (Foundation's calendar), "wa-" on a Monday or a Sunday?
    static func newForm(_ id: String) -> Bool {
        if SpanInk.matches(eventForm, id) { return true }
        guard let m = dayForm.firstMatch(in: id, range: NSRange(id.startIndex..., in: id)),
              let kind = Range(m.range(at: 1), in: id), let y = Range(m.range(at: 2), in: id).flatMap({ Int(id[$0]) }),
              let mo = Range(m.range(at: 3), in: id).flatMap({ Int(id[$0]) }), let d = Range(m.range(at: 4), in: id).flatMap({ Int(id[$0]) }) else { return false }
        var c = DateComponents()
        c.year = y
        c.month = mo
        c.day = d
        guard y >= 1, c.isValidDate(in: SpanFixtures.utc), let date = SpanFixtures.utc.date(from: c) else { return false }
        guard id[kind] == "wa" else { return true }
        let weekday = SpanFixtures.utc.component(.weekday, from: date) // 1 = Sunday, 2 = Monday
        return weekday == 1 || weekday == 2
    }

    /// What this version writes: the 1.3 forms by the frozen regex, or one of the four new forms.
    static func writeForm(_ id: String) -> Bool {
        SpanInk.expectedWriteForm(id) || newForm(id)
    }

    /// The page in front of a prefixed name, by the widened regex.
    static func prefix(_ name: String) -> (page: String, local: String)? {
        guard SpanInk.matches(prefixForm, name), let bar = name.firstIndex(of: "|") else { return nil }
        return (String(name[..<bar]), String(name[name.index(after: bar)...]))
    }
}

private func cardPageGuardChecks() {
    typealias E = CardGuardExpect
    let hex32 = "0123456789abcdef0123456789abcdef"

    // 1. The write form: the table of §5.4 (right forms, no date, a wrong weekday, a day that does not exist, upper-case
    //    hex, 31 and 33 characters, "proto-" in front, prefixed names, wb- and db-, other spellings, white space, a day
    //    that exists written in 13 bytes another way).
    let rows: [(String, Bool)] = [
        ("wa-2027-03-01", true), ("wa-2027-02-28", true), ("wa-2026-12-27", true), ("wa-2028-02-28", true), ("da-2027-03-02", true),
        ("dc-2027-03-02", true), ("da-2028-02-29", true), ("dc-2024-02-29", true), ("ec-" + hex32, true), ("ec-" + String(repeating: "0", count: 32), true),
        ("ec-" + String(repeating: "f", count: 32), true), ("da-0001-01-01", true), ("dc-9999-12-31", true),
        ("wa-", false), ("da-", false), ("dc-", false), ("ec-", false), ("wa-2027-03", false), ("dc-2027", false),
        ("wa-2027-03-02", false), ("wa-2027-03-03", false), ("wa-2027-03-06", false), ("wa-2027-02-30", false),
        ("da-2027-02-29", false), ("dc-2027-02-30", false), ("dc-2027-00-10", false), ("da-2027-13-01", false), ("dc-2027-03-32", false),
        ("ec-" + hex32.uppercased(), false), ("ec-0123456789ABCDEF0123456789abcdef", false), ("ec-" + String(hex32.dropLast()), false),
        ("ec-" + hex32 + "0", false), ("ec-" + String(hex32.dropLast()) + "g", false), ("ec-" + String(hex32.dropLast()) + "-", false),
        ("proto-wa-2027-03-01", false), ("proto-da-2027-03-02", false), ("proto-dc-2027-03-02", false), ("proto-ec-" + hex32, false),
        ("wa-2027-03-01|band:2027-03-02", false), ("da-2027-03-02|band", false), ("dc-2027-03-02|note", false),
        ("ec-\(hex32)|note:2027-03-02", false), ("wa-2027-03-01|", false), ("dc-2027-03-02|", false), ("ec-\(hex32)|", false),
        ("wb-2026-11-02", false), ("db-2026-11-02", false), ("wb-2027-03-01", false), ("db-2027-03-02", false), ("dd-2027-03-02", false),
        ("WA-2027-03-01", false), ("Dc-2027-03-02", false), ("EC-" + hex32, false), ("dc-2027-3-2", false), ("dc-2027-03-2", false),
        ("da-20270-03-02", false), ("dc-2027-03-020", false), ("dc-2027/03/02", false), ("dc-2027-03-02x", false), ("xdc-2027-03-02", false),
        ("dc-\u{0662}\u{0660}\u{0662}\u{0667}-03-02", false), ("wa-\u{FF12}\u{FF10}\u{FF12}\u{FF17}-03-01", false),
        (" dc-2027-03-02", false), ("dc-2027-03-02 ", false), ("dc-2027-03-02\n", false), ("ec-\(hex32)\n", false), ("ec- \(String(hex32.dropLast()))", false),
        ("wa+2027-03-01", false), ("dc-+027-03-02", false), ("dc--027-03-02", false), ("ec_" + hex32, false), ("span~card~0", false),
        // 13 bytes, digits and hyphens, a day that exists but not written exactly so (DayKey reads it; the guard does not).
        ("dc-2027-3-002", false), ("da-02027-3-02", false), ("wa-2027-3-001", false), ("dc-2027-003-2", false), ("da-002027-3-2", false),
    ]
    for (id, want) in rows {
        checkEqual(E.writeForm(id), want, "card guard: the expectation of \(id.debugDescription) (the table itself)")
        checkEqual(SpanGuard.isWriteForm(id), want, "card guard: \(id.debugDescription) is\(want ? "" : " not") of the write form (G8-1)")
        checkEqual(SpanGuard.savesPageId(id), want, "card guard: the app saves \(id.debugDescription): \(want)")
        checkEqual(SpanGuard.checkForSave(InkPage(pageId: id)), want ? .ok : .refused,
                   "card guard: an empty page \(id.debugDescription) is \(want ? "saved" : "refused") (release)")
        // G8-3: the prototype saves "proto-" + exactly the same ids, and refuses every real one.
        checkEqual(SpanGuard.savesPageId("proto-" + id, mode: .prototype), want, "card guard: the prototype saves proto-\(id.debugDescription): \(want) (G8-3)")
        checkEqual(SpanGuard.checkForSave(InkPage(pageId: "proto-" + id), mode: .prototype), want ? .ok : .refused,
                   "card guard: the prototype page proto-\(id.debugDescription) is \(want ? "saved" : "refused") (G8-3)")
        if !id.hasPrefix("proto-") {
            checkEqual(SpanGuard.checkForSave(InkPage(pageId: id), mode: .prototype), .refused, "card guard: the prototype refuses the real id \(id.debugDescription)")
        }
        checkEqual(CardPageKey.kind(of: id) != nil, want, "card guard: \(id.debugDescription) — CardPageKey reads exactly what the guard saves")
    }

    // 2. Every day of 2026-12 … 2029-01 as each form, and each made id: the guard saves exactly what CardPageKey makes and
    //    reads (wa- on a Monday or a Sunday only); the 1.3 forms of the same days keep the frozen regex's answer.
    var day = DayKey(year: 2026, month: 12, day: 1)
    var made = 0
    while day < DayKey(year: 2029, month: 2, day: 1) {
        for id in ["wa-", "da-", "dc-"].map({ $0 + day.description }) {
            checkEqual(SpanGuard.isWriteForm(id), E.newForm(id), "card guard: \(id) (weekday \(day.weekday))")
            checkEqual(SpanGuard.isWriteForm(id), CardPageKey.kind(of: id) != nil, "card guard: \(id) saved ⇔ read by CardPageKey")
        }
        for id in [CardPageKey.bandDay(day), CardPageKey.dayCard(day), CardPageKey.bandWeek(containing: day, weekStart: .monday),
                   CardPageKey.bandWeek(containing: day, weekStart: .sunday), CardPageKey.eventCard(seriesExternalId: "series-\(day.dayNumber % 97)", occurrenceDay: day)] {
            check(SpanGuard.isWriteForm(id) && SpanGuard.checkForSave(InkPage(pageId: id)) == .ok, "card guard: the made id \(id) is saved")
            made += 1
        }
        for id in ["d-", "w-"].map({ $0 + day.description }) {
            checkEqual(SpanGuard.isWriteForm(id), SpanInk.expectedWriteForm(id), "card guard: \(id) keeps the frozen regex's answer")
        }
        day = day.adding(days: 1)
    }
    check(made >= 3_900, "card guard: \(made) made ids saved (≥ 3,900)")

    // 3. Random ids from the pieces of the forms: the guard ⇔ the regex (the 1.3 forms and the new ones), and ⇔ CardPageKey for
    //    the new prefixes.
    var rng = Rng(seed: 0x1_8C4D_0008)
    let heads = ["wa-", "da-", "dc-", "ec-", "wb-", "db-", "d-", "w-", "m1-", "y-", "WA-", "dA-", "proto-wa-", "", "e-", "w"]
    let digits = Array("0123456789")
    let hexChars = Array("0123456789abcdefABCDEFg-")
    var randomIds = 0, writeForms = 0
    for _ in 0..<6_000 {
        let head = heads[rng.int(heads.count)]
        var id = head
        switch rng.int(5) {
        case 0, 1: // a date, sometimes one that does not exist, sometimes the wrong length
            let y = rng.int(3) == 0 ? String(rng.int(10_000)) : String(format: "%04d", 2026 + rng.int(4))
            let m = String(format: rng.int(5) == 0 ? "%d" : "%02d", rng.int(14))
            let d = String(format: rng.int(5) == 0 ? "%d" : "%02d", rng.int(33))
            id += y + "-" + m + "-" + d
        case 2: // hex, 30…34 characters
            id += String((0..<(30 + rng.int(5))).map { _ in rng.int(4) == 0 ? hexChars[rng.int(hexChars.count)] : hexChars[rng.int(16)] })
        case 3: // digits and hyphens
            id += String((0..<(8 + rng.int(4))).map { _ in rng.int(4) == 0 ? "-" : digits[rng.int(10)] })
        default: // a date of the band's year, a Monday as often as not
            let n = DayKey(year: 2027, month: 1, day: 4).adding(days: rng.int(2) == 0 ? 7 * rng.int(52) : rng.int(365))
            id += n.description
        }
        if rng.int(12) == 0 { id += ["|", "|band", " ", "x", "\n"][rng.int(5)] }
        let want = E.writeForm(id)
        checkEqual(SpanGuard.isWriteForm(id), want, "card guard random: \(id.debugDescription)")
        if ["wa-", "da-", "dc-", "ec-"].contains(where: { id.hasPrefix($0) }) {
            checkEqual(SpanGuard.isWriteForm(id), CardPageKey.kind(of: id) != nil, "card guard random: \(id.debugDescription) saved ⇔ read by CardPageKey")
        }
        randomIds += 1
        if want { writeForms += 1 }
    }
    print("   card guard random: \(randomIds) ids, \(writeForms) of the write form")
    check(writeForms >= 500 && randomIds - writeForms >= 2_000, "card guard random: \(writeForms) of the write form (≥ 500) and \(randomIds - writeForms) not (≥ 2,000)")

    // 4. SpanName's band prefixes (§3.11, 0r-34): "wa-…|" and "da-…|" are window names, "dc-…|" and "ec-…|" are not, and the
    //    1.3 forms keep the frozen regex's answers.
    let names: [String] = [
        "wa-2027-03-01|band:2027-03-02", "wa-2027-03-01|band:2027-03-07", "da-2027-03-02|band", "wa-2027-02-28|band:2027-02-28",
        "da-2027-03-02|", "wa-2027-03-01|span~a~3", "da-2027-03-02|w-2027-03-01|grid", "wa-2027-03-01|da-2027-03-02|band",
        "wa-2027-03-03|band:2027-03-03", "wa-2027-02-30|x", "da-2027-13-45|x", // the form only, as "w-2026-13-45|grid"
        "dc-2027-03-02|note", "ec-\(hex32)|note:2027-03-02", "dc-2027-03-02|", "ec-\(hex32)|",
        "wb-2026-11-02|x", "db-2026-11-02|x", "WA-2027-03-01|x", "Da-2027-03-02|x", "wa-2027-3-01|x", "da-2027-03-2|x", "wa-20270-03-01|x",
        "wa-\u{FF12}\u{FF10}\u{FF12}\u{FF17}-03-01|x", "da-\u{0662}\u{0660}\u{0662}\u{0667}-03-02|x", "xwa-2027-03-01|x", "wa-2027-03-01x|y",
        "wa-2027-03-01", "da-2027-03-02", "wa-2027-03-01 |x", " da-2027-03-02|x", "wa|2027", "da-|x", "wa-2027-03-01~x",
        "band:2027-03-02", "band", "note", "note:2027-03-02",
    ] + SpanFixtures.realNames + SpanFixtures.prefixedNames.map(\.name)
    for name in names {
        let want = E.prefix(name)
        checkEqual(SpanName.isPrefixed(name), want != nil, "card guard: \(name.debugDescription) is\(want == nil ? " not" : "") prefixed")
        check(SpanName.split(name).map { [$0.page, $0.local] } == want.map { [$0.page, $0.local] },
              "card guard: \(name.debugDescription) splits into \(want.map { "\($0.page) | \($0.local)" } ?? "nothing")")
        checkEqual(SpanName.strip(id: name), want?.local ?? name, "card guard: \(name.debugDescription) stripped")
        checkEqual(SpanGuard.isWindowName(name), want != nil || name.hasPrefix("span~"), "card guard: \(name.debugDescription) is\(want == nil ? " not" : "") a window name")
        if !name.hasPrefix("wa-") && !name.hasPrefix("da-") {
            checkEqual(SpanGuard.isWindowName(name), SpanInk.isWindowName(name), "card guard: \(name.debugDescription) keeps the frozen regex's answer")
        }
    }
    // Every band page of 2027 × the band's cells and a stroke id: prefixed, split back, stripped, aliased.
    day = DayKey(year: 2027, month: 1, day: 1)
    var bandNames = 0
    for _ in 0..<365 {
        let week = CardPageKey.bandWeek(containing: day, weekStart: day.dayNumber % 2 == 0 ? .monday : .sunday)
        for (page, cell) in [(week, CardPageKey.bandCell(day)), (CardPageKey.bandDay(day), CardPageKey.bandDayCell)] {
            let prefixedCell = SpanName.prefixed(cell, page: page)
            let strokeId = "0f0e0d0c-0b0a-4000-9000-\(String(format: "%012x", day.dayNumber))"
            let prefixedId = SpanName.prefixed(id: strokeId, page: page)
            check(SpanName.split(prefixedCell.raw).map { $0.page == page && $0.local == cell.raw } == true
                  && SpanName.strip(prefixedCell) == cell && SpanName.strip(id: prefixedId) == strokeId
                  && SpanGuard.isWindowName(prefixedCell.raw) && SpanGuard.isWindowName(prefixedId),
                  "card guard: \(page)'s \(cell.raw) and a stroke id round trip through the prefix")
            let alias = SpanName.alias(page: page, number: day.dayNumber % 1000)
            check(SpanName.aliasNumber(alias).map { $0.page == page && $0.number == day.dayNumber % 1000 } == true,
                  "card guard: \(page)'s alias reads back")
            bandNames += 1
        }
        for (page, cell) in [(CardPageKey.dayCard(day), CardPageKey.dayNoteCell), (CardPageKey.eventCard(seriesExternalId: "s", occurrenceDay: day), CardPageKey.eventNoteCell(day))] {
            let name = page + "|" + cell.raw
            check(!SpanName.isPrefixed(name) && SpanName.strip(id: name) == name && !SpanGuard.isWindowName(name),
                  "card guard: \(page) makes no window (\(name) is no window name)")
        }
        day = day.adding(days: 1)
    }
    checkEqual(bandNames, 730, "card guard: 365 week-band and 365 day-band names")

    // 5. The save of each new page (§3.10, §3.11): its own cells save untouched and go out; the names of its band window are
    //    stripped on its own page and dropped on another page; an added id with "|" is dropped (K-10); and the repaired
    //    page saves untouched, goes out and reads back the same through JSON.
    let ec = CardPageKey.eventCard(seriesExternalId: "8F0C2C1E-5B7A-4C11-9E1D-3A2B6C4D5E6F", occurrenceDay: DayKey(year: 2027, month: 3, day: 15))
    let pages: [(String, [String])] = [
        ("wa-2027-03-01", ["band:2027-03-01", "band:2027-03-03", "band:2027-03-07"]), ("wa-2027-02-28", ["band:2027-02-28", "band:2027-03-06"]),
        ("da-2027-03-02", ["band"]), ("dc-2027-03-02", ["note"]), (ec, ["note:2027-03-15", "note:2027-03-22"]),
    ]
    func pen(_ id: String, _ cell: String, _ t: Int) -> InkStroke {
        InkStroke(id: id, cell: CellKey(raw: cell), tool: .pen, color: "#1f2937", t: t, dev: "kitchecks",
                  points: (0..<3).map { InkPoint(x: 20 + CGFloat($0) * 10, y: 12, dtMs: 8 * $0, sizeW: 2, sizeH: 2, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.5) })
    }
    for (pageId, cells) in pages {
        var page = InkPage(pageId: pageId)
        for (i, cell) in cells.enumerated() { page.add(pen(String(format: "0f0e0d0c-0b0a-4000-9000-%012x", i + 1), cell, 1_800_000_000_000 + i)) }
        page.deleted["0f0e0d0c-0b0a-4000-9000-0000000000ff"] = 1_800_000_000_100
        page.unknownStrokes["0f0e0d0c-0b0a-4000-8000-000000000001"] = .object(["id": .string("0f0e0d0c-0b0a-4000-8000-000000000001"), "tool": .string("text"),
                                                                                 "cell": .string(cells[0]), "t": .number(1_800_000_000_050)])
        checkEqual(SpanGuard.checkForSave(page), .ok, "card guard: \(pageId) with its cells, a tombstone and an item saves untouched")
        check(SpanGuard.checkForTransfer(page), "card guard: \(pageId) with its cells goes out")
        checkEqual(SpanGuard.checkForSave(page, added: Set(page.strokes.keys)), .ok, "card guard: \(pageId) with its own strokes just added saves untouched")
        let bytes = try? InkPageCodec.encode(page)
        check(bytes.flatMap { try? InkPageCodec.decode($0) } == page, "card guard: \(pageId) reads back through the codec")

        // Its band window's names (only the band pages make one).
        let band = pageId.hasPrefix("wa-") || pageId.hasPrefix("da-")
        var window = page
        let own = SpanName.prefixed(id: "0f0e0d0c-0b0a-4000-9000-0000000000a1", page: pageId)
        let other = SpanName.prefixed(id: "0f0e0d0c-0b0a-4000-9000-0000000000a2", page: pageId.hasPrefix("da-") ? "wa-2027-03-01" : "da-2027-03-02")
        window.add(pen(own, SpanName.prefixed(CellKey(raw: cells[0]), page: pageId).raw, 1_800_000_000_200))
        window.add(pen(other, cells[0], 1_800_000_000_201))
        if band {
            check(!SpanGuard.checkForTransfer(window), "card guard: \(pageId) holding its band window's names never goes out")
            guard case .repaired(let fixed, let stripped, let dropped) = SpanGuard.checkForSave(window) else {
                check(false, "card guard: \(pageId) holding its band window's names is repaired")
                continue
            }
            checkEqual(stripped, [own], "card guard: \(pageId): its own prefix is stripped")
            checkEqual(dropped, [other], "card guard: \(pageId): another band page's prefix is dropped")
            check(fixed.strokes["0f0e0d0c-0b0a-4000-9000-0000000000a1"]?.cell.raw == cells[0] && fixed.strokes[other] == nil && fixed.strokes[own] == nil,
                  "card guard: \(pageId): the stripped stroke is on its own cell, the other page's is left out")
            check(page.strokes.allSatisfy { fixed.strokes[$0.key] == $0.value } && fixed.deleted == page.deleted && fixed.unknownStrokes == page.unknownStrokes,
                  "card guard: \(pageId): every other item is kept")
            checkEqual(SpanGuard.checkForSave(fixed), .ok, "card guard: \(pageId): the repaired page saves untouched")
            check(SpanGuard.checkForTransfer(fixed), "card guard: \(pageId): the repaired page goes out")
            let back = (try? InkPageCodec.encode(fixed)).flatMap { try? InkPageCodec.decode($0) }
            check(back == fixed, "card guard: \(pageId): the repaired page reads back through the codec")
        } else {
            // A card margin makes no window: "dc-…|…" / "ec-…|…" is a name that merely holds "|", kept as read...
            var holds = page
            let barred = pageId + "|0f0e0d0c-0b0a-4000-9000-0000000000a3"
            holds.add(pen(barred, cells[0], 1_800_000_000_202))
            checkEqual(SpanGuard.checkForSave(holds), .ok, "card guard: \(pageId): \(barred) is no window name and is kept as read")
            check(SpanGuard.checkForTransfer(holds), "card guard: \(pageId): \(barred) goes out")
            // ...unless this session added it (K-10: no "|" in what 1.3 and later make).
            guard case .repaired(_, let stripped, let dropped) = SpanGuard.checkForSave(holds, added: [barred]) else {
                check(false, "card guard: \(pageId): an added id with | is repaired")
                continue
            }
            check(stripped.isEmpty && dropped == [barred], "card guard: \(pageId): an added id with | is dropped (K-10)")
            // A band page's prefix on a card page is another page's: dropped.
            guard case .repaired(_, let s2, let d2) = SpanGuard.checkForSave(window) else {
                check(false, "card guard: \(pageId): a band page's prefix on a card page is repaired")
                continue
            }
            check(d2.contains(other) && !s2.contains(own), "card guard: \(pageId): the band's prefix is dropped, its own \"|\" name kept (\(s2), \(d2))")
        }
    }
    // The prototype: "proto-" + a band page strips the band's own prefix too (G8-3, §4.6 (a)).
    var proto = InkPage(pageId: "proto-da-2027-03-02")
    let protoOwn = SpanName.prefixed(id: "0f0e0d0c-0b0a-4000-9000-0000000000b1", page: "da-2027-03-02")
    proto.add(pen(protoOwn, "band", 1_800_000_000_300))
    if case .repaired(let fixed, let stripped, let dropped) = SpanGuard.checkForSave(proto, mode: .prototype) {
        check(stripped == [protoOwn] && dropped.isEmpty && fixed.strokes["0f0e0d0c-0b0a-4000-9000-0000000000b1"] != nil,
              "card guard: the prototype page proto-da-2027-03-02 strips the band's own prefix")
    } else {
        check(false, "card guard: the prototype page proto-da-2027-03-02 is repaired")
    }
    checkEqual(SpanGuard.checkForSave(InkPage(pageId: "proto-wb-2026-11-02"), mode: .prototype), .refused, "card guard: proto-wb- is refused")
}
