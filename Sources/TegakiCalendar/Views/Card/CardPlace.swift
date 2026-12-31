import CoreLocation
import MapKit
import UIKit

// 1.8 (docs/R1_8_CONTRACT.md §3.7 「地図」, 0r-15; role D): the place under a card's small map: its coordinates (`CardGeocoder`), the
// network's return (`CardNetwork`) and when the map service is asked (`CardMapLoader`).
//
// The map service is asked when a card opens. What it answered stays for this run; what it could not answer, because the network was
// not there, is asked again when a card opens again, or while the card is open when the network has come back. Never by the clock and
// never in a loop: every further try needs a card opened or a network that was gone and returned (`CardMapLoader.maxTries`).

/// What the map service said of a place's text.
enum CardPlaceAnswer: Equatable {
    case found(CardCoordinate)
    /// It knows no such place.
    case nowhere
    /// It gave no answer (no network, too many questions, its own trouble).
    case unreachable
}

/// The places of this run found by their text (memory only, never saved): a text that was answered, with a place or with none, is not
/// asked again.
@MainActor
final class CardGeocoder {
    static let shared = CardGeocoder()
    /// A service that says nothing at all has failed after this long (s; an answer takes less than 2): a later card asks again.
    static let patience: TimeInterval = 20

    private var known: [String: CardCoordinate] = [:]
    private var nowhere: Set<String> = []
    /// The questions on their way: a second card with the same text waits for the first one's answer.
    private var asking: [String: Task<CardPlaceAnswer, Never>] = [:]
    private let ask: @MainActor (String) async -> CardPlaceAnswer
    private let sleep: @MainActor (TimeInterval) async -> Void
    /// How often the service was asked (the tests).
    private(set) var asks = 0

    init(ask: @escaping @MainActor (String) async -> CardPlaceAnswer = { await CardGeocoder.look($0) },
         sleep: @escaping @MainActor (TimeInterval) async -> Void = { try? await Task.sleep(for: .seconds($0)) }) {
        self.ask = ask
        self.sleep = sleep
    }

    func place(for text: String) async -> CardPlaceAnswer {
        // A link, somebody's telephone number, a page of notes: no place, and it is not sent.
        guard let key = CardPlaceRule.question(text), !nowhere.contains(key) else { return .nowhere }
        if let found = known[key] { return .found(found) }
        if let underWay = asking[key] { return await underWay.value }
        asks += 1
        // Its own task: a card that closes or turns meanwhile does not take the answer from the others.
        let question = Task { @MainActor in
            let answer = await inTime(key)
            asking[key] = nil
            switch answer {
            case .found(let place): known[key] = place
            case .nowhere: nowhere.insert(key)
            case .unreachable: break
            }
            return answer
        }
        asking[key] = question
        return await question.value
    }

    /// The answer, or `.unreachable` when there is none after `patience`; what comes later still is not used.
    private func inTime(_ key: String) async -> CardPlaceAnswer {
        await withCheckedContinuation { continuation in
            var waiting: CheckedContinuation<CardPlaceAnswer, Never>? = continuation
            func close(_ answer: CardPlaceAnswer) {
                waiting?.resume(returning: answer)
                waiting = nil
            }
            let clock = Task { @MainActor in
                await sleep(Self.patience)
                close(.unreachable)
            }
            Task { @MainActor in
                close(await ask(key))
                clock.cancel()
            }
        }
    }

    /// The map service's answer to a place's text, as far as it can be believed (`CardPlaceRule.place`).
    static func look(_ question: String, _ service: CardPlaceService = .maps) async -> CardPlaceAnswer {
        do {
            return answer(try await CardPlaceRule.place(question, service)?.location)
        } catch {
            return failure(error)
        }
    }

    nonisolated static func answer(_ coordinate: CLLocationCoordinate2D?) -> CardPlaceAnswer {
        coordinate.flatMap { CardCoordinate($0) }.map(CardPlaceAnswer.found) ?? .nowhere
    }

