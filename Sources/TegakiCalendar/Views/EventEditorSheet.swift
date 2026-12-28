import Layout
import SwiftUI
import UIKit

/// How the event sheet is used (M3b contract §4.3).
enum EventEditorMode: Equatable {
    case create
    case edit(eventId: String, recurring: Bool)
    /// `calendar.allowsContentModifications == false`: every field disabled, 「閉じる」 only.
    case readOnly(eventId: String)
}

/// What the person asked the sheet's owner to do.
enum EventEditorResult {
    /// `span` is non-nil only when a recurring event is edited (「この回だけ／以降すべて」).
    case save(EventDraft, span: EventSpan?, eraseInk: Bool)
    case delete(span: EventSpan?)
    case cancel
}

/// The create / edit / view sheet of one event (M3b contract §4.3, DESIGN §4.5–4.6; the web
/// version's event-dialog.js). The form state is the pure `EventEditorForm`; this view only binds
/// it to the controls, validates on 「保存」, asks the recurrence scope and the delete confirmation,
/// and runs `onSubmit`. A thrown error keeps the sheet open and shows `errorDescription` in red
/// (so a handwritten title is never lost); the owner closes the sheet on success.
///
/// 1.6 (docs/R1_6_CONTRACT.md §2, §3.6–§3.8, §3.12): the 「繰り返し」 rows below the dates (`EventRepeatSection`), the save's
/// question chosen by `EventRepeat.ask` (none; 「この回だけ／以降すべて」; or 「以降すべて」 only, red for 「しない」), the
/// scope note switched to `event.repeat.note.future` while the repeat is changed, and the create sheet's first choice (and
/// the demo's title) under `--screenshot-repeat`.
///
/// 1.6.1 (docs/R1_6_1_CONTRACT.md §2, §3.1–§3.10): the dates in the shape of Apple's Calendar. The rows 「開始」 「終了」
/// 「終日」 (in this order; the names stay 「開始」 「終了」 when all-day), each with a day button and a time button
/// (`EventDateRow`, `EventDatePill`); a tap opens that one's calendar or time wheel (one minute at a time, the owner's
/// decision) right under its row, one at a time (`openField`, set only by `EventDateField.next` / `.after`), and the sheet
/// scrolls it into sight (`EventDateField.scrollTarget`, on the next run loop; a least scroll settles: it is sent again
/// after `EventDateScroll.settleDelay` and whenever the open editor's or the form's height changes, `EventDateSettle`). An
/// end before the start is struck, not corrected; 「保存」 stays enabled and `save()` refuses it with today's red text as
/// before, then the open editor closes and the red text scrolls into sight. The calendars follow the app's week start
/// (`pickerCalendar`). The repeat's 「日付」 opens the same way in the same `openField`.
///
/// 1.7 (the owner's request of 2026-12-25): the calendar of an existing event can be changed, with the same row as a new
/// event's (`EventCalendarRow`). The form tells whether the calendar alone changed (`EventEditorForm.calendarMove`); for a
/// repeating event the question says that all its occurrences move. Back from the list with another calendar the sheet shows
/// its row (`cameBackWithCalendar`), and a refused save's red text at the sheet's end scrolls into sight and is spoken
/// (`refusals`), as the dates' and the repeat's scroll.
struct EventEditorSheet: View {
    var mode: EventEditorMode
    /// The initial values.
    var draft: EventDraft
    /// Create and (1.7) edit: the writable calendars, the event's own among them (`EventCalendarRule.choices`; its own alone
    /// when it cannot move). View: the event's own calendar (one entry).
    var calendars: [CalendarOption]
    /// The handwriting the event is made from (lasso → 「予定にする」 only).
    var snapshot: UIImage?
    /// Show the 「この手書きを消す」 switch (lasso → 「予定にする」 only).
    var showEraseOption: Bool
    /// Initial value of that switch (`AppSettings.eraseInkAfterConvert`).
    var eraseDefault: Bool
    /// Performs the save / delete. A throw keeps the sheet open with the error in the footer.
    var onSubmit: (EventEditorResult) async throws -> Void
    var onCancel: () -> Void
    /// M5 (M5_CONTRACT §3.3, M5-31): the footnote of the `.readOnly` sheet while the *app* is read only
    /// (`subscriptionNote`). nil keeps the calendar's own 「このカレンダーは変更できません（読み取り専用）」,
    /// which would tell an unsubscribed person the wrong cause.
    var readOnlyNote: String? = nil
    /// 「購読する」 under that footnote (the owner closes this sheet and shows the paywall); nil = no button.
    var onSubscribe: (() -> Void)? = nil
    /// 1.4 (docs/M7D_CONTRACT.md §2.1, §4.4): the window's size (the root view's, with its safe area) the sheet is shown in.
    /// nil (the default) keeps 1.3's idiom branch exactly; with a size `WindowClass.usesFormSheet` decides (`usesFormSheet`).
    var windowSize: CGSize? = nil

