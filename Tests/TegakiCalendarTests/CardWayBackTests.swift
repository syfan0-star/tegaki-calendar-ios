import DayKit
import Layout
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §3.4, 0r-103): after ‹ › or a swipe a closing card goes back to the slab of what it shows now, when that slab's
/// middle is on the paper; else to the one it came out of, where that is now; else it fades. The empty place is always at that slab.
@MainActor
final class CardWayBackTests: XCTestCase {
    private let first = CGRect(x: 100, y: 200, width: 120, height: 60)
    private let second = CGRect(x: 400, y: 260, width: 120, height: 90)
    private let a = ReliefCardSubject.event("a"), b = ReliefCardSubject.event("b"), c = ReliefCardSubject.event("c")

    @MainActor
    private struct Rig {
        var window: UIWindow
        var controller: FlipCardController
        var view: FlipCardHostView
        /// The slab's empty place on the paper.
        var hollow: UIView { view.subviews[0] }
        /// The pictures of slabs and of the card on its way back.
        var slabs: [SlabPicture] { view.subviews.compactMap { $0 as? SlabPicture } }
    }

    /// A host on a window whose slabs lie at `places` (a box: the tests move them); with a real paper under it, `paper`.
    private final class Places { var at: [ReliefCardSubject: [ReliefSlabPlace]] = [:] }

    private func rig(_ places: Places, reduced: Bool = false, paper: Bool = false) throws -> Rig {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        try XCTSkipIf(scene == nil, "no window scene")
        let window = UIWindow(windowScene: scene!)
        window.frame = CGRect(x: 0, y: 0, width: 834, height: 1112)
        if paper { window.addSubview(Self.paper(in: window.bounds)) }
        window.isHidden = false
        let controller = FlipCardController()
        controller.reduceMotion = { reduced }
        controller.level = { $0 == .event("b") ? .three : .one }
        controller.content = { _, _ in AnyView(Color.clear.frame(height: 400)) }
        controller.places = { places.at[$0.stepKey] ?? [] }
        let view = FlipCardHostView(frame: window.bounds)
        view.controller = controller
        controller.host = view
        window.addSubview(view)
        RunLoop.main.run(until: Date().addingTimeInterval(0.1))
        return Rig(window: window, controller: controller, view: view)
    }

    /// The canvas of a week on `frame`, at the zoom 1 (a paper point is a window point, from the frame's corner).
    private static func paper(in frame: CGRect) -> InkCanvasContainerView {
        let day = DayKey(year: 2026, month: 10, day: 7)
        let layout = WeekLayoutEngine.layout(WeekLayoutInput(focus: day, events: [], inkBottoms: [:], now: day.startOfDay()))
        let container = InkCanvasContainerView(paperView: PaperView(content: .week(WeekPaperContent(layout: layout))))
        container.frame = frame
        container.canvasView.contentSize = layout.size
        container.layoutIfNeeded()
        return container
    }

    private func open(_ rig: Rig, steps: [ReliefCardSubject]? = nil) {
        rig.controller.open(ReliefCardOpening(subject: a, source: .box, from: first, steps: steps ?? [a, b, c]))
        wait(rig) { rig.controller.state.phase == .open }
        XCTAssertEqual(rig.controller.state.phase, .open)
    }

    private func wait(_ rig: Rig, until there: () -> Bool) {
        for _ in 0..<300 where !there() { RunLoop.main.run(until: Date().addingTimeInterval(0.01)) }
    }

    // MARK: The choice

