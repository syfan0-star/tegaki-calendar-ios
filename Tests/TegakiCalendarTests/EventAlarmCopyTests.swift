import CoreLocation
import EventKit
import Layout
import XCTest
@testable import TegakiCalendar

// 1.6.2 (docs/R1_6_2.md): a copy of an event (「複製」, and the new event of plan S) has alarms of its own, made anew from the
// values of the first event's (`EventKitService.newAlarms`). Up to 1.6.1 they were `copy()`s: saved with the other event, a
// `copy()` takes the stored alarm away from the first, which only a real store shows (outside of the repository, on iOS
// 27.2 and 27.3; docs/R1_6_2.md). Here nothing is saved: the values, the objects, and the sources' words are read.
// A file of its own, because EventKitServiceMoveTests and EventRepeatWiringTests are frozen (tools/span/TESTS_1_5.sha256,
// TESTS_1_6.sha256); their tests of `copyFields` and `splitEvent` hold as they are.

@MainActor
final class EventAlarmCopyTests: XCTestCase {
    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private func at(_ d: Int, _ h: Int) -> Date {
        DayKey(year: 2026, month: 10, day: d).startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(TimeInterval(h * 3600))
    }

    /// Each alarm of the copy is made anew from the values of the source's, one for each and none left out. The source's
    /// alarms tell when they are copied.
    func testCopyFieldsMakesTheAlarmsAnewAndNeverCopiesThem() throws {
        let store = EKEventStore()
        let source = EKEvent(eventStore: store)
        source.calendar = EKCalendar(for: .event, eventStore: store)
        source.title = "打合せ"
        source.startDate = at(7, 10)
        source.endDate = at(7, 11)
        let before = ToldAlarm()
        before.relativeOffset = -600
        let morning = ToldAlarm()
        morning.relativeOffset = 32_400
        let dated = ToldAlarm()
        dated.absoluteDate = at(6, 20)
        let placed = ToldAlarm()
        placed.relativeOffset = 0
        let place = EKStructuredLocation(title: "Office")
        place.geoLocation = CLLocation(latitude: 35.681, longitude: 139.767)
        place.radius = 150
        placed.structuredLocation = place
        placed.proximity = .enter
        source.alarms = [before, morning, dated, placed]
        let old = try XCTUnwrap(source.alarms)
        XCTAssertEqual(old.count, 4)
        XCTAssertTrue(old.allSatisfy { $0 is ToldAlarm }, "the event holds these very alarms")
        ToldAlarm.copies = 0

        let copy = EKEvent(eventStore: store)
        EventKitService.copyFields(from: source, to: copy)
        XCTAssertEqual(ToldAlarm.copies, 0, "no copy() of an alarm")
        let new = try XCTUnwrap(copy.alarms)
        XCTAssertEqual(new.count, 4, "none is left out")
        for alarm in new {
            XCTAssertFalse(old.contains { $0 === alarm }, "not the source's own")
            XCTAssertFalse(alarm is ToldAlarm, "a new one, not a copy")
        }
        // An event gives its alarms in no order.
        XCTAssertEqual(new.map(Self.values).sorted(), ["\(at(6, 20))", "-600.0", "0.0 Office 35.681 139.767 150.0 1", "32400.0"].sorted())
        let newPlace = try XCTUnwrap(new.compactMap(\.structuredLocation).first)
        XCTAssertFalse(newPlace === placed.structuredLocation, "a place of its own")
        // The source keeps its own.
        XCTAssertEqual(source.alarms?.count, 4)
        XCTAssertTrue(source.alarms?.contains { $0 === before } ?? false)
    }

    /// An event without alarms gives none: nil stays nil, an empty list stays empty.
    func testNewAlarmsOfNone() {
        XCTAssertNil(EventKitService.newAlarms(like: nil))
        XCTAssertEqual(EventKitService.newAlarms(like: [])?.count, 0)
    }

    /// No alarm of an event is ever copied with `copy()`: no source that uses EventKit calls it, and `copyFields` (the one
    /// place that hands an event's alarms on, for 「複製」 and for plan S) sets them once, made anew by `newAlarms`.
    func testNoAlarmIsEverCopied() throws {
        let root = Self.repository.appendingPathComponent("Sources")
        let files = try XCTUnwrap(FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil)?.allObjects as? [URL])
            .filter { $0.pathExtension == "swift" }
        var read = 0
        for file in files {
            let code = String(WeekMemoSpanTests.codeOnly(try String(contentsOf: file, encoding: .utf8)))
            guard code.contains("import EventKit") else { continue }
            read += 1
            XCTAssertEqual(Self.count(".copy(", in: code), 0, "\(file.lastPathComponent): an object of EventKit is made anew, never copied")
        }
        XCTAssertGreaterThanOrEqual(read, 9, "the sources that use EventKit were read")

        let url = Self.repository.appendingPathComponent("Sources/TegakiCalendar/Calendar/EventKitService.swift")
        let service = String(WeekMemoSpanTests.codeOnly(try String(contentsOf: url, encoding: .utf8)))
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
        let head = try XCTUnwrap(service.range(of: "static func copyFields(from source: EKEvent, to copy: EKEvent) {"))
        let copyFields = String(service[head.upperBound...].prefix { $0 != "}" })
        XCTAssertEqual(Self.count("copy.alarms = Self.newAlarms(like: source.alarms)", in: copyFields), 1, copyFields)
        XCTAssertEqual(Self.count(".alarms = ", in: service), 1, "no other place hands alarms on")
    }

    /// The date, else the offset, then the place (title, position, radius) and the way in or out.
    private static func values(_ alarm: EKAlarm) -> String {
        var text = alarm.absoluteDate.map { "\($0)" } ?? "\(alarm.relativeOffset)"
        if let place = alarm.structuredLocation {
            let position = place.geoLocation?.coordinate
            text += " \(place.title ?? "") \(position?.latitude ?? 0) \(position?.longitude ?? 0) \(place.radius) \(alarm.proximity.rawValue)"
        }
        return text
    }

    private static func count(_ needle: String, in text: String) -> Int {
        text.components(separatedBy: needle).count - 1
    }

    /// An alarm that tells when it is copied.
    private final class ToldAlarm: EKAlarm {
        nonisolated(unsafe) static var copies = 0

        override func copy(with zone: NSZone? = nil) -> Any {
            Self.copies += 1
            return super.copy(with: zone)
        }
    }
}
