import Access
import DayKit
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// The paywall's words (M5_CONTRACT §4.1 / §7.6): the lead per reason and read-only reason, the CTA,
/// the trial line, the price lines, the yearly note, the price after the trial, Apple's disclosure in
/// both eligibility branches, and the notes (the table: `PaywallTableTests`). The prices are the screenshot mode's fixed
/// `StoreStrings.demo*` (the real sheet shows StoreKit's `displayPrice`, whose yen sign may be the
/// full-width 「￥」 on a device).
@MainActor
final class PaywallSheetTests: XCTestCase {
    private let yearly = PlanOffer(
        plan: .yearly,
        displayPrice: StoreStrings.demoYearlyPrice,
        price: 2400,
        isEligibleForIntroOffer: true,
        introDays: ProductIDs.trialDays,
        perMonthDisplayPrice: StoreStrings.demoPerMonthPrice
    )
    private let monthly = PlanOffer(
        plan: .monthly,
        displayPrice: StoreStrings.demoMonthlyPrice,
        price: 300,
        isEligibleForIntroOffer: true,
        introDays: ProductIDs.trialDays,
        perMonthDisplayPrice: nil
    )

    /// The numbers of a US storefront on the yearly card (§7.2; the session test `testUSStorefrontPrices`
    /// needs a working StoreKit test environment, this one does not): the prices are StoreKit's words,
    /// the months to save come from the prices (floor(12 − 14.99 / 1.99) = 4).
    func testUSPricesOnTheYearlyNote() {
        let usYearly = PlanOffer(plan: .yearly, displayPrice: "$14.99", price: Decimal(string: "14.99")!, isEligibleForIntroOffer: true,
                                 introDays: ProductIDs.trialDays, perMonthDisplayPrice: "$1.25")
        let usMonthly = PlanOffer(plan: .monthly, displayPrice: "$1.99", price: Decimal(string: "1.99")!, isEligibleForIntroOffer: true,
                                  introDays: ProductIDs.trialDays, perMonthDisplayPrice: nil)
        XCTAssertEqual(PaywallSheet.yearlyNote(usYearly, monthly: usMonthly), "月あたり $1.25・4 か月分お得")
        XCTAssertEqual(PaywallSheet.priceLine(usYearly), "$14.99/年")
        XCTAssertEqual(PaywallSheet.priceLine(usMonthly), "$1.99/月")
    }

    func testCtaTitle() {
        XCTAssertEqual(PaywallSheet.ctaTitle(eligible: true), "14 日間無料で試す")
        XCTAssertEqual(PaywallSheet.ctaTitle(eligible: false), "購入する")
    }

    func testTrialLine() {
        let eligible = PaywallSheet.trialLine(eligible: true)
        XCTAssertTrue(eligible.hasPrefix("14 日間無料でお試し。"), eligible)
        XCTAssertEqual(eligible, "14 日間無料でお試し。試用期間が終わると自動的に有料になります。お試しの終わる 24 時間前までに解約すれば、料金はかかりません。")
        XCTAssertEqual(PaywallSheet.trialLead + PaywallSheet.trialRest, eligible, "the view bolds the lead and appends the rest")
        XCTAssertEqual(PaywallSheet.trialLine(eligible: false), "無料のお試しは、1 つの Apple Account につき 1 回です。")
    }

    func testPriceLine() {
        XCTAssertEqual(PaywallSheet.priceLine(yearly), "\(StoreStrings.demoYearlyPrice)/年")
        XCTAssertEqual(PaywallSheet.priceLine(monthly), "\(StoreStrings.demoMonthlyPrice)/月")
        XCTAssertEqual(PaywallSheet.priceLine(yearly), "¥2,400/年")
        XCTAssertEqual(PaywallSheet.priceLine(monthly), "¥300/月")
        // The device's string is used as it is (a full-width yen sign stays).
        var device = yearly
        device.displayPrice = "￥2,400"
        XCTAssertEqual(PaywallSheet.priceLine(device), "￥2,400/年")
    }

