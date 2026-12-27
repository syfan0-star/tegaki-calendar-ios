import XCTest
import Foundation
import InkModel
import Layout
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §2 row D, §3.7, §3.10, §5.4; role D): the event card's facts from the writable demo
/// (`DemoEventBook`, screenshot mode: EventKit is never asked), the key of the card's margin, the own score of a slab,
/// and the coordinates kept as plain values. `EventFacts` (1.5) is untouched (the frozen tests build it memberwise).
@MainActor
final class EventCardFactsTests: XCTestCase {
    private let month = YearMonth(year: 2027, month: 3)

    private func model(_ book: DemoEventBook) -> EventStoreModel {
        let defaults = UserDefaults(suiteName: "EventCardFactsTests-\(UUID().uuidString)")!
        let model = EventStoreModel(defaults: defaults, screenshot: true, demoBook: book)
        model.load(kind: .month, focus: month.firstDay, weekStart: .monday)
        return model
    }

    func testTheFactsOfADemoEvent() throws {
        let book = DemoEventBook(month: month)
        let event = try XCTUnwrap(book.events.first { !$0.allDay })
        let facts = try XCTUnwrap(book.facts(eventId: event.id))
        let card = EventCardFacts.demo(facts, colorHex: event.colorHex, calendarTitle: "Demo")
        XCTAssertEqual(card.layoutId, event.id)
        XCTAssertEqual(card.title, event.title)
        XCTAssertEqual(card.start, event.start)
        XCTAssertEqual(card.end, event.end)
        XCTAssertEqual(card.colorHex, event.colorHex)
        XCTAssertEqual(card.externalId, facts.calendarItemIdentifier, "a demo event's own id is its external id")
        XCTAssertTrue(card.isSaved)
        XCTAssertFalse(card.repeats)
        XCTAssertNil(card.coordinate)
        XCTAssertEqual(card.cardPageId(), CardPageKey.eventCard(seriesExternalId: facts.calendarItemIdentifier, occurrenceDay: nil),
                       "an event that does not repeat: its external id alone, no day")

        let fromModel = try XCTUnwrap(model(book).cardFacts(eventId: event.id))
        XCTAssertEqual(fromModel.layoutId, event.id, "screenshot mode reads the demo book")
        XCTAssertEqual(fromModel.colorHex, event.colorHex)
        XCTAssertNil(model(book).cardFacts(eventId: "no-such-event"))
    }

    func testTheKeyOfTheCardsMargin() {
        let start = DayKey(year: 2027, month: 3, day: 3).startOfDay()
        var facts = EventCardFacts(layoutId: "a@1", externalId: "SERIES/RID=123", calendarItemIdentifier: "local-a", occurrenceDate: start,
                                   timeZone: nil, title: "A", allDay: false, start: start, end: start.addingTimeInterval(3600),
                                   location: nil, coordinate: nil, notes: nil, url: nil, alarms: [], calendarId: "c", calendarTitle: "",
                                   colorHex: "#2563eb", repeats: true, repeatShown: .custom, hasAttendees: false, writable: true, isSaved: true)
        XCTAssertEqual(facts.cardPageId(deviceTimeZone: .current),
                       CardPageKey.eventCard(externalId: "SERIES/RID=123", occurrenceDate: start, timeZone: nil, allDay: false,
                                             repeats: true, isSaved: true, deviceTimeZone: .current),
                       "a repeating occurrence: the series' id and the occurrence's day")
        facts.externalId = ""
        XCTAssertEqual(facts.cardPageId(), CardPageKey.eventCard(seriesExternalId: "local-a",
                                                                 occurrenceDay: CardPageKey.occurrenceDay(start, timeZone: nil, allDay: false, deviceTimeZone: .current)),
                       "no external id: this device's id")
        facts.isSaved = false
        XCTAssertNil(facts.cardPageId(), "no margin before the event is saved")
    }

    func testTheOwnScoreOfASlab() {
        let none = ReliefEventNotes.ownScore(notes: "  ", hasCoordinates: false, url: nil, location: " ")
        XCTAssertEqual(none.score, 0, "white space is no memo and no place")
        let long = ReliefEventNotes.ownScore(notes: String(repeating: "あ", count: 301), hasCoordinates: true,
                                             url: URL(string: "https://example.com"), location: "Hall")
        XCTAssertEqual(long.memoLength, 301)
        XCTAssertEqual(long.score, 1 + 1 + 1 + 0.5 + 0.5, "memo, memo over 300, coordinates, URL, place")
        XCTAssertEqual(long.level, .three)
        XCTAssertEqual(ReliefEventNotes.ownScore(notes: String(repeating: "あ", count: 300), hasCoordinates: false, url: nil, location: nil).score,
                       1, "300 characters is not over 300")
    }

    func testTheDemoReliefFactsOfTheModel() throws {
        let book = DemoEventBook(month: month)
        let model = model(book)
        let ids = book.events.map(\.id)
        let facts = model.reliefFacts(layoutIds: ids)
        XCTAssertEqual(Set(facts.keys), Set(ids))
        XCTAssertTrue(facts.values.allSatisfy { $0.cardPageId?.hasPrefix(CardPageKey.eventCardPrefix) == true })
        XCTAssertEqual(model.reliefNotes, ReliefEventNotes.demo(book.events), "the year's timed notes of the demo")
    }

    func testCoordinatesArePlainValues() {
        XCTAssertNil(CardCoordinate(latitude: 0, longitude: 0), "EventKit's 0,0 is no place")
        XCTAssertNil(CardCoordinate(latitude: 91, longitude: 10))
        XCTAssertNil(CardCoordinate(latitude: .nan, longitude: 10))
        XCTAssertEqual(CardCoordinate(latitude: 35.68, longitude: 139.76)?.location.latitude, 35.68)
        XCTAssertEqual(CardAlarm.relative(-600), .relative(-600))
        XCTAssertFalse(CardMapView.shows(coordinate: nil, locationText: "  "))
        XCTAssertTrue(CardMapView.shows(coordinate: nil, locationText: "Hall"))
        XCTAssertEqual(CardMaps.searchURL("Tokyo Station")?.scheme, "maps")
        XCTAssertNil(CardMaps.searchURL(" "))
    }
}
