import Layout
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.8 part F: ☁ and its words have one place, the one of 「保存済み」, in every state of the sync, every language and every size of the text:
/// the switch, 「＋予定」 and the others beside it never move under a finger (seen on 1.7: about 12 pt while 「同期中」 showed).
@MainActor
final class HeaderSyncPlaceTests: XCTestCase {
    private let states: [SyncStatus] = [.synced, .pending, .syncing, .offline, .localOnly(.noAccount), .error(.quota), .accountMismatch]
    private let keys = ["saved", "syncing", "syncing", "offline", "localOnly", "error", "stopped"]

    private func words(_ language: UILanguage, _ state: Int) -> String { L.text("sync.header.\(keys[state])", in: language) }

    func testTheSignIsAsWideInEveryState() {
        for language in UILanguage.allCases {
            for size in [DynamicTypeSize.xSmall, .large, .xxxLarge, .accessibility3, .accessibility5] {
                for showsText in [true, false] {
                    let sizes = states.indices.map { i -> CGSize in
                        var sync = states[i].header
                        sync.text = words(language, i)
                        let sign = HeaderSyncSign(sync: sync, showsText: showsText, saved: words(language, 0)).environment(\.dynamicTypeSize, size)
                        return UIHostingController(rootView: sign).sizeThatFits(in: CGSize(width: 2_000, height: 400))
                    }
                    XCTAssertGreaterThan(sizes[0].width, showsText ? 40 : 10)
                    XCTAssertEqual(Set(sizes.map(\.width)).count, 1, "\(language) \(size) \(showsText): \(sizes)")
                    XCTAssertEqual(Set(sizes.map(\.height)).count, 1, "\(language) \(size) \(showsText): \(sizes)")
                }
            }
        }
    }

    /// The words stay in the place: whole, smaller, or on two lines; only where they would be smaller than 9 pt the sign stands alone.
    func testTheWordsFitTheirPlace() {
        let font = UIFont.systemFont(ofSize: 13)
        var alone: [String] = []
        for language in UILanguage.allCases {
            let room = PaperText.width(of: words(language, 0), font: font) + HeaderSyncSign.sidePadding
            for i in states.indices.dropFirst(2) {
                let text = words(language, i)
                guard let fitted = HeaderSyncSign.fit(text, into: words(language, 0), font: font) else {
                    alone.append("\(language.rawValue) \(keys[i])")
                    continue
                }
                XCTAssertEqual(fitted.text.split(whereSeparator: \.isWhitespace), text.split(whereSeparator: \.isWhitespace), "\(language): every word")
                XCTAssertGreaterThanOrEqual(fitted.scale * 13, 9)
                let lines = fitted.text.components(separatedBy: "\n")
                XCTAssertLessThanOrEqual(lines.count, 2)
                XCTAssertFalse(lines.contains { $0.count < 2 }, "\(language): a syllable alone, \(lines)")
                for line in lines { XCTAssertLessThanOrEqual(PaperText.width(of: line, font: font) * fitted.scale, room + 0.01, "\(language): \(line)") }
                XCTAssertLessThanOrEqual(CGFloat(lines.count) * font.lineHeight * fitted.scale, 44)
            }
        }
        XCTAssertEqual(alone, ["en localOnly", "it localOnly", "pt-BR syncing", "pt-BR localOnly"], "the sign alone")
        XCTAssertEqual(HeaderSyncSign.fit(words(.ja, 2), into: words(.ja, 0), font: font)?.scale, 1, "「同期中」 as it was")
    }

    /// The whole header, both hands, an iPhone upright and lying, an iPad's widths: the switch has one place, and nothing but the sign's own
    /// place looks different.
    func testNothingBesideTheSignMoves() throws {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        try XCTSkipIf(scene == nil, "no window scene")
        for (width, compact) in [(402, true), (750, false), (834, false), (1_024, false), (1_194, false)] as [(CGFloat, Bool)] {
            for hand in [Hand.right, .left] {
                let what = "\(width) pt, \(hand)"
                let window = UIWindow(windowScene: scene!)
                window.frame = CGRect(x: 0, y: 0, width: width, height: 140)
                func header(_ sync: HeaderSync) -> some View {
                    PageHeaderView(kind: .week, title: "2026年10月5日〜11日", compact: compact, onPrevious: {}, onToday: {}, onNext: {}, onKindChange: { _ in },
                                   onAddEvent: {}, onSettings: {}, sync: sync, width: width, hand: hand)
                        .frame(width: width, height: 140).ignoresSafeArea()
                }
                let host = UIHostingController(rootView: header(states[0].header))
                window.rootViewController = host
                window.isHidden = false
                defer { window.isHidden = true }
                func seen(_ sync: HeaderSync) throws -> (picker: CGRect, bytes: [UInt8], columns: Int) {
                    host.rootView = header(sync)
                    host.view.layoutIfNeeded()
                    RunLoop.main.run(until: Date().addingTimeInterval(0.05))
                    let picker = try XCTUnwrap(Self.first(UISegmentedControl.self, in: host.view), what)
                    let format = UIGraphicsImageRendererFormat()
                    format.scale = 1
                    let image = UIGraphicsImageRenderer(size: window.bounds.size, format: format).image { _ in host.view.drawHierarchy(in: host.view.bounds, afterScreenUpdates: true) }
                    let cg = try XCTUnwrap(image.cgImage)
                    var bytes = [UInt8](repeating: 0, count: cg.width * cg.height * 4)
                    CGContext(data: &bytes, width: cg.width, height: cg.height, bitsPerComponent: 8, bytesPerRow: cg.width * 4, space: CGColorSpaceCreateDeviceRGB(),
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)?.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
                    return (picker.convert(picker.bounds, to: nil), bytes, cg.width)
                }
                let sign = HeaderSyncSign(sync: states[0].header, showsText: !compact && width >= PageHeaderView.syncTextWidth)
                let place = UIHostingController(rootView: sign).sizeThatFits(in: CGSize(width: 2_000, height: 400)).width + 2 * HeaderSyncSign.sidePadding
                let saved = try seen(states[0].header)
                XCTAssertGreaterThan(saved.picker.width, 200, what)
                for state in states.dropFirst() {
                    let now = try seen(state.header)
                    XCTAssertEqual(now.picker, saved.picker, "\(what), \(state): the switch")
                    let changed = (0..<now.columns).filter { x in
                        stride(from: x * 4, to: now.bytes.count, by: now.columns * 4).contains { i in
                            (0..<3).contains { abs(Int(now.bytes[i + $0]) - Int(saved.bytes[i + $0])) > 24 }
                        }
                    }
                    guard let from = changed.first, let to = changed.last else {
                        XCTAssertTrue(state == .pending && !sign.showsText, "\(what), \(state): the sign changed (waiting, it has the cloud of 「保存済み」)")
                        continue
                    }
                    XCTAssertLessThanOrEqual(CGFloat(to - from), place + 1, "\(what), \(state): only its own place, \(from)…\(to)")
                }
            }
        }
    }

    private static func first<T: UIView>(_ type: T.Type, in view: UIView) -> T? {
        if let found = view as? T { return found }
        for child in view.subviews { if let found = first(type, in: child) { return found } }
        return nil
    }
}