    func testYearlyNote() {
        let note = PaywallSheet.yearlyNote(yearly, monthly: monthly)
        XCTAssertEqual(note, "月あたり \(StoreStrings.demoPerMonthPrice)・4 か月分お得")
        XCTAssertTrue(note?.contains(StoreStrings.demoPerMonthPrice) ?? false)
        XCTAssertTrue(note?.contains("4 か月分お得") ?? false)
        XCTAssertTrue(note?.contains(PlanText.yearlyBadge) ?? false, "the same words as the photo's fixed badge")
        // Without a monthly price only the per-month part; a yearly that saves nothing: the same.
        XCTAssertEqual(PaywallSheet.yearlyNote(yearly, monthly: nil), "月あたり \(StoreStrings.demoPerMonthPrice)")
        var dear = yearly
        dear.price = 3600
        XCTAssertEqual(PaywallSheet.yearlyNote(dear, monthly: monthly), "月あたり \(StoreStrings.demoPerMonthPrice)")
        // ¥2,300 (M5-7): still 「4 か月分お得」 (2300 / 300 = 7.67 → 12 − 7.67 → 4).
        var cheaper = yearly
        cheaper.price = 2300
        XCTAssertEqual(PaywallSheet.yearlyNote(cheaper, monthly: monthly), "月あたり \(StoreStrings.demoPerMonthPrice)・4 か月分お得")
        // No per-month price from StoreKit: the savings alone; nothing at all → nil.
        var bare = yearly
        bare.perMonthDisplayPrice = nil
        XCTAssertEqual(PaywallSheet.yearlyNote(bare, monthly: monthly), "4 か月分お得")
        bare.price = 3600
        XCTAssertNil(PaywallSheet.yearlyNote(bare, monthly: monthly))
    }

    func testAfterLine() {
        XCTAssertEqual(PaywallSheet.afterLine(yearly, eligible: true), "試用後は ¥2,400/年。いつでも解約できます。")
        XCTAssertEqual(PaywallSheet.afterLine(yearly, eligible: false), "¥2,400/年。自動更新です。いつでも解約できます。")
        XCTAssertEqual(PaywallSheet.afterLine(monthly, eligible: true), "試用後は ¥300/月。いつでも解約できます。")
        XCTAssertEqual(PaywallSheet.afterLine(monthly, eligible: false), "¥300/月。自動更新です。いつでも解約できます。")
    }

    /// The billing moment follows the eligibility (3.1.2 and 景表法): the eligible text never says
    /// 「購入の確認時」, the ineligible one never says 「無料試用の終了時」.
    func testDisclosure() {
        let eligible = PaywallSheet.disclosure(eligible: true)
        let ineligible = PaywallSheet.disclosure(eligible: false)
        XCTAssertTrue(eligible.contains("料金は無料試用の終了時に請求されます。"), eligible)
        XCTAssertFalse(eligible.contains("購入の確認時"), eligible)
        XCTAssertTrue(ineligible.contains("料金は購入の確認時に請求されます。"), ineligible)
        XCTAssertFalse(ineligible.contains("無料試用の終了時"), ineligible)
        for text in [eligible, ineligible] {
            XCTAssertTrue(text.contains("24 時間前"), text)
            XCTAssertTrue(text.contains("自動更新"), text)
            XCTAssertTrue(text.contains("Apple Account"), text)
            XCTAssertTrue(text.contains("サブスクリプション"), text)
            XCTAssertTrue(text.contains(PlanText.cancelPath), "the short in-app cancel path (M5-29)")
            XCTAssertFalse(text.contains("Apple ID"), "no iPadOS 17 parenthesis in the app (M5-29)")
            XCTAssertTrue(text.hasPrefix("サブスクリプションは自動更新です。"), text)
            XCTAssertTrue(text.hasSuffix("解約しても、支払い済みの期間が終わるまで使えます。"), text)
        }
    }

    func testTitleAndPlanOrder() {
        XCTAssertEqual(PaywallSheet.title, "てがきカレンダー")
        XCTAssertEqual(PaywallSheet.planOrder, [.yearly, .monthly], "年額 on top")
    }

