import UIKit
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.1 rows 12 and 13, §3.2's R0 and R5, §5.4 ItemHandlesTests): the four corners of the selected
// item. Each corner's target is 44 × 44 pt round a 12 pt dot; only a finger, a trackpad or a mouse drag it (the grip's pan,
// never the Apple Pencil); the Apple Pencil on a corner ends the selection; everywhere else the touch goes to the paper;
// a new cancel trigger ends a running drag. The UIKit views are driven without SwiftUI, as PaletteGripTests does.

@MainActor
final class ItemHandlesTests: XCTestCase {
    private let item = CGRect(x: 100, y: 200, width: 160, height: 120)

    func testTheTargetIs44PointsRoundA12PointDot() {
        XCTAssertEqual(ItemHandles.targetSide, 44)
        XCTAssertEqual(ItemHandles.dotSide, 12)
        XCTAssertEqual(ItemHandles.targetFrame(.tl, of: item), CGRect(x: 78, y: 178, width: 44, height: 44))
        XCTAssertEqual(ItemHandles.targetFrame(.br, of: item), CGRect(x: 238, y: 298, width: 44, height: 44))
        XCTAssertEqual(ItemHandles.dotFrame(.tr, of: item), CGRect(x: 254, y: 194, width: 12, height: 12))
        XCTAssertEqual(ItemHandleCorner.tl.opposite, .br)
        XCTAssertEqual(ItemHandleCorner.tr.opposite, .bl)
        XCTAssertEqual(ItemHandleCorner.allCases.map(\.identifier),
                       ["item.handle.tl", "item.handle.tr", "item.handle.bl", "item.handle.br"])
    }

    func testTheCornerUnderATouch() {
        XCTAssertEqual(ItemHandles.corner(at: CGPoint(x: 121, y: 221), of: item), .tl, "21 pt in: still the target")
        XCTAssertEqual(ItemHandles.corner(at: CGPoint(x: 80, y: 318), of: item), .bl)
        XCTAssertNil(ItemHandles.corner(at: CGPoint(x: 180, y: 260), of: item), "the middle goes to the paper")
        XCTAssertNil(ItemHandles.corner(at: CGPoint(x: 123, y: 200), of: item), "23 pt along the edge: outside the target")
        // A small item: the targets overlap and the nearest corner takes the touch.
        let small = CGRect(x: 0, y: 0, width: 20, height: 20)
        XCTAssertEqual(ItemHandles.corner(at: CGPoint(x: 18, y: 19), of: small), .br)
        XCTAssertEqual(ItemHandles.corner(at: CGPoint(x: 2, y: 3), of: small), .tl)
    }

    func testFingerAndPointerOnly() throws {
        XCTAssertEqual(ItemHandles.allowedTouchTypes, [.direct, .indirectPointer])
        XCTAssertTrue(ItemHandles.drags(.direct))
        XCTAssertTrue(ItemHandles.drags(.indirectPointer))
        XCTAssertFalse(ItemHandles.drags(.pencil), "R0: the Apple Pencil never drags a corner")
        let view = ItemHandlesView.HandlesView(frame: CGRect(x: 0, y: 0, width: 600, height: 600))
        for corner in ItemHandleCorner.allCases {
            let handle = try XCTUnwrap(view.handles[corner])
            XCTAssertEqual(Set(handle.pan.allowedTouchTypes.map(\.intValue)),
                           Set([UITouch.TouchType.direct, .indirectPointer].map(\.rawValue)), "\(corner)")
            XCTAssertEqual(handle.pan.maximumNumberOfTouches, 1)
        }
    }

    func testThePencilOnACornerEndsTheSelection() throws {
        let view = ItemHandlesView.HandlesView(frame: CGRect(x: 0, y: 0, width: 600, height: 600))
        var ended = 0
        view.configure(handles(onPencil: { ended += 1 }))
        let handle = try XCTUnwrap(view.handles[.tr])
        handle.noteTouch(.direct)
        handle.noteTouch(.indirectPointer)
        XCTAssertEqual(ended, 0, "a finger and a pointer are the pan's")
        handle.noteTouch(.pencil)
        XCTAssertEqual(ended, 1, "R5: the Pencil clears the selection")
    }

    func testOnlyTheCornersTakeTouches() throws {
        let view = ItemHandlesView.HandlesView(frame: CGRect(x: 0, y: 0, width: 600, height: 600))
        view.configure(handles(frame: nil))
        XCTAssertNil(view.hitTest(CGPoint(x: 100, y: 200), with: nil), "no selection: every touch goes through")
        XCTAssertTrue(view.handles.values.allSatisfy(\.isHidden))
        view.configure(handles(frame: item))
        XCTAssertTrue(view.hitTest(CGPoint(x: 101, y: 199), with: nil) === view.handles[.tl])
        XCTAssertTrue(view.hitTest(CGPoint(x: 259, y: 321), with: nil) === view.handles[.br])
        XCTAssertNil(view.hitTest(CGPoint(x: 180, y: 260), with: nil), "the item itself is the paper's (its drag, its tap)")
        XCTAssertNil(view.hitTest(CGPoint(x: 500, y: 500), with: nil))
        for corner in ItemHandleCorner.allCases {
            let handle = try XCTUnwrap(view.handles[corner])
            XCTAssertFalse(handle.isHidden)
            XCTAssertEqual(handle.frame, ItemHandles.targetFrame(corner, of: item))
            XCTAssertEqual(handle.accessibilityIdentifier, corner.identifier)
        }
    }