    /// The errors that are an answer (no such place); every other one is none, so the text may be asked again.
    nonisolated static func failure(_ error: Error) -> CardPlaceAnswer {
        if let error = error as? CLError, error.code == .geocodeFoundNoResult || error.code == .geocodeFoundPartialResult { return .nowhere }
        if let error = error as? MKError, error.code == .placemarkNotFound { return .nowhere }
        return .unreachable
    }
}

extension CardPlaceService {
    /// Apple's map service, asked with the words of the event's place and nothing else (no region, no place of the person).
    static let maps = CardPlaceService(search: { text in
        do {
            return try await MKLocalSearch(request: MKLocalSearch.Request(naturalLanguageQuery: text)).start().mapItems.compactMap(find)
        } catch let error as MKError where error.code == .placemarkNotFound {
            return []
        }
    }, names: { try await names($0, [.address, .pointOfInterest]) }, addresses: { try await names($0, .address) })

    @MainActor
    private static func names(_ text: String, _ kinds: MKLocalSearchCompleter.ResultType) async throws -> [CardPlaceName] {
        do {
            return try await CardPlaceNames().list(text, kinds)
        } catch let error as MKError where error.code == .placemarkNotFound {
            return []
        }
    }

    @MainActor
    static func find(_ item: MKMapItem) -> CardPlaceFind? {
        let location: CLLocationCoordinate2D, address: String?
        if #available(iOS 26.0, *) {
            (location, address) = (item.location.coordinate, item.address?.fullAddress)
        } else {
            (location, address) = (item.placemark.coordinate, item.placemark.title)
        }
        guard let name = item.name, let coordinate = CardCoordinate(location) else { return nil }
        return CardPlaceFind(name: name, address: address ?? "", category: item.pointOfInterestCategory?.rawValue, coordinate: coordinate, isWide: isWide(item))
    }

    /// The radius (m) of an area that is no town any more: the largest cities of Japan (釧路市, 高山市, 静岡市) are just under it, Cornwall and
    /// Skye, which the service calls towns, over it.
    private static let widest = 50_000.0

    /// An area (nothing with a category: a station has no town either now and then) that lies in no town or in the water, or that is too wide.
    /// (iOS 26 has a new address beside the placemark, but that one calls a prefecture a city.)
    @MainActor
    private static func isWide(_ item: MKMapItem) -> Bool {
        guard item.pointOfInterestCategory == nil else { return false }
        let mark = item.placemark
        return mark.locality == nil || mark.inlandWater != nil || mark.ocean != nil || (mark.region as? CLCircularRegion).map { $0.radius > widest } == true
    }
}

/// One question to the map service's list of names.
@MainActor
private final class CardPlaceNames: NSObject, MKLocalSearchCompleterDelegate {
    /// The list promises no answer (it has none for an empty text): after this long the question has failed (s; it takes less than 1).
    private static let patience = 10.0

    private let completer = MKLocalSearchCompleter()
    private var answer: CheckedContinuation<[CardPlaceName], Error>?

    func list(_ text: String, _ kinds: MKLocalSearchCompleter.ResultType) async throws -> [CardPlaceName] {
        completer.delegate = self
        completer.resultTypes = kinds
        return try await withCheckedThrowingContinuation {
            answer = $0
            completer.queryFragment = text
            Task { [weak self] in
                try? await Task.sleep(for: .seconds(Self.patience))
                self?.close(.failure(URLError(.timedOut)))
            }
        }
    }

    private func close(_ result: Result<[CardPlaceName], Error>) {
        answer?.resume(with: result)
        answer = nil
    }

    nonisolated func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        MainActor.assumeIsolated { close(.success(completer.results.map { CardPlaceName(title: $0.title, place: $0.subtitle) })) }
    }

    nonisolated func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        MainActor.assumeIsolated { close(.failure(error)) }
    }
}

/// How often the network came back (gone, then there again), for the maps of the open card.
@MainActor
final class CardNetwork {
    static let shared = CardNetwork()

    private let watch: any NetworkWatching
    private(set) var returns = 0
    private var gone = false
    private var waiting: [Int: CheckedContinuation<Bool, Never>] = [:]
    private var waits = 0

