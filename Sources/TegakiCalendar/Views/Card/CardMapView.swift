import CoreLocation
import MapKit
import SwiftUI
import UIKit

/// 1.8 (docs/R1_8_CONTRACT.md §3.7 「地図」, 0r-15; role D): the small still map of an event's place and 「マップで開く」.
///
/// - Only a still picture (`MKMapSnapshotter`) and the button (`MKMapItem.openInMaps`); no live map, no location
///   permission.
/// - A place with text but no coordinates is turned into coordinates once when the card opens (`CardGeocoder`: memory
///   only, never saved). With no network or no answer the map is not shown and 「マップで開く」 stays (it searches by the
///   text).
/// - Screenshot mode draws a sample map (no network, `sample`).
/// - Showing the map sends the place's text or coordinates to Apple's map service (not to the developer; the privacy
///   policy's line, §7.5).
struct CardMapView: View {
    var coordinate: CardCoordinate?
    var locationText: String?
    /// Screenshot mode: a drawn sample map, nothing is asked over the network.
    var sample = false
    var height: CGFloat = 120

    @State private var image: UIImage?
    @State private var resolved: CardCoordinate?
    @Environment(\.displayScale) private var displayScale

    /// Whether the card shows a map section at all (coordinates or the place's text).
    static func shows(coordinate: CardCoordinate?, locationText: String?) -> Bool {
        coordinate != nil || !(locationText ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        if Self.shows(coordinate: coordinate, locationText: locationText) {
            VStack(alignment: .leading, spacing: 6) {
                if sample {
                    CardSampleMap()
                        .frame(height: height)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                } else if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: height)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .accessibilityHidden(true)
                }
                Button {
                    CardMaps.open(coordinate: resolved ?? coordinate, name: locationText)
                } label: {
                    Label(L.text("card.openInMaps"), systemImage: "map")
                        .font(.subheadline)
                }
                .buttonStyle(.borderless)
                .cardLink()
            }
            .background(GeometryReader { proxy in
                let width = CardWidth.whole(proxy.size.width)
                Color.clear.task(id: width) { await load(width: width) }
            })
        }
    }

    private func load(width: CGFloat) async {
        guard !sample, width > 0 else { return }
        var place = coordinate
        if place == nil, let text = locationText {
            place = await CardGeocoder.shared.coordinate(for: text)
        }
        resolved = place
        guard let place else { return }
        image = await CardMaps.snapshot(coordinate: place, size: CGSize(width: width, height: height), scale: displayScale)
    }
}

/// The geocoded places of this run (memory only; each text is asked at most once).
@MainActor
final class CardGeocoder {
    static let shared = CardGeocoder()

    private var known: [String: CardCoordinate] = [:]
    private var asked: Set<String> = []

    /// The coordinates of `text`, asked once per text in this run; nil when the answer was none (or the network was not
    /// there: it is not asked again in this run).
    func coordinate(for text: String) async -> CardCoordinate? {
        let key = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else { return nil }
        if let found = known[key] { return found }
        guard asked.insert(key).inserted else { return nil }
        let found = await Self.geocode(key)
        if let found { known[key] = found }
        return found
    }

    /// The number of texts asked (the tests: once per text).
    var askedCount: Int { asked.count }

    private static func geocode(_ text: String) async -> CardCoordinate? {
        if #available(iOS 26.0, *) {
            guard let request = MKGeocodingRequest(addressString: text),
                  let items = try? await request.mapItems else { return nil }
            return items.first.flatMap { CardCoordinate($0.location.coordinate) }
        }
        return await withCheckedContinuation { continuation in
            CLGeocoder().geocodeAddressString(text) { placemarks, _ in
                continuation.resume(returning: placemarks?.first?.location.flatMap { CardCoordinate($0.coordinate) })
            }
        }
    }
}

/// The map service's two doors: the still picture and the Maps app.
enum CardMaps {
    /// The span of the small map (m).
    static let span: CLLocationDistance = 700

