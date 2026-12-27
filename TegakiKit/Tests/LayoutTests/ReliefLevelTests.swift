import XCTest
import Foundation
import CoreGraphics
import Layout

/// 1.8 (docs/R1_8_CONTRACT.md §3.12, §5.4, RF-12): the one formula of the levels, the day's and the event's scores, the
/// thickness tables (month 3 / 4.5 / 6 lu, 0r-59) and the thin form.
final class ReliefLevelTests: XCTestCase {
    func testTheOneFormulasEdges() {
        let rows: [(Double, ReliefLevel)] = [
            (-1, .flat), (0, .flat), (0.0001, .one), (0.5, .one), (0.9999, .one), (1, .two), (1.5, .two), (2.4999, .two),
            (2.5, .three), (3, .three), (100, .three), (.infinity, .three), (-.infinity, .flat), (.nan, .flat),
        ]
        for (score, level) in rows {
            XCTAssertEqual(ReliefLevel.of(score: score), level, "of(\(score))")
        }
        XCTAssertEqual(ReliefLevel.ofEvent(score: 0), .one, "an event is always at least one step")
        XCTAssertEqual(ReliefLevel.ofEvent(score: -3), .one)
        XCTAssertEqual(ReliefLevel.ofEvent(score: 1), .two)
        XCTAssertEqual(ReliefLevel.ofEvent(score: 2.5), .three)
        XCTAssertTrue(ReliefLevel.flat < .one && .one < .two && .two < .three)
    }

    func testTheDayScore() {
        XCTAssertEqual(DayScore().score, 0)
        XCTAssertEqual(DayScore().level, .flat, "an empty day stays flat")
        XCTAssertEqual(DayScore(events: 1).score, 0.5)
        XCTAssertEqual(DayScore(inkPlaces: 1).score, 1)
        XCTAssertEqual(DayScore(items: 1).score, 0.5)
        XCTAssertEqual(DayScore(events: 3, inkPlaces: 2, items: 4).score, 1.5 + 2 + 2)
        XCTAssertEqual(DayScore(events: -2, inkPlaces: -1, items: -5).score, 0, "negative counts count as 0")
    }

    /// §3.12's table against the owner's rows 5, 7 and 14 (the first edition's formulas did not thicken rows 5 and 7).
    func testTheRowsOfTheOwnersTable() {
        // Row 5: the week's 「りったい2」 (no memo, no place) gets a 「て」 beside it.
        XCTAssertEqual(EventScore().level, .one)
        XCTAssertEqual(EventScore(nearInk: true).score, 1)
        XCTAssertEqual(EventScore(nearInk: true).level, .two)
        // Row 7: March 8 (two events, a line in the week's column) gets a line in the day card's margin.
        let before = DayScore(events: 2, inkPlaces: 1)
        XCTAssertEqual(before.score, 2)
        XCTAssertEqual(before.level, .two)
        let after = DayScore(events: 2, inkPlaces: 2)
        XCTAssertEqual(after.score, 3)
        XCTAssertEqual(after.level, .three)
        // Row 14: a photo on an empty March 4.
        XCTAssertEqual(DayScore().level, .flat)
        XCTAssertEqual(DayScore(items: 1).score, 0.5)
        XCTAssertEqual(DayScore(items: 1).level, .one)
    }

    func testTheEventScoresItems() {
        XCTAssertEqual(EventScore(memoLength: 1).score, 1, "a memo")
        XCTAssertEqual(EventScore(memoLength: 300).score, 1, "300 characters is not long")
        XCTAssertEqual(EventScore(memoLength: 301).score, 2, "longer than 300: once more")
        XCTAssertEqual(EventScore(hasCoordinates: true).score, 1)
        XCTAssertEqual(EventScore(hasURL: true).score, 0.5)
        XCTAssertEqual(EventScore(hasLocationText: true).score, 0.5)
        XCTAssertEqual(EventScore(hasCoordinates: true, hasLocationText: true).score, 1.5, "added one by one")
        XCTAssertEqual(EventScore(nearLabelsAndPDFs: 3).score, 1.5)
        XCTAssertEqual(EventScore(nearPhotos: 2).score, 2)
        XCTAssertEqual(EventScore(cardInk: true).score, 1)
        XCTAssertEqual(EventScore(nearLabelsAndPDFs: -1, nearPhotos: -1).score, 0)
        let all = EventScore(memoLength: 500, hasCoordinates: true, hasURL: true, hasLocationText: true, nearLabelsAndPDFs: 1,
                             nearPhotos: 1, nearInk: true, cardInk: true)
        XCTAssertEqual(all.score, 1 + 1 + 1 + 0.5 + 0.5 + 0.5 + 1 + 1 + 1)
        XCTAssertEqual(all.level, .three)
        XCTAssertEqual(EventScore.memoLength(nil), 0)
        XCTAssertEqual(EventScore.memoLength(""), 0)
        XCTAssertEqual(EventScore.memoLength("会議の\u{1F44D}\u{1F3FD}"), 4, "characters, not bytes or scalars")
    }

    func testTheThicknessTables() {
        XCTAssertEqual(ReliefLevel.thicknessTable(.month), [3, 4.5, 6])
        XCTAssertEqual(ReliefLevel.thicknessTable(.year), [2, 3, 4])
        XCTAssertEqual(ReliefLevel.thicknessTable(.week), [3, 4.5, 6])
        XCTAssertEqual(ReliefLevel.thicknessTable(.day), [4, 6, 8])
        for kind in PageKind.allCases {
            XCTAssertEqual(ReliefLevel.thickness(.flat, on: kind), 0, "\(kind): flat has no thickness")
            let t = ReliefLevel.allCases.map { ReliefLevel.thickness($0, on: kind) }
            XCTAssertEqual(t, t.sorted(), "\(kind): a higher level is thicker")
        }
        XCTAssertEqual(ReliefLevel.thickness(.two, on: .month), 4.5)
        XCTAssertEqual(ReliefLevel.thickness(.three, on: .day), 8)
    }

    func testTheThinForm() {
        XCTAssertFalse(ReliefThinForm.drawsEdge(pixelsPerLu: 0.99), "no edge line under one pixel per lu")
        XCTAssertTrue(ReliefThinForm.drawsEdge(pixelsPerLu: 1))
        XCTAssertTrue(ReliefThinForm.drawsEdge(pixelsPerLu: 3))
        XCTAssertFalse(ReliefThinForm.drawsEdge(pixelsPerLu: .nan))
        XCTAssertFalse(ReliefThinForm.drawsEdge(pixelsPerLu: .infinity))
        let face = CGRect(x: 10, y: 20, width: 100, height: 50)
        XCTAssertEqual(ReliefThinForm.sideBand(face: face, thickness: 4.5), CGRect(x: 10, y: 70, width: 100, height: 4.5),
                       "the side is only the band below the face")
        XCTAssertEqual(ReliefThinForm.sideBand(face: face, thickness: 0), .zero)
        XCTAssertEqual(ReliefThinForm.sideBand(face: face, thickness: .nan), .zero)
        XCTAssertEqual(ReliefThinForm.sideBand(face: .null, thickness: 3), .zero)
    }
}