    init(watch: (any NetworkWatching)? = nil) {
        self.watch = watch ?? NetworkWatch()
    }

    /// From the first map on (`NetworkWatch`: one monitor, however often this is called).
    func start() {
        guard watch.onChange == nil else { return }
        watch.onChange = { [weak self] in self?.heard($0) }
        watch.start()
    }

    private func heard(_ state: NetworkState) {
        guard state.reachable else {
            gone = true
            return
        }
        guard gone else { return }
        gone = false
        returns += 1
        let woken = waiting
        waiting = [:]
        for wait in woken.values { wait.resume(returning: true) }
    }

    /// Waits until the network has come back since it had `count` times; false when the caller was cancelled (the card closed).
    func cameBack(since count: Int) async -> Bool {
        guard returns <= count else { return true }
        waits += 1
        let id = waits
        return await withTaskCancellationHandler {
            await withCheckedContinuation { continuation in
                if Task.isCancelled { continuation.resume(returning: false) } else { waiting[id] = continuation }
            }
        } onCancel: {
            Task { @MainActor [weak self] in self?.waiting.removeValue(forKey: id)?.resume(returning: false) }
        }
    }
}

/// The small map of one card (one opening): its place, its picture, and when the service is asked for them.
@MainActor
final class CardMapLoader: ObservableObject {
    /// The place on the event: its coordinates, else its text.
    struct Place: Hashable {
        var coordinate: CardCoordinate?
        var text: String?
    }

    @Published private(set) var image: UIImage?
    /// The coordinates 「マップで開く」 takes: the event's, or the answer for its text.
    @Published private(set) var resolved: CardCoordinate?

    /// The most tries of one place while its card is open: at the opening, then one for each return of the network.
    static let maxTries = 4
    /// How long a network that has just come back is left alone (s).
    static let settle: TimeInterval = 1

    private let geocoder: CardGeocoder
    private let network: CardNetwork
    private let sleep: @MainActor (TimeInterval) async -> Void
    private var place: Place?
    private var tries = 0
    /// `CardNetwork.returns` before the last try that brought nothing.
    private var failedAt: Int?

    init(geocoder: CardGeocoder? = nil, network: CardNetwork? = nil,
         sleep: @escaping @MainActor (TimeInterval) async -> Void = { try? await Task.sleep(for: .seconds($0)) }) {
        self.geocoder = geocoder ?? .shared
        self.network = network ?? .shared
        self.sleep = sleep
    }

    /// The map of `place` at the card's width now; called again for another width or another place, the call before it cancelled. Returns
    /// with the picture, with the service's word that there is no such place, or when it is not asked any more; until then it waits for
    /// the network.
    func load(_ place: Place, picture: @MainActor (CardCoordinate) async -> UIImage?) async {
        if self.place != place {
            self.place = place
            image = nil
            resolved = nil
            tries = 0
            failedAt = nil
        }
        network.start()
        while true {
            // A try that failed is made again for a network that came back, not for another width.
            if let failedAt {
                guard tries < Self.maxTries, await network.cameBack(since: failedAt) else { return }
                await sleep(Self.settle)
            }
            guard !Task.isCancelled else { return }
            let before = network.returns
            let done = await look(place, picture)
            guard !Task.isCancelled, !done else { return }
            tries += 1
            failedAt = before
        }
    }

    /// One try: true when there is nothing more to ask.
    private func look(_ place: Place, _ picture: @MainActor (CardCoordinate) async -> UIImage?) async -> Bool {
        var at = place.coordinate
        if at == nil {
            switch await geocoder.place(for: place.text ?? "") {
            case .found(let found): at = found
            case .nowhere: return true
            case .unreachable: return false
            }
        }
        guard !Task.isCancelled, let at else { return false }
        if resolved != at { resolved = at }
        guard let made = await picture(at) else { return false }
        guard !Task.isCancelled else { return false }
        image = made
        failedAt = nil
        return true
    }
}
