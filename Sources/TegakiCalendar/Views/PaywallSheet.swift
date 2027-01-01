import Access
import InkModel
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
/// the app's name and one sentence, what is free and what the subscription adds (1.9, `PaywallTable`), the two plans
/// (年額 on top, selected, 「おすすめ」, 「月あたり ¥200・4 か月分お得」), the trial line, the CTA, the price after the trial, Apple's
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
    /// 1.9: this device holds handwriting (`StoredInk`, or an open page): only then the sheet says that it is still here.
    var holdsInk = false
    /// 「あとで」・スワイプ・購入成功の後
    var onClose: () -> Void

    @State private var selected: Plan = .yearly
    /// 〔サブスクリプションを管理〕 while the payment failed (`.manageSubscriptionsSheet`, M5-21).
    @State private var showManage = false
    @Environment(\.openURL) private var openURL
    @Environment(\.verticalSizeClass) private var heightClass
    @Environment(\.dynamicTypeSize) private var typeSize

    // MARK: - Words (pure; M5_CONTRACT §3.3, §4.1, §7.6)

    static let title = L.text("paywall.title")
    /// `.firstLaunch` / `.settings` / `.badge`
    static let intro = L.text("paywall.intro")
    /// `.blocked` (§3.3)
    static let blockedLead = L.text("paywall.blockedLead")
    /// 1.8: who can try it free reads that first (a review of 2026-12-27 took the need of a subscription for a price).
    static let blockedTrialFirst = L.plural("paywall.blockedTrialFirst", count: ProductIDs.trialDays, L.count(ProductIDs.trialDays))
    /// 1.9: the trial or the subscription has ended, and the handwriting is on this device: that nothing is lost comes first.
    static let keptLead = L.text("paywall.keptLead")
    /// `access == .readOnly(.billingRetry)`, whatever the reason (§3.3)
    static let billingRetryLead = L.format("paywall.billingRetryLead", PlanText.paymentPath(language: L.language))
    /// `access == .readOnly(.revoked)` (§3.3); with handwriting on this device it says first that it is still here (1.9).
    static let revokedLead = L.text("paywall.revokedLead")
    static let revokedKeptLead = L.text("paywall.revokedKeptLead")
    /// 1.9: `ReadOnlyReader.unchecked`: Settings' own words. Who has paid must not read that a subscription is needed.
    static let unknownLead = PlanText.readOnlyNote(.unknown, language: L.language)
    /// In the corner of the table for who can try it free: the free days are not the column 「無料」.
    static let trialNote = L.text("paywall.table.note.trial")
    /// Under 「いつでも解約できます。」: the handwriting stays.
    static let keptAfter = L.text("paywall.after.kept")
    /// What the money of a subscription is for, in the developer's own words; apart from Apple's disclosure.
    static let feeReason = L.text("paywall.feeReason")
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

    /// The lead sentence: a payment problem, a refund, an unanswered check and an ended trial or subscription win over
    /// `reason` (§3.3; 1.9, `ReadOnlyReader`), wherever the sheet was opened from. `reader` nil: the app is not read only.
    static func lead(_ reason: PaywallReason, reader: ReadOnlyReader?, holdsInk: Bool) -> String {
        switch reader {
        case .paymentProblem: return billingRetryLead
        case .refunded: return holdsInk ? revokedKeptLead : revokedLead
        case .unchecked: return unknownLead
        case .had where holdsInk: return keptLead
        case .canTry, .had, .other, .none: break
        }
        switch reason {
        case .blocked:
            return reader == .canTry ? blockedTrialFirst : blockedLead
        case .firstLaunch, .settings, .badge:
            return intro
        }
    }

    /// 1.9: the lead says that the handwriting is still here, so the line under the price need not. After a reinstall or on a
    /// second device it may not be here (it comes back only through iCloud), and nobody is told so: `holdsInk`.
    static func leadSaysKept(_ reader: ReadOnlyReader?, holdsInk: Bool) -> Bool {
        holdsInk && (reader == .had || reader == .refunded)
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
        case .nothingToRestore, .pending, .productsUnavailable, .unanswered, .failed: return true
        }
    }

    /// Red under the CTA.
    static func isFailure(_ message: StoreMessage) -> Bool {
        if case .failed = message { return true }
        return message == .unanswered
    }

    // MARK: - The column

    /// What stands in the column. `pieces` says which of them, and in which order, for every state, so `PaywallSheetTests` can
    /// read what is there and what is not.
    enum Piece: Hashable, CaseIterable {
        case bar, lead, table, plans, trialLine, manage, reload, buy, message, price, feeReason, disclosure, links, later
    }

    static func pieces(reader: ReadOnlyReader?, hasPrices: Bool) -> [Piece] {
        var pieces: [Piece] = [.bar, .lead, .table, .plans]
        if hasPrices { pieces.append(.trialLine) }
        // Paying again would not fix a failed payment: send the person to Apple's screen.
        if reader == .paymentProblem { pieces.append(.manage) }
        // Before the buy button: who may be paying asks the App Store again first. Else after it, while there are no prices.
        if reader == .unchecked { pieces.append(.reload) }
        pieces.append(.buy)
        if !hasPrices, reader != .unchecked { pieces.append(.reload) }
        pieces.append(.message)
        if hasPrices { pieces.append(.price) }
        // 1.9: the developer's words under the button, so it does not go down.
        return pieces + [.feeReason, .disclosure, .links, .later]
    }

    /// The buy button works: the selected plan has a price to agree to, and no purchase or restore is running.
    static func canBuy(hasPrice: Bool, phase: StorePhase) -> Bool {
        switch phase {
        case .purchasing, .restoring: return false
        case .idle, .loadingProducts: return hasPrice
        }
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

    private var reader: ReadOnlyReader? { ReadOnlyReader(snapshot) }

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
            .scrollDisabled(MUT("W1"))
        }
        .presentationDragIndicator(.visible)
        .manageSubscriptionsSheet(isPresented: $showManage)
        .onChange(of: snapshot.message) { messageChanged() }
        .modifier(ClosingWhenEditingIsBack(canEdit: snapshot.access.canEdit, appleSheetIsUp: showManage, onClose: onClose))
        .onDisappear {
            // A success is the owner's to tell and to clear: it may come after the sheet has closed for `ClosingWhenEditingIsBack`.
            if let message = snapshot.message, Self.showsInSheet(message) { store.clearMessage() }
        }
    }

    /// The one column: the 「あとで」 bar, then §4.1's 1–10 (`pieces`).
    private var page: some View {
        // 10, and 8 on a phone on its side (16 until 1.8): the table is taller than the three features, and the buy button
        // must not go down for it. 5 while the texts are larger than the default (`isAboveDefault`), for the same reason.
        VStack(alignment: .leading, spacing: typeSize.isAboveDefault ? 5 : heightClass == .compact ? 8 : 10) {
            ForEach(Self.pieces(reader: reader, hasPrices: !offers.isEmpty), id: \.self) { piece in view(piece) }
        }
        .padding([.horizontal, .bottom], 20)
        .padding(.top, 14) // below the drag indicator
    }

    @ViewBuilder
    func view(_ piece: Piece) -> some View {
        switch piece {
        case .bar: PaywallBar(onClose: onClose)
        case .lead: Text(Self.lead(reason, reader: reader, holdsInk: holdsInk))
        case .table: PaywallTable(note: eligible ? Self.trialNote : nil)
        case .plans: planCards
        case .trialLine: trialLineView
        case .manage: manageButton
        case .reload: reloadButton
        case .buy: cta
        case .message: messageLine
        case .price: priceLines
        case .feeReason: feeReasonText
        case .disclosure: disclosureText
        case .links: linkRows
        case .later:
            Button(Self.laterTitle, action: onClose)
                .frame(maxWidth: .infinity)
                .padding(.top, 4)
                .accessibilityIdentifier("paywall.laterBottom")
        }
    }

    // MARK: - Pieces

    private var planCards: some View {
        VStack(spacing: 10) {
            ForEach(Self.planOrder, id: \.self) { plan in
                planCard(plan)
            }
        }
        .padding(.top, typeSize.isAboveDefault ? 10 : 6) // room for the 「おすすめ」 tag above the first card
    }

    private func planCard(_ plan: Plan) -> some View {
        let offer = offer(for: plan)
        let price = offer.map(Self.priceLine) ?? Self.noPrice
        return Button {
            selected = plan
        } label: {
            PaywallPlanCard(plan: plan, price: price, note: Self.cardNote(plan, offer: offer, monthly: self.offer(for: .monthly)), isSelected: selected == plan)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(PlanText.name(plan, language: L.language) + " " + price)
        .accessibilityAddTraits(selected == plan ? [.isSelected] : [])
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

    /// 「14 日間無料で試す」 / 「購入する」; a spinner while purchasing; disabled without a price (`canBuy`).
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
        .disabled(!Self.canBuy(hasPrice: selectedOffer != nil, phase: snapshot.phase))
    }

    /// The price after the trial, and that the handwriting stays.
    @ViewBuilder
    private var priceLines: some View {
        if let offer = selectedOffer {
            VStack(alignment: .leading, spacing: 2) {
                Text(Self.afterLine(offer, eligible: eligible))
                if !Self.leadSaysKept(reader, holdsInk: holdsInk) {
                    Text(Self.keptAfter) // else the lead has said it already
                }
            }
            .font(.footnote)
        }
    }

    private var feeReasonText: some View {
        Text(Self.feeReason)
            .font(.footnote)
            .foregroundStyle(.secondary)
            .accessibilityIdentifier("paywall.feeReason")
    }

    /// Apple's terms, with a line above them: the developer's words over it are not theirs.
    @ViewBuilder
    private var disclosureText: some View {
        Divider()
        Text(Self.disclosure(eligible: eligible))
            .font(.caption)
            .foregroundStyle(.secondary)
            .accessibilityIdentifier("paywall.disclosure")
    }

    /// Shown while there are no prices or the App Store has not answered: `refresh(reason: .paywall)` is the one path that may set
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

/// 1.9: the purchase sheet closes for who can write again (「再読み込み」, a purchase on another device, the first answer that came late):
/// nothing is left to do there. Only a change while the sheet is up counts, so it never closes for who had the subscription when it
/// opened, and Apple's own sheet, which would go with it, is waited for. A purchase or a restore closes it by its message in the same
/// moment, and the owner tells it either way.
struct ClosingWhenEditingIsBack: ViewModifier {
    var canEdit: Bool
    var appleSheetIsUp: Bool
    var onClose: () -> Void
    @State private var isBack = false

    func body(content: Content) -> some View {
        content
            .onChange(of: canEdit) {
                isBack = canEdit
                close()
            }
            .onChange(of: appleSheetIsUp) { close() }
    }

    private func close() {
        guard isBack, !appleSheetIsUp else { return }
        onClose()
    }
}

/// 「あとで」 at the top left, where the navigation bar's cancel button used to be, and since 1.9 the app's name in the middle of
/// the same row, as a navigation bar has it (room for the table, as the column's spacing). Beside the button when the middle is
/// too narrow, one under the other, as before, when the row is (the largest texts).
struct PaywallBar: View {
    var onClose: () -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                later
                Spacer(minLength: 0)
                title.font(.headline)
                Spacer(minLength: 0)
                Text(PaywallSheet.laterTitle).hidden()
            }
            HStack(spacing: 12) {
                later
                Spacer(minLength: 0)
                title.font(.headline)
                Spacer(minLength: 0)
            }
            VStack(alignment: .leading, spacing: 16) {
                later
                title.font(.title.weight(.semibold))
            }
        }
    }

    private var later: some View { Button(PaywallSheet.laterTitle, action: onClose) }

    private var title: some View {
        Text(PaywallSheet.title)
            .accessibilityAddTraits(.isHeader)
    }
}