    /// 1.9: in the corner of the table: the free days are not its column 「無料」; under the price: what stays after a cancellation.
    func testTheNotes() {
        XCTAssertEqual(PaywallSheet.trialNote, "お試し中は、すべて使えます。")
        XCTAssertEqual(PaywallSheet.keptAfter, "やめた後も、書いた手書きは残ります。")
        // Not twice on one sheet: the lead of who had it says it already.
        for reader in ReadOnlyReader.allCases {
            XCTAssertEqual(PaywallSheet.leadSaysKept(reader, holdsInk: true), PaywallSheet.lead(.badge, reader: reader, holdsInk: true).contains("残っています"), "\(reader)")
            XCTAssertFalse(PaywallSheet.leadSaysKept(reader, holdsInk: false), "\(reader)")
            XCTAssertFalse(PaywallSheet.lead(.badge, reader: reader, holdsInk: false).contains("残っています"), "\(reader): there is none here")
        }
        XCTAssertTrue(PaywallSheet.leadSaysKept(.had, holdsInk: true))
        XCTAssertTrue(PaywallSheet.leadSaysKept(.refunded, holdsInk: true))
    }

    /// 1.9, by the developer's own words: why it is a subscription. It is said once, promises nothing, and is not Apple's text.
    func testTheReasonForTheSubscription() {
        XCTAssertEqual(PaywallSheet.feeReason, "購読の料金は、新しい iOS への対応と、改善を続けるために使っています。買い切りにしていないのは、そのためです。")
        for eligible in [true, false] { XCTAssertFalse(PaywallSheet.disclosure(eligible: eligible).contains("買い切り")) }
    }

    func testLead() {
        // A refused operation: the free days first (1.8) for who still has them, the need alone for the others.
        let blocked = PaywallSheet.lead(.blocked(.draw), reader: .canTry, holdsInk: false)
        XCTAssertEqual(blocked, "最初の 14 日間は無料です。お試しを始めると、書く・消す・予定を作ることができます。")
        XCTAssertEqual(PaywallSheet.lead(.blocked(.createEvent), reader: .other, holdsInk: false), "書く・消す・予定を作るには購読が必要です。")
        // The other reasons: the one-sentence introduction, also for a subscriber (nil).
        for reason in [PaywallReason.firstLaunch, .settings, .badge] {
            for reader in [ReadOnlyReader.canTry, .other, nil] {
                XCTAssertEqual(PaywallSheet.lead(reason, reader: reader, holdsInk: true), "iPad と iPhone のカレンダーの上に、Apple Pencil や指で自由に書ける手帳です。", "\(reason)")
            }
        }
        // The payment problem, the refund and the unanswered check win over every reason.
        for reason in [PaywallReason.blocked(.draw), .blocked(.webImport), .badge, .settings, .firstLaunch] {
            let billing = PaywallSheet.lead(reason, reader: .paymentProblem, holdsInk: true)
            XCTAssertTrue(billing.contains("お支払いに問題"), billing)
            XCTAssertTrue(billing.contains(PlanText.paymentPath), billing)
            // 1.9: seeing and exporting still work after a refund, and the handwriting is named only where there is some.
            XCTAssertEqual(PaywallSheet.lead(reason, reader: .refunded, holdsInk: true), "購入が返金または取り消されました。書いた手書きは残っています。続きを書くには、購読をお選びください。")
            XCTAssertEqual(PaywallSheet.lead(reason, reader: .refunded, holdsInk: false), "購入が返金または取り消されました。書く・消す・予定を作るには購読が必要です。")
            for ink in [true, false] {
                XCTAssertEqual(PaywallSheet.lead(reason, reader: .unchecked, holdsInk: ink), "購入の状態を確認できていません。インターネットにつながる所でアプリを開き直すと、もう一度確認します。")
            }
        }
    }

    /// 1.9: who had it (the trial or the subscription ended) reads first that nothing is lost, wherever the sheet was opened
    /// from; but only while this device holds handwriting, and nobody else does.
    func testLeadOfWhoHadIt() {
        let kept = "書いた手書きは、このまま残っています。続きを書くには、購読をお選びください。"
        for reason in [PaywallReason.blocked(.draw), .blocked(.createEvent), .badge, .settings, .firstLaunch] {
            XCTAssertEqual(PaywallSheet.lead(reason, reader: .had, holdsInk: true), kept, "\(reason)")
            for other in ReadOnlyReader.allCases where other != .had { XCTAssertNotEqual(PaywallSheet.lead(reason, reader: other, holdsInk: true), kept, "\(other)") }
        }
        // No handwriting here (reinstalled, a second device, nothing came back from iCloud): nobody is told it is.
        XCTAssertEqual(PaywallSheet.lead(.blocked(.draw), reader: .had, holdsInk: false), PaywallSheet.blockedLead)
        XCTAssertEqual(PaywallSheet.lead(.badge, reader: .had, holdsInk: false), PaywallSheet.intro)
    }

