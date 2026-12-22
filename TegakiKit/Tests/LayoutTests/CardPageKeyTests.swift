import XCTest
import Foundation
import CoreGraphics
import Layout

/// 1.8 (docs/R1_8_CONTRACT.md §3.10, §3.11, §4 K-1, K-10, K-11, §5.4, RF-10, RF-40, RF-41; L288 7, L289): the ids of the
/// four new pages, the `ec-` key of RP-8's form and the cells.
final class CardPageKeyTests: XCTestCase {
    private typealias K = CardPageKey
    private let series = "8F0C2C1E-5B7A-4C11-9E1D-3A2B6C4D5E6F"
    private let tokyo = TimeZone(identifier: "Asia/Tokyo")!
    private let losAngeles = TimeZone(identifier: "America/Los_Angeles")!

    private func day(_ y: Int, _ m: Int, _ d: Int) -> DayKey { DayKey(year: y, month: m, day: d) }

    private func instant(_ y: Int, _ m: Int, _ d: Int, _ h: Int, _ mi: Int = 0, in zone: TimeZone) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        return calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: mi))!
    }

    func testTheFourForms() {
        XCTAssertEqual(K.bandWeek(firstDay: day(2027, 3, 1)), "wa-2027-03-01")
        XCTAssertEqual(K.bandWeek(containing: day(2027, 3, 3), weekStart: .monday), "wa-2027-03-01")
        XCTAssertEqual(K.bandWeek(containing: day(2027, 3, 3), weekStart: .sunday), "wa-2027-02-28", "K-11: two forms, two pages")
        XCTAssertEqual(K.bandDay(day(2027, 3, 2)), "da-2027-03-02")
        XCTAssertEqual(K.dayCard(day(2027, 3, 2)), "dc-2027-03-02")
        for id in [K.bandWeek(firstDay: day(2027, 3, 1)), K.bandDay(day(2027, 3, 2)), K.dayCard(day(2027, 3, 2))] {
            XCTAssertFalse(id.hasPrefix("wb-") || id.hasPrefix("db-"), "\(id): never wb- or db- (0r-48)")
        }
        XCTAssertEqual([K.bandWeekPrefix, K.bandDayPrefix, K.dayCardPrefix, K.eventCardPrefix], ["wa-", "da-", "dc-", "ec-"])
    }

    func testTheEventKeyIsTheFirst32HexOfSha256() {
        // Worked out apart from the code: sha256("<series>\n<YYYY-MM-DD>") in UTF-8, the first 32 hex characters.
        XCTAssertEqual(K.eventCard(seriesExternalId: series, occurrenceDay: day(2027, 3, 15)), "ec-f77d1edca00f0d6b7603a801e4f9fc9d")
        XCTAssertEqual(K.eventCard(seriesExternalId: series, occurrenceDay: day(2027, 3, 29)), "ec-9175967186bf58611de562cd0d7a1b41")
        XCTAssertEqual(K.eventCard(seriesExternalId: "local-only-id", occurrenceDay: day(2027, 3, 2)), "ec-9dc598b00f8502b57bc0a7de5319caad")
        XCTAssertEqual(K.eventCard(seriesExternalId: "", occurrenceDay: day(2027, 3, 2)), "ec-bb8ce2bb2bc7e7aece77f54dea70eaba")
        let key = K.eventCard(seriesExternalId: series, occurrenceDay: day(2027, 3, 15))
        XCTAssertEqual(key.count, 3 + 32)
        XCTAssertEqual(K.kind(of: key), .eventCard)
    }

    func testEveryOccurrenceHasItsOwnKey() {
        // RF-10: the occurrence's day is part of the key; a weekly series gives six keys.
        let keys = (0..<6).map { K.eventCard(seriesExternalId: series, occurrenceDay: day(2027, 3, 15).adding(days: 7 * $0)) }
        XCTAssertEqual(Set(keys).count, 6)
    }

    func testTheSeriesIdCutsOnlyATrailingRID() {
        XCTAssertEqual(K.seriesId(series + "/RID=827971200"), series, "a detached occurrence (RP-8 (3))")
        XCTAssertEqual(K.seriesId(series), series)
        XCTAssertEqual(K.seriesId(series + "/RID="), series + "/RID=", "no digits: kept")
        XCTAssertEqual(K.seriesId(series + "/RID=12a"), series + "/RID=12a", "not only digits: kept")
        XCTAssertEqual(K.seriesId(series + "/RID=12/x"), series + "/RID=12/x", "not at the end: kept")
        XCTAssertEqual(K.seriesId(series + "/RID=\u{0661}\u{0662}"), series + "/RID=\u{0661}\u{0662}", "ASCII digits only")
        XCTAssertEqual(K.seriesId("a/RID=1/RID=2"), "a/RID=1", "cut once")
        XCTAssertEqual(K.seriesId("/RID=5"), "")
        XCTAssertEqual(K.seriesId(""), "")
        XCTAssertEqual(K.seriesId(series + "/rid=5"), series + "/rid=5", "the case is EventKit's")
    }

    func testTheOccurrenceDayIsReadInTheEventsZone() {
        // 2027-03-01 15:30 UTC is March 2 in Tokyo and March 1 in Los Angeles.
        let utc = instant(2027, 3, 1, 15, 30, in: TimeZone(identifier: "UTC")!)
        XCTAssertEqual(K.occurrenceDay(utc, timeZone: tokyo, allDay: false, deviceTimeZone: losAngeles), day(2027, 3, 2))
        XCTAssertEqual(K.occurrenceDay(utc, timeZone: losAngeles, allDay: false, deviceTimeZone: tokyo), day(2027, 3, 1))
        // The day does not depend on the device's zone for an event with a zone.
        XCTAssertEqual(K.occurrenceDay(utc, timeZone: tokyo, allDay: false, deviceTimeZone: tokyo),
                       K.occurrenceDay(utc, timeZone: tokyo, allDay: false, deviceTimeZone: losAngeles))
        // Just before and at midnight in the event's zone.
        XCTAssertEqual(K.occurrenceDay(instant(2027, 3, 1, 23, 59, in: tokyo), timeZone: tokyo, allDay: false), day(2027, 3, 1))
        XCTAssertEqual(K.occurrenceDay(instant(2027, 3, 2, 0, 0, in: tokyo), timeZone: tokyo, allDay: false), day(2027, 3, 2))
    }

    func testFloatingAndAllDayEventsAreReadInTheDevicesZone() {
        // EventKit gives a floating or all-day date as the wall clock of the device's zone: each device reads its own date.
        for device in [tokyo, losAngeles] {
            let midnight = instant(2027, 3, 2, 0, 0, in: device)
            XCTAssertEqual(K.occurrenceDay(midnight, timeZone: nil, allDay: false, deviceTimeZone: device), day(2027, 3, 2), "floating, \(device.identifier)")
            XCTAssertEqual(K.occurrenceDay(midnight, timeZone: nil, allDay: true, deviceTimeZone: device), day(2027, 3, 2), "all-day, \(device.identifier)")
            XCTAssertEqual(K.occurrenceDay(midnight, timeZone: tokyo, allDay: true, deviceTimeZone: device), day(2027, 3, 2),
                           "an all-day event's zone is not read, \(device.identifier)")
        }
    }

    /// RP-8's record as the example: a weekly series from 2027-03-15 09:00 in Tokyo.
    func testTheKeyFollowsTheEditsOfRP8() {
        func key(_ external: String, _ occurrence: Date, saved: Bool = true) -> String? {
            K.eventCard(externalId: external, occurrenceDate: occurrence, timeZone: tokyo, allDay: false, isSaved: saved, deviceTimeZone: tokyo)
        }
        let third = instant(2027, 3, 29, 9, in: tokyo)
        let before = key(series, third)
        XCTAssertEqual(before, "ec-9175967186bf58611de562cd0d7a1b41")
        // (3) "this occurrence only": the external id gets "/RID=<seconds of the original start since 2001>".
        XCTAssertEqual(Int(third.timeIntervalSinceReferenceDate), 827_971_200)
        XCTAssertEqual(key(series + "/RID=827971200", third), before, "RF-40: the detached occurrence keeps its margin")
        // (4) the whole series moved by 30 minutes: every occurrence date moves, the day stays.
        XCTAssertEqual(key(series, instant(2027, 3, 29, 9, 30, in: tokyo)), before, "RF-41: the day, not the time")
        XCTAssertEqual(key(series, instant(2027, 3, 29, 23, 0, in: tokyo)), before)
        // The limits (§3.10): moved to another day, or split by "this and following" (a new series id), it is a new key.
        XCTAssertNotEqual(key(series, instant(2027, 3, 30, 9, in: tokyo)), before)
        XCTAssertNotEqual(key("NEW-SERIES", third), before)
        // No key before the save, none for an empty id.
        XCTAssertNil(key(series, third, saved: false))
        XCTAssertNil(key("", third))
    }

    func testTheKindsOfPageIds() {
        let valid: [(String, CardPageKey.Kind)] = [
            ("wa-2027-03-01", .bandWeek), ("wa-2027-02-28", .bandWeek), ("da-2027-03-02", .bandDay), ("dc-2027-03-02", .dayCard),
            ("da-2028-02-29", .bandDay), ("ec-" + String(repeating: "0123456789abcdef", count: 2), .eventCard),
        ]
        for (id, kind) in valid {
            XCTAssertEqual(K.kind(of: id), kind, id)
        }
        let hex31 = String(repeating: "a", count: 31), hex33 = String(repeating: "a", count: 33)
        let invalid = [
            "wb-2026-11-02", "db-2026-11-02", "wa-2027-03-03", "wa-2027-03-06", "wa-2027-02-30", "da-2027-02-29", "dc-2027-13-01",
            "da-2027-3-02", "dc-27-03-02", "ec-" + hex31, "ec-" + hex33, "ec-" + String(repeating: "A", count: 32),
            "ec-" + String(repeating: "g", count: 32), "ec-", "proto-dc-2027-03-02", "proto-ec-" + String(repeating: "a", count: 32),
            "dc-2027-03-02|note", "wa-2027-03-01|band:2027-03-02", " dc-2027-03-02", "dc-2027-03-02 ", "dc-2027-03-02\n",
            "dc-\u{FF12}\u{FF10}\u{FF12}\u{FF17}-03-02", "", "d-2027-03-02", "w-2027-03-01", "m1-2027-03", "y-2027", "DC-2027-03-02",
            "span~day~0",
        ]
        for id in invalid {
            XCTAssertNil(K.kind(of: id), id.debugDescription)
            XCTAssertNil(K.day(of: id), id.debugDescription)
        }
        XCTAssertEqual(K.day(of: "wa-2027-02-28"), day(2027, 2, 28))
        XCTAssertEqual(K.day(of: "dc-2027-03-02"), day(2027, 3, 2))
        XCTAssertNil(K.day(of: "ec-" + String(repeating: "a", count: 32)))
        XCTAssertEqual(K.bandWeekStart("wa-2027-03-01"), .monday)
        XCTAssertEqual(K.bandWeekStart("wa-2027-02-28"), .sunday)
        XCTAssertNil(K.bandWeekStart("da-2027-03-01"))
    }

    func testTheCells() {
        XCTAssertEqual(K.bandCell(day(2027, 3, 2)).raw, "band:2027-03-02")
        XCTAssertEqual(K.bandDayCell.raw, "band")
        XCTAssertEqual(K.dayNoteCell.raw, "note")
        XCTAssertEqual(K.eventNoteCell(day(2027, 3, 2)).raw, "note:2027-03-02")
        XCTAssertEqual(K.bandCellDay(CellKey(raw: "band:2027-03-02")), day(2027, 3, 2))
        XCTAssertEqual(K.noteCellDay(CellKey(raw: "note:2027-03-02")), day(2027, 3, 2))
        XCTAssertNil(K.bandCellDay(CellKey(raw: "band")))
        XCTAssertNil(K.bandCellDay(CellKey(raw: "band:2027-02-30")))
        XCTAssertNil(K.noteCellDay(CellKey(raw: "note")))
        XCTAssertNil(K.noteCellDay(CellKey(raw: "allday:2027-03-02")))
        XCTAssertNil(K.noteCellDay(CellKey(raw: "note:2027-3-2")))
    }

    /// K-1 (no name starts with "allday") and K-10 (ASCII digits in the ids, lower-case hex, no "|" or "~").
    func testTheNamesRules() {
        var names: [String] = []
        var d = day(2026, 12, 20)
        for _ in 0..<800 {
            names += [K.bandWeek(containing: d, weekStart: .monday), K.bandWeek(containing: d, weekStart: .sunday), K.bandDay(d), K.dayCard(d),
                      K.bandCell(d).raw, K.eventNoteCell(d).raw, K.eventCard(seriesExternalId: series + d.description, occurrenceDay: d)]
            d = d.adding(days: 1)
        }
        names += [K.bandDayCell.raw, K.dayNoteCell.raw]
        for name in names {
            XCTAssertFalse(name.hasPrefix("allday"), name)
            XCTAssertFalse(name.contains("|") || name.contains("~"), name)
            XCTAssertTrue(name.allSatisfy { $0.isASCII }, name)
            XCTAssertFalse(name.contains(where: { $0.isUppercase }), name)
        }
        for id in names where !id.hasPrefix("band") && !id.hasPrefix("note") {
            XCTAssertNotNil(K.kind(of: id), "every id made is read back: \(id)")
        }
    }

    func testTheMarginsScale() {
        XCTAssertEqual(K.marginWidth, 1000)
        XCTAssertEqual(K.marginScale(cardWidth: 720), 0.72, accuracy: 1e-12)
        XCTAssertEqual(K.marginScale(cardWidth: 382), 0.382, accuracy: 1e-12)
        XCTAssertEqual(K.marginScale(cardWidth: 0), 0)
        XCTAssertEqual(K.marginScale(cardWidth: .nan), 0)
    }
}