/// One plan: the name left, the price right (「—」 without a price), the note under it, the accent border while selected, the
/// 「おすすめ」 tag on the yearly card.
struct PaywallPlanCard: View {
    let plan: Plan
    let price: String
    let note: String?
    let isSelected: Bool

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: typeSize.isAboveDefault ? 2 : 4) {
            if plan == .yearly, typeSize.isAccessibilitySize {
                tag // on the border it would cover the price
            }
            HStack(alignment: .firstTextBaseline) {
                Text(PlanText.name(plan, language: L.language))
                    .font(.headline)
                Spacer()
                Text(price)
                    .font(.headline)
            }
            if let note {
                Text(note)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 12)
        .padding(.bottom, typeSize.isAboveDefault ? 9 : 12) // the buy button is under the cards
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
            if plan == .yearly, !typeSize.isAccessibilitySize {
                // It grows upwards from its lower edge, which stays 8 below the border: the price starts at 12.
                tag
                    .fixedSize()
                    .frame(height: 0, alignment: .bottom)
                    .offset(x: -10, y: 8)
            }
        }
        .contentShape(Rectangle())
    }

    private var tag: some View {
        Text(PaywallSheet.recommended)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 7)
            .padding(.vertical, 2)
            .background(Capsule().fill(Color.accentColor))
    }
}