    /// The footnote while the app is read only (M5_CONTRACT §3.3).
    static let subscriptionNote = L.text("event.subscriptionNote")
    /// The footnote of a calendar that cannot be modified (`allowsContentModifications == false`).
    static let calendarReadOnlyNote = L.text("event.calendarReadOnlyNote")

    /// The text of the read-only sheet's footnote: `note` when given, else the calendar's (M5_CONTRACT §7.6).
    static func readOnlyFootnote(note: String?) -> String {
        note ?? calendarReadOnlyNote
    }

    @State private var form: EventEditorForm
    @State private var calendarId: String
    @State private var eraseInk: Bool
    @State private var titleError: String?
    @State private var dateError: String?
    /// 1.6 (§3.8): the repeat's error, under its rows.
    @State private var repeatError: String?
    @State private var footerError: String?
    /// 1.7: how often a save or a deletion was refused; each time the sheet scrolls to `footerError` (counted, as the same
    /// words can come again).
    @State private var refusals = 0
    @State private var isBusy = false
    @State private var showDeleteConfirmation = false
    @State private var showSaveScope = false
    /// 1.6 (§3.6): what the save's question is about: `.save` (the fields), `.rule` or `.ruleOff` (the repeat changes).
    /// 1.7: `scopeAsked` holds it, with the pending draft's change of the calendar (`RecurrenceScopeKind.with`).
    @State private var scopeAsked: RecurrenceScopeKind = .save
    @State private var showDeleteScope = false
    /// The validated draft waiting for the 「この回だけ／以降すべて」 answer.
    @State private var pendingDraft: EventDraft?
    @FocusState private var titleFocused: Bool
    /// 1.6.1 (docs/R1_6_1_CONTRACT.md §3.2, 0n-3): the one editor open under a date row (the calendar or the time wheel of
    /// 「開始」 or 「終了」, or the repeat's 「日付」 calendar); nil = none. Set only to what `EventDateField.next` and
    /// `EventDateField.after` return (RD-7), besides its first value in `init`.
    @State private var openField: EventDateField?
    /// 1.6.1 (§3.2; docs/R1_6_1.md L18): the settling of the editor that opened last (`EventDateSettle`): its least scroll is
    /// sent again while it lasts. Set only to `EventDateSettle.start`'s value (in `scrollToOpen`), to its
    /// `heightReported` (the open editor's laid-out height) and to nil (the person touched the form: a change of its
    /// values, a scroll, a keyboard).
    @State private var settle: EventDateSettle?
    /// 1.6.1 (§3.2; docs/R1_6_1.md L21): where the rows the settling scrolls to are on the screen; it is sent again only to
    /// those out of sight (`scroll`). A reference: a report draws nothing again.
    @State private var sight = EventDateSightBox()
    /// 1.6.1 (§3.5, 0n-9): the calendar of the date rows' calendars, the repeat's and the time wheels: the form's calendar
    /// with the app's week start (the month page's), made once in `init`.
    private let pickerCalendar: Calendar
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(
        mode: EventEditorMode,
        draft: EventDraft,
        calendars: [CalendarOption],
        snapshot: UIImage? = nil,
        showEraseOption: Bool = false,
        eraseDefault: Bool = true,
        onSubmit: @escaping (EventEditorResult) async throws -> Void,
        onCancel: @escaping () -> Void,
        readOnlyNote: String? = nil,
        onSubscribe: (() -> Void)? = nil,
        windowSize: CGSize? = nil
    ) {
        self.mode = mode
        self.draft = draft
        self.calendars = calendars
        self.snapshot = snapshot
        self.showEraseOption = showEraseOption
        self.eraseDefault = eraseDefault
        self.onSubmit = onSubmit
        self.onCancel = onCancel
        self.readOnlyNote = readOnlyNote
        self.onSubscribe = onSubscribe
        self.windowSize = windowSize
        var form = EventEditorForm(draft: draft)
        // 1.6 (docs/R1_6_CONTRACT.md §3.12): the create sheet's first choice under `--screenshot-repeat` (create-weekly:
        // 毎週・回数 10; end-before: 毎週 ending the day before the start), read here as `HolidaySettingsSection` reads its
        // setting (`openCreate` is not changed, F-10). nil outside screenshot mode, without the argument and for edit-custom.
        // With it, an empty title becomes the demo's (`repeatTitle`), so that 「保存」 reaches the repeat's check (§3.8 checks
        // the title first) and RepeatSheetUITests type nothing (§5.5).
        if mode == .create,
           let choice = ScreenshotMode.repeatChoice(ScreenshotMode.current, start: draft.start, calendar: DayKey.deviceCalendar) {
            form.setRepeat(choice)
            if form.title.isEmpty, let title = ScreenshotMode.repeatTitle(ScreenshotMode.current) {
                form.title = title
            }
        }
        // 1.6.1 (docs/R1_6_1_CONTRACT.md §3.9, §5.5, 0n-15): the create sheet's first shape under `--screenshot-date` (the
        // photos of "Date rows shots (1.6.1)" and DateRowsUITests), read here as `--screenshot-repeat` is above: the form
        // through its own functions (`DateShot.apply(to:language:)`) and the first open editor (`DateShot.openField`, given
        // below as `openField`'s first value; the sheet scrolls to it on appearing, §3.2). nil outside screenshot mode,
        // without the argument and for the edit and view-only sheets: nothing is open at first, as in 1.6.
        let dateShot = mode == .create ? ScreenshotMode.dateShot(ScreenshotMode.current) : nil
        dateShot?.apply(to: &form)
        // 1.7: an edit's save is measured against the form as it opens (a new event's calendar is where it is created).
        if case .edit(_, let recurring) = mode {
            form.openedForEdit(calendarId: draft.calendarId,
                               alone: recurring ? EventCalendarRule.otherAccounts(calendars, than: draft.calendarId) : [])
        }
        // 1.6.1 (docs/R1_6_1_CONTRACT.md §3.5, 0n-9): the calendars start their weeks on the app's week start, read here
        // (`WeekStartChoice.current`, which the screen keeps; `openCreate` is not changed, F-10).
        pickerCalendar = WeekStartChoice.pickerCalendar(form.calendar, weekStart: WeekStartChoice.current)
        _form = State(initialValue: form)
        _calendarId = State(initialValue: draft.calendarId)
        _eraseInk = State(initialValue: eraseDefault)
        _openField = State(initialValue: dateShot?.openField)
    }

