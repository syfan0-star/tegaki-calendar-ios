import Combine
import CoreLocation
import MapKit
import Network
import SwiftUI
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.7, 0r-15; role D): when the map service is asked for a card's place: once at each opening while it has
// not answered, once more when the network came back, never for another width, never by itself again and again. The service, the clock
// and `NWPathMonitor` are stand-ins: nothing here goes over the network.

@MainActor
final class CardPlaceTests: XCTestCase {
    private var maker: PathMonitorMaker!
    private var network: CardNetwork!
    private var geocoder: CardGeocoder!
    /// The service's answers, the last one again and again.
    private var answers: [CardPlaceAnswer] = []
    private var questions: [String] = []
    /// The question waits until this is opened.
    private var gate: CheckedContinuation<Void, Never>?
    private var gated = false
    private var pictures = 0
    private var slept: [TimeInterval] = []
    private let hall = CardCoordinate(latitude: 35.68, longitude: 139.77)!

    override func setUp() async throws {
        maker = PathMonitorMaker()
        network = CardNetwork(watch: NetworkWatch(makeMonitor: maker.make, toMain: PathMonitorMaker.onMainNow))
        answers = []
        questions = []
        gate = nil
        gated = false
        pictures = 0
        slept = []
        geocoder = CardGeocoder { [weak self] text in
            guard let self else { return .unreachable }
            self.questions.append(text)
            if self.gated { await withCheckedContinuation { self.gate = $0 } }
            return self.answers.count > 1 ? self.answers.removeFirst() : self.answers.first ?? .unreachable
        }
    }

    private func loader() -> CardMapLoader {
        CardMapLoader(geocoder: geocoder, network: network, sleep: { [weak self] in self?.slept.append($0) })
    }

    private func picture(_ at: CardCoordinate) -> UIImage? {
        pictures += 1
        return UIImage()
    }

    /// The card shows the map (or its width changed): the view's task.
    private func show(_ loader: CardMapLoader, _ text: String = "Hall") -> Task<Void, Never> {
        Task { @MainActor in await loader.load(.init(coordinate: nil, text: text)) { self.picture($0) } }
    }

    private func turns(_ n: Int = 40) async {
        for _ in 0..<n { await Task.yield() }
    }

    private func close(_ card: Task<Void, Never>) async {
        card.cancel()
        await card.value
    }

    // MARK: The card opened again

    func testAPlaceThatCouldNotBeAskedIsAskedWhenTheCardOpensAgain() async {
        answers = [.unreachable, .found(hall)]
        let first = loader()
        let card = show(first)
        await turns()
        XCTAssertEqual(questions, ["Hall"], "once, and no more by itself")
        XCTAssertNil(first.image)
        await close(card)
        let second = loader()
        await show(second, " Hall ").value
        XCTAssertEqual(questions, ["Hall", "Hall"])
        XCTAssertNotNil(second.image)
        XCTAssertEqual(second.resolved, hall)
        let third = loader()
        await show(third).value
        XCTAssertEqual(questions.count, 2, "what was answered stays for this run")
        XCTAssertNotNil(third.image)
        XCTAssertEqual(slept, [], "no waiting by the clock")
    }

    /// The service knows no such place: that is an answer, and it stays.
    func testNoSuchPlaceIsNotAskedAgain() async {
        answers = [.nowhere, .found(hall)]
        let first = loader()
        await show(first).value
        maker.last?.send(.unsatisfied)
        maker.last?.send(.satisfied)
        let second = loader()
        await show(second).value
        XCTAssertEqual(questions, ["Hall"])
        XCTAssertNil(second.image)
        XCTAssertNil(second.resolved, "「マップで開く」 searches by the text")
        await show(loader(), "  ").value
        XCTAssertEqual(questions, ["Hall"], "nothing to ask")
    }

    // MARK: The network back

    func testTheOpenCardAsksOnceWhenTheNetworkIsBack() async {
        answers = [.unreachable, .found(hall)]
        let map = loader()
        var card = show(map)
        await turns()
        maker.last?.send(.unsatisfied)
        await turns()
        XCTAssertEqual(questions.count, 1)
        // Another width while the network is away (the iPad turned): not a reason to ask.
        for _ in 0..<3 {
            await close(card)
            card = show(map)
            await turns()
        }
        XCTAssertEqual(questions.count, 1)
        maker.last?.send(.satisfied)
        await card.value
        XCTAssertEqual(questions.count, 2)
        XCTAssertNotNil(map.image)
        XCTAssertEqual(slept, [CardMapLoader.settle])
        maker.last?.send(.unsatisfied)
        maker.last?.send(.satisfied)
        await turns()
        XCTAssertEqual(questions.count, 2, "it has its picture")
    }

