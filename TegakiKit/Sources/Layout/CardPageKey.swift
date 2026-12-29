import Foundation
import CoreGraphics
import CryptoKit

/// 1.8 (docs/R1_8_CONTRACT.md §3.10, §3.11, §4 K-10 and K-11, 0r-26〜0r-28, 0r-48, 0r-63, 0r-71; L288 7 and L289; role K): the ids
/// of the four new pages and their cells.
///
/// - `wa-YYYY-MM-DD`: the week's all-day band (the date is the week's first day: a Monday or a Sunday, K-11), cells
///   `band:YYYY-MM-DD` (one per column).
/// - `da-YYYY-MM-DD`: the day's all-day band, cell `band`.
/// - `dc-YYYY-MM-DD`: the day card's margin, cell `note`.
/// - `ec-<32 lower-case hex>`: an event card's margin, cells `note:YYYY-MM-DD` (the event's start day when written).
///
/// `wb-` and `db-` are never made: the frozen KitChecks (`SpanInkChecks.swift`, `SpanChecks.swift`) hold them as names that
/// are not of the write form (0r-48). Whether `SpanGuard` saves these pages is role G's (G8); this file only makes and
/// reads the ids.
public enum CardPageKey {
    public enum Kind: String, CaseIterable, Equatable, Sendable {
        case bandWeek, bandDay, dayCard, eventCard
    }

    public static let bandWeekPrefix = "wa-"
    public static let bandDayPrefix = "da-"
    public static let dayCardPrefix = "dc-"
    public static let eventCardPrefix = "ec-"
    /// The hex characters of an `ec-` id.
    public static let eventHexLength = 32

    // MARK: - Page ids

    /// "wa-YYYY-MM-DD" of the week whose first day is `firstDay` (a Monday or a Sunday; give the first day of the week of
    /// the current setting, `bandWeek(containing:weekStart:)`).
    public static func bandWeek(firstDay: DayKey) -> String {
        bandWeekPrefix + firstDay.description
    }

    /// "wa-" + the first day of the week that holds `day` under `weekStart` (K-11: the two forms are two pages).
    public static func bandWeek(containing day: DayKey, weekStart: WeekStart) -> String {
        bandWeek(firstDay: weekStart.firstDay(of: day))
    }

    /// "da-YYYY-MM-DD".
    public static func bandDay(_ day: DayKey) -> String {
        bandDayPrefix + day.description
    }

    /// "dc-YYYY-MM-DD".
    public static func dayCard(_ day: DayKey) -> String {
        dayCardPrefix + day.description
    }

    /// The series' external id: `calendarItemExternalIdentifier` without a trailing "/RID=<digits>" (the form a detached
    /// occurrence of a repeating event gets, RP-8 (3)); the id itself when it has none. Only a "/RID=" followed by ASCII
    /// digits to the very end is cut (L289: anchored at the end), once.
    public static func seriesId(_ externalId: String) -> String {
        guard let range = externalId.range(of: "/RID=", options: .backwards) else { return externalId }
        let digits = externalId[range.upperBound...]
        guard MUT("RF-40.2") || !digits.isEmpty && digits.allSatisfy({ $0.isASCII && $0.isNumber }) else { return externalId }
        return String(externalId[..<range.lowerBound])
    }

    /// The occurrence's day (§3.10, L289): `occurrenceDate` read as a calendar day in the event's time zone. An all-day
    /// event and a floating event (no time zone) are read in `deviceTimeZone` (EventKit gives their dates as the wall
    /// clock of the device's zone, so every device reads the day it was written on; an estimate, not measured across zones).
    public static func occurrenceDay(_ occurrenceDate: Date, timeZone: TimeZone?, allDay: Bool,
                                     deviceTimeZone: TimeZone) -> DayKey {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = (allDay ? nil : timeZone) ?? (MUT("RF-55") && !allDay ? TimeZone(identifier: "UTC")! : deviceTimeZone)
        return DayKey(occurrenceDate, calendar: calendar)
    }

    /// "ec-" + the first 32 characters (lower-case hex) of a sha256 in UTF-8: of `seriesExternalId` + "\n" + "YYYY-MM-DD"
    /// with a day (an occurrence of a repeating event: give the series' id `seriesId` and the occurrence's day
    /// `occurrenceDay`), of `seriesExternalId` alone without one (an event that does not repeat: its external id, 0r-71).
    /// Make it only for an event that is saved (an event's external id changes when it is first saved, RP-8 (1)).
    public static func eventCard(seriesExternalId: String, occurrenceDay: DayKey?) -> String {
        let text = occurrenceDay.map { seriesExternalId + "\n" + $0.description } ?? seriesExternalId
        let hex = SHA256.hash(data: Data(text.utf8)).map { String(format: "%02x", $0) }.joined()
        return eventCardPrefix + String(hex.prefix(eventHexLength))
    }

