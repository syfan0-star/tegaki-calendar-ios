import Access
import Layout
import StoreKit
import SwiftUI
import UIKit

/// Why the paywall is up (M5_CONTRACT §4.1): the lead sentence depends on it.
enum PaywallReason: Equatable {
    /// Once after the onboarding, when the first refresh confirmed there is no subscription (M5-33).
    case firstLaunch
    /// A gated operation was tried (once per session; later tries are a toast, §4.2).
    case blocked(GatedAction)
    /// 設定 › 購入 › 「購読する」
    case settings
    /// The 「閲覧専用」 badge, or the compact notice row under the header.
    case badge
}

/// The purchase sheet (M5_CONTRACT §4.1, D4; DESIGN §2.9 / §7.3 / §7.5; review guideline 3.1.2):
/// the app's name and one sentence, three features, the two plans (年額 on top, selected, 「おすすめ」,
/// 「月あたり ¥200・4 か月分お得」), the trial line, the CTA, the price after the trial, Apple's
/// auto-renewal disclosure (the billing moment differs with the trial eligibility), 「購入を復元」 /
/// 「利用規約」 / 「プライバシーポリシー」 / the standard EULA, and 「あとで」. Everything it shows comes from
/// `store.snapshot`; prices are always StoreKit's `displayPrice` (the fixed 「¥2,400」 lives in the
/// screenshot mode's `StoreModel.screenshotDemo` only). The words are static pure functions so
/// `PaywallSheetTests` can pin them (§7.6).
struct PaywallSheet: View {
    @ObservedObject var store: StoreModel
    var reason: PaywallReason = .settings
    /// 1.4 (docs/M7D_CONTRACT.md §2.1, §4.4): the window's size (the root view's, with its safe area) the sheet is shown in.
    /// nil (the default) keeps 1.3's idiom branch exactly; with a size `WindowClass.usesFormSheet` decides (`usesFormSheet`).
    var windowSize: CGSize? = nil
    /// 「あとで」・スワイプ・購入成功の後
    var onClose: () -> Void

    @State private var selected: Plan = .yearly
    /// 〔サブスクリプションを管理〕 while the payment failed (`.manageSubscriptionsSheet`, M5-21).
    @State private var showManage = false
    @Environment(\.openURL) private var openURL

    // MARK: - Words (pure; M5_CONTRACT §3.3, §4.1, §7.6)

    static let title = L.text("paywall.title")
    /// `.firstLaunch` / `.settings` / `.badge`
    static let intro = L.text("paywall.intro")
    /// `.blocked` (§3.3)
    static let blockedLead = L.text("paywall.blockedLead")
    /// 1.8: who can try it free reads that first (a review of 2026-12-27 took the need of a subscription for a price).
    static let blockedTrialFirst = L.plural("paywall.blockedTrialFirst", count: ProductIDs.trialDays, L.count(ProductIDs.trialDays))
    /// `access == .readOnly(.billingRetry)`, whatever the reason (§3.3)
    static let billingRetryLead = L.format("paywall.billingRetryLead", PlanText.paymentPath(language: L.language))
    /// `access == .readOnly(.revoked)` (§3.3)
    static let revokedLead = L.text("paywall.revokedLead")
    /// The three `Label` rows.
    static let features: [String] = [
        L.text("paywall.feature.ink"),
        L.text("paywall.feature.events"),
        L.text("paywall.feature.sync"),
    ]
    static let featureSymbols: [String] = ["pencil.tip", "calendar.badge.plus", "icloud"]
    /// The cards' order: 年額 on top.
    static let planOrder: [Plan] = [.yearly, .monthly]
    static let recommended = L.text("paywall.recommended")
    /// The price while `offers` is empty, and the note under the card.
    static let noPrice = "—"
    static let noPriceNote = L.text("paywall.noPriceNote")
    static let reloadTitle = L.text("paywall.reload")
    static let restoreTitle = L.text("paywall.restore")
    static let termsTitle = L.text("paywall.terms")
    static let privacyTitle = L.text("paywall.privacy")
    static let laterTitle = L.text("paywall.later")
    static let manageTitle = L.text("paywall.manage")
    /// The bold start of the eligible trial line.
    static let trialLead = L.plural("paywall.trialLead", count: ProductIDs.trialDays, L.count(ProductIDs.trialDays))
    static let trialRest = L.text("paywall.trialRest")
    /// M5-17
    static let trialIneligible = L.text("paywall.trialIneligible")