    /// Reports of a network that was there all along (Wi-Fi to cellular, Low Data Mode, the first report) are no return.
    func testANetworkThatWasThereDoesNotAskAgain() async {
        let map = loader()
        let card = show(map)
        await turns()
        maker.last?.send(.satisfied)
        maker.last?.send(.satisfied, expensive: true)
        maker.last?.send(.satisfied, constrained: true)
        await turns()
        XCTAssertEqual(questions.count, 1)
        XCTAssertEqual(network.returns, 0)
        await close(card)
    }

    /// The network came back while the question that failed was still on its way: it is asked again, not waited for the next return.
    func testAReturnDuringTheQuestionCounts() async {
        answers = [.unreachable, .found(hall)]
        network.start()
        maker.last?.send(.unsatisfied)
        gated = true
        let map = loader()
        let card = show(map)
        await turns()
        maker.last?.send(.satisfied)
        gated = false
        gate?.resume()
        await card.value
        XCTAssertEqual(questions.count, 2)
        XCTAssertNotNil(map.image)
    }

    /// A network that comes and goes: at most `maxTries` questions for one opening, then the card waits no more.
    func testItNeverAsksInALoop() async {
        let map = loader()
        let card = show(map)
        await turns()
        for _ in 0..<12 {
            maker.last?.send(.unsatisfied)
            await turns()
            maker.last?.send(.satisfied)
            await turns()
        }
        XCTAssertEqual(network.returns, 12)
        XCTAssertEqual(questions.count, CardMapLoader.maxTries)
        guard questions.count == CardMapLoader.maxTries else { return card.cancel() } // it would wait for ever
        await card.value
        await show(map).value
        XCTAssertEqual(questions.count, CardMapLoader.maxTries, "nor for another width")
    }

    // MARK: One text, one question

    /// Two cards of one place, or a card whose width changed under the question: one question, and each gets the answer.
    func testTheAnswerUnderWayIsShared() async {
        answers = [.found(hall)]
        gated = true
        let one = loader(), two = loader()
        let first = show(one)
        await turns()
        let second = show(two)
        await turns()
        await turns()
        first.cancel()
        let again = show(one)
        await turns()
        XCTAssertEqual(questions, ["Hall"])
        gate?.resume()
        await second.value
        await again.value
        await first.value
        XCTAssertEqual(questions, ["Hall"])
        XCTAssertNotNil(one.image, "the card that turned under the question has its map")
        XCTAssertNotNil(two.image)
        XCTAssertEqual(geocoder.asks, 1)
    }

    /// The event's place was changed while its card is open: the old map goes and the new place is asked.
    func testAnotherPlaceIsAnotherQuestion() async {
        answers = [.found(hall), .nowhere]
        let map = loader()
        await show(map).value
        XCTAssertNotNil(map.image)
        await show(map, "Nowhere at all").value
        XCTAssertEqual(questions, ["Hall", "Nowhere at all"])
        XCTAssertNil(map.image)
        XCTAssertNil(map.resolved)
    }

    /// Coordinates need no question; the picture that could not be made is made when the network is back, and the picture there is stays
    /// while a new width's cannot be made.
    func testThePictureIsMadeWhenTheNetworkIsBack() async {
        let map = loader()
        var there = false
        func show() -> Task<Void, Never> {
            Task { @MainActor in
                await map.load(.init(coordinate: hall, text: "Hall")) { at in
                    XCTAssertEqual(at, self.hall)
                    self.pictures += 1
                    return there ? UIImage() : nil
                }
            }
        }
        let card = show()
        await turns()
        XCTAssertEqual(pictures, 1)
        XCTAssertNil(map.image)
        XCTAssertEqual(map.resolved, hall, "「マップで開く」 has the place")
        maker.last?.send(.unsatisfied)
        there = true
        maker.last?.send(.satisfied)
        await card.value
        XCTAssertEqual(pictures, 2)
        let shown = map.image
        XCTAssertNotNil(shown)
        there = false
        let wider = show()
        await turns()
        XCTAssertEqual(pictures, 3)
        XCTAssertTrue(map.image === shown)
        await close(wider)
        XCTAssertEqual(questions, [])
    }

    // MARK: What an error means