    func testWhereAClosingCardGoes() {
        let from = ReliefSlabPlace(rect: first, corner: 9), other = ReliefSlabPlace(rect: second, corner: 9)
        let hidden = ReliefSlabPlace(rect: second, corner: 9, isMiddleShown: false), moved = ReliefSlabPlace(rect: first.offsetBy(dx: 0, dy: 80), corner: 9)
        func state(_ steps: Int, opening: CGRect? = nil) -> FlipCardState {
            var state = FlipCardState()
            state.open(ReliefCardOpening(subject: a, source: .box, from: opening ?? first, steps: [a, b, c]))
            state.opened()
            for _ in 0..<steps { state.step(.next) }
            return state
        }
        func way(_ state: FlipCardState, _ opening: ReliefSlabPlace?, _ places: [ReliefCardSubject: [ReliefSlabPlace]]) -> ReliefWayBack {
            ReliefWayBack.make(state, opening: opening, origin: opening, near: CGPoint(x: first.midX, y: first.midY)) { places[$0.stepKey] ?? [] }
        }
        // Not stepped: the opening's own slab, where it is.
        XCTAssertEqual(way(state(0), from, [a: [from], b: [other]]), ReliefWayBack(subject: a, place: from))
        // Stepped: the slab of what the card shows.
        XCTAssertEqual(way(state(1), from, [a: [from], b: [other]]), ReliefWayBack(subject: b, place: other, isOpenings: false))
        // That one's middle is off the paper, or it is nowhere: the first one.
        XCTAssertEqual(way(state(1), from, [a: [from], b: [hidden]]), ReliefWayBack(subject: a, place: from))
        XCTAssertEqual(way(state(2), from, [a: [from], b: [other]]), ReliefWayBack(subject: a, place: from))
        // The first one lies somewhere else by now (turned, or its time moved); it is gone; both are gone.
        XCTAssertEqual(way(state(0), from, [a: [moved]]), ReliefWayBack(subject: a, place: moved, isOpenings: false))
        XCTAssertNil(way(state(0), from, [:]).place)
        XCTAssertNil(way(state(1), from, [b: [hidden]]).place)
        // Of two boxes of one event the nearest.
        XCTAssertEqual(way(state(1), from, [a: [from], b: [ReliefSlabPlace(rect: second.offsetBy(dx: 0, dy: 400)), other]]).place, other)
        // Out of no slab: it fades, unless ‹ › went on to one.
        XCTAssertNil(way(state(0), nil, [a: [from], b: [other]]).place)
        XCTAssertEqual(way(state(1), nil, [a: [from], b: [other]]).place, other)
        // An event's card over a day's goes back with the day.
        var day = FlipCardState()
        let key = DayKey(year: 2026, month: 10, day: 8)
        day.open(ReliefCardOpening(subject: .day(key, pressed: "a"), source: .slab, from: first, steps: [.day(key, pressed: nil)]))
        day.opened()
        day.push(event: "b")
        XCTAssertEqual(way(day, from, [.day(key, pressed: nil): [from], b: [other]]), ReliefWayBack(subject: .day(key, pressed: "a"), place: from))
    }

    /// The first card's event gets another id with its time (`rename`): it is still the first card's.
    func testTheFirstCardKeepsItsSlabUnderItsNewId() {
        var state = FlipCardState()
        state.open(ReliefCardOpening(subject: a, source: .box, from: first, steps: [a, b]))
        state.opened()
        XCTAssertTrue(state.rename(event: "a", to: "a2"))
        XCTAssertEqual(state.first, .event("a2"))
        state.step(.next)
        XCTAssertEqual(state.first, .event("a2"), "‹ › do not change it")
    }

    // MARK: The card

    func testAfterAStepTheEmptyPlaceAndTheWayBackAreTheShownOnes() throws {
        let places = Places()
        places.at = [a: [ReliefSlabPlace(rect: first, corner: 9)], b: [ReliefSlabPlace(rect: second, corner: 9)]]
        let rig = try rig(places, paper: true)
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        open(rig)
        XCTAssertEqual(rig.hollow.frame, first)
        rig.controller.step(.next)
        XCTAssertEqual(rig.hollow.frame, second, "the empty place is the shown one's")
        XCTAssertEqual(rig.hollow.alpha, 1)
        XCTAssertEqual(rig.hollow.layer.cornerRadius, 9)
        RunLoop.main.run(until: Date().addingTimeInterval(0.5))
        XCTAssertEqual(rig.view.subviews.filter { $0.layer.zPosition == rig.hollow.layer.zPosition }.count, 1, "and the only one")
        rig.controller.close()
        let card = try XCTUnwrap(rig.slabs.last)
        XCTAssertEqual(card.center, CGPoint(x: second.midX, y: second.midY), "the card goes there")
        wait(rig) { rig.slabs.contains { $0 !== card } }
        let slab = try XCTUnwrap(rig.slabs.first { $0 !== card }, "its other side is a picture of that slab, taken from the paper")
        XCTAssertEqual(slab.center, CGPoint(x: second.midX, y: second.midY))
        XCTAssertEqual(slab.bounds.size, second.size)
        XCTAssertEqual(slab.depth, 7, "as thick as that slab")
        wait(rig) { rig.view.isHidden }
        XCTAssertFalse(rig.controller.state.isShown)
    }

