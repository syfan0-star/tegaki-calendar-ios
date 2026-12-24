import InkModel
import Layout
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §3.5, §3.7 「読んでいる節」, §3.13, §18.3; int3): in the host's frame the title of the section being
/// read stays under the head while its own heading is hidden, lies where the heading's words lay, moves nothing of the content and
/// takes no touch; a memo's table of contents goes to its heading; the head hides what scrolls under it, lies clear of the
/// iPhone's clock and home line, and the card is light in dark mode too.
@MainActor
final class CardHeadingsTests: XCTestCase {
    private let calendar = DayKey.deviceCalendar
    private let day = DayKey(year: 2027, month: 3, day: 3)

    private func heading(_ title: String, _ top: CGFloat, stays: Bool = true) -> CardHeading {
        CardHeading(id: title, title: title, top: top, stays: stays)
    }

    // MARK: Which heading (pure)

    func testTheHeadingBeingRead() {
        let headings = [heading("memo", 200), heading("next", 600), heading("margin", 1_000), heading("other", 300, stays: false)]
        let line: CGFloat = 20
        func shown(_ offset: CGFloat) -> String? { CardHeadings.shown(headings, offset: offset, line: line)?.heading.title }
        XCTAssertNil(shown(0), "the first heading still shows")
        XCTAssertNil(shown(200 - CardHeadings.above), "its words are just under the head: they are read there")
        XCTAssertEqual(shown(200 - CardHeadings.above + 0.5), "memo", "they went under the head")
        XCTAssertEqual(shown(350), "memo", "a heading that does not stay is not shown")
        XCTAssertEqual(shown(595), "memo")
        XCTAssertEqual(shown(597), "next")
        XCTAssertEqual(shown(9_000), "margin")
        XCTAssertNil(CardHeadings.shown([], offset: 500, line: line)?.heading.title)
        XCTAssertEqual(CardHeadings.shown(headings.reversed(), offset: 700, line: line)?.heading.title, "next", "in any order")
    }

    func testTheNextHeadingPushesTheTitleAway() throws {
        let headings = [heading("memo", 200), heading("next", 600)]
        let line: CGFloat = 20, reach = CardHeadings.height(line: line) + CardHeadings.edge
        func push(_ offset: CGFloat) throws -> CGFloat { try XCTUnwrap(CardHeadings.shown(headings, offset: offset, line: line)).push }
        XCTAssertEqual(try push(300), 0)
        XCTAssertEqual(try push(600 - reach), 0, "it touches it")
        XCTAssertEqual(try push(600 - reach + 10), -10, "it goes up with the content, point by point")
        XCTAssertLessThanOrEqual(try push(600 - CardHeadings.above), -CardHeadings.height(line: line), "gone when the next one takes its place")
        XCTAssertEqual(try push(600), 0, "the next one's own, at rest")
        XCTAssertEqual(CardHeadings.offset(of: headings[1]), 600 - CardHeadings.above, "the table of contents puts the words where the strip's lie")
    }

    // MARK: The card's place

    func testTheCardLiesClearOfTheClockAndTheHomeLine() {
        let phone = CGSize(width: 402, height: 874)
        let frame = FlipCardHostView.cardFrame(in: phone, safe: UIEdgeInsets(top: 62, left: 0, bottom: 34, right: 0))
        XCTAssertEqual(frame, CGRect(x: 10, y: 62, width: 382, height: 778))
        XCTAssertEqual(FlipCardHostView.cardFrame(in: phone, safe: .zero), CardSize.frame(in: phone), "no clock: the contract's own")
        XCTAssertEqual(FlipCardHostView.cardFrame(in: CGSize(width: 375, height: 667), safe: UIEdgeInsets(top: 20, left: 0, bottom: 0, right: 0)),
                       CGRect(x: 10, y: 20, width: 355, height: 635), "an iPhone with a home button: 12 pt below, the clock above")
        for size in [CGSize(width: 1032, height: 1376), CGSize(width: 1376, height: 1032), CGSize(width: 874, height: 402)] {
            XCTAssertEqual(FlipCardHostView.cardFrame(in: size, safe: UIEdgeInsets(top: 32, left: 0, bottom: 20, right: 0)), CardSize.frame(in: size),
                           "the large form lies in the middle of the screen as before")
        }
        XCTAssertEqual(FlipCardHostView.cardFrame(in: .zero, safe: .zero), .zero)
        // A day with little in it: 470 pt, in the middle of the same room.
        let little = FlipCardHostView.cardFrame(in: phone, safe: UIEdgeInsets(top: 62, left: 0, bottom: 34, right: 0), content: 200)
        XCTAssertEqual(little, CGRect(x: 10, y: 216, width: 382, height: 470))
        XCTAssertEqual(FlipCardHostView.cardFrame(in: phone, safe: UIEdgeInsets(top: 62, left: 0, bottom: 34, right: 0), content: 2_000), frame)
    }

