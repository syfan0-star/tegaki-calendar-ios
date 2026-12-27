import SwiftUI

/// What the 「この回だけ／以降すべて」 question is about (M3b contract §4.4). 1.6 (docs/R1_6_CONTRACT.md §2.1, §3.6, 0m-8):
/// `rule` and `ruleOff` are the saves that change a repeating event's repeat or take it away; they offer 「以降すべて」 and
/// 「キャンセル」 only (one occurrence cannot have a rule of its own), and `ruleOff`'s 「以降すべて」 is red like a deletion's
/// (it removes the later occurrences, and a save has no undo).
///
/// 1.7: four saves that change the calendar of a repeating event. The calendar always changes for the whole series, so it
/// is told in one sentence and never asked: `calendar` (nothing else changed) has one way on, 「すべての回を移す」;
/// `calendarAndMore` keeps the two, which are about the other fields; `calendarAndRule` and `calendarAndRuleOff` are 1.6's
/// questions with the calendar's sentence before theirs.
enum RecurrenceScopeKind {
    case save, delete, rule, ruleOff
    case calendar, calendarAndMore, calendarAndRule, calendarAndRuleOff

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
        self == .save || self == .delete || self == .calendarAndMore
    }

    /// 1.7: the question of the same save when it also does `move` to the calendar.
    func with(_ move: EventCalendarMove) -> RecurrenceScopeKind {
        switch (self, move) {
        case (_, .keep): return self
        case (.save, .only): return .calendarAndMore // MUTATION CM-4
        case (.save, .withOthers): return .calendarAndMore
        case (.rule, _): return .calendarAndRule
        case (.ruleOff, _): return .calendarAndRuleOff
        default: return self
        }
    }

    /// The words of the way on for the later occurrences; 1.7: for the calendar alone, for all.
    var goOn: String {
        self == .calendar ? L.text("recurrence.allEvents") : L.text("recurrence.futureEvents")
    }

    /// The question's message.
    var message: String {
        switch self {
        case .save: return L.text("recurrence.message.save")
        case .delete: return L.text("recurrence.message.delete")
        case .rule: return L.text("recurrence.message.rule")
        case .ruleOff: return L.text("recurrence.message.ruleOff")
        case .calendar: return L.text("recurrence.message.calendar")
        case .calendarAndMore: return L.text("recurrence.message.calendarAndMore")
        case .calendarAndRule: return L.text("recurrence.message.calendar") + "\n" + L.text("recurrence.message.rule")
        case .calendarAndRuleOff: return L.text("recurrence.message.calendar") + "\n" + L.text("recurrence.message.ruleOff")
        }
    }
}

extension View {
    /// The question asked before a recurring event is saved or deleted (DESIGN §4.6): 「この回だけ」 →
    /// `.thisEvent`, 「以降すべて」 → `.futureEvents` (destructive for a deletion), 「キャンセル」.
    /// 1.6 (§3.6): `rule` and `ruleOff` without 「この回だけ」, each with its own message; `ruleOff`'s 「以降すべて」 is
    /// destructive too.
    /// 1.7: the calendar alone with 「すべての回を移す」 instead (it answers `.futureEvents`; the write moves the series whole
    /// whatever the span).
    func recurrenceScopeDialog(isPresented: Binding<Bool>, kind: RecurrenceScopeKind, onChoose: @escaping (EventSpan) -> Void) -> some View {
        confirmationDialog(L.text("recurrence.title"), isPresented: isPresented, titleVisibility: .visible) {
            if kind.offersThisEvent {
                Button(L.text("recurrence.thisEvent")) { onChoose(.thisEvent) }
            }
            Button(kind.goOn, role: kind == .delete || kind == .ruleOff || kind == .calendarAndRuleOff ? .destructive : nil) { onChoose(.futureEvents) }
            Button(L.text("event.cancel"), role: .cancel) {}
        } message: {
            Text(kind.message)
        }
    }
}