    func testWhichErrorsAreAnswers() {
        XCTAssertEqual(CardGeocoder.failure(CLError(.geocodeFoundNoResult)), .nowhere)
        XCTAssertEqual(CardGeocoder.failure(CLError(.geocodeFoundPartialResult)), .nowhere)
        XCTAssertEqual(CardGeocoder.failure(MKError(.placemarkNotFound)), .nowhere)
        for error in [CLError(.network), CLError(.geocodeCanceled), MKError(.serverFailure), MKError(.loadingThrottled), MKError(.unknown),
                      URLError(.notConnectedToInternet), CancellationError(), NSError(domain: "GEOErrorDomain", code: -8)] as [Error] {
            XCTAssertEqual(CardGeocoder.failure(error), .unreachable, "\(error)")
        }
        XCTAssertEqual(CardGeocoder.answer(nil), .nowhere)
        XCTAssertEqual(CardGeocoder.answer(CLLocationCoordinate2D(latitude: 0, longitude: 0)), .nowhere, "no place")
        XCTAssertEqual(CardGeocoder.answer(CLLocationCoordinate2D(latitude: 35.68, longitude: 139.77)), .found(hall))
    }

    // MARK: What an answer says of its size

    /// A placemark as the service gives them: with its town, its water and its size.
    private final class Mark: MKPlacemark, @unchecked Sendable {
        var town: String?, lake: String?, sea: String?, radius: Double?
        override var locality: String? { town }
        override var inlandWater: String? { lake }
        override var ocean: String? { sea }
        override var region: CLRegion? { radius.map { CLCircularRegion(center: coordinate, radius: $0, identifier: "area") } }
    }

    private final class Item: MKMapItem, @unchecked Sendable {
        var mark: MKPlacemark!
        override var placemark: MKPlacemark { mark }
    }

    /// No town (a prefecture), a lake or a sea, or more than 50 km around: too wide for the card's map. Not what has a category: a station may
    /// lie in no town.
    func testWhichAnswersAreWide() throws {
        func isWide(town: String? = "Town", lake: String? = nil, sea: String? = nil, radius: Double? = 5_000, _ category: MKPointOfInterestCategory? = nil) throws -> Bool {
            let mark = Mark(coordinate: CLLocationCoordinate2D(latitude: 35.68, longitude: 139.77)), item = Item(placemark: mark)
            (mark.town, mark.lake, mark.sea, mark.radius) = (town, lake, sea, radius)
            (item.mark, item.name, item.pointOfInterestCategory) = (mark, "Area", category)
            return try XCTUnwrap(CardPlaceService.find(item)).isWide
        }
        XCTAssertFalse(try isWide())
        XCTAssertFalse(try isWide(radius: nil))
        XCTAssertFalse(try isWide(radius: 48_600), "the largest cities are towns")
        XCTAssertTrue(try isWide(town: nil), "a prefecture")
        XCTAssertTrue(try isWide(lake: "Lake"))
        XCTAssertTrue(try isWide(sea: "Sea"))
        XCTAssertTrue(try isWide(radius: 50_001), "wider than a town")
        XCTAssertFalse(try isWide(town: nil, radius: 60_000, .publicTransport), "a station")
    }

    /// The photos' map is drawn: nothing is asked.
    func testTheSampleMapAsksNothing() async throws {
        let before = CardGeocoder.shared.asks
        let host = UIHostingController(rootView: CardMapView(coordinate: nil, locationText: "A sample place", sample: true).frame(width: 300))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 400))
        window.rootViewController = host
        window.isHidden = false
        host.view.layoutIfNeeded()
        try await Task.sleep(for: .milliseconds(200))
        XCTAssertEqual(CardGeocoder.shared.asks, before)
        window.isHidden = true
    }
}

// The version after 1.8 (docs/R1_9_CONTRACT.md 0s-22): a map service that is slow, that refuses and that answers when the card is gone. Nothing waits for ever,
// nothing comes up late, and the map of an earlier event is never on a card.
@MainActor
final class CardSlowMapTests: XCTestCase {
    /// A place in the service's answers, on a street of its own.
    private struct Stand {
        static func find(_ name: String, _ longitude: Double, _ category: String = "Landmark") -> CardPlaceFind {
            CardPlaceFind(name: name, address: "Berlin, Deutschland", category: "MKPOICategory" + category, coordinate: CardCoordinate(latitude: 52.5, longitude: longitude)!)
        }
        /// (For each of them the list is asked too.)
        static let hall = find("Old Hall", 13.1), tower = find("New Tower", 13.4), station = find("Main Station", 13.3, "PublicTransport")
    }

    private struct Late: Error {}

