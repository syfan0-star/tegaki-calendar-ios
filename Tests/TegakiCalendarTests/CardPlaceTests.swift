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
