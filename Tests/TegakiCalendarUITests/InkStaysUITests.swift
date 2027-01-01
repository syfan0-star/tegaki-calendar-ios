import UIKit
import XCTest

/// 1.8 (docs/R1_8_CONTRACT.md, F6): a line written with a finger is on the screen, and stays. PencilKit now and then left the tile of a
/// new line without a picture for good: the line was saved and in the drawing, and not to be seen (`InkStays` looks for it and paints
/// it again; `InkStaysTests` hold its rules). A stroke whose change call comes late is lost most often, so the app stands still for
/// 150 ms after each stroke (`--screenshot-ink-stall`): without `InkStays` this test missed the line in 4 of 5 openings on an iPhone
/// and in 5 of 5 on an iPad (simulators, 27.2), and a line that is missing was still missing 10 s later. Hence several openings: one
/// can go well by itself. The screen alone is looked at.
@MainActor
final class InkStaysUITests: ReliefUITestCase {
    private static let openings = 5
    /// Half the line's length (pt).
    private static let half: CGFloat = 40

    func testAFingersFirstLineOnAMonthStaysOnTheScreen() throws {
        let still = open()
        let demo = try settled(still)
        still.terminate()
        var missing: [Int] = []
        for opening in 1...Self.openings {
            let app = open()
            defer { app.terminate() }
            // The app is not asked for more than its canvas before the line: many looks at it before the first line keep the fault away.
            let canvas = app.descendants(matching: .any).matching(identifier: Ids.canvas).firstMatch
            XCTAssertTrue(canvas.waitForExistence(timeout: Wait.launch.rawValue), "the paper is there")
            Thread.sleep(forTimeInterval: 0.5)
            // Across the middle of the paper, where the demo has no handwriting.
            let middle = CGPoint(x: demo.frame.midX, y: demo.frame.midY)
            let before = try dark(around: middle)
            coordinate(app, CGPoint(x: middle.x - Self.half, y: middle.y)).press(forDuration: 0.01, thenDragTo: coordinate(app, CGPoint(x: middle.x + Self.half, y: middle.y)),
                                                                                 withVelocity: 300, thenHoldForDuration: 0)
            Thread.sleep(forTimeInterval: 2)
            let after = try dark(around: middle)
            log("opening \(opening): dark columns \(before) → \(after)")
            keepScreenshot(app, "ink stays — opening \(opening)")
            if after < before + 40 { missing.append(opening) }
            XCTAssertEqual(try settled(app).lines, demo.lines.map { $0 + 1 }, "the line is in the drawing and in the page")
        }
        XCTAssertEqual(missing, [], "openings whose line is not on the screen")
    }

    private func open() -> XCUIApplication {
        launch(page: "month", at: Paper.monthFirstRows, fingerWrites: true, extra: ["--screenshot-ink-stall", "150"])
    }

    /// How many of the 72 columns (1 pt each) of the line's place have a dark pixel: the pen's #1f2937 is darker than all that is there
    /// but the words.
    private func dark(around middle: CGPoint) throws -> Int {
        let image = try XCTUnwrap(XCUIScreen.main.screenshot().image.cgImage)
        let scale = CGFloat(image.width) / UIScreen.main.bounds.width, width = 72, height = 12
        let place = CGRect(x: (middle.x - 36) * scale, y: (middle.y - 6) * scale, width: CGFloat(width) * scale, height: CGFloat(height) * scale)
        let part = try XCTUnwrap(image.cropping(to: place))
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let context = try XCTUnwrap(CGContext(data: &bytes, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        context.draw(part, in: CGRect(x: 0, y: 0, width: width, height: height))
        return (0..<width).filter { x in
            (0..<height).contains { y in (0..<3).allSatisfy { bytes[(y * width + x) * 4 + $0] < 150 } }
        }.count
    }
}
