import Layout
import MapKit
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §3.5 「見た目」, §3.13; the lead's L313 1): the whole card is paper in Dark Mode too, its words, its map and a
/// face made before it lies on the card; only the desk and the curtain are dark.
@MainActor
final class CardInDarkTests: XCTestCase {
    /// What a card's content is told about the look.
    private final class Told {
        var looks: [ColorScheme] = []
    }

    private struct Teller: View {
        let told: Told
        @Environment(\.colorScheme) private var look

        var body: some View {
            told.looks.append(look)
            return Color.clear.frame(height: 300)
        }
    }

    private func rig(_ told: Told) throws -> (window: UIWindow, controller: FlipCardController, view: FlipCardHostView) {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        try XCTSkipIf(scene == nil, "no window scene")
        let window = UIWindow(windowScene: scene!)
        window.frame = CGRect(x: 0, y: 0, width: 834, height: 1112)
        window.overrideUserInterfaceStyle = .dark
        window.isHidden = false
        let controller = FlipCardController()
        controller.reduceMotion = { true }
        controller.content = { _, _ in AnyView(Teller(told: told)) }
        let view = FlipCardHostView(frame: window.bounds)
        view.controller = controller
        controller.host = view
        window.addSubview(view)
        return (window, controller, view)
    }

    /// Never dark, from the first drawing on: the face is made under the finger, before it lies on the card.
    func testAFaceIsLightFromItsFirstDrawing() throws {
        let told = Told()
        let (window, controller, view) = try rig(told)
        defer { controller.closeNow(); window.isHidden = true }
        let face = controller.makeFace(.event("e"))
        // Drawn on its own in the dark window, as a face made ahead is.
        face.view.frame = CGRect(x: 0, y: 0, width: 300, height: 300)
        window.addSubview(face.view)
        face.view.layoutIfNeeded()
        XCTAssertFalse(told.looks.isEmpty)
        XCTAssertEqual(face.traitCollection.userInterfaceStyle, .light)
        face.view.removeFromSuperview()
        XCTAssertTrue(controller.open(ReliefCardOpening(subject: .event("e"), source: .box, from: nil)))
        RunLoop.main.run(until: Date().addingTimeInterval(0.4))
        XCTAssertEqual(Set(told.looks), [.light])
        XCTAssertEqual(view.traitCollection.userInterfaceStyle, .dark, "the curtain and the paper's desk are the window's")
    }

    /// The map's picture is asked for in the light look, whatever the phone's; nothing of a card asks which look it is.
    func testTheMapIsTheLightOne() throws {
        let place = try XCTUnwrap(CardCoordinate(CLLocationCoordinate2D(latitude: 35.68, longitude: 139.76)))
        var options: MKMapSnapshotter.Options?
        UITraitCollection(userInterfaceStyle: .dark).performAsCurrent {
            options = CardMaps.options(coordinate: place, size: CGSize(width: 200, height: 96), scale: 3)
        }
        XCTAssertEqual(options?.traitCollection.userInterfaceStyle, .light)
        XCTAssertEqual(options?.size, CGSize(width: 200, height: 96))
        let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/TegakiCalendar/Views/Card")
        for file in try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil) where file.pathExtension == "swift" {
            let code = try String(contentsOf: file, encoding: .utf8)
            XCTAssertFalse(code.contains("\\.colorScheme"), "\(file.lastPathComponent) asks for the look")
            XCTAssertFalse(code.contains("userInterfaceStyle: .dark"), file.lastPathComponent)
        }
    }
}
