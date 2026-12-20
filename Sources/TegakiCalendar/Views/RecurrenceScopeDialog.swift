import SwiftUI

/// What the 「この回だけ／以降すべて」 question is about (M3b contract §4.4). 1.6 (docs/R1_6_CONTRACT.md §2.1, §3.6, 0m-8):
/// `rule` and `ruleOff` are the saves that change a repeating event's repeat or take it away; they offer 「以降すべて」 and
/// 「キャンセル」 only (one occurrence cannot have a rule of its own), and `ruleOff`'s 「以降すべて」 is red like a deletion's
/// (it removes the later occurrences, and a save has no undo).
enum RecurrenceScopeKind {
    case save, delete, rule, ruleOff

    /// 1.6 (§3.6): the question of a save, from `EventRepeat.ask` and the edit it saves: none (`.nothing`), the fields'
    /// 「この回だけ／以降すべて」 (`.save`), or 「以降すべて」 only — `.ruleOff` for 「しない」, else `.rule`.
    init?(ask: RepeatAsk, edit: RepeatEdit) {
        switch ask {
        case .nothing:
            return nil
        case .thisOrFuture:
            self = .save
        case .futureOnly:
            if case .set(let choice) = edit, choice.frequency == nil {
                self = .ruleOff
            } else {
                self = .rule
            }
        }
    }

    /// Whether 「この回だけ」 is offered: for a save of the fields and for a deletion, never when the repeat changes (§3.6).
    var offersThisEvent: Bool {
        self == .save || self == .delete
    }
}

extension View {
    /// The question asked before a recurring event is saved or deleted (DESIGN §4.6): 「この回だけ」 →
    /// `.thisEvent`, 「以降すべて」 → `.futureEvents` (destructive for a deletion), 「キャンセル」.
    /// 1.6 (§3.6): `rule` and `ruleOff` without 「この回だけ」, each with its own message; `ruleOff`'s 「以降すべて」 is
    /// destructive too.
    func recurrenceScopeDialog(isPresented: Binding<Bool>, kind: RecurrenceScopeKind, onChoose: @escaping (EventSpan) -> Void) -> some View {
        confirmationDialog(L.text("recurrence.title"), isPresented: isPresented, titleVisibility: .visible) {
            if kind.offersThisEvent {
                Button(L.text("recurrence.thisEvent")) { onChoose(.thisEvent) }
            }
            Button(L.text("recurrence.futureEvents"), role: kind == .delete || kind == .ruleOff ? .destructive : nil) { onChoose(.futureEvents) }
            Button(L.text("event.cancel"), role: .cancel) {}
        } message: {
            switch kind {
            case .save:
                Text(L.text("recurrence.message.save"))
            case .delete:
                Text(L.text("recurrence.message.delete"))
            case .rule:
                Text(L.text("recurrence.message.rule"))
            case .ruleOff:
                Text(L.text("recurrence.message.ruleOff"))
            }
        }
    }
}