    /// The key of a saved event read from EventKit (§3.10, 0r-27, 0r-63, 0r-71). An occurrence of a repeating event
    /// (`repeats`: `hasRecurrenceRules` or `isDetached`) gets the series' id (`seriesId`, the trailing "/RID=<digits>" cut)
    /// and the occurrence's day (`occurrenceDay`), so a detached occurrence and a series moved within the day keep their
    /// margins. An event that does not repeat gets its external id alone, no day: moved to another day it keeps its
    /// margin. nil for an event that is not saved yet (`isSaved` false: no key before the save) and for an empty id.
    public static func eventCard(externalId: String, occurrenceDate: Date, timeZone: TimeZone?, allDay: Bool,
                                 repeats: Bool, isSaved: Bool, deviceTimeZone: TimeZone) -> String? {
        guard isSaved || MUT("RF-42"), !externalId.isEmpty else { return nil }
        guard repeats || MUT("RF-54") else { return eventCard(seriesExternalId: externalId, occurrenceDay: nil) }
        let day = occurrenceDay(occurrenceDate, timeZone: timeZone, allDay: allDay, deviceTimeZone: deviceTimeZone)
        if MUT("RF-10") { return eventCard(seriesExternalId: seriesId(externalId), occurrenceDay: nil) }
        if MUT("RF-40.1") { return eventCard(seriesExternalId: externalId, occurrenceDay: day) }
        if MUT("RF-41") { return eventCard(seriesExternalId: seriesId(externalId) + "\n" + String(Int(occurrenceDate.timeIntervalSinceReferenceDate)), occurrenceDay: nil) }
        return eventCard(seriesExternalId: seriesId(externalId), occurrenceDay: day)
    }

    // MARK: - Reading

    /// The kind of a page id of exactly one of the four forms: `wa-` + an existing date that is a Monday or a Sunday,
    /// `da-` / `dc-` + an existing date, `ec-` + 32 lower-case hex characters (ASCII digits and a–f). Anything else —
    /// `wb-` and `db-`, a date that does not exist, another spelling, upper-case hex, 31 or 33 characters, "proto-" in
    /// front, a prefixed name "<id>|…", white space — is nil.
    public static func kind(of pageId: String) -> Kind? {
        if pageId.hasPrefix(eventCardPrefix) {
            let hex = pageId.utf8.dropFirst(eventCardPrefix.utf8.count)
            guard hex.count == eventHexLength,
                  hex.allSatisfy({ (0x30...0x39).contains($0) || (0x61...0x66).contains($0) }) else { return nil }
            return .eventCard
        }
        if pageId.hasPrefix(bandWeekPrefix) {
            guard let d = exactDay(pageId.dropFirst(bandWeekPrefix.count)), d.weekday == 0 || d.weekday == 1 else { return nil }
            return .bandWeek
        }
        if pageId.hasPrefix(bandDayPrefix) {
            return exactDay(pageId.dropFirst(bandDayPrefix.count)) == nil ? nil : .bandDay
        }
        if pageId.hasPrefix(dayCardPrefix) {
            return exactDay(pageId.dropFirst(dayCardPrefix.count)) == nil ? nil : .dayCard
        }
        return nil
    }

    /// The date of a `wa-` (the week's first day), `da-` or `dc-` id; nil for an `ec-` id and anything not of the forms.
    public static func day(of pageId: String) -> DayKey? {
        switch kind(of: pageId) {
        case .bandWeek, .bandDay, .dayCard:
            return exactDay(pageId.dropFirst(3))
        case .eventCard, nil:
            return nil
        }
    }

    /// The week start of a `wa-` id (its date is a Monday → `.monday`, a Sunday → `.sunday`); nil for anything else.
    public static func bandWeekStart(_ pageId: String) -> WeekStart? {
        guard kind(of: pageId) == .bandWeek, let d = day(of: pageId) else { return nil }
        return WeekStart(weekPageDate: d)
    }

    /// "YYYY-MM-DD" exactly as `DayKey.description` writes it, of a date that exists.
    static func exactDay(_ text: Substring) -> DayKey? {
        guard text.count == 10, text.allSatisfy({ $0.isASCII && ($0.isNumber || $0 == "-") }),
              let d = DayKey(ymd: String(text)), d.description == text else { return nil }
        return d
    }

    // MARK: - Cells (K-1: none starts with "allday"; K-10: none holds "|" or "~")

    public static let bandCellPrefix = "band:"
    public static let noteCellPrefix = "note:"

    /// A column of the week's band: "band:YYYY-MM-DD" (x from the column's left edge, y from the band's top, lu).
    public static func bandCell(_ day: DayKey) -> CellKey {
        CellKey(raw: bandCellPrefix + day.description)
    }

    /// The day's band: "band" (one cell; x from the band column's left edge, y from the band's top).
    public static let bandDayCell = CellKey(raw: "band")

    /// The day card's margin: "note" (1,000 lu wide, origin at the margin's top-left).
    public static let dayNoteCell = CellKey(raw: "note")

    /// An event card's margin: "note:YYYY-MM-DD", the event's start day when the line was written (0r-27).
    public static func eventNoteCell(_ day: DayKey) -> CellKey {
        CellKey(raw: noteCellPrefix + day.description)
    }

    /// The day of a "band:YYYY-MM-DD" cell; nil for every other cell.
    public static func bandCellDay(_ cell: CellKey) -> DayKey? {
        guard cell.raw.hasPrefix(bandCellPrefix) else { return nil }
        return exactDay(cell.raw.dropFirst(bandCellPrefix.count))
    }

    /// The day of a "note:YYYY-MM-DD" cell; nil for every other cell.
    public static func noteCellDay(_ cell: CellKey) -> DayKey? {
        guard cell.raw.hasPrefix(noteCellPrefix) else { return nil }
        return exactDay(cell.raw.dropFirst(noteCellPrefix.count))
    }

    /// The width of a card's margin in lu (K-4): the card's width in points only changes the scale (0r-26).
    public static let marginWidth: CGFloat = 1000

    /// Points per lu of a margin shown `cardWidth` points wide (0 for a width that is not a positive number).
    public static func marginScale(cardWidth: CGFloat) -> CGFloat {
        guard cardWidth.isFinite, cardWidth > 0 else { return 0 }
        return MUT("RF-21") ? 1 : cardWidth / marginWidth
    }
}