    /// Back at the first card by ‹: its own slab again, with the picture the opening turned.
    func testBackAtTheFirstCardItsOwnSlabComesRound() throws {
        let places = Places()
        places.at = [a: [ReliefSlabPlace(rect: first)], b: [ReliefSlabPlace(rect: second)]]
        let rig = try rig(places)
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        rig.controller.open(ReliefCardOpening(subject: a, source: .box, from: first, steps: [a, b]))
        let slab = try XCTUnwrap(rig.slabs.last)
        wait(rig) { rig.controller.state.phase == .open }
        rig.controller.step(.next)
        rig.controller.step(.previous)
        XCTAssertEqual(rig.hollow.frame, first)
        rig.controller.close()
        wait(rig) { rig.slabs == [slab] }
        XCTAssertEqual(rig.slabs, [slab])
        XCTAssertEqual(slab.center, CGPoint(x: first.midX, y: first.midY))
    }

    /// The shown one's slab is off the paper: the first one, as before; every way of closing asks the same.
    func testWithoutItsSlabOnThePaperTheCardGoesToTheFirst() throws {
        for input in [CardChrome.Input.closeButton, .escape, .headerPulled(translation: CGVector(dx: 0, dy: 90), velocity: .zero)] {
            for isShown in [true, false] {
                let places = Places()
                places.at = [a: [ReliefSlabPlace(rect: first)], b: [ReliefSlabPlace(rect: second, isMiddleShown: isShown)]]
                let rig = try rig(places)
                defer { rig.controller.closeNow(); rig.window.isHidden = true }
                open(rig)
                rig.controller.input(.arrowRight)
                XCTAssertEqual(rig.controller.state.top, b)
                let there = isShown ? second : first
                XCTAssertEqual(rig.hollow.frame, there)
                rig.controller.input(input)
                XCTAssertEqual(rig.controller.state.phase, .closing)
                XCTAssertEqual(try XCTUnwrap(rig.slabs.last).center, CGPoint(x: there.midX, y: there.midY), "\(input), \(isShown)")
            }
        }
    }

    /// The event of the card is deleted: its slab is gone, so the card fades where it is, and nothing turns towards an empty paper.
    func testADeletedEventsCardFades() throws {
        let places = Places()
        places.at = [a: [ReliefSlabPlace(rect: first)]]
        let rig = try rig(places)
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        open(rig, steps: [a])
        places.at = [:]
        rig.controller.keep { $0 != a }
        XCTAssertEqual(rig.controller.state.phase, .closing)
        XCTAssertTrue(rig.slabs.isEmpty)
        wait(rig) { rig.view.isHidden }
        XCTAssertFalse(rig.controller.state.isShown)
    }

    func testReducedMotionFadesAtTheRightSlab() throws {
        let places = Places()
        places.at = [a: [ReliefSlabPlace(rect: first)], b: [ReliefSlabPlace(rect: second)]]
        let rig = try rig(places, reduced: true)
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        open(rig)
        rig.controller.step(.next)
        XCTAssertEqual(rig.hollow.frame, second)
        places.at[b] = [ReliefSlabPlace(rect: second.offsetBy(dx: 0, dy: 30))]
        rig.controller.close()
        XCTAssertEqual(rig.hollow.frame, second.offsetBy(dx: 0, dy: 30), "asked again at the closing")
        XCTAssertTrue(rig.slabs.isEmpty, "nothing turns")
        wait(rig) { rig.view.isHidden }
        XCTAssertFalse(rig.controller.state.isShown)
    }