    /// A still picture of `coordinate` with a pin in the middle; nil when the service gives none (no network).
    @MainActor
    static func snapshot(coordinate: CardCoordinate, size: CGSize, scale: CGFloat) async -> UIImage? {
        let options = options(coordinate: coordinate, size: size, scale: scale)
        let snapshotter = MKMapSnapshotter(options: options)
        guard let shot = try? await snapshotter.start() else { return nil }
        let renderer = UIGraphicsImageRenderer(size: size, format: {
            let format = UIGraphicsImageRendererFormat.default()
            format.scale = scale
            return format
        }())
        return renderer.image { _ in
            shot.image.draw(at: .zero)
            let point = shot.point(for: coordinate.location)
            let dot = CGRect(x: point.x - 7, y: point.y - 7, width: 14, height: 14)
            UIColor.white.setFill()
            UIBezierPath(ovalIn: dot.insetBy(dx: -2, dy: -2)).fill()
            UIColor(CardLook.red).setFill()
            UIBezierPath(ovalIn: dot).fill()
        }
    }

    /// What the service is asked for: the light map in Dark Mode too, it is printed on the card's paper (§3.13).
    @MainActor
    static func options(coordinate: CardCoordinate, size: CGSize, scale: CGFloat) -> MKMapSnapshotter.Options {
        let options = MKMapSnapshotter.Options()
        options.region = MKCoordinateRegion(center: coordinate.location, latitudinalMeters: span, longitudinalMeters: span)
        options.size = size
        options.scale = scale
        options.traitCollection = UITraitCollection(userInterfaceStyle: .light)
        return options
    }

    /// Opens the Maps app at `coordinate`, or searching `name` when there is none.
    @MainActor
    static func open(coordinate: CardCoordinate?, name: String?) {
        if let coordinate {
            let item: MKMapItem
            if #available(iOS 26.0, *) {
                item = MKMapItem(location: CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude), address: nil)
            } else {
                item = MKMapItem(placemark: MKPlacemark(coordinate: coordinate.location))
            }
            item.name = name
            item.openInMaps(launchOptions: nil)
            return
        }
        guard let url = searchURL(name) else { return }
        UIApplication.shared.open(url)
    }

    /// The Maps app's search for `text` (nil for no text).
    static func searchURL(_ text: String?) -> URL? {
        let query = (text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return nil }
        var parts = URLComponents()
        parts.scheme = "maps"
        parts.host = ""
        parts.queryItems = [URLQueryItem(name: "q", value: query)]
        return parts.url
    }
}

/// Screenshot mode's drawn map: a few streets, a park and a pin (no network).
struct CardSampleMap: View {
    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(red: 0.95, green: 0.94, blue: 0.91)))
            let park = CGRect(x: size.width * 0.58, y: size.height * 0.12, width: size.width * 0.3, height: size.height * 0.38)
            context.fill(Path(roundedRect: park, cornerRadius: 6), with: .color(Color(red: 0.80, green: 0.90, blue: 0.76)))
            var streets = Path()
            for y in stride(from: size.height * 0.22, to: size.height, by: size.height * 0.33) {
                streets.move(to: CGPoint(x: 0, y: y))
                streets.addLine(to: CGPoint(x: size.width, y: y + 6))
            }
            for x in stride(from: size.width * 0.15, to: size.width, by: size.width * 0.27) {
                streets.move(to: CGPoint(x: x, y: 0))
                streets.addLine(to: CGPoint(x: x - 10, y: size.height))
            }
            context.stroke(streets, with: .color(.white), lineWidth: 7)
            context.stroke(streets, with: .color(Color(red: 0.86, green: 0.84, blue: 0.80)), lineWidth: 0.5)
            let centre = CGPoint(x: size.width * 0.45, y: size.height * 0.52)
            context.fill(Path(ellipseIn: CGRect(x: centre.x - 9, y: centre.y - 9, width: 18, height: 18)), with: .color(.white))
            context.fill(Path(ellipseIn: CGRect(x: centre.x - 7, y: centre.y - 7, width: 14, height: 14)), with: .color(CardLook.red))
        }
        .accessibilityHidden(true)
    }
}