    // MARK: - Derived

    private var isReadOnly: Bool {
        if case .readOnly = mode { return true }
        return false
    }

    private var isEdit: Bool {
        if case .edit = mode { return true }
        return false
    }

    private var isRecurringEdit: Bool {
        if case .edit(_, let recurring) = mode { return recurring }
        return false
    }

    /// Every field is frozen while read-only or while a submit is running.
    private var fieldsDisabled: Bool { isReadOnly || isBusy }

    /// 1.6 (§3.9): the repeat's rows are frozen with the other fields or by the event's lock.
    private var repeatDisabled: Bool { fieldsDisabled || form.repeatNow.lock != .open }

    /// 1.6.1 (docs/R1_6_1_CONTRACT.md §3.2): the repeat's 「日付」 row is there and can be used (`EventRepeatSection`'s
    /// condition for the row and its `disabled`). When it goes, its calendar closes (`.repeatEndRow(shown: false)`), so it
    /// does not open by itself when the row comes back.
    private var repeatEndRowShown: Bool {
        form.repeatPick.frequency != nil && form.repeatEndKind == .date && !repeatDisabled
    }

    /// 1.6.1 (§3.2, 0n-31): room for the row under an opened editor: not a compact height (an iPhone on its side) and not
    /// an accessibility text size. Without it the sheet scrolls to the editor itself (`EventDateField.scrollTarget`).
    private var roomy: Bool {
        verticalSizeClass != .compact && !dynamicTypeSize.isAccessibilitySize
    }

    /// 1.6.1 (§2.1, §3.7, 0n-13): the date rows' words (their keys are used here, where `app-S.json` says they are).
    private var dateTitles: EventDateTitles {
        EventDateTitles(start: L.text("event.start"), end: L.text("event.end"),
                        startDay: L.text("event.startDay"), endDay: L.text("event.endDay"))
    }

