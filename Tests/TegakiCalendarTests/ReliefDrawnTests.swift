import Layout
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §3.12, §3.13): the relief paper as it is drawn.
///
/// - An event's words can be read: 4.5 : 1 against the slab's face, 7 : 1 with 「コントラストを上げる」, the title and the time, over, in
///   progress and to come, in every colour of a calendar.
/// - Today's ring on the year follows the slab today stands on.
@MainActor
final class ReliefDrawnTests: XCTestCase {
    private typealias P = ReliefPalette
    private typealias Pixel = (r: Int, g: Int, b: Int)

    /// `ReliefPaletteTests`' colours: iOS Calendar's, grey, two yellows, near white, near black, and one that is no colour.
    private static let colours = ["#ff2968", "#ff9500", "#ffcc00", "#63da38", "#1badf8", "#cc73e1", "#a2845e", "#8e8e93", "#ffff00", "#fefefe", "#050505", "zz"]
    private let monday = DayKey(year: 2026, month: 10, day: 5)

    private enum State: CaseIterable { case past, current, coming }

    /// The page with one event as the paper draws it, 4 pixels a unit: `words` are full blocks, so a pixel of them has their whole colour.
    private func drawn(_ colour: String, _ state: State, strong: Bool, day: Bool, title: String, time: String, minutes: Int) throws -> (frame: CGRect, pixel: (CGPoint) -> Pixel) {
        let start = monday.startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(9 * 3_600)
        let event = LayoutEvent(id: "e", title: "e", allDay: false, start: start, end: start.addingTimeInterval(TimeInterval(minutes * 60)), colorHex: colour, calendarId: "c")
        let layout: any PageLayout
        if day {
            var page = DayLayoutEngine.layout(DayLayoutInput(day: monday, events: [event], inkBottoms: [:], now: start))
            page.timedBoxes[0].title = title
            page.timedBoxes[0].timeText = time
            page.timedBoxes[0].startText = time
            layout = page
        } else {
            var page = WeekLayoutEngine.layout(WeekLayoutInput(focus: monday, events: [event], inkBottoms: [:], now: start, weekStart: .monday, extraFloor: 0, freeMemo: true))
            page.timedBoxes[0].title = title
            page.timedBoxes[0].timeText = time
            page.timedBoxes[0].startText = time
            layout = page
        }
        let frame = try XCTUnwrap(layout.timedBoxes.first).frame
        let relief = ReliefStyle(increasedContrast: strong, eventRelief: ["e": EventRelief(level: .two, past: state == .past, current: state == .current)])
        let format = UIGraphicsImageRendererFormat()
        format.scale = 4
        format.opaque = true
        format.preferredRange = .standard
        let image = try XCTUnwrap(UIGraphicsImageRenderer(size: frame.size, format: format).image { context in
            let ctx = context.cgContext
            ctx.translateBy(x: -frame.minX, y: -frame.minY)
            ReliefPaper.fillPaper(ctx, dirty: frame)
            ReliefPaper.drawTimedEvents(layout, kind: day ? .day : .week, relief: relief, in: ctx, dirty: frame, zoom: 1, under: [])
        }.cgImage)
        let width = image.width, height = image.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let ctx = try XCTUnwrap(CGContext(data: &bytes, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                          space: try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB)), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        return (frame, { point in
            let x = min(width - 1, max(0, Int(point.x * 4))), y = min(height - 1, max(0, Int(point.y * 4))), i = (y * width + x) * 4
            return (Int(bytes[i]), Int(bytes[i + 1]), Int(bytes[i + 2]))
        })
    }

    private func hex(_ p: Pixel) -> String { String(format: "#%02x%02x%02x", p.r, p.g, p.b) }

    /// The words' colour and the face's: the darkest pixel right of the stripe and its ring, and one at the far right of the face.
    private func colours(_ page: (frame: CGRect, pixel: (CGPoint) -> Pixel)) -> (words: String, face: String) {
        let size = page.frame.size, face = page.pixel(CGPoint(x: size.width - 8, y: size.height * 0.4))
        var words = face
        for x in stride(from: CGFloat(12), to: size.width - 8, by: 0.5) {
            for y in stride(from: CGFloat(4), to: size.height * 0.6, by: 0.5) {
                let pixel = page.pixel(CGPoint(x: x, y: y))
                if pixel.r + pixel.g + pixel.b < words.r + words.g + words.b { words = pixel }
            }
        }
        return (hex(words), hex(face))
    }

    func testTheWordsReachTheContrastAsDrawn() throws {
        let block = "\u{2588}\u{2588}"
        for day in [false, true] {
            for colour in Self.colours {
                for state in State.allCases {
                    for strong in [false, true] {
                        // The title alone (an event under 30 minutes and a long one), the time alone (on its line, and before the title on one line).
                        for (title, time, minutes) in [(block, "", 15), (block, "", 180), ("", block, 180), ("", block, 35)] {
                            let page = try drawn(colour, state, strong: strong, day: day, title: title, time: time, minutes: minutes)
                            let (words, face) = colours(page), what = "\(colour) \(state) strong \(strong) day \(day) \(title.isEmpty ? "time" : "title") \(minutes) min: \(words) on \(face)"
                            XCTAssertEqual(face, EventTint.of(hex: colour, past: state == .past, increasedContrast: strong).face, what)
                            XCTAssertGreaterThanOrEqual(P.contrastRatio(words, face), strong ? 7 : 4.5, what)
                        }
                    }
                }
            }
        }
    }