    /// §3.5: a card is as tall as its content, 470 pt to its largest. What comes to a face makes it taller, never shorter under the reader; a
    /// hand on the card, or a margin written on, keeps it as it is (the paper does not move under the pen); the next face has its own height.
    func testTheCardIsAsTallAsItsContent() throws {
        XCTAssertEqual(FlipCardHostView.tall(nil, content: 300, isFresh: false, isHeld: false), 300)
        XCTAssertEqual(FlipCardHostView.tall(800, content: 300, isFresh: true, isHeld: true), 300, "a new face")
        XCTAssertEqual(FlipCardHostView.tall(800, content: 300, isFresh: false, isHeld: false), 800)
        XCTAssertEqual(FlipCardHostView.tall(500, content: 600, isFresh: false, isHeld: false), 600)
        XCTAssertEqual(FlipCardHostView.tall(500, content: 600, isFresh: false, isHeld: true), 500)

        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        try XCTSkipIf(scene == nil, "no window scene")
        for size in [CGSize(width: 402, height: 874), CGSize(width: 1032, height: 1376)] {
            let window = Screen(windowScene: scene!)
            window.clock = .zero
            window.frame = CGRect(origin: .zero, size: size)
            window.isHidden = false
            let controller = FlipCardController()
            controller.reduceMotion = { false }
            var told: ((CGFloat) -> Void)?, height: CGFloat = 200, written = false
            controller.marginWritten = { written }
            controller.content = { _, actions in
                told = actions.contentHeight
                return AnyView(Color.clear.frame(height: height))
            }
            let view = FlipCardHostView(frame: window.bounds)
            view.controller = controller
            controller.host = view
            window.addSubview(view)
            defer { controller.closeNow(); window.isHidden = true }
            let most = CardSize.frame(in: size).height, head = FlipCardHostView.headerHeight
            func card() throws -> CGRect { try XCTUnwrap(view.subviews.first { !($0 is SlabPicture) && $0.layer.cornerRadius == FlipCardHostView.corner }).frame }
            func rest() { RunLoop.main.run(until: Date().addingTimeInterval(0.6)) }
            func check(_ expected: CGFloat, _ what: String) throws {
                rest()
                let card = try card()
                XCTAssertEqual(card.height, expected, accuracy: 1, "\(size): \(what)")
                XCTAssertEqual(card.midY, size.height / 2, accuracy: 1, "\(size): \(what), in the middle")
            }
            let steps = [ReliefCardSubject.event("a"), .event("b"), .event("c")]
            XCTAssertTrue(controller.open(ReliefCardOpening(subject: .event("a"), source: .box, from: CGRect(x: 60, y: 300, width: 100, height: 60), steps: steps)))
            // Its content tells a height while the slab still turns.
            told?(450)
            rest()
            try check(450 + head, "told as it turned")
            told?(460)
            try check(460 + head, "what came")
            told?(300)
            try check(460 + head, "never shorter under the reader")
            written = true
            told?(560)
            try check(460 + head, "written on")
            written = false
            height = 2_000
            controller.step(.next)
            told?(2_000)
            try check(most, "a long one")
            height = 100
            controller.step(.next)
            told?(100)
            try check(470, "a short one")
        }
    }

    // MARK: In the frame

    private struct Rig {
        let window: UIWindow
        let controller: FlipCardController
        let view: FlipCardHostView
        let scroll: CardScrollView
    }

    private func at(_ hour: Int) -> Date {
        day.startOfDay(in: calendar).addingTimeInterval(TimeInterval(hour * 3600))
    }

    private static let memo = "Before the first heading.\n" + ["Bring", "Plan", "Decide", "After"].map { title in
        "\u{25A0}\(title)\n" + (1...9).map { "\(title) line \($0)" }.joined(separator: "\n")
    }.joined(separator: "\n")