    private var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }

    private var navigationTitle: String {
        switch mode {
        case .create: return L.text("event.title.create")
        case .edit: return L.text("event.title.edit")
        case .readOnly: return L.text("event.title.detail")
        }
    }

    /// 1.7: what a save now would do to the event's calendar.
    private var calendarMove: EventCalendarMove { form.calendarMove(to: calendarId) }

    /// 1.7: the sentence under the calendar's row: every occurrence of the event moves.
    private var showsCalendarNote: Bool { isRecurringEdit && calendarMove != .keep }

    /// 1.8: the sentence under the calendar's row: the chosen calendar is not shown, so the event will not be on the paper
    /// (2026-12-27: events moved to such a calendar looked lost, and were made again).
    private var showsHiddenNote: Bool { !isReadOnly && EventCalendarRule.isHidden(calendarId, in: calendars) }

    /// The save's question (1.6 §3.6), with the change of the calendar told in it (1.7): `save()` puts the draft aside first,
    /// then the kind `EventRepeat.ask` gave. Kept as set, so the words do not change while the question goes away.
    private var saveScopeKind: RecurrenceScopeKind {
        get { scopeAsked }
        nonmutating set { scopeAsked = newValue.with(pendingDraft?.calendarMove ?? .keep) }
    }

    /// 1.6 (§3.7, 0m-21): the keys of the notes about the repeat (`EventRepeat.note`): the scope note (shown where 1.5.1
    /// showed `event.recurringNote`) and the rows' notes.
    private var repeatNotes: [String] {
        EventRepeat.note(recurringEdit: isRecurringEdit, now: form.repeatNow, edit: form.repeatEdit)
    }

    // MARK: - Body

    var body: some View {
        // 1.4 (§4.4): by the window's size when the screen passes it, else by the idiom as in 1.3.
        let isPhone = UIDevice.current.userInterfaceIdiom == .phone
        if !Self.usesFormSheet(isPhone: isPhone, windowSize: windowSize) {
            sheetContent.presentationDetents([.large])
        } else {
            // 1.3's iPad sheet as it is (the system's form sheet; no sizing of its own, unlike the purchase sheet).
            sheetContent
        }
    }

    /// 1.4 (docs/M7D_CONTRACT.md §2.1, §4.4, §4.1 row 6): whether the sheet is the form sheet (else `.large`), as
    /// `PaywallSheet.usesFormSheet`. Without a window size (nil) it is 1.3's branch exactly: every idiom but the phone. With
    /// one, `WindowClass.usesFormSheet`: every idiom but the phone still, and a phone's window only when it is wide and
    /// `WindowClass.formSheetOnWide` (false until §4.4's shots decide it), so every phone window keeps 1.3's `.large` by
    /// default. The Scribble note (`isPad`, §4.1 row 7) is about what the device can do and stays the idiom's.
    static func usesFormSheet(isPhone: Bool, windowSize: CGSize?) -> Bool {
        guard let windowSize else { return !isPhone }
        return WindowClass.usesFormSheet(isPad: !isPhone, windowSize: windowSize)
    }

    private var sheetContent: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                fields
                    // 1.6.1 (docs/R1_6_1_CONTRACT.md §3.2): the one open editor scrolls into sight when it opens (and when the
                    // sheet opens with one open), and closes by `EventDateField.after` when 終日 is switched on (the wheels),
                    // the fields freeze, the repeat's 「日付」 row goes or 「保存」 is refused (then the red text scrolls into
                    // sight: under an open wheel it would be out of the iPad's card, and `save()` is not changed, 0n-12).
                    .onAppear {
                        if let open = openField { scrollToOpen(open, proxy) }
                    }
                    .onChange(of: openField) { _, open in
                        if let open { scrollToOpen(open, proxy) }
                    }
                    // 1.6.1 (§3.2; docs/R1_6_1.md L21): the rows and the form say where they are on the screen, so that the
                    // settling below sends nothing while its rows are in sight.
                    .environment(\.eventDateSight, sight)
                    .onGeometryChange(for: CGRect.self, of: { $0.frame(in: .global) }) { sight.now.visible = $0 }
                    // 1.6.1 (§3.2; docs/R1_6_1.md L18): the open editor's height or the form's changed (the calendar got
                    // its height late, the card its size): its least scroll again, while it settles; the person's touch
                    // (a change of the form's values, a scroll of the sheet, a keyboard) ends the settling.
                    .environment(\.eventDateEditorHeightChanged, { field in
                        settle = settle?.heightReported(field, at: ProcessInfo.processInfo.systemUptime)
                        settleAgain(field, proxy)
                    })
                    .modifier(EventDateFormWatch(heightChanged: {
                        // Not at once: the list may be about to lay itself out again (`EventDateScroll.reportDelay`, L21).
                        DispatchQueue.main.asyncAfter(deadline: .now() + EventDateScroll.reportDelay) {
                            if let open = openField { settleAgain(open, proxy) }
                        }
                    }, personScrolled: { settle = nil }))
                    .onChange(of: form) { settle = nil }
                    .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
                        settle = nil
                    }
                    .onChange(of: form.allDay) { _, on in
                        openField = EventDateField.after(.allDay(on), open: openField)
                    }
                    .onChange(of: fieldsDisabled) { _, disabled in
                        openField = EventDateField.after(.fieldsDisabled(disabled), open: openField)
                    }
                    .onChange(of: repeatEndRowShown) { _, shown in
                        openField = EventDateField.after(.repeatEndRow(shown: shown), open: openField)
                    }
                    .onChange(of: dateError) { _, error in
                        guard error != nil else { return }
                        openField = EventDateField.after(.refused, open: openField)
                        scroll([.dateError], anchor: nil, proxy)
                    }
                    .onChange(of: repeatError) { _, error in
                        guard error != nil else { return }
                        openField = EventDateField.after(.refused, open: openField)
                        scroll([.repeatError], anchor: nil, proxy)
                    }
                    // 1.7: back from the list of calendars, and a save refused after it was asked for (its red text is the
                    // sheet's last row, below what an iPhone and the iPad's card show).
                    .onAppear { cameBackWithCalendar(proxy) }
                    .onChange(of: refusals) { scroll([.footerError], anchor: nil, proxy) }
                    .onChange(of: repeatError) { _, error in Self.speak(error) }
                    .onChange(of: form) { _, _ in calendarAloneIsStale() }
            }
            .environment(\.calendar, form.calendar)
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(isReadOnly ? L.text("event.close") : L.text("event.cancel"), action: onCancel)
                        .disabled(isBusy)
                }
                if !isReadOnly {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(isBusy ? L.text("event.saving") : L.text("event.save"), action: save)
                            .fontWeight(.semibold)
                            .disabled(isBusy)
                    }
                }
            }
            .confirmationDialog(L.text("event.deleteConfirm"), isPresented: $showDeleteConfirmation, titleVisibility: .visible) {
                Button(L.text("event.delete"), role: .destructive, action: confirmDelete)
                Button(L.text("event.cancel"), role: .cancel) {}
            }
            .recurrenceScopeDialog(isPresented: $showSaveScope, kind: saveScopeKind) { span in
                guard let pending = pendingDraft else { return }
                pendingDraft = nil
                submit(.save(pending, span: span, eraseInk: showEraseOption && eraseInk))
            }
            .recurrenceScopeDialog(isPresented: $showDeleteScope, kind: .delete) { span in
                submit(.delete(span: span))
            }
        }
    }

    /// The sheet's sections (the date rows' scroll and closing are `sheetContent`'s, on this form).
    private var fields: some View {
        Form {
            snapshotSection
            titleSection
            dateSection
            repeatSection
            calendarSection
            Section(L.text("event.location")) {
                TextField(L.text("event.location"), text: $form.location)
                    .submitLabel(.done)
                    .disabled(fieldsDisabled)
            }
            Section(L.text("event.notes")) {
                TextEditor(text: $form.notes)
                    .frame(minHeight: 80)
                    .disabled(fieldsDisabled)
            }
            if showEraseOption, !isReadOnly {
                Section {
                    Toggle(L.text("event.eraseInk"), isOn: $eraseInk)
                        .disabled(fieldsDisabled)
                }
            }
            // 1.7: not while the calendar alone is changed: its save does not ask what this note announces.
            if isRecurringEdit, calendarMove != .only {
                Section {
                    // 1.6 (§3.7, 0m-21): 1.5.1's note while the repeat is not changed, else `event.repeat.note.future`.
                    Label(EventRepeatSection.scopeNoteText(repeatNotes), systemImage: "repeat")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            if isEdit {
                Section {
                    Button(L.text("event.delete"), role: .destructive) {
                        showDeleteConfirmation = true
                    }
                    .frame(maxWidth: .infinity)
                    .disabled(fieldsDisabled)
                }
            }
            if isReadOnly {
                Section {
                    Text(Self.readOnlyFootnote(note: readOnlyNote))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    if let onSubscribe {
                        // M5 (M5_CONTRACT §3.3): the subscription is what unlocks editing here.
                        Button(L.text("event.subscribe"), action: onSubscribe)
                    }
                }
            }
            if let footerError = footerError {
                Section {
                    Text(footerError)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .accessibilityAddTraits(.isStaticText)
                        .id(EventDateRowID.footerError)
                }
            }
        }
    }

    // MARK: - Sections

    @ViewBuilder
    private var snapshotSection: some View {
        if let snapshot = snapshot {
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Image(uiImage: snapshot)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxWidth: .infinity, maxHeight: 160)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .strokeBorder(Color.primary.opacity(0.1))
                        )
                        .accessibilityLabel(L.text("selection.handwriting"))
                    Text(L.text("event.snapshotCaption"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }
        }
    }

    private var titleSection: some View {
        Section {
            TextField(L.text("event.titlePlaceholder"), text: $form.title)
                .font(.title3)
                .submitLabel(.done)
                .focused($titleFocused)
                .disabled(fieldsDisabled)
                .onChange(of: form.title) { titleError = nil }
            if isPad, !isReadOnly {
                Text(L.text("event.scribbleNote"))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            if let titleError = titleError {
                Text(titleError)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        } header: {
            Text(L.text("event.titleHeader"))
        }
    }

    /// 1.6.1 (docs/R1_6_1_CONTRACT.md §2, §3.1, §3.2, §3.5–§3.7): 「開始」, 「終了」, then 「終日」 (0n-6), each row with its
    /// day button and, timed, its time button (`EventDateRow.pair`); the open one's calendar or time wheel right under its
    /// row, pushing the rows below down (0n-3); then today's red text. The ids are where the sheet scrolls to.
    private var dateSection: some View {
        let rows = EventDateRow.pair(form: form, titles: dateTitles, open: openField, locale: L.locale, tap: tapDate)
        return Section {
            rows.start
                .modifier(EventDateSightReport(id: .startRow))
                .disabled(fieldsDisabled)
                .id(EventDateRowID.startRow)
            if openField == .startDay {
                dayCalendar(.startDay, startDayBinding)
            }
            if openField == .startTime {
                timeWheel(.startTime, startTimeBinding)
            }
            rows.end
                .modifier(EventDateSightReport(id: .endRow))
                .disabled(fieldsDisabled)
                .id(EventDateRowID.endRow)
            if openField == .endDay {
                dayCalendar(.endDay, endDayBinding)
            }
            if openField == .endTime {
                timeWheel(.endTime, endTimeBinding)
            }
            Toggle(L.text("event.allDay"), isOn: allDayBinding)
                .modifier(EventDateSightReport(id: .allDayRow))
                .disabled(fieldsDisabled)
                .id(EventDateRowID.allDayRow)
            if let dateError = dateError {
                Text(dateError)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .id(EventDateRowID.dateError)
            }
        }
    }

    /// 1.6.1 (§3.5): the calendar under a row: the day only, `.graphical`, on `pickerCalendar` (the app's week start, RD-10)
    /// in the app's words (`L.locale`, 0n-30). No range: an end before the start can be picked, and is struck (§3.6).
    private func dayCalendar(_ field: EventDateField, _ selection: Binding<Date>) -> some View {
        EventDateEditor(field: field) {
            DatePicker("", selection: selection, displayedComponents: [.date])
                .datePickerStyle(.graphical)
                .labelsHidden()
                .environment(\.calendar, pickerCalendar)
                .environment(\.locale, L.locale)
        }
        .disabled(fieldsDisabled)
        .id(EventDateRowID.picker(field))
    }

    /// 1.6.1 (§3.4): the time wheel under a row, one minute at a time (0n-35), on `pickerCalendar` in the app's words.
    private func timeWheel(_ field: EventDateField, _ selection: Binding<Date>) -> some View {
        EventDateEditor(field: field) {
            EventTimeWheel(date: selection, calendar: pickerCalendar, locale: L.locale)
        }
        .disabled(fieldsDisabled)
        .id(EventDateRowID.picker(field))
    }

    /// 1.6 (§3.7): the repeat's rows, frozen with the other fields or by the event's lock (§3.9); the view-only sheet shows
    /// no note under them, as a calendar that cannot be changed (`EventRepeatSection.rowNotes(_:readOnly:)`). 1.6.1
    /// (docs/R1_6_1_CONTRACT.md §2.1, §3.8, 0n-11): its 「日付」 opens below its row as the dates do, in the same one
    /// `openField` (read there, never kept there) through the same `tapDate`, on the same `pickerCalendar`.
    private var repeatSection: some View {
        EventRepeatSection(
            form: $form,
            notes: EventRepeatSection.rowNotes(repeatNotes, readOnly: isReadOnly),
            error: repeatError,
            disabled: repeatDisabled,
            onChange: { repeatError = nil },
            open: openField,
            pickerCalendar: pickerCalendar,
            onTapDate: tapDate
        )
    }

    /// 1.7: under the row of a repeating event whose calendar was changed, the sentence of the save's question.
    private var calendarSection: some View {
        Section(L.text("event.calendar")) {
            EventCalendarRow(calendars: calendars, selection: $calendarId, isReadOnly: isReadOnly, isDisabled: fieldsDisabled)
                .id(EventDateRowID.calendarRow)
            if showsCalendarNote {
                Text(L.text("recurrence.message.calendar"))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .id(EventDateRowID.calendarNote)
            }
            if showsHiddenNote {
                Label(L.text("event.calendarHiddenNote"), systemImage: "eye.slash")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .id(EventDateRowID.hiddenNote)
            }
        }
    }

    // MARK: - Bindings (every change goes through the pure form)

    private var allDayBinding: Binding<Bool> {
        Binding(
            get: { form.allDay },
            set: { on in
                form.setAllDay(on)
                dateError = nil
                repeatError = nil
            }
        )
    }

    /// 1.6.1 (docs/R1_6_1_CONTRACT.md §2, §3.3): the 「開始」 calendar: the start's day (all-day: its 0:00). A pick moves the
    /// start and keeps the length (`setStartDay`).
    private var startDayBinding: Binding<Date> {
        Binding(
            get: { form.start },
            set: { date in
                form.setStartDay(DayKey(date, calendar: form.calendar))
                dateError = nil
                repeatError = nil
            }
        )
    }

    /// 1.6.1 (§3.3, §3.4): the 「開始」 time wheel: the start. A turn moves the start's minute and keeps the length
    /// (`setStartTime`); only the wheel's wall-clock minute is read.
    private var startTimeBinding: Binding<Date> {
        Binding(
            get: { form.start },
            set: { date in
                form.setStartTime(minute: EventEditorForm.minutes(of: date, calendar: form.calendar))
                dateError = nil
                repeatError = nil
            }
        )
    }

    /// 1.6.1 (§3.3): the 「終了」 calendar: the end's day (all-day: the inclusive last day). Put as picked (`setEndDay`), never
    /// corrected: an end before the start is struck (§3.6).
    private var endDayBinding: Binding<Date> {
        Binding(
            get: { form.endPickerDate },
            set: { date in
                form.setEndDay(DayKey(date, calendar: form.calendar))
                dateError = nil
                repeatError = nil
            }
        )
    }

    /// 1.6.1 (§3.3, §3.4): the 「終了」 time wheel: the end. A turn puts the end's minute as picked (`setEndTime`).
    private var endTimeBinding: Binding<Date> {
        Binding(
            get: { form.end },
            set: { date in
                form.setEndTime(minute: EventEditorForm.minutes(of: date, calendar: form.calendar))
                dateError = nil
                repeatError = nil
            }
        )
    }

    // MARK: - Actions

    /// 1.6.1 (docs/R1_6_1_CONTRACT.md §3.2, 0n-3): a date button (the rows' four, the repeat's 「日付」) was tapped: the
    /// keyboard goes (a title keeps its editor open, as Apple's Calendar), the red texts go (the strikethrough stays, and the
    /// next refused 「保存」 is a change again), and the one open editor opens, switches or closes (`EventDateField.next`),
    /// without motion under Reduce Motion.
    private func tapDate(_ field: EventDateField) {
        titleFocused = false
        dateError = nil
        repeatError = nil
        withAnimation(reduceMotion ? nil : .snappy) {
            openField = EventDateField.next(open: openField, tapped: field)
        }
    }

    /// 1.6.1 (§3.2, 0n-31): brings an opened editor into sight: `EventDateField.scrollTarget` (roomy: the row under it, then
    /// the tapped row; narrow: the editor itself, a calendar from its top). A least scroll settles (docs/R1_6_1.md L14,
    /// L18): it is sent again after `EventDateScroll.settleDelay` and whenever the open editor's or the form's laid-out
    /// height changes (`settleAgain`), while the same editor is open, the person has not touched the form and
    /// `EventDateSettle.window` has not passed: the first send can come before the Form has the editor's height (a
    /// calendar grows after its first layout, later on a busy device), and the row under it would stay below the iPad's
    /// card. Sent as the first one is, with no animation of its own (nothing new under Reduce Motion); an anchored one
    /// (R27) is sent once.
    private func scrollToOpen(_ open: EventDateField, _ proxy: ScrollViewProxy) {
        let target = EventDateField.scrollTarget(open: open, roomy: roomy)
        scroll(target.ids, anchor: target.anchor, proxy)
        settle = EventDateSettle.start(open, target: target, at: ProcessInfo.processInfo.systemUptime)
        guard target.settles else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + EventDateScroll.settleDelay) {
            settleAgain(open, proxy)
        }
    }

    /// 1.6.1 (§3.2; docs/R1_6_1.md L18): a height changed or `settleDelay` passed: sends the scroll of `field` now and once
    /// more `EventDateScroll.layoutDelay` later (after the Form's next layout pass), each while it settles.
    private func settleAgain(_ field: EventDateField, _ proxy: ScrollViewProxy) {
        sendSettling(field, proxy)
        DispatchQueue.main.asyncAfter(deadline: .now() + EventDateScroll.layoutDelay) {
            sendSettling(field, proxy)
        }
    }

    /// 1.6.1 (§3.2; docs/R1_6_1.md L18): sends the scroll of `field` if it still settles (`EventDateSettle.sendsAgain`: a
    /// least scroll of the editor that opened, still open, within the window; the person has not touched the form), and only
    /// to its rows that are out of sight (`scroll`'s `settling`; L21).
    private func sendSettling(_ field: EventDateField, _ proxy: ScrollViewProxy) {
        let target = EventDateField.scrollTarget(open: field, roomy: roomy)
        let now = ProcessInfo.processInfo.systemUptime
        guard let settle, settle.sendsAgain(field, open: openField, target: target, at: now) else { return }
        scroll(target.ids, anchor: target.anchor, proxy, settling: field)
    }

    /// 1.6.1 (§3.2): scrolls to `ids` in order, each on the next run loop after the one before (the first after this one):
    /// a Form makes a row it was just given late, so a scroll in the same update can miss it (R21); the second, the tapped
    /// row, comes after the row under the editor is in sight (DP-6, R26). `settling` (docs/R1_6_1.md L21), the open editor
    /// of a settling scroll: only the ones of `ids` that are out of sight are sent (`EventDateSight.missing`), as the list
    /// can move for a scroll that has nothing to do. Read here, just before the first send and not when it was asked for: a
    /// height is reported inside the layout that then moves the rows below it.
    private func scroll(_ ids: [EventDateRowID], anchor: UnitPoint?, _ proxy: ScrollViewProxy, settling field: EventDateField? = nil) {
        guard !ids.isEmpty else { return }
        DispatchQueue.main.async {
            let ids = field.map { sight.now.missing(ids, open: $0) } ?? ids
            guard let first = ids.first else { return }
            proxy.scrollTo(first, anchor: anchor)
            scroll(Array(ids.dropFirst()), anchor: anchor, proxy)
        }
    }

    /// 1.7: the sheet is in front again after another calendar was chosen in the pushed list: its row comes into sight, with
    /// the sentences under it (a repeating event's; 1.8: a calendar's that is not shown, which VoiceOver hears too) (least
    /// scrolls: nothing moves where they are in sight). An open date
    /// editor stays open, but the scroll to it on appearing gives way: this one is sent after it, and the change of the
    /// form ends its settling. Without another choice nothing is done (the open editor comes back as before).
    private func cameBackWithCalendar(_ proxy: ScrollViewProxy) {
        guard calendarId != form.calendarSeen ?? draft.calendarId else { return }
        form.calendarSeen = calendarId
        let notes: [EventDateRowID] = (showsHiddenNote ? [.hiddenNote] : []) + (showsCalendarNote ? [.calendarNote] : [])
        if showsHiddenNote { Self.speak(L.text("event.calendarHiddenNote")) }
        // One run loop later than `scrollToOpen`'s two sends, whichever of the two closures of the appearing came first; the
        // row is sent once more at the end, as a scroll can miss a row that was just made.
        DispatchQueue.main.async { scroll(notes + [.calendarRow, .calendarRow], anchor: nil, proxy) }
    }

    /// 1.7: the refusal 「カレンダーだけを変えて保存してください」 is about the form as it was: with any change of it (another calendar
    /// too, `cameBackWithCalendar`) its red text goes, and the next refused 「保存」 is a change again: it scrolls and speaks.
    private func calendarAloneIsStale() {
        if repeatError == EventFormError.calendarAlone.errorDescription { repeatError = nil }
    }

    /// 1.7: a refusal's words for VoiceOver, not cut off by what it says of the question that closes at that moment.
    private static func speak(_ words: String?) {
        guard let words else { return }
        var spoken = AttributedString(words)
        spoken.accessibilitySpeechAnnouncementPriority = .high
        AccessibilityNotification.Announcement(spoken).post()
    }

    private func save() {
        guard !isBusy, !isReadOnly else { return }
        titleError = nil
        dateError = nil
        repeatError = nil
        footerError = nil
        switch form.draft(calendarId: calendarId) {
        case .failure(let error):
            if error == .emptyTitle {
                titleError = error.errorDescription
                titleFocused = true
            } else if error.isRepeatError {
                repeatError = error.errorDescription
            } else {
                dateError = error.errorDescription
            }
        case .success(let validated):
            // 1.6 (§3.6): nothing for an event that does not repeat (a new one, or one the repeat is added to);
            // 「この回だけ／以降すべて」 when a repeating event's repeat is kept; 「以降すべて」 only when it changes.
            let ask = EventRepeat.ask(recurring: isRecurringEdit, edit: validated.repeatEdit)
            if let kind = RecurrenceScopeKind(ask: ask, edit: validated.repeatEdit) {
                pendingDraft = validated
                saveScopeKind = kind
                showSaveScope = true
            } else {
                submit(.save(validated, span: nil, eraseInk: showEraseOption && eraseInk))
            }
        }
    }

    private func confirmDelete() {
        if isRecurringEdit {
            // The confirmation dialog must be gone before the scope question can appear.
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(0.35))
                showDeleteScope = true
            }
        } else {
            submit(.delete(span: nil))
        }
    }

    private func submit(_ result: EventEditorResult) {
        guard !isBusy else { return }
        isBusy = true
        footerError = nil
        Task { @MainActor in
            do {
                try await onSubmit(result)
            } catch {
                footerError = (error as? LocalizedError)?.errorDescription ?? L.text("event.saveFailed")
                refusals += 1
                Self.speak(footerError)
            }
            isBusy = false
        }
    }
}
