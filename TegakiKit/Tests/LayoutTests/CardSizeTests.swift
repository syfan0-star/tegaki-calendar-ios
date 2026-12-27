import XCTest
import Foundation
import CoreGraphics
import Layout

/// 1.8 (docs/R1_8_CONTRACT.md §3.5, §5.4, RF-18, 0r-11): the open card's size and place.
final class CardSizeTests: XCTestCase {
    func testTheIPadSizes() {
        // iPad 13 inch landscape (1376 × 1032): 720 wide, 86 % of 1032 = 887.52 → 887.
        XCTAssertEqual(CardSize.frame(in: CGSize(width: 1376, height: 1032)), CGRect(x: 328, y: 72, width: 720, height: 887))
        // Portrait (1032 × 1376): 0.86 × 1376 = 1183 → capped at 940.
        XCTAssertEqual(CardSize.frame(in: CGSize(width: 1032, height: 1376)), CGRect(x: 156, y: 218, width: 720, height: 940))
        // iPad mini portrait (744 × 1133): 744 − 64 = 680 wide.
        XCTAssertEqual(CardSize.frame(in: CGSize(width: 744, height: 1133)).width, 680)
        // 600 wide is still the iPad's form.
        XCTAssertEqual(CardSize.frame(in: CGSize(width: 600, height: 900)).width, 536)
        XCTAssertFalse(CardSize.isCompact(width: 600))
    }

    func testTheIPhoneAndNarrowSizes() {
        // iPhone 17 Pro portrait (402 × 874): 382 wide, min(850, 1000).
        XCTAssertEqual(CardSize.frame(in: CGSize(width: 402, height: 874)), CGRect(x: 10, y: 12, width: 382, height: 850))
        // A tall narrow area: the height stops at 1000.
        XCTAssertEqual(CardSize.frame(in: CGSize(width: 500, height: 1366)).height, 1000)
        // Slide Over / a narrow Split View is the iPhone's form.
        XCTAssertTrue(CardSize.isCompact(width: 599.9))
        XCTAssertEqual(CardSize.frame(in: CGSize(width: 320, height: 1032)).width, 300)
        // Landscape iPhone (874 × 402) is 600 wide or more: the iPad's form, 86 % of the height.
        XCTAssertEqual(CardSize.frame(in: CGSize(width: 874, height: 402)), CGRect(x: 77, y: 28, width: 720, height: 345))
    }

    func testALightContentCard() {
        let area = CGSize(width: 1376, height: 1032)
        XCTAssertEqual(CardSize.frame(in: area, contentHeight: 200).height, 470, "at least 470")
        XCTAssertEqual(CardSize.frame(in: area, contentHeight: 600.2).height, 601, "the content's height, whole points")
        XCTAssertEqual(CardSize.frame(in: area, contentHeight: 5000).height, 887, "up to the largest")
        XCTAssertEqual(CardSize.frame(in: area, contentHeight: 200).midY.rounded(), CardSize.frame(in: area, contentHeight: 600).midY.rounded(), "centred")
        // An area lower than 470 + margins: the largest wins.
        XCTAssertEqual(CardSize.frame(in: CGSize(width: 874, height: 402), contentHeight: 100).height, 345)
        XCTAssertEqual(CardSize.frame(in: area, contentHeight: .nan).height, 887)
    }

    func testTheFrameIsOnWholePointsAndInside() {
        var w: CGFloat = 300
        while w <= 1400 {
            var h: CGFloat = 380
            while h <= 1400 {
                for content in [nil, 0, 480.5, 2000] as [CGFloat?] {
                    let f = CardSize.frame(in: CGSize(width: w, height: h), contentHeight: content)
                    for v in [f.minX, f.minY, f.width, f.height] {
                        XCTAssertEqual(v, v.rounded(), "\(w)×\(h)")
                    }
                    XCTAssertGreaterThanOrEqual(f.minX, 0)
                    XCTAssertGreaterThanOrEqual(f.minY, 0)
                    XCTAssertLessThanOrEqual(f.maxX, w)
                    XCTAssertLessThanOrEqual(f.maxY, h)
                    XCTAssertLessThanOrEqual(abs(f.minX - (w - f.maxX)), 1 + (w - w.rounded(.down)), "centred across (whole points to the left)")
                }
                h += 97.5
            }
            w += 61.25
        }
    }

    func testDegenerateAreas() {
        XCTAssertEqual(CardSize.frame(in: .zero), .zero)
        XCTAssertEqual(CardSize.frame(in: CGSize(width: -10, height: 500)), .zero)
        XCTAssertEqual(CardSize.frame(in: CGSize(width: CGFloat.nan, height: 500)), .zero)
        XCTAssertEqual(CardSize.frame(in: CGSize(width: 10, height: 10)).width, 0, "narrower than the margins: no negative width")
    }
}