    /// The lead sentence. `readOnlyReason` `.billingRetry` / `.revoked` win over `reason` (§3.3).
    static func lead(_ reason: PaywallReason, eligible: Bool, readOnlyReason: ReadOnlyReason? = nil) -> String {
        switch readOnlyReason {
        case .billingRetry:
            return billingRetryLead
        case .revoked:
            return revokedLead
        case .notSubscribed, .expired, .unknown, .none:
            break
        }
        switch reason {
        case .blocked:
            return eligible && !MUT("RF-137") ? blockedTrialFirst : blockedLead
        case .firstLaunch, .settings, .badge:
            return intro
        }
    }

    /// 「14 日間無料で試す」 / 「購入する」
    static func ctaTitle(eligible: Bool) -> String {
        eligible ? L.plural("paywall.cta.trial", count: ProductIDs.trialDays, L.count(ProductIDs.trialDays)) : L.text("paywall.cta.buy")
    }

    static func trialLine(eligible: Bool) -> String {
        eligible ? trialLead + trialRest : trialIneligible
    }

    /// 「¥2,400/年」「¥300/月」
    static func priceLine(_ offer: PlanOffer) -> String {
        offer.displayPrice + PlanText.perPeriod(offer.plan, language: L.language)
    }

    /// 「月あたり ¥200・4 か月分お得」; 「月あたり ¥200」 alone when there is nothing to save (or no
    /// monthly price); nil when the yearly offer carries no per-month price either.
    static func yearlyNote(_ yearly: PlanOffer, monthly: PlanOffer?) -> String? {
        var savings: String?
        if let monthly {
            savings = PlanText.savingsText(months: PlanText.savingsMonths(monthly: monthly.price, yearly: yearly.price), language: L.language)
        }
        switch (yearly.perMonthDisplayPrice, savings) {
        case let (perMonth?, savings?):
            return L.format("paywall.yearlyNote.both", perMonth, savings)
        case let (perMonth?, nil):
            return L.format("paywall.yearlyNote.perMonth", perMonth)
        case let (nil, savings):
            return savings
        }
    }

    /// 「試用後は ¥2,400/年。いつでも解約できます。」 / 「¥2,400/年。自動更新です。いつでも解約できます。」
    static func afterLine(_ offer: PlanOffer, eligible: Bool) -> String {
        eligible
            ? L.format("paywall.after.trial", priceLine(offer))
            : L.format("paywall.after.paid", priceLine(offer))
    }

    /// Apple's auto-renewal disclosure. The billing moment is told apart by the trial eligibility:
    /// 「購入の確認時に請求」 to an eligible person would contradict the trial line (3.1.2 and 景表法).
    static func disclosure(eligible: Bool) -> String {
        let path = PlanText.cancelPath(language: L.language)
        return eligible ? L.format("paywall.disclosure.trial", path) : L.format("paywall.disclosure.paid", path)
    }

    /// The note under a plan's card: the yearly's 「月あたり ¥200・4 か月分お得」, or 「価格を取得できません」
    /// while there is no offer; nothing under a priced monthly card.
    static func cardNote(_ plan: Plan, offer: PlanOffer?, monthly: PlanOffer?) -> String? {
        guard let offer else { return noPriceNote }
        return plan == .yearly ? yearlyNote(offer, monthly: monthly) : nil
    }

    /// `.purchased` / `.restored` close the sheet (the owner toasts them); everything else is shown
    /// under the CTA.
    static func showsInSheet(_ message: StoreMessage) -> Bool {
        switch message {
        case .purchased, .restored: return false
        case .nothingToRestore, .pending, .productsUnavailable, .failed: return true
        }
    }

    /// Red under the CTA.
    static func isFailure(_ message: StoreMessage) -> Bool {
        if case .failed = message { return true }
        return false
    }

    // MARK: - Derived

    private var snapshot: StoreSnapshot { store.snapshot }
    private var offers: [PlanOffer] { snapshot.offers }

    private func offer(for plan: Plan) -> PlanOffer? {
        offers.first { $0.plan == plan }
    }

    private var selectedOffer: PlanOffer? { offer(for: selected) }

    /// The selected offer's eligibility (the group's, so both plans agree). Unknown while there is
    /// no price: false, which never advertises a trial that cannot be confirmed (the CTA is
    /// disabled then anyway; 「再読み込み」 fetches the prices).
    private var eligible: Bool {
        selectedOffer?.isEligibleForIntroOffer ?? offers.first?.isEligibleForIntroOffer ?? false
    }

    private var readOnlyReason: ReadOnlyReason? {
        if case .readOnly(let reason) = snapshot.access { return reason }
        return nil
    }