    private var network: CardNetwork!
    private var maker: PathMonitorMaker!
    private var questions: [String] = []
    /// The questions that wait for the test, by their text: slow ones.
    private var slow: Set<String> = []
    private var waiting: [String: [CheckedContinuation<Void, Never>]] = [:]
    private var refusal: Error?
    /// The geocoder's clocks, stopped until the test lets them run out.
    private var clocks: [CheckedContinuation<Void, Never>] = []
    private var pictures: [CardCoordinate] = []
    private var watches: Set<AnyCancellable> = []
    private var places: [CardCoordinate] = []

    override func setUp() async throws {
        maker = PathMonitorMaker()
        network = CardNetwork(watch: NetworkWatch(makeMonitor: maker.make, toMain: PathMonitorMaker.onMainNow))
        (questions, slow, waiting, refusal, clocks, pictures, watches, places) = ([], [], [:], nil, [], [], [], [])
    }

    override func tearDown() async throws {
        for text in Array(waiting.keys) { answer(text) }
        runOut()
        await turns()
    }

    private func turns(_ n: Int = 60) async {
        for _ in 0..<n { await Task.yield() }
    }

    private func service() -> CardPlaceService {
        func ask(_ text: String) async throws {
            questions.append(text)
            if slow.contains(text) { await withCheckedContinuation { waiting[text, default: []].append($0) } }
            if let refusal { throw refusal }
        }
        return CardPlaceService(search: { text in
            try await ask(text)
            return [Stand.hall, Stand.tower, Stand.station].filter { $0.name == text }
        }, names: { text in
            try await ask("list " + text)
            return []
        }, addresses: { text in
            try await ask("list " + text)
            return []
        })
    }

    private func geocoder() -> CardGeocoder {
        let service = service()
        return CardGeocoder(ask: { await CardGeocoder.look($0, service) }, sleep: { [weak self] seconds in
            XCTAssertEqual(seconds, CardGeocoder.patience)
            await withCheckedContinuation { self?.clocks.append($0) ?? $0.resume() }
        })
    }

    private func loader(_ geocoder: CardGeocoder) -> CardMapLoader {
        let loader = CardMapLoader(geocoder: geocoder, network: network, sleep: { _ in })
        loader.$resolved.compactMap { $0 }.sink { [weak self] in self?.places.append($0) }.store(in: &watches)
        return loader
    }

    private func show(_ loader: CardMapLoader, _ text: String) -> Task<Void, Never> {
        Task { @MainActor in
            await loader.load(.init(coordinate: nil, text: text)) { at in
                self.pictures.append(at)
                return UIImage()
            }
        }
    }

    private func answer(_ text: String) { waiting.removeValue(forKey: text)?.forEach { $0.resume() } }

    private func runOut() {
        let all = clocks
        clocks = []
        all.forEach { $0.resume() }
    }

    /// It never answers: the card has no map, and when the time is over the next card asks again instead of waiting with the first one.
    func testAServiceThatNeverAnswersKeepsNoCardWaiting() async {
        slow = ["Old Hall"]
        let geocoder = geocoder(), first = loader(geocoder)
        let card = show(first, "Old Hall")
        await turns()
        XCTAssertEqual(questions, ["Old Hall"])
        XCTAssertNil(first.image)
        runOut()
        await turns()
        card.cancel()
        // It ends, though the service is still silent.
        let ended = expectation(description: "the first card waits no longer")
        Task { @MainActor in
            await card.value
            ended.fulfill()
        }
        guard await XCTWaiter().fulfillment(of: [ended], timeout: 5) == .completed else { return XCTFail("the first card hangs") }
        slow = []
        let second = loader(geocoder)
        await show(second, "Old Hall").value
        XCTAssertEqual(questions, ["Old Hall", "Old Hall", "list Old Hall"])
        XCTAssertNotNil(second.image)
        XCTAssertEqual(second.resolved, Stand.hall.coordinate)
        // The first answer after all: nothing changes.
        let shown = second.image
        answer("Old Hall")
        await turns()
        XCTAssertNil(first.image)
        XCTAssertTrue(second.image === shown)
        XCTAssertEqual(pictures.count, 1)
    }