    private func eventCard() -> some View {
        let facts = EventCardFacts(layoutId: "e@1", externalId: "X1", calendarItemIdentifier: "e", occurrenceDate: at(9), timeZone: nil,
                                   title: "Meeting", allDay: false, start: at(9), end: at(10), location: nil, coordinate: nil,
                                   notes: Self.memo, url: URL(string: "https://example.com"), alarms: [], calendarId: "c",
                                   calendarTitle: "Work", colorHex: "#2563eb", repeats: false, repeatShown: .none, hasAttendees: false,
                                   writable: true, isSaved: true)
        return EventCardView(model: EventCardModel.make(facts, now: at(7), calendar: calendar), nearby: [], items: [], imageSource: nil,
                             backTitle: nil, sampleMap: true, actions: EventCardActions(), chrome: .hosted,
                             progress: CardReadProgress()) { Color.clear.frame(height: 700) }
    }

    /// The card in the frame, its height told as `ReliefCardContent` does.
    private func rig(_ card: some View, dark: Bool = false) throws -> Rig {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        try XCTSkipIf(scene == nil, "no window scene")
        let window = UIWindow(windowScene: scene!)
        window.frame = CGRect(x: 0, y: 0, width: 402, height: 874)
        window.overrideUserInterfaceStyle = dark ? .dark : .light
        window.isHidden = false
        let controller = FlipCardController()
        controller.reduceMotion = { true }
        controller.content = { _, actions in
            AnyView(VStack(spacing: 0) {
                card.fixedSize(horizontal: false, vertical: true)
                    .background(GeometryReader { proxy in Color.clear.onAppear { actions.contentHeight(proxy.size.height) } })
                Spacer(minLength: 0)
            }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top))
        }
        let view = FlipCardHostView(frame: window.bounds)
        view.controller = controller
        controller.host = view
        window.addSubview(view)
        controller.open(ReliefCardOpening(subject: .event("e@1"), source: .box, from: nil))
        RunLoop.main.run(until: Date().addingTimeInterval(0.8))
        return Rig(window: window, controller: controller, view: view,
                   scroll: try XCTUnwrap(Self.all(view).compactMap { $0 as? CardScrollView }.first))
    }

    private static func all(_ view: UIView) -> [UIView] {
        [view] + view.subviews.flatMap(all)
    }

    private func strip(_ rig: Rig) throws -> CardHeadingStrip {
        try XCTUnwrap(Self.all(rig.view).compactMap { $0 as? CardHeadingStrip }.first)
    }

    /// The headings the card told, by scrolling through it: each title once, in the order they are read.
    private func read(_ rig: Rig) -> [String] {
        var titles: [String] = []
        for y in stride(from: -FlipCardHostView.headerHeight, through: rig.scroll.contentSize.height, by: 4) {
            rig.scroll.contentOffset.y = y
            if let title = rig.view.shownHeading?.title, titles.last != title { titles.append(title) }
        }
        return titles
    }

    func testTheEventCardsSectionsStayWhileTheyAreRead() throws {
        let rig = try rig(eventCard())
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        XCTAssertNil(rig.view.shownHeading, "at the top nothing stays: every heading shows itself")
        let size = rig.scroll.contentSize
        XCTAssertEqual(read(rig), [L.text("event.notes"), "Bring", "Plan", "Decide", "After", L.text("card.section.details"), L.text("card.margin")])
        XCTAssertEqual(rig.scroll.contentSize, size, "the content is not moved nor made longer")
        XCTAssertEqual(rig.scroll.contentInset.top, FlipCardHostView.headerHeight)
        rig.scroll.contentOffset.y = -FlipCardHostView.headerHeight
        XCTAssertNil(rig.view.shownHeading, "back at the top it goes")
        let strip = try strip(rig)
        XCTAssertFalse(strip.isUserInteractionEnabled)
        XCTAssertTrue(strip.accessibilityElementsHidden, "VoiceOver reads the heading itself, once")
    }

    /// The title takes its place without a jump: just before and just after its heading goes under the head the screen shows the
    /// same (a card's own title and a memo's heading; the memo's lines have their words low in a tall line).
    func testTheTitleLiesOverItsHeadingsWords() throws {
        let rig = try rig(eventCard())
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        for title in [L.text("event.notes"), "Plan"] {
            var found: CardHeading?
            for y in stride(from: -FlipCardHostView.headerHeight, through: rig.scroll.contentSize.height, by: 4) where found == nil {
                rig.scroll.contentOffset.y = y
                if rig.view.shownHeading?.title == title { found = rig.view.shownHeading }
            }
            let y = CardHeadings.offset(of: try XCTUnwrap(found)) - FlipCardHostView.headerHeight + 0.01
            func shot(_ y: CGFloat, strip shown: Bool) throws -> [UInt8] {
                rig.scroll.contentOffset.y = y
                try strip(rig).isHidden = !shown
                RunLoop.main.run(until: Date().addingTimeInterval(0.1))
                let card = try XCTUnwrap(rig.scroll.superview)
                let area = CGRect(x: 14, y: FlipCardHostView.headerHeight + 1, width: 150, height: 34)
                return Self.gray(card, area)
            }
            let own = try shot(y, strip: false), over = try shot(y, strip: true)
            let dark = own.filter { $0 < 128 }.count
            XCTAssertGreaterThan(dark, 200, "the heading's words are there (\(title))")
            let shift = Self.shift(own, over, width: 450)
            XCTAssertLessThanOrEqual(abs(shift.dx), 1, "the title lies over them (\(title)), px at 3x: \(shift)")
            XCTAssertLessThanOrEqual(abs(shift.dy), 1, "the title lies over them (\(title)), px at 3x: \(shift)")
        }
    }

    /// How far (px) the second picture's words lie from the first one's: the shift that leaves the least difference.
    private static func shift(_ a: [UInt8], _ b: [UInt8], width: Int) -> (dx: Int, dy: Int) {
        let height = a.count / width, reach = 12
        var best = (dx: 0, dy: 0), least = Int.max
        for dy in -reach...reach {
            for dx in -reach...reach {
                var sum = 0
                for y in reach..<height - reach {
                    for x in reach..<width - reach { sum += abs(Int(a[y * width + x]) - Int(b[(y + dy) * width + x + dx])) }
                }
                if sum < least { (best, least) = ((dx, dy), sum) }
            }
        }
        return best
    }

    private static func gray(_ view: UIView, _ area: CGRect) -> [UInt8] {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        format.opaque = true
        let image = UIGraphicsImageRenderer(size: area.size, format: format).image { _ in
            view.drawHierarchy(in: view.bounds.offsetBy(dx: -area.minX, dy: -area.minY), afterScreenUpdates: true)
        }
        guard let cg = image.cgImage else { return [] }
        var bytes = [UInt8](repeating: 0, count: cg.width * cg.height)
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: cg.width, height: cg.height, bitsPerComponent: 8, bytesPerRow: cg.width,
                                    space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)
            context?.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
        }
        return bytes
    }

    func testATableOfContentsGoesToItsHeading() throws {
        var link: CardFaceLink?
        let rig = try rig(eventCard().background(LinkReader { link = $0 }))
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        _ = read(rig)
        rig.scroll.contentOffset.y = -FlipCardHostView.headerHeight
        var told: [CardHeading] = []
        let given = try XCTUnwrap(link)
        for y in stride(from: 0, through: rig.scroll.contentSize.height, by: 4) {
            rig.scroll.contentOffset.y = y
            if let heading = rig.view.shownHeading, !told.contains(heading) { told.append(heading) }
        }
        let plan = try XCTUnwrap(told.first { $0.title == "Plan" })
        XCTAssertTrue(plan.id.hasPrefix("memo-"))
        given.show(plan.id)
        XCTAssertEqual(rig.scroll.contentOffset.y + FlipCardHostView.headerHeight, plan.top - CardHeadings.above, accuracy: 0.5,
                       "its words lie just under the head")
        let there = rig.scroll.contentOffset
        given.show("no such heading")
        XCTAssertEqual(rig.scroll.contentOffset, there)
    }

    private struct LinkReader: View {
        let read: (CardFaceLink?) -> Void
        @Environment(\.cardFace) private var face
        var body: some View { Color.clear.onAppear { read(face) } }
    }

    /// A touch on the title does not go to what it hides; under it and at the top everything is touched as before.
    func testTheTitleKeepsATouchFromWhatItHides() throws {
        let rig = try rig(eventCard())
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        let card = try XCTUnwrap(rig.scroll.superview)
        let on = card.convert(CGPoint(x: 100, y: FlipCardHostView.headerHeight + 12), to: rig.view)
        let below = card.convert(CGPoint(x: 100, y: FlipCardHostView.headerHeight + 60), to: rig.view)
        XCTAssertFalse(rig.view.hitTest(on, with: nil) === rig.scroll, "no title yet: the content's")
        rig.scroll.contentOffset.y = 500
        XCTAssertNotNil(rig.view.shownHeading)
        XCTAssertTrue(rig.view.hitTest(on, with: nil) === rig.scroll, "the scroll's: it can still be dragged there")
        XCTAssertFalse(rig.view.hitTest(below, with: nil) === rig.scroll)
    }

    func testTheDayCardKeepsNoTitle() throws {
        let start = at(9)
        let event = LayoutEvent(id: "e@1", title: "Meeting", allDay: false, start: start, end: at(10), colorHex: "#2563eb", calendarId: "c")
        let model = DayCardModel.make(day: day, events: [event], contents: DayContents(), now: at(7), calendar: calendar)
        let rig = try rig(DayCardView(model: model, ink: CardInk(), items: [], imageSource: nil, sampleMap: true, actions: DayCardActions(),
                                      chrome: .hosted) { Color.clear.frame(height: 1_500) })
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        XCTAssertGreaterThan(rig.scroll.contentSize.height, 1_500)
        XCTAssertEqual(read(rig), [], "only the event card has 「読んでいる節」 (§3.7)")
    }

    /// A face put away tells nothing any more.
    func testAnOldFacesHeadingsAreForgotten() throws {
        let rig = try rig(eventCard())
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        rig.scroll.contentOffset.y = 500
        XCTAssertNotNil(rig.view.shownHeading)
        rig.view.show(headings: [heading("old", 10)], of: UIViewController())
        XCTAssertNotEqual(rig.view.shownHeading?.title, "old")
        rig.controller.content = { _, _ in AnyView(Color.clear.frame(height: 2_000)) }
        rig.controller.reloadTop()
        RunLoop.main.run(until: Date().addingTimeInterval(0.2))
        rig.scroll.contentOffset.y = 500
        XCTAssertNil(rig.view.shownHeading)
    }

    // MARK: The turn

    private final class Menu: UIEditMenuInteraction {
        var closed = 0
        override func dismissMenu() {
            closed += 1
            super.dismissMenu()
        }
    }

    /// A window whose margins change without telling its views, as they stay untold while they are hidden.
    private final class Screen: UIWindow {
        var clock: UIEdgeInsets?
        override var safeAreaInsets: UIEdgeInsets { clock ?? super.safeAreaInsets }
    }

    /// Filmed on the simulators: the card flew to a place under the clock and jumped down at the end (a hidden view has no safe
    /// area), half of it turned behind the curtain (siblings cut where they cross in depth), and on an iPad PencilKit's own menu
    /// lay over it.
    func testTheCardTurnsWholeIntoItsPlace() throws {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        try XCTSkipIf(scene == nil, "no window scene")
        let window = Screen(windowScene: scene!)
        window.frame = CGRect(x: 0, y: 0, width: 402, height: 874)
        window.isHidden = false
        let controller = FlipCardController()
        controller.reduceMotion = { false }
        controller.content = { _, _ in AnyView(Color.clear.frame(height: 400)) }
        // As on the screen: SwiftUI's layer over the paper, past the safe area.
        let screen = UIHostingController(rootView: ZStack { Color.white; ReliefCardLayer(controller: controller).ignoresSafeArea() })
        window.rootViewController = screen
        let paper = UIView(frame: window.bounds)
        window.addSubview(paper)
        defer { controller.closeNow(); window.isHidden = true }
        let papers = Menu(delegate: nil), cards = Menu(delegate: nil)
        paper.addInteraction(papers)
        RunLoop.main.run(until: Date().addingTimeInterval(0.3))
        let view = try XCTUnwrap(controller.host)
        view.addInteraction(cards)
        XCTAssertTrue(view.isHidden)
        XCTAssertEqual(view.convert(view.bounds, to: nil), window.bounds)
        window.clock = UIEdgeInsets(top: 90, left: 0, bottom: 50, right: 0)
        XCTAssertNotEqual(view.safeAreaInsets, window.safeAreaInsets, "the hidden host was not told")

        controller.open(ReliefCardOpening(subject: .event("e@1"), source: .box, from: CGRect(x: 60, y: 300, width: 100, height: 60)))
        let place = try XCTUnwrap(view.subviews.firstIndex(where: \.accessibilityViewIsModal))
        let card = view.subviews[place]
        // Its frame without the turn it stands in (on its edge at the slab).
        let end = FlipCardHostView.cardFrame(in: window.bounds.size, safe: window.safeAreaInsets, content: 400 + FlipCardHostView.headerHeight)
        XCTAssertEqual(card.bounds.size, end.size)
        XCTAssertEqual(card.center, CGPoint(x: end.midX, y: end.midY), "it is laid out where it ends")
        XCTAssertGreaterThanOrEqual(end.minY, window.safeAreaInsets.top)
        // A card as wide as any screen reaches half its width before and behind itself.
        let below = view.subviews[..<place].map(\.layer.zPosition), reach: CGFloat = 2_000
        XCTAssertEqual(below.count, 2, "the hollow, the curtain over it")
        XCTAssertEqual(below, below.sorted())
        XCTAssertEqual(Set(below).count, 2)
        XCTAssertTrue(below.allSatisfy { $0 < -reach })
        XCTAssertGreaterThan(card.layer.zPosition, try XCTUnwrap(below.last) + reach / 4, "on its edge behind the slab, over the curtain")
        XCTAssertTrue(view.subviews.contains { $0.layer.zPosition > reach }, "the light")
        XCTAssertEqual(papers.closed, 1)

        RunLoop.main.run(until: Date().addingTimeInterval(1.5))
        XCTAssertTrue(controller.isShown)
        XCTAssertEqual(card.layer.zPosition, 0)
        XCTAssertEqual(card.frame, end)
        XCTAssertGreaterThan(papers.closed, 1, "a menu that comes a moment after the card closes too")
        XCTAssertEqual(cards.closed, 0, "the card's own menus stay")
    }

    // MARK: The head and the paper

    func testTheHeadIsTheOnlyMarginAndHidesWhatScrolls() throws {
        let rig = try rig(eventCard())
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        XCTAssertEqual(rig.scroll.contentInsetAdjustmentBehavior, .never, "the clock's height is not added again")
        XCTAssertEqual(rig.scroll.adjustedContentInset.top, FlipCardHostView.headerHeight)
        rig.view.show(headings: [], of: nil)
        // The first line of the card lies just under the head (its own 16 pt), and a scrolled one is not seen through the head.
        let card = try XCTUnwrap(rig.scroll.superview)
        rig.scroll.contentOffset.y = 700
        RunLoop.main.run(until: Date().addingTimeInterval(0.1))
        let head = Self.gray(card, CGRect(x: 20, y: 16, width: 90, height: 34))
        XCTAssertGreaterThan(head.count, 0)
        XCTAssertTrue(head.allSatisfy { $0 > 235 }, "only paper left of the buttons")
    }

    func testTheCardIsLightInDarkMode() throws {
        var scheme: ColorScheme?
        let rig = try rig(SchemeReader { scheme = $0 }, dark: true)
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        XCTAssertEqual(rig.view.traitCollection.userInterfaceStyle, .dark, "the screen is dark")
        XCTAssertEqual(rig.scroll.traitCollection.userInterfaceStyle, .light)
        XCTAssertEqual(scheme, .light, "dark words on the light paper (§3.13)")
    }

    private struct SchemeReader: View {
        let read: (ColorScheme) -> Void
        @Environment(\.colorScheme) private var scheme
        var body: some View { Color.clear.frame(height: 500).onAppear { read(scheme) } }
    }

    /// A glass effect given as a button's background is drawn as a square with an edge: the system's glass button instead.
    func testTheHeadsButtonsAreTheSystemsGlass() throws {
        try XCTSkipUnless({ if #available(iOS 26.0, *) { return true } else { return false } }(), "iOS 26 and later")
        let configuration = FlipCardHostView.floatingButton()
        if #available(iOS 26.0, *) {
            XCTAssertFalse(configuration.background.visualEffect is UIGlassEffect)
        }
        if !UIAccessibility.isReduceTransparencyEnabled { XCTAssertNotEqual(configuration, .plain()) }
    }
}