    func testCardNoteAndMessages() {
        XCTAssertEqual(PaywallSheet.cardNote(.yearly, offer: yearly, monthly: monthly), "月あたり ¥200・4 か月分お得")
        XCTAssertNil(PaywallSheet.cardNote(.monthly, offer: monthly, monthly: monthly), "nothing under a priced monthly card")
        XCTAssertEqual(PaywallSheet.cardNote(.yearly, offer: nil, monthly: nil), "価格を取得できません")
        XCTAssertEqual(PaywallSheet.cardNote(.monthly, offer: nil, monthly: nil), "価格を取得できません")
        XCTAssertEqual(PaywallSheet.noPrice, "—")
        // A success closes the sheet (the owner toasts it); the rest is shown under the CTA, failures in red.
        XCTAssertFalse(PaywallSheet.showsInSheet(.purchased(.yearly)))
        XCTAssertFalse(PaywallSheet.showsInSheet(.restored))
        XCTAssertTrue(PaywallSheet.showsInSheet(.pending))
        XCTAssertTrue(PaywallSheet.showsInSheet(.nothingToRestore))
        XCTAssertTrue(PaywallSheet.showsInSheet(.productsUnavailable))
        XCTAssertTrue(PaywallSheet.showsInSheet(.failed(StoreStrings.offline)))
        XCTAssertTrue(PaywallSheet.showsInSheet(.unanswered))
        XCTAssertTrue(PaywallSheet.isFailure(.failed(StoreStrings.unverified)))
        XCTAssertTrue(PaywallSheet.isFailure(.unanswered))
        XCTAssertFalse(PaywallSheet.isFailure(.pending))
        XCTAssertFalse(PaywallSheet.isFailure(.productsUnavailable))
        XCTAssertEqual(PaywallSheet.laterTitle, "あとで")
        XCTAssertEqual(PaywallSheet.restoreTitle, "購入を復元")
        XCTAssertEqual(PaywallSheet.reloadTitle, "再読み込み")
        XCTAssertEqual(PaywallSheet.manageTitle, "サブスクリプションを管理")
    }

    // MARK: - The column

    /// What stands on the sheet in every state, and where: nothing twice, the price, the trial line and the links always there with
    /// the prices, 「再読み込み」 before the buy button only for who may be paying already.
    func testThePiecesOfTheColumn() {
        typealias Piece = PaywallSheet.Piece
        for reader in [nil] + ReadOnlyReader.allCases.map(Optional.some) {
            for hasPrices in [true, false] {
                let pieces = PaywallSheet.pieces(reader: reader, hasPrices: hasPrices), state = "\(String(describing: reader)), prices \(hasPrices)"
                XCTAssertEqual(pieces.count, Set(pieces).count, "\(state): nothing twice")
                func at(_ piece: Piece) -> Int { pieces.firstIndex(of: piece) ?? -1 }
                let order: [Piece] = [.bar, .lead, .table, .plans, .buy, .message, .feeReason, .disclosure, .links, .later]
                XCTAssertFalse(order.map(at).contains(-1), "\(state): always there")
                XCTAssertEqual(order.map(at), order.map(at).sorted(), state)
                XCTAssertEqual(pieces.contains(.trialLine), hasPrices, state)
                XCTAssertEqual(pieces.contains(.price), hasPrices, state)
                if hasPrices {
                    XCTAssertEqual(at(.trialLine), at(.plans) + 1, "\(state): what the trial turns into is read before the button")
                    XCTAssertEqual(at(.price), at(.message) + 1, state)
                }
                XCTAssertEqual(pieces.contains(.manage), reader == .paymentProblem, state)
                if reader == .paymentProblem { XCTAssertEqual(at(.manage), at(.buy) - 1, state) }
                XCTAssertEqual(pieces.contains(.reload), reader == .unchecked || !hasPrices, state)
                if pieces.contains(.reload) { XCTAssertEqual(at(.reload), at(.buy) + (reader == .unchecked ? -1 : 1), state) }
            }
        }
    }

