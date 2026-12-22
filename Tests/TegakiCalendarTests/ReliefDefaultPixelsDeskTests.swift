import InkModel
import Layout
import PencilKit
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.13, §5.1 R8-10, §5.4 `ReliefDefaultPixelsTests`, 0r-52; role Z): the desk's row of
// `ReliefDefaultPixelsTests` — the paper's, the band's and the header's default pictures are role P's rows of that class; the
// desk is the canvas's (R8-10), so it stands here as its own class. With `paperRelief` nil the desk is #ecebe6 in light and
// dark mode alike (the frozen `InkCanvasViewTests` run with this default); with the relief on it is #1c1c1b in dark mode only;
// the canvas (the paper's ink) stays light either way.

@MainActor
final class ReliefDefaultPixelsDeskTests: XCTestCase {
    private let wednesday = DayKey(year: 2026, month: 10, day: 7)

    private func rgb(_ color: UIColor?, _ style: UIUserInterfaceStyle) -> [Int] {
        guard let color else { return [] }
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.resolvedColor(with: UITraitCollection(userInterfaceStyle: style)).getRed(&r, green: &g, blue: &b, alpha: &a)
        return [r, g, b, a].map { Int(($0 * 255).rounded()) }
    }

    private func makeView(relief: ReliefStyle?) -> InkCanvasView {
        let layout = WeekLayoutEngine.layout(WeekLayoutInput(focus: wednesday, events: [], inkBottoms: [:],
                                                             now: wednesday.startOfDay().addingTimeInterval(10 * 3600)))
        var view = InkCanvasView(
            layout: layout,
            paper: .week(WeekPaperContent(layout: layout)),
            tool: .ink(InkPresets.defaultPen),
            allowFinger: false,
            page: .constant(InkPage.empty(pageId: layout.pageId)),
            initialScrollY: 0,
            onTap: { _, _ in },
            onInkBoundsChanged: {},
            undoTrigger: 0,
            redoTrigger: 0
        )
        view.paperRelief = relief
        return view
    }

    private func makeRig(relief: ReliefStyle?) -> (InkCanvasView.Coordinator, InkCanvasContainerView) {
        let view = makeView(relief: relief)
        let coordinator = InkCanvasView.Coordinator(parent: view)
        let container = InkCanvasContainerView(paperView: PaperView(content: view.paper))
        coordinator.attach(container)
        coordinator.update(from: view)
        container.frame = CGRect(x: 0, y: 0, width: 1024, height: 1180)
        container.layoutSubviews()
        return (coordinator, container)
    }

    /// `paperRelief` nil: the desk is today's #ecebe6, in dark mode too, the very colour the container has always had.
    func testWithoutTheReliefTheDeskStaysLightInDarkMode() {
        let (_, container) = makeRig(relief: nil)
        XCTAssertEqual(rgb(container.backgroundColor, .dark), [0xec, 0xeb, 0xe6, 255])
        XCTAssertEqual(rgb(container.backgroundColor, .light), [0xec, 0xeb, 0xe6, 255])
        XCTAssertEqual(rgb(container.backgroundColor, .dark), rgb(InkCanvasContainerView.deskColor, .dark))
        XCTAssertEqual(rgb(ReliefLift.deskColor(nil), .dark), [0xec, 0xeb, 0xe6, 255])
    }

    /// With the relief on, the desk is #1c1c1b in dark mode and #ecebe6 in light mode; the canvas stays light; back to nil, the
    /// desk is today's again.
    func testWithTheReliefTheDeskDarkensOnlyInDarkMode() {
        let (coordinator, container) = makeRig(relief: nil)
        coordinator.update(from: makeView(relief: ReliefStyle()))
        XCTAssertEqual(rgb(container.backgroundColor, .dark), [0x1c, 0x1c, 0x1b, 255])
        XCTAssertEqual(rgb(container.backgroundColor, .light), [0xec, 0xeb, 0xe6, 255])
        XCTAssertEqual(container.canvasView.overrideUserInterfaceStyle, .light, "the paper's ink stays light")
        XCTAssertEqual(container.paperView.relief, ReliefStyle())
        coordinator.update(from: makeView(relief: nil))
        XCTAssertEqual(rgb(container.backgroundColor, .dark), [0xec, 0xeb, 0xe6, 255])
        XCTAssertEqual(rgb(container.backgroundColor, .light), [0xec, 0xeb, 0xe6, 255])
    }

    /// R8-2 and R8-10 through `makeUIView` (the screen's first frame): the canvas hosted by SwiftUI in a window has the relief on
    /// its paper and the relief's desk (#ecebe6 light, #1c1c1b dark) when `paperRelief` is set, and today's flat paper and desk
    /// when it is nil. SwiftUI's first update would set both too, so this pins the first frame, not which of the two places set it
    /// (the D1 local run looks at the picture). Skipped where the test host has no window scene (the Mac runner).
    func testTheHostedCanvasStartsWithTheReliefAndItsDesk() async throws {
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else {
            throw XCTSkip("the test host has no window scene")
        }
        let relief = ReliefStyle(increasedContrast: false, reduceTransparency: false, now: nil, dayLevels: [wednesday: .two])
        for value in [ReliefStyle?.none, relief] {
            let window = UIWindow(windowScene: scene)
            window.frame = CGRect(x: 0, y: 0, width: 700, height: 900)
            let host = UIHostingController(rootView: makeView(relief: value).frame(width: 700, height: 900))
            window.rootViewController = host
            window.isHidden = false
            host.view.layoutIfNeeded()
            for _ in 0..<24 { await Task.yield() }
            let container = try XCTUnwrap(Self.first(InkCanvasContainerView.self, in: host.view), "the canvas is hosted")
            XCTAssertEqual(container.paperView.relief, value)
            XCTAssertEqual(rgb(container.backgroundColor, .light), [0xec, 0xeb, 0xe6, 255])
            XCTAssertEqual(rgb(container.backgroundColor, .dark), value == nil ? [0xec, 0xeb, 0xe6, 255] : [0x1c, 0x1c, 0x1b, 255])
            window.isHidden = true
            window.rootViewController = nil
            for _ in 0..<24 { await Task.yield() }
        }
    }

    private static func first<V: UIView>(_ type: V.Type, in view: UIView) -> V? {
        if let found = view as? V { return found }
        for child in view.subviews {
            if let found = first(type, in: child) { return found }
        }
        return nil
    }

    /// The colours are the Kit's table (`ReliefPalette.deskLight`, `deskDark`), drawn by the paper's own hex reading.
    func testTheDeskColoursAreThePalettes() {
        XCTAssertEqual(rgb(ReliefLift.desk, .light), rgb(PaperPalette.color(hex: ReliefPalette.deskLight), .light))
        XCTAssertEqual(rgb(ReliefLift.desk, .dark), rgb(PaperPalette.color(hex: ReliefPalette.deskDark), .light))
    }
}