    /// The time for one place is twenty seconds, both questions together: one clock, and it alone ends the waiting.
    func testTheTimeForOnePlaceIsTwentySeconds() async {
        XCTAssertEqual(CardGeocoder.patience, 20)
        slow = ["New Tower"]
        let geocoder = geocoder()
        var answer: CardPlaceAnswer?
        let place = Task { @MainActor in answer = await geocoder.place(for: "New Tower") }
        await turns()
        XCTAssertEqual(questions, ["New Tower"])
        XCTAssertEqual(clocks.count, 1)
        XCTAssertNil(answer, "nothing is said before the time is over")
        runOut()
        await turns()
        XCTAssertEqual(answer, .unreachable, "not `.nowhere`: a later card asks again")
        place.cancel()
        slow = ["list Main Station"]
        answer = nil
        questions = []
        let second = Task { @MainActor in answer = await geocoder.place(for: "Main Station") }
        await turns()
        XCTAssertEqual(questions, ["Main Station", "list Main Station"])
        XCTAssertEqual(clocks.count, 1, "the second question has no clock of its own")
        XCTAssertNil(answer)
        runOut()
        await turns()
        XCTAssertEqual(answer, .unreachable)
        second.cancel()
    }

    /// A slow answer inside the time is the answer, and it stops the clock.
    func testASlowAnswerIsShown() async {
        slow = ["Old Hall"]
        let map = loader(geocoder()), card = show(map, "Old Hall")
        await turns()
        XCTAssertNil(map.image)
        answer("Old Hall")
        await card.value
        XCTAssertNotNil(map.image)
        runOut()
        await turns()
        XCTAssertNotNil(map.image)
        XCTAssertEqual(questions, ["Old Hall", "list Old Hall"])
    }

    /// Too many questions: no map, no second try by itself, and one more question when a card opens again.
    func testAServiceThatRefusesIsAskedOnceForACard() async {
        for error in [MKError(.loadingThrottled), MKError(.serverFailure), Late()] as [Error] {
            refusal = error
            questions = []
            let geocoder = geocoder(), first = loader(geocoder), card = show(first, "Old Hall")
            await turns()
            XCTAssertEqual(questions, ["Old Hall"], "\(error)")
            XCTAssertNil(first.image)
            XCTAssertNil(first.resolved, "「マップで開く」 searches by the text")
            card.cancel()
            await card.value
            refusal = nil
            let second = loader(geocoder)
            await show(second, "Old Hall").value
            XCTAssertEqual(questions, ["Old Hall", "Old Hall", "list Old Hall"], "\(error)")
            XCTAssertNotNil(second.image)
        }
    }

    /// The answer comes when the card has closed: no picture is made and nothing is set; the next card has the answer without a question.
    func testAnAnswerAfterTheCardHasClosed() async {
        slow = ["Old Hall"]
        let geocoder = geocoder(), closed = loader(geocoder), card = show(closed, "Old Hall")
        await turns()
        card.cancel()
        answer("Old Hall")
        await card.value
        await turns()
        XCTAssertNil(closed.image)
        XCTAssertNil(closed.resolved)
        XCTAssertEqual(pictures, [])
        await show(loader(geocoder), "Old Hall").value
        XCTAssertEqual(questions, ["Old Hall", "list Old Hall"])
        XCTAssertEqual(pictures, [Stand.hall.coordinate])
    }

    /// The card turned to another event while the first one's place was on its way: the first place comes up nowhere, not for a moment.
    func testTheMapOfAnEarlierEventIsNeverShown() async {
        slow = ["Old Hall"]
        let map = loader(geocoder()), first = show(map, "Old Hall")
        await turns()
        first.cancel()
        await show(map, "New Tower").value
        let shown = map.image
        XCTAssertNotNil(shown)
        answer("Old Hall")
        await first.value
        await turns()
        XCTAssertEqual(map.resolved, Stand.tower.coordinate)
        XCTAssertTrue(map.image === shown)
        XCTAssertEqual(places, [Stand.tower.coordinate])
        XCTAssertEqual(pictures, [Stand.tower.coordinate])
    }

    /// The same when it was the picture that was slow; and the old picture goes at once, before the new place is known.
    func testAnEarlierPictureIsNeverShown() async {
        var picture: CheckedContinuation<Void, Never>?
        let map = loader(geocoder()), late = UIImage()
        let first = Task { @MainActor in
            await map.load(.init(coordinate: Stand.hall.coordinate, text: nil)) { _ in
                await withCheckedContinuation { picture = $0 }
                return late
            }
        }
        await turns()
        first.cancel()
        await show(map, "New Tower").value
        picture?.resume()
        await first.value
        XCTAssertFalse(map.image === late)
        XCTAssertNotNil(map.image)
        slow = ["Old Hall"]
        let third = show(map, "Old Hall")
        await turns()
        XCTAssertNil(map.image, "no map of the event before")
        XCTAssertNil(map.resolved)
        third.cancel()
    }
}