    /// A past event is still told from a coming one: its face is lighter, and its words are paler where the colour lets them be.
    func testAPastEventIsStillPaler() throws {
        for colour in Self.colours {
            let coming = ReliefInk.tint(hex: colour, past: false, increasedContrast: false), past = ReliefInk.tint(hex: colour, past: true, increasedContrast: false)
            XCTAssertEqual(coming.title.cgColor.alpha, 1)
            XCTAssertLessThan(past.time.cgColor.alpha, 1.001)
            XCTAssertLessThanOrEqual(past.time.cgColor.alpha, past.title.cgColor.alpha)
            XCTAssertGreaterThanOrEqual(past.title.cgColor.alpha, 0.74 - 0.001)
            let faces = [false, true].map { EventTint.of(hex: colour, past: $0, increasedContrast: false).face }
            if colour != "#fefefe" { XCTAssertNotEqual(faces[0], faces[1], colour) }
        }
        XCTAssertEqual(ReliefInk.tint(hex: "#5856d6", past: true, increasedContrast: false).title.cgColor.alpha, 0.74, accuracy: 0.005, "a colour with dark words keeps the wish")
    }

    /// Today's ring: inside the cell as before where today is flat; where it stands on a slab, along the slab's rounded face, its corners the
    /// face's, and no line outside the face.
    func testTodaysRingFollowsItsSlab() throws {
        let cell = CGRect(x: 100, y: 200, width: 100, height: 40)
        for zoom in [0.34, 1, 2.5] as [CGFloat] {
            XCTAssertEqual(ReliefPaper.todayRing(cell: cell, level: .flat, zoom: zoom), CGPath(rect: cell.insetBy(dx: 1, dy: 1), transform: nil))
            for level in [ReliefLevel.one, .two, .three] {
                let face = try XCTUnwrap(ReliefSlabPlan.geometry(cell: cell, level: level, kind: .year)).face
                let ring = ReliefPaper.todayRing(cell: cell, level: level, zoom: zoom), line = 1.5 / zoom
                let outer = ring.boundingBoxOfPath.insetBy(dx: -line / 2, dy: -line / 2)
                XCTAssertEqual(outer.minX, face.minX, accuracy: 0.001)
                XCTAssertEqual(outer.maxY, face.maxY, accuracy: 0.001)
                XCTAssertFalse(ring.contains(CGPoint(x: ring.boundingBoxOfPath.minX + 0.05, y: ring.boundingBoxOfPath.minY + 0.05)), "round, as the face")
            }
        }
        // Drawn: on the slab's corner there is no line, on its side there is.
        let now = try XCTUnwrap(DayKey.deviceCalendar.date(from: DateComponents(year: 2026, month: 10, day: 7, hour: 9)))
        let layout = YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: [], inkBottoms: [:], now: now))
        let today = DayKey(year: 2026, month: 10, day: 7), place = try XCTUnwrap(layout.cells[.yearDay(month: 10, day: 7)])
        let face = try XCTUnwrap(ReliefSlabPlan.geometry(cell: place, level: .two, kind: .year)).face
        let view = PaperView(content: try XCTUnwrap(PaperSpan.paperContent(of: layout)))
        view.relief = ReliefStyle(dayLevels: [today: .two])
        view.contentScaleFactor = 4
        view.show(visible: place.insetBy(dx: -30, dy: -30), zoom: 1, contentSize: layout.size)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 4
        format.opaque = true
        format.preferredRange = .standard
        let image = try XCTUnwrap(UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { _ in view.draw(view.bounds) }.cgImage)
        var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let ctx = try XCTUnwrap(CGContext(data: &bytes, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4,
                                          space: try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB)), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        /// How blue a point (paper units) is.
        func blue(_ x: CGFloat, _ y: CGFloat) -> Int {
            let i = (Int((y - view.contentWindow.minY) * 4) * image.width + Int((x - view.contentWindow.minX) * 4)) * 4
            return Int(bytes[i + 2]) - Int(bytes[i])
        }
        XCTAssertGreaterThan(blue(face.minX + 0.7, face.midY), 100, "the ring's side")
        XCTAssertLessThan(blue(face.minX + 0.4, face.minY + 0.4), 60, "the corner is round")
        XCTAssertLessThan(blue(place.minX + 1, place.midY), 60, "no line outside the slab")
    }

    /// The words of a bar (the all-day band's, the month's, the year's chips) have the tint's own colour, which reaches the contrast on the face.
    func testABarsWords() {
        for colour in Self.colours {
            for strong in [false, true] {
                let tint = ReliefInk.tint(hex: colour, past: false, increasedContrast: strong)
                func hex(_ color: UIColor) -> String {
                    var (r, g, b, a) = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
                    color.getRed(&r, green: &g, blue: &b, alpha: &a)
                    XCTAssertEqual(a, 1)
                    return self.hex((Int((r * 255).rounded()), Int((g * 255).rounded()), Int((b * 255).rounded())))
                }
                XCTAssertGreaterThanOrEqual(P.contrastRatio(hex(tint.text), hex(tint.face)), strong ? 7 : 4.5, colour)
            }
        }
    }
}