    /// Every piece is drawn: it takes its height in the column (the message only when there is one).
    func testEveryPieceIsDrawn() {
        let sheet = PaywallSheet(store: .screenshotDemo(access: .readOnly(.notSubscribed)), reason: .badge, onClose: {})
        for piece in PaywallSheet.Piece.allCases {
            let height = UIHostingController(rootView: VStack { sheet.view(piece) }).sizeThatFits(in: CGSize(width: 335, height: 5_000)).height
            if piece == .message { XCTAssertEqual(height, 0, "no message") } else { XCTAssertGreaterThan(height, 12, "\(piece)") }
        }
        // The two rows of links: the restore, the terms, the privacy policy, and Apple's EULA under them.
        XCTAssertGreaterThan(UIHostingController(rootView: sheet.view(.links)).sizeThatFits(in: CGSize(width: 335, height: 5_000)).height, 36)
    }

    /// The buy button needs a price to agree to: by the rule, and by the colour of the button on the sheet itself.
    func testTheBuyButtonNeedsAPrice() async throws {
        for phase in [StorePhase.idle, .loadingProducts] {
            XCTAssertTrue(PaywallSheet.canBuy(hasPrice: true, phase: phase))
            XCTAssertFalse(PaywallSheet.canBuy(hasPrice: false, phase: phase))
        }
        for phase in [StorePhase.purchasing(.yearly), .restoring] { XCTAssertFalse(PaywallSheet.canBuy(hasPrice: true, phase: phase), "\(phase): no second tap") }
        // Both prices; none; and only the monthly one, while the yearly card is the selected one.
        for (products, enabled) in [(FakeStoreClient.demoProducts, true), ([], false), ([FakeStoreClient.product(.monthly)], false)] {
            let client = FakeStoreClient()
            client.productsResult = .success(products)
            let store = StoreModel(client: client, cache: MemoryAccessCache(), now: { Date(timeIntervalSince1970: 1_760_000_000) })
            await store.refresh()
            let button = try await blueButton(PaywallSheet(store: store, reason: .badge, onClose: {}), width: 375, height: 700, expected: enabled)
            XCTAssertEqual(button != nil, enabled, "\(products.count) prices")
        }
    }

    /// The buy button is on the first screen of an iPhone's sheet up to the largest of the ordinary text sizes, as in 1.8: 637 pt of an
    /// iPhone SE, the lowest, and 780 of an iPhone 17; there at the first accessibility size too. In Japanese, the tests' language; the
    /// other nine were measured by hand.
    func testTheBuyButtonStaysOnTheFirstScreen() async throws {
        for text in [DynamicTypeSize.large, .xLarge, .xxLarge, .xxxLarge, .accessibility1] {
            for tried in [false, true] {
                for (width, height) in [(375, 637), (402, 780)] as [(CGFloat, CGFloat)] where width == 402 || !text.isAccessibilitySize {
                    let store = StoreModel.screenshotDemo(access: .readOnly(tried ? .expired : .notSubscribed), eligible: !tried)
                    let sheet = PaywallSheet(store: store, reason: tried ? .blocked(.draw) : .firstLaunch, holdsInk: tried, onClose: {})
                    let button = try await blueButton(sheet.dynamicTypeSize(text), width: width, height: height + 40, expected: true)
                    XCTAssertLessThanOrEqual(try XCTUnwrap(button, "\(width) \(text) tried \(tried): further down").upperBound, height, "\(width) \(text) tried \(tried)")
                }
            }
        }
    }