    /// Turned while the card is open: the empty place is off the paper until the paper rests, then where the slab is now, and the card goes there.
    func testAfterATurnOfTheScreenTheSlabIsWhereItIsNow() throws {
        let places = Places()
        places.at = [a: [ReliefSlabPlace(rect: first)]]
        let rig = try rig(places)
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        open(rig, steps: [a])
        rig.view.frame = CGRect(x: 0, y: 0, width: 1112, height: 834)
        rig.view.layoutIfNeeded()
        XCTAssertEqual(rig.hollow.alpha, 0, "not at the old place")
        let now = CGRect(x: 300, y: 90, width: 170, height: 60)
        places.at = [a: [ReliefSlabPlace(rect: now)]]
        wait(rig) { rig.hollow.alpha == 1 }
        XCTAssertEqual(rig.hollow.frame, now)
        rig.controller.close()
        XCTAssertEqual(try XCTUnwrap(rig.slabs.last).center, CGPoint(x: now.midX, y: now.midY))
        wait(rig) { rig.view.isHidden }
        XCTAssertFalse(rig.controller.state.isShown)
    }

    // MARK: The paper

    /// The slabs that show, cut to the paper; one whose middle lies under the heading says so; one off the paper is none. The picture is the
    /// paper's own, also under a card, and there is none beside the paper.
    func testTheSlabsPlacesOnThePaper() throws {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        try XCTSkipIf(scene == nil, "no window scene")
        let window = UIWindow(windowScene: scene!)
        window.frame = CGRect(x: 0, y: 0, width: 834, height: 1112)
        defer { window.isHidden = true }
        window.isHidden = false
        XCTAssertEqual(ReliefPaperPlace.places(of: [first], corner: 9, in: window), [], "no paper yet")
        XCTAssertNil(ReliefPaperPlace.picture(of: first, in: window))
        let paper = Self.paper(in: CGRect(x: 0, y: 200, width: 834, height: 900))
        window.addSubview(paper)
        RunLoop.main.run(until: Date().addingTimeInterval(0.05))
        paper.canvasView.contentOffset = CGPoint(x: 0, y: 500)
        let whole = CGRect(x: 100, y: 520, width: 100, height: 50), half = CGRect(x: 100, y: 440, width: 100, height: 100), off = CGRect(x: 100, y: 300, width: 100, height: 50)
        XCTAssertEqual(ReliefPaperPlace.places(of: [whole, half, off], corner: 9, in: window),
                       [ReliefSlabPlace(rect: CGRect(x: 100, y: 220, width: 100, height: 50), corner: 9),
                        ReliefSlabPlace(rect: CGRect(x: 100, y: 200, width: 100, height: 40), corner: 9, isMiddleShown: false)])
        XCTAssertEqual(ReliefPaperPlace.picture(of: CGRect(x: 100, y: 220, width: 100, height: 50), in: window)?.bounds.size, CGSize(width: 100, height: 50))
        XCTAssertNil(ReliefPaperPlace.picture(of: CGRect(x: 100, y: 20, width: 100, height: 50), in: window), "a date of the heading")
    }

    /// The screen tells the card where the slabs are: the paper's, and in the week and the day the heading's date of the day.
    func testTheScreenSaysWhereTheSlabsAre() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let raw = try String(contentsOf: root.appendingPathComponent("Sources/TegakiCalendar/Views/CalendarRootScreen.swift"), encoding: .utf8)
        let code = raw.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        for line in ["card.places = { [weak window] subject in window.map { reliefSlabPlaces(of: subject, in: $0) } ?? [] }",
                     "if case .day(let day, _) = subject, kind == .week || kind == .day { return headerSwipe.dateFrames.filter { $0.day == day }",
                     "return ReliefPaperPlace.places(of: ReliefTap.slabRects(of: subject, layout: page), corner: flipCard.corner(), in: window)",
                     "let place = reliefHeaderPlace(frame, of: day) card.open(ReliefCardOpening(subject: .day(day, pressed: nil), source: .header, from: place.rect, corner: place.corner))"] {
            XCTAssertEqual(code.components(separatedBy: line).count - 1, 1, line)
        }
    }
}
