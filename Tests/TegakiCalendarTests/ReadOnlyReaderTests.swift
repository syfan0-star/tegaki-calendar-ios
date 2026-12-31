import Access
import DayKit
import InkModel
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.9: who the read-only words are for (`ReadOnlyReader`), from the real `StoreModel` over the fake App Store to the words of the
/// sheet, the toast, the notice row, Settings and the event sheet; whether there is handwriting to speak of (`StoredInk`); and
/// that the screens pass both on.
@MainActor
final class ReadOnlyReaderTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_760_000_000)
    private let day: TimeInterval = 86_400
    private let offline = URLError(.notConnectedToInternet)
    private var client: FakeStoreClient!

    override func setUp() async throws { client = FakeStoreClient() }

    private func model(_ kept: AccessState?) -> (StoreModel, MemoryAccessCache) {
        let now = self.now
        let cache = MemoryAccessCache(kept.map { AccessSnapshot(state: $0, savedAt: now.addingTimeInterval(-40 * 86_400)) })
        return (StoreModel(client: client, cache: cache, now: { now }), cache)
    }

    private func monthly(until days: Double, renews: Bool = true) -> AccessState {
        .subscribed(Subscription(plan: .monthly, until: now.addingTimeInterval(days * day), willAutoRenew: renews, inGrace: false))
    }

    private func products(eligible: Bool) -> [StoreProduct] {
        FakeStoreClient.demoProducts.map { var product = $0; product.isEligibleForIntroOffer = eligible; return product }
    }

    private func entitlement(until days: Double) -> EntitlementInput {
        EntitlementInput(id: 1, productID: Plan.monthly.productID, subscriptionGroupID: FakeStoreClient.groupID, purchaseDate: now.addingTimeInterval(-60 * day),
                         expirationDate: now.addingTimeInterval(days * day), revocationDate: nil, isIntroductory: false)
    }

    // MARK: - Who

    func testTheRule() {
        func reader(_ reason: ReadOnlyReason, eligible: Bool = false, confirmed: Bool = true, refreshed: Bool = true) -> ReadOnlyReader {
            ReadOnlyReader(reason, eligible: eligible, confirmed: confirmed, refreshed: refreshed)
        }
        XCTAssertEqual(reader(.expired), .had)
        XCTAssertEqual(reader(.expired, confirmed: false), .unchecked)
        XCTAssertEqual(reader(.notSubscribed), .other)
        XCTAssertEqual(reader(.notSubscribed, confirmed: false), .unchecked)
        XCTAssertEqual(reader(.unknown, confirmed: false), .unchecked)
        XCTAssertEqual(reader(.unknown, confirmed: false, refreshed: false), .other, "a new install: the first answer is on its way")
        for reason in [ReadOnlyReason.expired, .notSubscribed, .unknown] {
            XCTAssertEqual(reader(reason, eligible: true, confirmed: false), .canTry, "\(reason): whoever can still try it has never paid")
        }
        for eligible in [true, false] {
            XCTAssertEqual(reader(.billingRetry, eligible: eligible), .paymentProblem)
            XCTAssertEqual(reader(.revoked, eligible: eligible), .refunded)
            XCTAssertEqual(reader(.billingRetry, eligible: eligible, confirmed: false), .unchecked, "the card may work again")
            XCTAssertEqual(reader(.revoked, eligible: eligible, confirmed: false), .unchecked, "bought again on another device, maybe")
        }
        XCTAssertNil(ReadOnlyReader(StoreModel.screenshotDemo(access: StoreModel.demoSubscription(today: now)).snapshot), "not read only")
        XCTAssertEqual(ReadOnlyReader(StoreModel.screenshotDemo(access: .readOnly(.expired), eligible: true).snapshot), .canTry)
        XCTAssertEqual(ReadOnlyReader(StoreModel.screenshotDemo(access: .readOnly(.expired), eligible: false).snapshot), .had)
    }

    /// A subscriber opens the app ten days after the renewal, without a connection: the app cannot know that it was renewed.
    func testAPayingSubscriberOfflineIsNotToldToBuy() async {
        client.productsResult = .failure(offline)
        client.renewalsResult = .failure(offline)
        client.entitlements = [entitlement(until: -10)]
        let (store, cache) = model(monthly(until: -10))
        XCTAssertEqual(store.snapshot.access, .readOnly(.expired), "the kept period is over")
        XCTAssertEqual(ReadOnlyReader(store.snapshot), .unchecked, "before the first refresh, also with a connection")
        await store.refresh()
        XCTAssertEqual(store.snapshot.access, .readOnly(.expired))
        XCTAssertEqual(ReadOnlyReader(store.snapshot), .unchecked)
        XCTAssertNil(cache.saved)
        assertNoBuying(store.snapshot)
        // The connection is back: the renewed period.
        client.productsResult = .success(products(eligible: false))
        client.renewalsResult = .success([])
        client.entitlements = [entitlement(until: 20)]
        await store.refresh()
        XCTAssertNil(ReadOnlyReader(store.snapshot))
        XCTAssertTrue(store.snapshot.access.canEdit)
    }

    /// The same without a connection, where the device answers for the renewals from its own copy: that is not the App Store,
    /// and what it says is not kept either, else the next launch would take it for an answer.
    func testTheDevicesOwnCopyIsNoAnswer() async {
        client.productsResult = .failure(offline)
        client.renewalsResult = .success([])
        client.entitlements = [entitlement(until: -10)]
        let (store, cache) = model(monthly(until: -10))
        await store.refresh()
        XCTAssertTrue(store.snapshot.storeReachable, "the last call was answered")
        XCTAssertEqual(ReadOnlyReader(store.snapshot), .unchecked)
        assertNoBuying(store.snapshot)
        XCTAssertNil(cache.saved)
        // Online, and it has really ended: now it is told, kept, and known at the next launch.
        client.productsResult = .success(products(eligible: false))
        await store.refresh()
        XCTAssertEqual(ReadOnlyReader(store.snapshot), .had)
        XCTAssertEqual(cache.saved?.state, .readOnly(.expired))
        XCTAssertEqual(ReadOnlyReader(model(.readOnly(.expired)).0.snapshot), .had, "the next launch, before its first refresh")
    }

    /// Kept from an answer: refunded, or the payment failed. Offline later nobody knows whether it still is so: the person may have
    /// bought again on another device, or mended the card.
    func testAKeptRefundOrPaymentProblemIsNotSaidWithoutAnAnswer() async {
        for (reason, said) in [(ReadOnlyReason.revoked, ReadOnlyReader.refunded), (.billingRetry, .paymentProblem)] {
            for copy in [false, true] {
                client = FakeStoreClient()
                client.productsResult = .failure(offline)
                client.renewalsResult = copy ? .success([]) : .failure(offline)
                let (store, cache) = model(.readOnly(reason))
                XCTAssertEqual(ReadOnlyReader(store.snapshot), said, "the first frame: the last answer")
                await store.refresh()
                XCTAssertEqual(ReadOnlyReader(store.snapshot), .unchecked, "\(reason), the device's own copy \(copy)")
                assertNoBuying(store.snapshot)
                XCTAssertNil(cache.saved)
            }
        }
        // The App Store itself says so.
        client = FakeStoreClient()
        client.renewalsResult = .success([RenewalInput(productID: Plan.monthly.productID, state: .revoked, willAutoRenew: false)])
        let (store, _) = model(nil)
        await store.refresh()
        XCTAssertEqual(ReadOnlyReader(store.snapshot), .refunded)
    }

    /// The three days in which a renewing subscription goes on without a connection (`AccessCache.offlineRenewalAllowanceDays`), while
    /// the device answers for the renewals from its own copy: they count from the end of the period, whatever is asked and kept
    /// meanwhile, and a subscription that was not to renew has none.
    func testThreeDaysAndNoLongerWithoutAnAnswer() async {
        let expired = RenewalInput(productID: Plan.monthly.productID, state: .expired, willAutoRenew: false, latestTransaction: entitlement(until: 0))
        for renewals in [[], [expired]] {
            client = FakeStoreClient()
            client.productsResult = .failure(offline)
            client.renewalsResult = .success(renewals)
            client.entitlements = [entitlement(until: 0)]
            let clock = TestClock(now)
            let cache = MemoryAccessCache(AccessSnapshot(state: monthly(until: 0), savedAt: now.addingTimeInterval(-day)))
            var store = StoreModel(client: client, cache: cache, now: { clock.now })
            for hours in [1, 20, 40, 60, 71] {
                clock.now = now.addingTimeInterval(Double(hours) * 3_600)
                if hours == 40 { store = StoreModel(client: client, cache: cache, now: { clock.now }) } // a new launch
                await store.refresh()
                XCTAssertTrue(store.snapshot.access.canEdit, "\(hours) h")
                XCTAssertEqual(store.snapshot.access.until, now, "the end of the period does not move")
                XCTAssertFalse(store.snapshot.confirmed)
            }
            for hours in [73, 24 * 30] {
                clock.now = now.addingTimeInterval(Double(hours) * 3_600)
                await store.refresh()
                XCTAssertEqual(store.snapshot.access, .readOnly(.expired), "\(hours) h")
                XCTAssertEqual(ReadOnlyReader(store.snapshot), .unchecked)
                XCTAssertFalse(StoreModel(client: client, cache: cache, now: { clock.now }).snapshot.access.canEdit, "a new launch does not start them again")
            }
        }
        // Cancelled: the end is the end.
        client = FakeStoreClient()
        client.productsResult = .failure(offline)
        let (cancelled, _) = model(monthly(until: -0.1, renews: false))
        await cancelled.refresh()
        XCTAssertFalse(cancelled.snapshot.access.canEdit)
        // And with an answer it is over at once.
        client = FakeStoreClient()
        client.productsResult = .success(products(eligible: false))
        client.renewalsResult = .success([expired])
        let (ended, _) = model(monthly(until: -0.1))
        await ended.refresh()
        XCTAssertEqual(ended.snapshot.access, .readOnly(.expired))
        XCTAssertEqual(ReadOnlyReader(ended.snapshot), .had)
    }

    /// The prices are asked for once an hour. When the period has ended within that hour and the connection is gone, only the device's
    /// own copy would answer: the App Store is asked again.
    func testTheEndOfThePeriodAsksAgainWithinTheHour() async {
        client.productsResult = .success(products(eligible: false))
        client.entitlements = [entitlement(until: 0.01)]
        let clock = TestClock(now), cache = MemoryAccessCache()
        let store = StoreModel(client: client, cache: cache, now: { clock.now })
        await store.refresh()
        XCTAssertTrue(store.snapshot.access.canEdit)
        clock.now = now.addingTimeInterval(0.02 * day)
        client.productsResult = .failure(offline)
        await store.refresh()
        XCTAssertEqual(client.productsCalls, 2)
        XCTAssertTrue(store.snapshot.access.canEdit, "the three days")
        XCTAssertFalse(store.snapshot.confirmed)
        XCTAssertNotEqual(cache.saved?.state, .readOnly(.expired))
    }

    /// 「再読み込み」 without an answer says so: in the words of the prices where they are missing on the sheet, else that the App Store
    /// cannot be reached. The next one takes it back, and no other refresh says anything.
    func testReloadSaysThatItFailed() async {
        client.productsResult = .failure(offline)
        client.renewalsResult = .failure(offline)
        client.entitlements = [entitlement(until: -10)]
        let (store, _) = model(monthly(until: -10))
        await store.refresh()
        XCTAssertNil(store.snapshot.message, "nobody asked")
        await store.refresh(reason: .check)
        XCTAssertEqual(store.snapshot.message, .unanswered, "Settings and the notice row: no prices there")
        XCTAssertEqual(StoreStrings.text(for: .unanswered, access: store.snapshot.access), StoreStrings.offline)
        await store.refresh(reason: .paywall)
        XCTAssertEqual(store.snapshot.message, .productsUnavailable, "the sheet")
        // The prices are there, the renewals are not.
        client.productsResult = .success(products(eligible: false))
        await store.refresh(reason: .paywall)
        XCTAssertEqual(ReadOnlyReader(store.snapshot), .unchecked)
        XCTAssertEqual(store.snapshot.message, .unanswered)
        client.renewalsResult = .success([])
        await store.refresh(reason: .check)
        XCTAssertNil(store.snapshot.message, "answered: what the last one said is taken back")
        XCTAssertEqual(ReadOnlyReader(store.snapshot), .had)
    }

    /// A kept subscription whose period is over, and no connection.
    private func unanswered() -> StoreModel {
        client = FakeStoreClient()
        client.productsResult = .failure(offline)
        client.renewalsResult = .failure(offline)
        client.entitlements = [entitlement(until: -10)]
        return model(monthly(until: -10)).0
    }

    /// A failed 「再読み込み」 is taken back by any answer, also by one that nobody asked for (the app comes back from the Settings app with the
    /// Wi-Fi on): on the sheet, in Settings, and where the notice row left it because one of them had come up. The person is then told
    /// one thing only.
    func testAnAnswerTakesBackWhatAFailedReloadSaid() async {
        for (reason, said) in [(RefreshReason.check, StoreMessage.unanswered), (.paywall, .productsUnavailable)] {
            for renewed in [true, false] {
                let store = unanswered(), sheet = PaywallSheet(store: store, reason: .badge, onClose: {})
                func line() -> CGFloat { UIHostingController(rootView: VStack { sheet.view(.message) }).sizeThatFits(in: CGSize(width: 335, height: 5_000)).height }
                await store.refresh(reason: reason)
                XCTAssertEqual(store.snapshot.message, said)
                XCTAssertGreaterThan(line(), 12, "drawn on the sheet")
                await store.refresh()
                XCTAssertEqual(store.snapshot.message, said, "still nobody knows")
                client.productsResult = .success(products(eligible: false))
                client.renewalsResult = .success([])
                if renewed { client.entitlements = [entitlement(until: 20)] }
                await store.refresh()
                XCTAssertNil(store.snapshot.message, "\(reason), renewed \(renewed)")
                XCTAssertEqual(line(), 0)
                XCTAssertEqual(ReadOnlyReader(store.snapshot), renewed ? nil : .had)
            }
        }
    }

    /// What a purchase or a restore said stays when an answer comes: it is about what the person did, also in the very words of a failed
    /// 「再読み込み」, for a purchase without a connection has still not gone through.
    func testAnAnswerLeavesWhatAPurchaseOrARestoreSaid() async {
        let failures: [(Result<StorePurchaseResult, Error>, StoreMessage)] = [
            (.failure(offline), .failed(StoreStrings.offline)), (.success(.unverified), .failed(StoreStrings.unverified)), (.success(.pending), .pending),
            (.success(.success(entitlement(until: 20))), .purchased(.monthly)),
        ]
        for (result, said) in failures {
            client = FakeStoreClient()
            client.purchaseResults = [result]
            let (store, _) = model(nil)
            await store.purchase(.monthly)
            XCTAssertEqual(store.snapshot.message, said)
            await store.refresh()
            XCTAssertTrue(store.snapshot.confirmed, "an answer")
            XCTAssertEqual(store.snapshot.message, said)
        }
        for (error, days, said) in [(offline, -10, StoreMessage.failed(StoreStrings.offline)), (nil, -10, .nothingToRestore), (nil, 20, .restored)] as [(URLError?, Double, StoreMessage)] {
            client = FakeStoreClient()
            client.syncError = error
            client.entitlements = [entitlement(until: days)]
            let (store, _) = model(nil)
            await store.restore()
            XCTAssertEqual(store.snapshot.message, said)
            await store.refresh()
            XCTAssertTrue(store.snapshot.confirmed)
            XCTAssertEqual(store.snapshot.message, said)
        }
    }

    /// 「再読み込み」 pressed while the app is asking by itself: the press has a run of its own after that one, and is told when it fails.
    func testReloadDuringAQuietRefreshIsTold() async {
        for (reason, said) in [(RefreshReason.check, StoreMessage.unanswered), (.paywall, .productsUnavailable)] {
            let store = unanswered(), client = self.client!
            client.pauseEntitlements = true
            let quiet = Task { await store.refresh() }
            for _ in 0..<600 where client.entitlementsWaiting == 0 { try? await Task.sleep(for: .milliseconds(5)) }
            let pressed = Task { await store.refresh(reason: reason) }
            for _ in 0..<20 { await Task.yield() }
            XCTAssertNil(store.snapshot.message)
            client.pauseEntitlements = false
            client.resumeEntitlements()
            await quiet.value
            await pressed.value
            XCTAssertEqual(client.entitlementsCalls, 2)
            XCTAssertEqual(store.snapshot.message, said, "\(reason)")
        }
    }

    /// Reinstalled: nothing is kept.
    func testAReinstallWithoutAnAnswer() async {
        client.productsResult = .failure(offline)
        let (store, _) = model(nil)
        XCTAssertEqual(ReadOnlyReader(store.snapshot), .other)
        await store.refresh()
        XCTAssertEqual(ReadOnlyReader(store.snapshot), .unchecked)
        assertNoBuying(store.snapshot)
        client.productsResult = .success(products(eligible: true))
        await store.refresh()
        XCTAssertEqual(ReadOnlyReader(store.snapshot), .canTry)
    }

    /// Nowhere is this reader told that a subscription is needed, or offered one.
    private func assertNoBuying(_ snapshot: StoreSnapshot, file: StaticString = #filePath, line: UInt = #line) {
        guard let reader = ReadOnlyReader(snapshot) else { return XCTFail("read only", file: file, line: line) }
        var words = [reader.toast(holdsInk: true), reader.toast(holdsInk: false), reader.notice, reader.noticeButton, reader.eventNote,
                     SettingsScreen.planText(snapshot.accessForWords), PlanText.readOnlyNote(.unknown)]
        for reason in [PaywallReason.blocked(.draw), .badge, .settings, .firstLaunch] {
            words += [true, false].map { PaywallSheet.lead(reason, reader: reader, holdsInk: $0) }
        }
        for text in words {
            for bad in ["購読する", "購読が必要", "購読をお選び", "購読してください", "期限切れ", "期限が切れ"] {
                XCTAssertFalse(text.contains(bad), text, file: file, line: line)
            }
        }
        XCTAssertFalse(reader.offersPurchase, file: file, line: line)
        XCTAssertTrue(SettingsScreen.purchaseFooter(snapshot.accessForWords).hasPrefix(PlanText.readOnlyNote(.unknown)), file: file, line: line)
    }

    // MARK: - Words

    func testTheToastAndTheRow() {
        let buying = "閲覧専用です。書く・消す・予定を作るには購読が必要です"
        let kept = "書いた手書きは残っています。続きを書くには購読が必要です"
        XCTAssertEqual(ReadOnlyReader.allCases.map { $0.toast(holdsInk: true) },
                       ["お支払いに問題（閲覧専用）", kept, "最初の 14 日間は無料で使えます", "閲覧専用です。購入の状態を確認できていません。", kept, buying])
        XCTAssertEqual(ReadOnlyReader.allCases.map { $0.toast(holdsInk: false) },
                       ["お支払いに問題（閲覧専用）", buying, "最初の 14 日間は無料で使えます", "閲覧専用です。購入の状態を確認できていません。", buying, buying])
        let free = "閲覧専用です。見る・書き出すは今のまま使えます。"
        XCTAssertEqual(ReadOnlyReader.allCases.map(\.notice), ["お支払いに問題（閲覧専用）", free, free, "閲覧専用です。購入の状態を確認できていません。", free, free])
        XCTAssertEqual(ReadOnlyReader.allCases.map(\.noticeButton), ["詳しく", "購読する", "14 日間無料で試す", "再読み込み", "購読する", "購読する"])
        XCTAssertEqual(ReadOnlyReader.allCases.map(\.offersPurchase), [false, true, true, false, true, true])
        for reader in ReadOnlyReader.allCases where reader.offersPurchase { XCTAssertEqual(reader.eventNote, EventEditorSheet.subscriptionNote) }
        XCTAssertEqual(ReadOnlyReader.unchecked.eventNote, PlanText.readOnlyNote(.unknown))
        XCTAssertEqual(ReadOnlyReader.paymentProblem.eventNote, PlanText.readOnlyNote(.billingRetry))
        // What the row says is free is free.
        for action in [GatedAction.viewEvent, .export] { XCTAssertTrue(CalendarRootScreen.isAllowed(action, access: .readOnly(.expired))) }
    }

    func testTheStateInWords() {
        let store = StoreModel.screenshotDemo(access: .readOnly(.expired), eligible: false)
        XCTAssertEqual(store.snapshot.accessForWords, .readOnly(.expired))
        var guess = store.snapshot
        guess.confirmed = false
        XCTAssertEqual(guess.accessForWords, .readOnly(.unknown))
        XCTAssertEqual(SettingsScreen.planText(guess.accessForWords), "確認中（閲覧専用）")
    }

    // MARK: - The handwriting

    private func folder() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("ReadOnlyReaderTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return url
    }

    private func page(_ pageId: String, _ cell: CellKey, erased: Bool = false) -> InkPage {
        var page = InkPage.empty(pageId: pageId)
        page.add(InkStroke(id: "s", cell: cell, tool: .pen, color: "#1f2937", t: 1_760_000_001_000,
                           points: [InkPoint(x: 10, y: 20, dtMs: 0, sizeW: 3, sizeH: 3, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.4)]))
        if erased { page.remove(ids: ["s"], at: 1_760_000_900_000) }
        return page
    }

    /// A line in a month's memo, in a week's free notes or on a year page belongs to no day: the day index has none, the files have it.
    func testALineWithoutADayIsFound() throws {
        for (pageId, cell) in [("m1-2026-10", CellKey.memo), ("w1-2026-10-05", .extra), ("y-2026", .yearDay(month: 2, day: 30)), ("d-2026-10-07", .extra), ("m1-2026-10", .day(DayKey(year: 2026, month: 10, day: 7)))] {
            let store = InkPageStore(directory: try folder())
            XCTAssertFalse(StoredInk.search(store), "nothing is stored")
            try store.save(page("d-2026-01-01", .memo, erased: true))
            XCTAssertFalse(StoredInk.search(store), "only an erased line")
            try store.save(page(pageId, cell))
            XCTAssertTrue(StoredInk.search(store), "\(pageId) \(cell)")
            XCTAssertFalse(StoredInk.search(store) { true }, "cancelled")
        }
        // The fault that this mends.
        var table = ReliefDayTable()
        table.update(page("m1-2026-10", .memo))
        XCTAssertEqual(table.pages.values.filter { !$0.ink.isEmpty }.count, 0)
    }

    /// The watch on the screen: it finds a line that is there, one that comes in later, and sees that all of it was erased.
    func testTheWatchFollowsTheStore() async throws {
        final class Box: ObservableObject { @Published var found = false; @Published var isOn = false; @Published var sheet = false }
        struct Host: View {
            @ObservedObject var box: Box
            let store: InkPageStore
            var body: some View { Color.clear.modifier(StoredInkWatch(store: store, isOn: box.isOn, sheetIsUp: box.sheet, found: $box.found)) }
        }
        func wait(_ found: Bool, _ box: Box, _ message: String, line: UInt = #line) async {
            for _ in 0..<600 where box.found != found { try? await Task.sleep(for: .milliseconds(5)) }
            XCTAssertEqual(box.found, found, message, line: line)
        }
        let directory = try folder()
        let store = InkPageStore(directory: directory), box = Box()
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: Host(box: box, store: store))
        window.isHidden = false
        defer { window.isHidden = true }
        try store.save(page("m1-2026-10", .memo))
        try await Task.sleep(for: .milliseconds(100))
        XCTAssertFalse(box.found, "nobody who can write is searched for")
        box.isOn = true
        await wait(true, box, "read only: the memo's line")
        try store.save(page("m1-2026-10", .memo, erased: true))
        NotificationCenter.default.post(name: ReliefDayIndex.didChange, object: nil)
        await wait(false, box, "erased")
        try store.save(page("y-2026", .yearDay(month: 5, day: 1)))
        box.sheet = true
        await wait(true, box, "looked for again when the sheet opens")
    }

    // MARK: - The wiring

    private static let repository = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private static func flatCode(_ path: String) throws -> String {
        let text = try String(contentsOf: repository.appendingPathComponent(path), encoding: .utf8)
        return String(WeekMemoSpanTests.codeOnly(text)).split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// The screens cannot be asked what they pass on, so their code is read: every place that speaks to a read-only person asks the
    /// one rule about the store's own snapshot, and the two that speak of the handwriting are given the answer about it.
    func testTheScreensPassItOn() throws {
        func assertCode(_ code: String, _ pieces: [String], line: UInt = #line) {
            for piece in pieces { XCTAssertEqual(code.components(separatedBy: piece).count - 1, 1, piece, line: line) }
        }
        let screen = try Self.flatCode("Sources/TegakiCalendar/Views/CalendarRootScreen.swift")
        assertCode(screen, [
            "PaywallSheet(store: store, reason: paywallReason, windowSize: windowSize, holdsInk: holdsInk, onClose:",
            "private var holdsInk: Bool { storedInk || paths.openPages.contains { $0.liveStrokeCount > 0 } }",
            ".modifier(StoredInkWatch(store: sync.store, isOn: readOnly, sheetIsUp: showPaywall, found: $storedInk))",
            "private var readOnlyReader: ReadOnlyReader? { ReadOnlyReader(store.snapshot) }",
            "readOnlyReader?.toast(holdsInk: holdsInk)",
            "if compact, let reader = readOnlyReader { noticeRow(reader.notice, buttonTitle: reader.noticeButton, lines: 4) { if reader == .unchecked { checkAgain() } else",
            "await store.refresh(reason: .check) guard !showSettings, !showPaywall, store.snapshot.message == .unanswered else { return } store.clearMessage() showToast(StoreStrings.offline, isError: true)",
            ".onChange(of: store.snapshot.confirmed) { if store.snapshot.confirmed, toast?.text == StoreStrings.offline { toast = nil } }",
            "private func showPaywall(reason: PaywallReason) { guard readOnly else { return }",
            "showPaywall = readOnly }",
            "readOnlyNote: readOnlyReader?.eventNote, onSubscribe: readOnlyReader?.offersPurchase == true ? {",
        ])
        XCTAssertEqual(screen.components(separatedBy: "storedInk = ").count - 1, 1, "only the watch writes it")
        let sheet = try Self.flatCode("Sources/TegakiCalendar/Views/PaywallSheet.swift")
        assertCode(sheet, [
            "private var snapshot: StoreSnapshot { store.snapshot }",
            "private var reader: ReadOnlyReader? { ReadOnlyReader(snapshot) }",
            "Text(Self.lead(reason, reader: reader, holdsInk: holdsInk))",
            "PaywallTable(note: eligible ? Self.trialNote : nil)",
            "if !Self.leadSaysKept(reader, holdsInk: holdsInk) { Text(Self.keptAfter)",
            // Which pieces stand there, and in which order: `PaywallSheetTests`.
            "ForEach(Self.pieces(reader: reader, hasPrices: !offers.isEmpty), id: \\.self) { piece in view(piece) }",
            "case .trialLine: trialLineView", "case .manage: manageButton", "case .reload: reloadButton", "case .buy: cta", "case .price: priceLines", "case .links: linkRows",
            "case .feeReason: feeReasonText", "case .disclosure: disclosureText", "Text(Self.afterLine(offer, eligible: eligible))", "Text(Self.feeReason)",
            "Divider() Text(Self.disclosure(eligible: eligible))", // a line parts the developer's reason from Apple's terms
            ".disabled(!Self.canBuy(hasPrice: selectedOffer != nil, phase: snapshot.phase))",
            "Button { Task { await store.refresh(reason: .paywall) } } label: { Group { if isLoadingProducts {",
            // Apple's sheet: `PaywallSheetTests`.
            ".manageSubscriptionsSheet(isPresented: $showManage)", ".modifier(ClosingWhenEditingIsBack(canEdit: snapshot.access.canEdit, appleSheetIsUp: showManage, onClose: onClose))",
            "Task { await store.restore() }", "openURL(LegalLinks.terms(for: L.language))", "openURL(LegalLinks.privacy(for: L.language))", "openURL(LegalLinks.appleEULA)",
        ])
        let settings = try Self.flatCode("Sources/TegakiCalendar/Views/SettingsScreen.swift")
        assertCode(settings, [
            "private var access: AccessState { store.snapshot.accessForWords }",
            "if ReadOnlyReader(store.snapshot) == .unchecked { Button(PaywallSheet.reloadTitle) { Task { await store.refresh(reason: .check) } }",
            "if let message = store.snapshot.message { Text(StoreStrings.text(for: message, access: access)) .foregroundStyle(Self.isFailure(message)",
        ])
    }
}