    /// Where the blue button is in a sheet of this size, from the sheet's upper edge: the only thing at its left that is blue for more
    /// than 30 pt. (A sheet higher than its column would have it in the middle.) The first picture may come before the first drawing: it
    /// waits for what is `expected`, for two seconds.
    private func blueButton(_ sheet: some View, width: CGFloat, height: CGFloat, expected: Bool) async throws -> ClosedRange<CGFloat>? {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene), host = UIHostingController(rootView: sheet.background(Color.white))
        host.safeAreaRegions = []
        window.frame = CGRect(x: 0, y: 0, width: width, height: height)
        window.overrideUserInterfaceStyle = .light
        window.rootViewController = host
        window.isHidden = false
        defer { window.isHidden = true }
        var found: ClosedRange<CGFloat>?
        for _ in 0..<40 {
            try await Task.sleep(for: .milliseconds(50))
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            let image = UIGraphicsImageRenderer(size: window.bounds.size, format: format).image { _ in window.drawHierarchy(in: window.bounds, afterScreenUpdates: true) }
            let rows = try Self.blueRows(try XCTUnwrap(image.cgImage), x: 45)
            found = nil
            var first = -1
            for (i, row) in rows.enumerated() {
                if i == 0 || row != rows[i - 1] + 1 { first = row }
                if row - first > 30 { found = CGFloat(first)...CGFloat(row + 1) }
            }
            if (found != nil) == expected { break }
        }
        return found
    }

    // MARK: - Closing

    private func subscription(_ client: FakeStoreClient, until days: Double) {
        client.entitlements = [EntitlementInput(id: 1, productID: Plan.monthly.productID, subscriptionGroupID: FakeStoreClient.groupID, purchaseDate: Date(timeIntervalSince1970: 1_759_000_000),
                                                expirationDate: Date(timeIntervalSince1970: 1_760_000_000 + days * 86_400), revocationDate: nil, isIntroductory: false)]
    }

    /// The sheet over `store` in a window; `closed` counts how often it asks its owner to close it.
    private final class Owner {
        var closed = 0
        var window: UIWindow?
    }

    private func present(_ store: StoreModel) throws -> Owner {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let owner = Owner(), window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: PaywallSheet(store: store, reason: .blocked(.draw), onClose: { owner.closed += 1 }))
        window.isHidden = false
        window.layoutIfNeeded()
        owner.window = window
        addTeardownBlock { @MainActor in window.isHidden = true }
        return owner
    }

    private func settle(until condition: () -> Bool = { false }) async {
        for _ in 0..<60 where !condition() { try? await Task.sleep(for: .milliseconds(10)) }
    }

    /// 1.9: editing comes back while the sheet is up (「再読み込み」, a purchase on another device, the first answer after the sheet):
    /// it closes. Nothing else closes it: not an answer that leaves the app read only, not a subscription that was there already.
    func testTheSheetClosesWhenEditingComesBack() async throws {
        let offline = URLError(.notConnectedToInternet), now = Date(timeIntervalSince1970: 1_760_000_000)
        let client = FakeStoreClient()
        client.productsResult = .failure(offline)
        client.renewalsResult = .failure(offline)
        subscription(client, until: -10)
        let store = StoreModel(client: client, cache: MemoryAccessCache(AccessSnapshot(state: .subscribed(Subscription(plan: .monthly, until: now.addingTimeInterval(-10 * 86_400), willAutoRenew: true, inGrace: false)), savedAt: now)), now: { now })
        let owner = try present(store)
        await settle()
        await store.refresh(reason: .paywall)
        await settle()
        XCTAssertEqual(ReadOnlyReader(store.snapshot), .unchecked)
        XCTAssertEqual(store.snapshot.message, .productsUnavailable)
        XCTAssertEqual(owner.closed, 0, "still read only: the person reads why")
        client.productsResult = .success([FakeStoreClient.product(.yearly, eligible: false), FakeStoreClient.product(.monthly, eligible: false)])
        client.renewalsResult = .success([])
        subscription(client, until: 20)
        await store.refresh(reason: .paywall)
        await settle { owner.closed > 0 }
        XCTAssertTrue(store.snapshot.access.canEdit)
        XCTAssertGreaterThan(owner.closed, 0)

        // It ends while a sheet is up: that closes nothing, and the subscriber's sheet was not closed when it opened either.
        let second = try present(store)
        await settle()
        XCTAssertEqual(second.closed, 0, "never in the face of who had it when the sheet opened")
        await store.refresh()
        await settle()
        XCTAssertEqual(second.closed, 0, "nor by an answer that changes nothing")
        subscription(client, until: -1)
        await store.refresh()
        await settle()
        XCTAssertFalse(store.snapshot.access.canEdit)
        XCTAssertEqual(second.closed, 0)
    }

    /// Apple's sheet (「サブスクリプションを管理」) is over ours when editing comes back: ours, which would take it along, closes after it, and
    /// only then.
    func testAppleSheetIsWaitedFor() async throws {
        final class Box: ObservableObject { @Published var canEdit = false; @Published var appleSheet = false; var closed = 0 }
        struct Host: View {
            @ObservedObject var box: Box
            var body: some View { Color.clear.modifier(ClosingWhenEditingIsBack(canEdit: box.canEdit, appleSheetIsUp: box.appleSheet, onClose: { box.closed += 1 })) }
        }
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        func opened(canEdit: Bool) async -> (Box, UIWindow) {
            let box = Box(), window = UIWindow(windowScene: scene)
            box.canEdit = canEdit
            window.rootViewController = UIHostingController(rootView: Host(box: box))
            window.isHidden = false
            await settle()
            return (box, window)
        }
        let (box, window) = await opened(canEdit: false)
        defer { window.isHidden = true }
        for isUp in [true, false] {
            box.appleSheet = isUp
            await settle()
            XCTAssertEqual(box.closed, 0, "still read only: Apple's sheet comes and goes")
        }
        box.appleSheet = true
        await settle()
        box.canEdit = true
        await settle()
        XCTAssertEqual(box.closed, 0, "not under Apple's sheet")
        box.appleSheet = false
        await settle { box.closed > 0 }
        XCTAssertEqual(box.closed, 1, "after it")
        // Who had the subscription when the sheet opened looks at Apple's sheet: nothing closes.
        let (second, other) = await opened(canEdit: true)
        defer { other.isHidden = true }
        for isUp in [true, false] {
            second.appleSheet = isUp
            await settle()
        }
        XCTAssertEqual(second.closed, 0)
    }

    /// A purchase and a restore close the sheet, and what they say is still there for the owner's toast when the sheet has gone;
    /// what the sheet itself says goes with it.
    func testTheMessageAfterThePurchaseOutlivesTheSheet() async throws {
        let now = Date(timeIntervalSince1970: 1_760_000_000)
        for restoring in [false, true] {
            let client = FakeStoreClient()
            let store = StoreModel(client: client, cache: MemoryAccessCache(), now: { now })
            await store.refresh()
            let owner = try present(store)
            await settle()
            subscription(client, until: 20)
            client.purchaseResults = [.success(.success(client.entitlements[0]))]
            if restoring { await store.restore() } else { await store.purchase(.monthly) }
            await settle { owner.closed > 0 }
            XCTAssertGreaterThan(owner.closed, 0)
            owner.window?.rootViewController = UIViewController() // the sheet disappears
            await settle()
            XCTAssertEqual(store.snapshot.message, restoring ? .restored : .purchased(.monthly))
        }
        let client = FakeStoreClient(), store = StoreModel(client: client, cache: MemoryAccessCache(), now: { now })
        let owner = try present(store)
        await settle()
        await store.restore()
        await settle()
        XCTAssertEqual(store.snapshot.message, .nothingToRestore)
        XCTAssertEqual(owner.closed, 0)
        owner.window?.rootViewController = UIViewController()
        await settle { store.snapshot.message == nil }
        XCTAssertNil(store.snapshot.message, "told in the sheet, for this visit only")
    }

    /// The photo's sheet (`--screenshot-sheet paywall`, §7.5): the demo offers give exactly the lines
    /// §8-5 expects, in the trial-eligible branch.
    func testScreenshotDemoFeedsTheSheet() {
        let model = StoreModel.screenshotDemo(access: .readOnly(.notSubscribed))
        let offers = model.snapshot.offers
        XCTAssertEqual(offers.map(\.plan), [.yearly, .monthly])
        XCTAssertEqual(offers.first.map(PaywallSheet.priceLine), "¥2,400/年")
        XCTAssertEqual(offers.last.map(PaywallSheet.priceLine), "¥300/月")
        XCTAssertEqual(PaywallSheet.yearlyNote(offers[0], monthly: offers[1]), "月あたり ¥200・4 か月分お得")
        XCTAssertTrue(offers.allSatisfy(\.isEligibleForIntroOffer), "the photo shows the trial branch of the disclosure")
        XCTAssertEqual(PaywallSheet.afterLine(offers[0], eligible: true), "試用後は ¥2,400/年。いつでも解約できます。")
        XCTAssertEqual(PaywallSheet.lead(.firstLaunch, reader: ReadOnlyReader(model.snapshot), holdsInk: false), PaywallSheet.intro)
    }

    /// The app's name stands in the row of 「あとで」 up to the largest of the ordinary texts, on 335 pt (an iPhone of 375): under it,
    /// it would take 57 pt and push the buy button off the first screen.
    func testTheNameCostsNoRowOfItsOwn() {
        for text in DynamicTypeSize.allCases where !text.isAccessibilitySize {
            let bar = UIHostingController(rootView: PaywallBar {}.dynamicTypeSize(text)).sizeThatFits(in: CGSize(width: 335, height: 5_000))
            let row = UIHostingController(rootView: Button(PaywallSheet.laterTitle) {}.dynamicTypeSize(text)).sizeThatFits(in: CGSize(width: 335, height: 5_000))
            XCTAssertLessThanOrEqual(bar.height, row.height + 4, "\(text)")
            XCTAssertLessThanOrEqual(bar.width, 335.5, "\(text)")
        }
    }

    /// 「おすすめ」 never covers the price, at any text size: the picture of the yearly card is read. The price starts 12 pt below the
    /// card's border; the tag, which stands on it, ends before that; at the accessibility sizes it is a line of its own.
    func testTheTagNeverCoversThePrice() throws {
        func card(_ plan: Plan, _ text: DynamicTypeSize) -> some View {
            PaywallPlanCard(plan: plan, price: "¥2,400/年", note: nil, isSelected: false).frame(width: 335).padding(40).dynamicTypeSize(text)
        }
        func height(_ view: some View) -> CGFloat {
            UIHostingController(rootView: view).sizeThatFits(in: CGSize(width: 415, height: 5_000)).height
        }
        for text in DynamicTypeSize.allCases {
            let yearly = height(card(.yearly, text)), monthly = height(card(.monthly, text))
            let renderer = ImageRenderer(content: card(.yearly, text))
            renderer.scale = 2
            let image = try XCTUnwrap(renderer.cgImage)
            // The rows with the accent colour, in the column just inside the right end of the tag on the border, where the price is.
            let rows = try Self.blueRows(image, x: Int((40 + 335 - 10 - 5) * 2)).map { CGFloat($0) / 2 - 40 }
            if text.isAccessibilitySize {
                XCTAssertGreaterThan(yearly, monthly + 20, "\(text): a line of its own")
                XCTAssertEqual(rows, [], "\(text): nothing on the price")
                let left = try Self.blueRows(image, x: Int((40 + 14 + 6) * 2)).map { CGFloat($0) / 2 - 40 }
                XCTAssertGreaterThan(try XCTUnwrap(left.first, "\(text): a tag above the name"), 11, "\(text): inside the card")
            } else {
                let top = try XCTUnwrap(rows.first, "\(text): a tag"), bottom = try XCTUnwrap(rows.last)
                XCTAssertEqual(yearly, monthly, "\(text): the tag costs no height")
                XCTAssertLessThan(bottom, 9, "\(text)")
                XCTAssertGreaterThan(bottom, 4, "\(text): it stands on the border")
                XCTAssertLessThan(top, -4, "\(text)")
                XCTAssertGreaterThan(top, -18, "\(text): and not on the table above")
            }
        }
    }

    /// The rows (pixels) of column `x` with a strong blue.
    private static func blueRows(_ image: CGImage, x: Int) throws -> [Int] {
        let width = image.width, height = image.height
        var data = [UInt8](repeating: 0, count: width * height * 4)
        let context = try XCTUnwrap(CGContext(data: &data, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                              space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        return (0..<height).filter { let i = ($0 * width + x) * 4; return data[i + 2] > 200 && data[i] < 60 && data[i + 3] > 200 }
    }
}
