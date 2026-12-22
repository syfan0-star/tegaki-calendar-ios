import XCTest
import Foundation
import CoreGraphics
import Layout

/// 1.8 (docs/R1_8_CONTRACT.md §3.10, §3.11, §4 K-1, K-10, K-11, §5.4, RF-10, RF-40, RF-41, RF-54, RF-55; L288 7, L289,
/// 0r-71): the ids of the four new pages, the `ec-` key of RP-8's form and the cells.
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
        // Without a day (an event that does not repeat, 0r-71): sha256 of the id alone.
        XCTAssertEqual(K.eventCard(seriesExternalId: series, occurrenceDay: nil), "ec-4453f93a85ffc35cfa3a3edfe8c1b992")
        XCTAssertEqual(K.eventCard(seriesExternalId: "local-only-id", occurrenceDay: nil), "ec-06d96fafb505280f6203d5ecdb1972c9")
        XCTAssertNotEqual(K.eventCard(seriesExternalId: series, occurrenceDay: nil), K.eventCard(seriesExternalId: series, occurrenceDay: day(2027, 3, 15)))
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
        XCTAssertEqual(K.occurrenceDay(instant(2027, 3, 1, 23, 59, in: tokyo), timeZone: tokyo, allDay: false, deviceTimeZone: losAngeles), day(2027, 3, 1))
        XCTAssertEqual(K.occurrenceDay(instant(2027, 3, 2, 0, 0, in: tokyo), timeZone: tokyo, allDay: false, deviceTimeZone: losAngeles), day(2027, 3, 2))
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
            K.eventCard(externalId: external, occurrenceDate: occurrence, timeZone: tokyo, allDay: false, repeats: true, isSaved: saved,
                        deviceTimeZone: tokyo)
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

    /// One event as RP-8's probe read it from EventKit (the local calendar of a throwaway simulator, Tokyo): the step, the
    /// external id, `hasRecurrenceRules`, `isDetached`, `occurrenceDate` (Tokyo wall clock), all-day, saved, and the key
    /// worked out apart from the code by the contract's rule (a Python script over the probe's record).
    private struct Row {
        let step: String, external: String, rules: Bool, detached: Bool, occurrence: String, allDay: Bool, saved: Bool, key: String?
        init(_ step: String, _ external: String, rules: Bool, detached: Bool, _ occurrence: String, allDay: Bool, saved: Bool, _ key: String?) {
            self.step = step; self.external = external; self.rules = rules; self.detached = detached
            self.occurrence = occurrence; self.allDay = allDay; self.saved = saved; self.key = key
        }
    }

    /// RP-8 replayed (§3.10, L288 7, L289, 0r-71): every row of the probe's record (iPhone, iOS 27.3) gives the key the
    /// contract's rule gives, and the keys stay where §3.10 says they stay: the one-off and the all-day event across days,
    /// other calendars and a fresh store; each occurrence of the weekly series across "this occurrence only" (the
    /// "/RID=<digits>" form), a notes-only edit of one occurrence, the whole series moved by 30 minutes and another
    /// calendar. Only the occurrences split off by "this and following" (a new series id) and the unsaved event change.
    func testTheRecordOfRP8Replayed() {
        let record: [Row] = [
            Row("single.created", "700A238B-B852-43F3-8314-58BDB6F05F5B", rules: false, detached: false, "2027-03-10T10:00", allDay: false, saved: false, nil),
            Row("single.saved", "E17DC570-184A-4E46-853E-DD4F5FF20255", rules: false, detached: false, "2027-03-10T10:00", allDay: false, saved: true, "ec-9a9257337be1731e3da5342a08f8faa8"),
            Row("single.saved.fresh", "E17DC570-184A-4E46-853E-DD4F5FF20255", rules: false, detached: false, "2027-03-10T10:00", allDay: false, saved: true, "ec-9a9257337be1731e3da5342a08f8faa8"),
            Row("single.moved", "E17DC570-184A-4E46-853E-DD4F5FF20255", rules: false, detached: false, "2027-03-11T13:00", allDay: false, saved: true, "ec-9a9257337be1731e3da5342a08f8faa8"),
            Row("single.moved.fresh", "E17DC570-184A-4E46-853E-DD4F5FF20255", rules: false, detached: false, "2027-03-11T13:00", allDay: false, saved: true, "ec-9a9257337be1731e3da5342a08f8faa8"),
            Row("single.edited", "E17DC570-184A-4E46-853E-DD4F5FF20255", rules: false, detached: false, "2027-03-11T13:00", allDay: false, saved: true, "ec-9a9257337be1731e3da5342a08f8faa8"),
            Row("single.otherCalendar", "E17DC570-184A-4E46-853E-DD4F5FF20255", rules: false, detached: false, "2027-03-11T13:00", allDay: false, saved: true, "ec-9a9257337be1731e3da5342a08f8faa8"),
            Row("single.otherCalendar.fresh", "E17DC570-184A-4E46-853E-DD4F5FF20255", rules: false, detached: false, "2027-03-11T13:00", allDay: false, saved: true, "ec-9a9257337be1731e3da5342a08f8faa8"),
            Row("weekly.created", "B68A274D-6CDE-4290-8FAB-6C81050B155A", rules: true, detached: false, "2027-03-15T09:00", allDay: false, saved: false, nil),
            Row("weekly.saved", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-03-15T09:00", allDay: false, saved: true, "ec-7c3567900c2b701d296f934b02e7a946"),
            Row("weekly.occ", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-03-15T09:00", allDay: false, saved: true, "ec-7c3567900c2b701d296f934b02e7a946"),
            Row("weekly.occ", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-03-22T09:00", allDay: false, saved: true, "ec-9e42eaea346f32916f609d8926663197"),
            Row("weekly.occ", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-03-29T09:00", allDay: false, saved: true, "ec-cb068d4a7f01b9d219f1863c68da8486"),
            Row("weekly.occ", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-04-05T09:00", allDay: false, saved: true, "ec-d6e7c396779f147c9c1f2c91bcb69fb5"),
            Row("weekly.occ", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-04-12T09:00", allDay: false, saved: true, "ec-e7a0933eb72d607a1a9baedb6db08cf7"),
            Row("weekly.occ", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-04-19T09:00", allDay: false, saved: true, "ec-bda988239d950f5afc22204a87a593e2"),
            Row("weekly.occ3.detached", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF/RID=827971200", rules: false, detached: true, "2027-03-29T09:00", allDay: false, saved: true, "ec-cb068d4a7f01b9d219f1863c68da8486"),
            Row("weekly.afterDetach", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-03-15T09:00", allDay: false, saved: true, "ec-7c3567900c2b701d296f934b02e7a946"),
            Row("weekly.afterDetach", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-03-22T09:00", allDay: false, saved: true, "ec-9e42eaea346f32916f609d8926663197"),
            Row("weekly.afterDetach", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF/RID=827971200", rules: false, detached: true, "2027-03-29T09:00", allDay: false, saved: true, "ec-cb068d4a7f01b9d219f1863c68da8486"),
            Row("weekly.afterDetach", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-04-05T09:00", allDay: false, saved: true, "ec-d6e7c396779f147c9c1f2c91bcb69fb5"),
            Row("weekly.afterDetach", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-04-12T09:00", allDay: false, saved: true, "ec-e7a0933eb72d607a1a9baedb6db08cf7"),
            Row("weekly.afterDetach", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-04-19T09:00", allDay: false, saved: true, "ec-bda988239d950f5afc22204a87a593e2"),
            Row("weekly.occ4.notesOnly", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF/RID=828576000", rules: false, detached: true, "2027-04-05T09:00", allDay: false, saved: true, "ec-d6e7c396779f147c9c1f2c91bcb69fb5"),
            Row("weekly.afterNotesOnly", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-03-15T09:00", allDay: false, saved: true, "ec-7c3567900c2b701d296f934b02e7a946"),
            Row("weekly.afterNotesOnly", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-03-22T09:00", allDay: false, saved: true, "ec-9e42eaea346f32916f609d8926663197"),
            Row("weekly.afterNotesOnly", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF/RID=827971200", rules: false, detached: true, "2027-03-29T09:00", allDay: false, saved: true, "ec-cb068d4a7f01b9d219f1863c68da8486"),
            Row("weekly.afterNotesOnly", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF/RID=828576000", rules: false, detached: true, "2027-04-05T09:00", allDay: false, saved: true, "ec-d6e7c396779f147c9c1f2c91bcb69fb5"),
            Row("weekly.afterNotesOnly", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-04-12T09:00", allDay: false, saved: true, "ec-e7a0933eb72d607a1a9baedb6db08cf7"),
            Row("weekly.afterNotesOnly", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-04-19T09:00", allDay: false, saved: true, "ec-bda988239d950f5afc22204a87a593e2"),
            Row("weekly.allMoved.first", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-03-15T09:30", allDay: false, saved: true, "ec-7c3567900c2b701d296f934b02e7a946"),
            Row("weekly.afterAllMoved", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-03-15T09:30", allDay: false, saved: true, "ec-7c3567900c2b701d296f934b02e7a946"),
            Row("weekly.afterAllMoved", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-03-22T09:30", allDay: false, saved: true, "ec-9e42eaea346f32916f609d8926663197"),
            Row("weekly.afterAllMoved", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF/RID=827971200", rules: false, detached: true, "2027-03-29T09:30", allDay: false, saved: true, "ec-cb068d4a7f01b9d219f1863c68da8486"),
            Row("weekly.afterAllMoved", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF/RID=828576000", rules: false, detached: true, "2027-04-05T09:30", allDay: false, saved: true, "ec-d6e7c396779f147c9c1f2c91bcb69fb5"),
            Row("weekly.afterAllMoved", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-04-12T09:30", allDay: false, saved: true, "ec-e7a0933eb72d607a1a9baedb6db08cf7"),
            Row("weekly.afterAllMoved", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-04-19T09:30", allDay: false, saved: true, "ec-bda988239d950f5afc22204a87a593e2"),
            Row("weekly.split.fifth", "DE3773F6-46D3-41CF-8488-17220AE8F6A1", rules: true, detached: false, "2027-04-12T11:30", allDay: false, saved: true, "ec-cbdb3761229cde5e4910707f26c5c131"),
            Row("weekly.afterSplit", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-03-15T09:30", allDay: false, saved: true, "ec-7c3567900c2b701d296f934b02e7a946"),
            Row("weekly.afterSplit", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-03-22T09:30", allDay: false, saved: true, "ec-9e42eaea346f32916f609d8926663197"),
            Row("weekly.afterSplit", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF/RID=827971200", rules: false, detached: true, "2027-03-29T09:30", allDay: false, saved: true, "ec-cb068d4a7f01b9d219f1863c68da8486"),
            Row("weekly.afterSplit", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF/RID=828576000", rules: false, detached: true, "2027-04-05T09:30", allDay: false, saved: true, "ec-d6e7c396779f147c9c1f2c91bcb69fb5"),
            Row("weekly.afterSplit", "DE3773F6-46D3-41CF-8488-17220AE8F6A1", rules: true, detached: false, "2027-04-12T11:30", allDay: false, saved: true, "ec-cbdb3761229cde5e4910707f26c5c131"),
            Row("weekly.afterSplit", "DE3773F6-46D3-41CF-8488-17220AE8F6A1", rules: true, detached: false, "2027-04-19T11:30", allDay: false, saved: true, "ec-d47d05558434d45b8bc8d49345d5cba4"),
            Row("weekly.otherCalendar.first", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-03-15T09:30", allDay: false, saved: true, "ec-7c3567900c2b701d296f934b02e7a946"),
            Row("weekly.afterOtherCalendar", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-03-15T09:30", allDay: false, saved: true, "ec-7c3567900c2b701d296f934b02e7a946"),
            Row("weekly.afterOtherCalendar", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF", rules: true, detached: false, "2027-03-22T09:30", allDay: false, saved: true, "ec-9e42eaea346f32916f609d8926663197"),
            Row("weekly.afterOtherCalendar", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF/RID=827971200", rules: false, detached: true, "2027-03-29T09:30", allDay: false, saved: true, "ec-cb068d4a7f01b9d219f1863c68da8486"),
            Row("weekly.afterOtherCalendar", "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF/RID=828576000", rules: false, detached: true, "2027-04-05T09:30", allDay: false, saved: true, "ec-d6e7c396779f147c9c1f2c91bcb69fb5"),
            Row("weekly.afterOtherCalendar", "DE3773F6-46D3-41CF-8488-17220AE8F6A1", rules: true, detached: false, "2027-04-12T11:30", allDay: false, saved: true, "ec-cbdb3761229cde5e4910707f26c5c131"),
            Row("weekly.afterOtherCalendar", "DE3773F6-46D3-41CF-8488-17220AE8F6A1", rules: true, detached: false, "2027-04-19T11:30", allDay: false, saved: true, "ec-d47d05558434d45b8bc8d49345d5cba4"),
            Row("allday.saved", "36443679-BF5F-46FE-B659-C0F399B02E55", rules: false, detached: false, "2027-03-20T00:00", allDay: true, saved: true, "ec-57923d47db6758e067c1775b1a8730cb"),
            Row("allday.moved", "36443679-BF5F-46FE-B659-C0F399B02E55", rules: false, detached: false, "2027-03-21T00:00", allDay: true, saved: true, "ec-57923d47db6758e067c1775b1a8730cb"),
        ]
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = tokyo
        func date(_ text: String) -> Date {
            let parts = text.split(whereSeparator: { "-T:".contains($0) }).map { Int($0)! }
            return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2], hour: parts[3], minute: parts[4]))!
        }
        for row in record {
            let key = K.eventCard(externalId: row.external, occurrenceDate: date(row.occurrence), timeZone: tokyo, allDay: row.allDay,
                                  repeats: row.rules || row.detached, isSaved: row.saved, deviceTimeZone: tokyo)
            XCTAssertEqual(key, row.key, row.step)
        }
        XCTAssertEqual(record.count, 53)
        // The one-off event keeps one key from its save on, also moved from the 10th to the 11th (0r-71).
        let single = Set(record.filter { $0.step.hasPrefix("single.") && $0.saved }.compactMap(\.key))
        XCTAssertEqual(single.count, 1)
        XCTAssertEqual(Set(record.filter { $0.step.hasPrefix("allday.") }.compactMap(\.key)).count, 1, "the all-day event moved a day")
        // The weekly series: one key per occurrence day, whatever the step and the "/RID=" form.
        let weekly = record.filter { $0.step.hasPrefix("weekly.") && $0.saved }
        let series = "AD68FEBE-CB2A-40C7-82EA-010D7ADA40BF"
        var byDay: [String: Set<String>] = [:]
        for row in weekly where K.seriesId(row.external) == series {
            byDay[String(row.occurrence.prefix(10)), default: []].insert(row.key!)
        }
        XCTAssertEqual(byDay.count, 6)
        for (day, set) in byDay {
            XCTAssertEqual(set.count, 1, "the occurrence of \(day) keeps its key through every edit")
        }
        XCTAssertEqual(Set(byDay.values.map { $0.first! }).count, 6, "each occurrence has its own key")
        // "This and following" from the fifth: a new series, new keys for those days (the limit of §3.10).
        let split = weekly.filter { K.seriesId($0.external) != series }
        XCTAssertEqual(Set(split.map(\.external)).count, 1)
        for row in split {
            XCTAssertFalse(byDay.values.contains { $0.contains(row.key!) }, row.step)
        }
        // Not saved yet: no key.
        XCTAssertEqual(record.filter { !$0.saved }.map(\.step), ["single.created", "weekly.created"])
    }

    /// RF-54 / 0r-71: an event that does not repeat (one-off or all-day) keeps its key when it is moved to another day;
    /// the key is its external id alone (no "/RID=" cut, no day).
    func testAnEventThatDoesNotRepeatKeepsItsKeyAcrossDays() {
        func key(_ external: String, _ occurrence: Date, allDay: Bool = false, zone: TimeZone? = nil) -> String? {
            K.eventCard(externalId: external, occurrenceDate: occurrence, timeZone: zone ?? tokyo, allDay: allDay, repeats: false, isSaved: true,
                        deviceTimeZone: tokyo)
        }
        let first = key(series, instant(2027, 3, 10, 10, in: tokyo))
        XCTAssertEqual(first, "ec-4453f93a85ffc35cfa3a3edfe8c1b992")
        XCTAssertEqual(key(series, instant(2027, 3, 11, 13, in: tokyo)), first, "moved to the next day")
        XCTAssertEqual(key(series, instant(2027, 7, 1, 8, in: tokyo)), first, "moved months away")
        XCTAssertEqual(key(series, instant(2027, 3, 11, 13, in: tokyo), zone: losAngeles), first, "its zone is not read")
        XCTAssertEqual(key(series, instant(2027, 3, 20, 0, in: tokyo), allDay: true), first, "all-day")
        XCTAssertEqual(key(series, instant(2027, 3, 21, 0, in: tokyo), allDay: true), first, "all-day, moved")
        // The id is taken as it is: a trailing "/RID=" is not cut for an event that does not repeat.
        XCTAssertEqual(key(series + "/RID=827971200", instant(2027, 3, 10, 10, in: tokyo)), "ec-311a50b3204aadbdee94d03aca28020e")
        // Not saved, or no id: no key.
        XCTAssertNil(K.eventCard(externalId: series, occurrenceDate: Date(), timeZone: nil, allDay: false, repeats: false, isSaved: false, deviceTimeZone: tokyo))
        XCTAssertNil(K.eventCard(externalId: "", occurrenceDate: Date(), timeZone: nil, allDay: false, repeats: false, isSaved: true, deviceTimeZone: tokyo))
    }

    /// §3.10's limit: two occurrences of one series on the same day share one key (one margin, nothing lost).
    func testTwoOccurrencesOnOneDayShareAKey() {
        func key(_ h: Int) -> String? {
            K.eventCard(externalId: series, occurrenceDate: instant(2027, 3, 2, h, in: tokyo), timeZone: tokyo, allDay: false, repeats: true,
                        isSaved: true, deviceTimeZone: tokyo)
        }
        XCTAssertEqual(key(9), key(15))
        XCTAssertEqual(key(9), "ec-5f4d90ac6f25504a9845abb7f12772b6")
        XCTAssertEqual(key(0), key(23))
    }

    /// L289: only a trailing "/RID=<digits>" is cut; a "/RID=" in the middle stays part of the series' id.
    func testARIDInTheMiddleIsNotCut() {
        let middle = "abc/RID=12/x"
        let key = K.eventCard(externalId: middle, occurrenceDate: instant(2027, 3, 29, 9, in: tokyo), timeZone: tokyo, allDay: false, repeats: true,
                              isSaved: true, deviceTimeZone: tokyo)
        XCTAssertEqual(key, "ec-69e45ffe2d3f71cc2454ac04ba3be4c1", "sha256(\"abc/RID=12/x\\n2027-03-29\")")
        XCTAssertEqual(key, K.eventCard(seriesExternalId: middle, occurrenceDay: day(2027, 3, 29)))
    }

    /// RF-55: a floating event's day is read in the device's zone, not in a fixed one (UTC): an evening in Los Angeles and
    /// a morning in Tokyo are other days in UTC.
    func testAFloatingEventsKeyUsesTheDevicesZone() {
        func key(_ date: Date, device: TimeZone) -> String? {
            K.eventCard(externalId: series, occurrenceDate: date, timeZone: nil, allDay: false, repeats: true, isSaved: true, deviceTimeZone: device)
        }
        XCTAssertEqual(key(instant(2027, 3, 2, 8, in: tokyo), device: tokyo), K.eventCard(seriesExternalId: series, occurrenceDay: day(2027, 3, 2)),
                       "08:00 in Tokyo is March 1 in UTC")
        XCTAssertEqual(key(instant(2027, 3, 1, 20, in: losAngeles), device: losAngeles), "ec-2da2915d8cd34b0ca235dbe68a0a575c",
                       "20:00 in Los Angeles is March 2 in UTC")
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
