import Access

/// 1.9: who reads the words of the read-only app. One rule for the purchase sheet, the toast, the notice row, Settings and
/// the event sheet: nobody is told two things, and nobody who may be paying is told to buy.
enum ReadOnlyReader: Equatable, CaseIterable {
    /// The subscription is there, its payment failed, by the App Store's own answer.
    case paymentProblem
    /// By the App Store's own answer too: who has bought again on another device and is offline here is `unchecked`.
    case refunded
    /// The free days are still to come.
    case canTry
    /// The App Store has not said it: a refresh ended without its answer, or a kept period has just passed on this launch.
    /// Who pays every month and has been offline since the renewal is here.
    case unchecked
    /// The trial or the subscription has ended, by the App Store's own answer.
    case had
    /// Neither a subscription nor free days left, or the first answer of a new install is still on its way.
    case other

    /// nil: the app is not read only.
    init?(_ snapshot: StoreSnapshot) {
        guard case .readOnly(let reason) = snapshot.access else { return nil }
        self.init(reason, eligible: snapshot.offers.first?.isEligibleForIntroOffer ?? false, confirmed: snapshot.confirmed, refreshed: snapshot.refreshed)
    }

    init(_ reason: ReadOnlyReason, eligible: Bool, confirmed: Bool, refreshed: Bool) {
        switch reason {
        case .billingRetry: self = confirmed ? .paymentProblem : .unchecked
        case .revoked: self = confirmed ? .refunded : .unchecked
        case .expired, .notSubscribed, .unknown:
            if eligible {
                self = .canTry
            } else if reason == .unknown {
                self = refreshed ? .unchecked : .other
            } else if !confirmed {
                self = .unchecked
            } else {
                self = reason == .expired ? .had : .other
            }
        }
    }

    // MARK: - Words

    /// The toast of the second and later refused operations of a session. `holdsInk`: this device holds handwriting.
    func toast(holdsInk: Bool) -> String {
        switch self {
        case .canTry: return L.plural("toast.readOnly.trial", count: ProductIDs.trialDays, L.count(ProductIDs.trialDays))
        case .had where holdsInk, .refunded where holdsInk: return L.text("toast.readOnly.kept")
        case .had, .refunded, .other: return CalendarRootScreen.readOnlyToast
        case .unchecked, .paymentProblem: return notice
        }
    }

    /// The iPhone's notice row under the header.
    var notice: String {
        switch self {
        case .canTry, .had, .refunded, .other: return L.text("notice.readOnly.free")
        case .unchecked: return L.text("notice.readOnly.unchecked")
        case .paymentProblem: return PlanText.statusTitle(.readOnly(.billingRetry), language: L.language)
        }
    }

    /// The row's button: it opens the purchase sheet, and for `.unchecked` asks the App Store again.
    var noticeButton: String {
        switch self {
        case .canTry: return L.text("notice.readOnly.trial") // the days are in the text itself: the long languages have no room for them
        case .had, .refunded, .other: return CalendarRootScreen.readOnlyNoticeButton
        case .unchecked: return PaywallSheet.reloadTitle
        case .paymentProblem: return L.text("notice.readOnly.details")
        }
    }

    /// The event sheet's note; its 「購読する」 stands beside it only when `offersPurchase`.
    var eventNote: String {
        switch self {
        case .canTry, .had, .refunded, .other: return EventEditorSheet.subscriptionNote
        case .unchecked: return PlanText.readOnlyNote(.unknown, language: L.language)
        case .paymentProblem: return PlanText.readOnlyNote(.billingRetry, language: L.language)
        }
    }

    /// A subscription is what this reader needs.
    var offersPurchase: Bool { self != .unchecked && self != .paymentProblem }
}

extension StoreSnapshot {
    /// The state as the words may say it: 「期限切れ」 only from the App Store's own answer.
    var accessForWords: AccessState { ReadOnlyReader(self) == .unchecked ? .readOnly(.unknown) : access }
}