    /// An item scrolled past the top of the canvas (the view is as big as the canvas): its ring and dots do not reach over the
    /// date row that stands still above it, and a touch up there is not theirs.
    func testNothingIsDrawnOrTouchedOutsideTheCanvas() throws {
        let window = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
        window.backgroundColor = .white
        let view = ItemHandlesView.HandlesView(frame: CGRect(x: 0, y: 100, width: 300, height: 200))
        window.addSubview(view)
        view.configure(handles(frame: CGRect(x: 60, y: -40, width: 160, height: 120)))
        window.layoutIfNeeded()
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let picture = UIGraphicsImageRenderer(size: window.bounds.size, format: format).image { window.layer.render(in: $0.cgContext) }
        let pixels = try XCTUnwrap(picture.cgImage?.dataProvider?.data) as Data
        let row = try XCTUnwrap(picture.cgImage?.bytesPerRow)
        func isWhite(rows: Range<Int>) -> Bool {
            !rows.contains { y in (0..<300).contains { x in (0..<3).contains { pixels[y * row + x * 4 + $0] < 250 } } }
        }
        XCTAssertTrue(isWhite(rows: 0..<100), "nothing over the date row")
        XCTAssertFalse(isWhite(rows: 100..<200), "the rest of the ring and its dots over the paper")
        XCTAssertNil(view.hitTest(CGPoint(x: 60, y: -30), with: nil), "the top corner lies under the date row")
        XCTAssertTrue(view.hitTest(CGPoint(x: 60, y: 82), with: nil) === view.handles[.bl])
    }

    func testADragReportsItsCornerAndANewTriggerCancelsIt() async throws {
        let view = ItemHandlesView.HandlesView(frame: CGRect(x: 0, y: 0, width: 600, height: 600))
        var began: [ItemHandleCorner] = []
        var changed: [ItemHandleCorner] = []
        var cancelled: [ItemHandleCorner] = []
        view.configure(handles(frame: item, onBegan: { corner, _ in began.append(corner) },
                               onChanged: { corner, _ in changed.append(corner) },
                               onCancelled: { cancelled.append($0) }))
        let handle = try XCTUnwrap(view.handles[.br])
        handle.handle(.began, location: CGPoint(x: 260, y: 320), translation: CGPoint(x: 4, y: 0), velocity: .zero)
        XCTAssertTrue(began.isEmpty, "not before 10 pt")
        handle.handle(.changed, location: CGPoint(x: 272, y: 320), translation: CGPoint(x: 12, y: 0), velocity: .zero)
        XCTAssertEqual(began, [.br])
        XCTAssertEqual(changed, [.br])
        view.apply(cancelTrigger: view.lastCancelTrigger)
        try await Task.sleep(nanoseconds: 50_000_000)
        XCTAssertTrue(cancelled.isEmpty, "the same trigger ends nothing")
        view.apply(cancelTrigger: view.lastCancelTrigger + 1)
        let deadline = Date().addingTimeInterval(5)
        while cancelled.isEmpty, Date() < deadline {
            try await Task.sleep(nanoseconds: 5_000_000)
        }
        XCTAssertEqual(cancelled, [.br], "a new trigger ends the running drag (on the next turn): the item goes back")
    }

    func testThePalmRuleCanStopADrag() throws {
        let view = ItemHandlesView.HandlesView(frame: CGRect(x: 0, y: 0, width: 600, height: 600))
        var began = 0
        view.configure(handles(frame: item, mayBegin: { false }, onBegan: { _, _ in began += 1 }))
        let handle = try XCTUnwrap(view.handles[.tl])
        handle.handle(.changed, location: CGPoint(x: 80, y: 180), translation: CGPoint(x: -20, y: -20), velocity: .zero)
        XCTAssertEqual(began, 0)
    }

    private func handles(frame: CGRect? = nil, mayBegin: @escaping () -> Bool = { true },
                         onBegan: @escaping (ItemHandleCorner, CGPoint) -> Void = { _, _ in },
                         onChanged: @escaping (ItemHandleCorner, CGPoint) -> Void = { _, _ in },
                         onCancelled: @escaping (ItemHandleCorner) -> Void = { _ in },
                         onPencil: @escaping () -> Void = {}) -> ItemHandlesView {
        ItemHandlesView(itemFrame: frame, mayBegin: mayBegin, onBegan: onBegan, onChanged: onChanged, onEnded: { _, _ in },
                        onCancelled: onCancelled, onPencil: onPencil, cancelTrigger: 0)
    }
}