    private var isBillingRetry: Bool { readOnlyReason == .billingRetry }

    private var isPurchasing: Bool {
        if case .purchasing = snapshot.phase { return true }
        return false
    }

    private var isRestoring: Bool { snapshot.phase == .restoring }
    private var isLoadingProducts: Bool { snapshot.phase == .loadingProducts }
    /// A purchase or a restore is running: no second tap anywhere.
    private var isBusy: Bool { isPurchasing || isRestoring }

    // MARK: - Body

    var body: some View {
        // 1.4 (§4.4): by the window's size when the screen passes it, else by the idiom as in 1.3.
        let isPhone = UIDevice.current.userInterfaceIdiom == .phone
        if !Self.usesFormSheet(isPhone: isPhone, windowSize: windowSize) {
            // iPhone: full height. iPad: the standard form sheet.
            content.presentationDetents([.large])
        } else if #available(iOS 18.0, *) {
            // iPad: the form sheet's width, the content's height (clamped to the screen). iOS 17's fixed
            // form sheet (≈ 650 pt on the 13-inch) leaves the EULA row and the bottom 「あとで」 below the
            // fold (CI run 38958098578); on iOS 17 the sheet still scrolls to them.
            content.presentationSizing(.form.fitted(horizontal: false, vertical: true))
        } else {
            content
        }
    }

    /// 1.4 (docs/M7D_CONTRACT.md §2.1, §4.4, §4.1 row 5): whether the sheet is the form sheet (else `.large`). Without a
    /// window size (nil) it is 1.3's branch exactly: every idiom but the phone. With one, `WindowClass.usesFormSheet`: every
    /// idiom but the phone still (an iPad, an iPad app on a Mac: 1.3's form sheet), and a phone's window only when it is wide
    /// and `WindowClass.formSheetOnWide` (false until §4.4's shots of the Duo's inner screen decide it), so every phone
    /// window, the Duo's two screens included, keeps 1.3's `.large` by default.
    static func usesFormSheet(isPhone: Bool, windowSize: CGSize?) -> Bool {
        guard let windowSize else { return !isPhone }
        return WindowClass.usesFormSheet(isPad: !isPhone, windowSize: windowSize)
    }

    /// The fitted sheet takes the content's ideal height, and a `NavigationStack` or a `ScrollView`
    /// reports a tiny one (the sheet collapsed to the 「あとで」 bar and the title in CI run 38965068987).
    /// So the column is laid out bare whenever it fits, and only a sheet that is shorter than the
    /// column (an iPhone, iOS 17's fixed form sheet, a landscape iPad) wraps it in a scroll view.
    /// 「あとで」 sits in a plain top bar instead of a navigation bar for the same reason.
    private var content: some View {
        ViewThatFits(in: .vertical) {
            page
            ScrollView {
                page
            }
        }
        .presentationDragIndicator(.visible)
        .manageSubscriptionsSheet(isPresented: $showManage)
        .onChange(of: snapshot.message) { messageChanged() }
        .onDisappear { store.clearMessage() }
    }

    /// The one column: the 「あとで」 bar, then §4.1's 1–10.
    private var page: some View {
        VStack(alignment: .leading, spacing: 16) {
            topBar
            Text(Self.title)
                .font(.title.weight(.semibold))
                .accessibilityAddTraits(.isHeader)
            Text(Self.lead(reason, eligible: eligible, readOnlyReason: readOnlyReason))
            featureList
            planCards
            if !offers.isEmpty {
                trialLineView
            }
            if isBillingRetry {
                // Paying again would not fix a failed payment: send the person to Apple's screen.
                manageButton
            }
            cta
            if offers.isEmpty {
                reloadButton
            }
            messageLine
            if let offer = selectedOffer {
                Text(Self.afterLine(offer, eligible: eligible))
                    .font(.footnote)
            }
            Text(Self.disclosure(eligible: eligible))
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityIdentifier("paywall.disclosure")
            linkRows
            Button(Self.laterTitle, action: onClose)
                .frame(maxWidth: .infinity)
                .padding(.top, 4)
                .accessibilityIdentifier("paywall.laterBottom")
        }
        .padding([.horizontal, .bottom], 20)
        .padding(.top, 14) // below the drag indicator
    }

    /// 「あとで」 at the top left, where the navigation bar's cancel button used to be.
    private var topBar: some View {
        HStack {
            Button(Self.laterTitle, action: onClose)
            Spacer()
        }
    }

    // MARK: - Pieces

    private var featureList: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(Array(Self.features.enumerated()), id: \.offset) { item in
                Label(item.element, systemImage: Self.featureSymbols[item.offset])
            }
        }
        .font(.subheadline)
    }

    private var planCards: some View {
        VStack(spacing: 10) {
            ForEach(Self.planOrder, id: \.self) { plan in
                planCard(plan)
            }
        }
        .padding(.top, 6) // room for the 「おすすめ」 tag above the first card
    }

    /// One plan: the name left, the price right (「—」 without a price), the note under it, the
    /// accent border while selected, the 「おすすめ」 tag on the yearly card.
    private func planCard(_ plan: Plan) -> some View {
        let offer = offer(for: plan)
        let isSelected = selected == plan
        let price = offer.map(Self.priceLine) ?? Self.noPrice
        return Button {
            selected = plan
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline) {
                    Text(PlanText.name(plan, language: L.language))
                        .font(.headline)
                    Spacer()
                    Text(price)
                        .font(.headline)
                }
                if let note = Self.cardNote(plan, offer: offer, monthly: self.offer(for: .monthly)) {
                    Text(note)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color(uiColor: .secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(isSelected ? Color.accentColor : Color.primary.opacity(0.1), lineWidth: isSelected ? 2 : 1)
            )
            .overlay(alignment: .topTrailing) {
                if plan == .yearly {
                    Text(Self.recommended)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Color.accentColor))
                        .offset(x: -10, y: -9)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(PlanText.name(plan, language: L.language) + " " + price)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    @ViewBuilder
    private var trialLineView: some View {
        if eligible {
            (Text(Self.trialLead).fontWeight(.semibold) + Text(Self.trialRest))
                .font(.footnote)
        } else {
            Text(Self.trialIneligible)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private var manageButton: some View {
        Button(Self.manageTitle) {
            guard !ScreenshotMode.isActive else { return }
            showManage = true
        }
        .buttonStyle(.bordered)
        .frame(maxWidth: .infinity)
    }

    /// 「14 日間無料で試す」 / 「購入する」; a spinner while purchasing; disabled without prices.
    private var cta: some View {
        Button {
            Task { await store.purchase(selected) }
        } label: {
            Group {
                if isPurchasing {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text(Self.ctaTitle(eligible: eligible))
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 24)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .disabled(offers.isEmpty || isBusy)
    }

    /// Shown while there are no prices: `refresh(reason: .paywall)` is the one path that may set
    /// `.productsUnavailable` (§2.4).
    private var reloadButton: some View {
        Button {
            Task { await store.refresh(reason: .paywall) }
        } label: {
            Group {
                if isLoadingProducts {
                    ProgressView()
                } else {
                    Text(Self.reloadTitle)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
        .disabled(isLoadingProducts)
    }

    /// `.failed` in red, `.pending` / `.nothingToRestore` / `.productsUnavailable` in grey (§2.5).
    @ViewBuilder
    private var messageLine: some View {
        if let message = snapshot.message, Self.showsInSheet(message) {
            Text(StoreStrings.text(for: message, access: snapshot.access))
                .font(.footnote)
                .foregroundStyle(Self.isFailure(message) ? Color.red : Color.secondary)
                .accessibilityAddTraits(.isStaticText)
        }
    }

    /// 〔購入を復元〕／〔利用規約〕／〔プライバシーポリシー〕, then 〔使用許諾契約（Apple 標準 EULA）〕 (M5-8).
    private var linkRows: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 16) {
                Button {
                    Task { await store.restore() }
                } label: {
                    if isRestoring {
                        ProgressView()
                            .controlSize(.small)
                    } else {
                        Text(Self.restoreTitle)
                    }
                }
                .disabled(isBusy)
                .accessibilityIdentifier("paywall.restore")
                Button(Self.termsTitle) { openURL(LegalLinks.terms(for: L.language)) }
                    .accessibilityIdentifier("paywall.terms")
                Button(Self.privacyTitle) { openURL(LegalLinks.privacy(for: L.language)) }
                    .accessibilityIdentifier("paywall.privacy")
            }
            Button(LegalLinks.appleEULATitle(L.language)) { openURL(LegalLinks.appleEULA) }
                .accessibilityIdentifier("paywall.eula")
        }
        .font(.footnote)
        .buttonStyle(.borderless)
    }

    // MARK: - Messages

    /// A success closes the sheet; the owner shows the toast (§4.1).
    private func messageChanged() {
        guard let message = snapshot.message, !Self.showsInSheet(message) else { return }
        onClose()
    }
}
