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
struct EventEditorSheet: View {
    var mode: EventEditorMode
    /// The initial values.
    var draft: EventDraft
    /// Create: the writable calendars. Edit / view: the event's own calendar (one entry).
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
    @State private var isBusy = false
    @State private var showDeleteConfirmation = false
    @State private var showSaveScope = false
    /// 1.6 (§3.6): what the save's question is about: `.save` (the fields), `.rule` or `.ruleOff` (the repeat changes).
    @State private var saveScopeKind: RecurrenceScopeKind = .save
    @State private var showDeleteScope = false
    /// The validated draft waiting for the 「この回だけ／以降すべて」 answer.
    @State private var pendingDraft: EventDraft?
    @FocusState private var titleFocused: Bool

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
        _form = State(initialValue: form)
        _calendarId = State(initialValue: draft.calendarId)
        _eraseInk = State(initialValue: eraseDefault)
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

    private var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }

    private var navigationTitle: String {
        switch mode {
        case .create: return L.text("event.title.create")
        case .edit: return L.text("event.title.edit")
        case .readOnly: return L.text("event.title.detail")
        }
    }

    private var currentCalendar: CalendarOption? {
        calendars.first { $0.id == calendarId } ?? calendars.first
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
                if isRecurringEdit {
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
                    }
                }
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

    private var dateSection: some View {
        Section {
            Toggle(L.text("event.allDay"), isOn: allDayBinding)
                .disabled(fieldsDisabled)
            if form.allDay {
                DatePicker(L.text("event.startDay"), selection: startBinding, displayedComponents: [.date])
                    .disabled(fieldsDisabled)
                DatePicker(L.text("event.endDay"), selection: endBinding, displayedComponents: [.date])
                    .disabled(fieldsDisabled)
            } else {
                DatePicker(L.text("event.start"), selection: startBinding, displayedComponents: [.date, .hourAndMinute])
                    .disabled(fieldsDisabled)
                DatePicker(L.text("event.end"), selection: endBinding, displayedComponents: [.date, .hourAndMinute])
                    .disabled(fieldsDisabled)
            }
            if let dateError = dateError {
                Text(dateError)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
    }

    /// 1.6 (§3.7): the repeat's rows, frozen with the other fields or by the event's lock (§3.9); the view-only sheet shows
    /// no note under them, as a calendar that cannot be changed (`EventRepeatSection.rowNotes(_:readOnly:)`).
    private var repeatSection: some View {
        EventRepeatSection(
            form: $form,
            notes: EventRepeatSection.rowNotes(repeatNotes, readOnly: isReadOnly),
            error: repeatError,
            disabled: fieldsDisabled || form.repeatNow.lock != .open,
            onChange: { repeatError = nil }
        )
    }

    @ViewBuilder
    private var calendarSection: some View {
        Section(L.text("event.calendar")) {
            if mode == .create, calendars.count > 1 {
                Picker(L.text("event.calendar"), selection: $calendarId) {
                    ForEach(calendars) { option in
                        calendarLabel(option).tag(option.id)
                    }
                }
                .pickerStyle(.navigationLink)
                .disabled(fieldsDisabled)
            } else if let option = currentCalendar {
                calendarLabel(option)
            }
        }
    }

    private func calendarLabel(_ option: CalendarOption) -> some View {
        HStack(spacing: 8) {
            Circle()
                .fill(Color(uiColor: PaperPalette.color(hex: option.colorHex)))
                .frame(width: 10, height: 10)
            Text(option.title)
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

    private var startBinding: Binding<Date> {
        Binding(
            get: { form.start },
            set: { date in
                form.setStart(date)
                dateError = nil
                repeatError = nil
            }
        )
    }

    /// All-day: the inclusive last day; timed: the end instant.
    private var endBinding: Binding<Date> {
        Binding(
            get: { form.endPickerDate },
            set: { date in
                form.setEnd(date)
                dateError = nil
                repeatError = nil
            }
        )
    }

    // MARK: - Actions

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
            }
            isBusy = false
        }
    }
}
