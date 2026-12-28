import XCTest
@testable import TegakiCalendar

// 1.6.1 (docs/R1_6_1_CONTRACT.md §2, §2.1, §3.2–§3.8, §5.4, §5.7): the wiring of the date rows, read from the sources in code
// only (comments and strings blanked, `WeekMemoSpanTests.codeOnly`, every run of white space one space), as
// EventRepeatWiringTests does. The decisions themselves are pure functions (EventDateRowsTests); what is read here is that
// the sheet takes them and nothing else, which no unit test can see from outside a view and the mutation branch runs no UI
// test to see (§5.7):
// - the dates have no compact picker; each calendar is the day-only `.graphical` one on `pickerCalendar` (RD-10);
// - `save()` and 「保存」 are 5231309's, to the character (the owner's answer 2: a struck end is refused by today's `save()`,
//   RD-9);
// - the open editor is set only to `EventDateField.next` / `.after` (RD-7), the repeat section reads it and keeps none of
//   its own (RD-8), and the closers and the scroll are hooked where §3.2 says, with the settling of a least scroll
//   (`EventDateSettle`, docs/R1_6_1.md L18: the editor's and the form's heights send it again, the person's touch ends it;
//   only to its rows that are out of sight, `EventDateSight`, L21) and no modifier after a row's id (it would hide the row
//   from `scrollTo`);
// - the time wheel writes on `.valueChanged` only and is set up by `configure`;
// - the buttons are struck by `EventDatePill.isStruck`, and no first weekday is written outside WeekStartChoice (L-14).

@MainActor
final class EventDateWiringTests: XCTestCase {
    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private static let sheet = "Sources/TegakiCalendar/Views/EventEditorSheet.swift"
    private static let rows = "Sources/TegakiCalendar/Views/EventDateRows.swift"
    private static let repeatSection = "Sources/TegakiCalendar/Views/EventRepeatSection.swift"
    private static let root = "Sources/TegakiCalendar/Views/CalendarRootScreen.swift"
    private static let weekStart = "Sources/TegakiCalendar/Persistence/WeekStartChoice.swift"

    /// The body of the sheet's `save()` at 5231309 (= 1.6's da70603), in code only (§3.6, 0n-12: not one character changes).
    private static let save5231309 = "guard !isBusy, !isReadOnly else { return } titleError = nil dateError = nil repeatError = nil "
        + "footerError = nil switch form.draft(calendarId: calendarId) { case .failure(let error): if error == .emptyTitle { "
        + "titleError = error.errorDescription titleFocused = true } else if error.isRepeatError { "
        + "repeatError = error.errorDescription } else { dateError = error.errorDescription } case .success(let validated): "
        + "let ask = EventRepeat.ask(recurring: isRecurringEdit, edit: validated.repeatEdit) "
        + "if let kind = RecurrenceScopeKind(ask: ask, edit: validated.repeatEdit) { pendingDraft = validated "
        + "saveScopeKind = kind showSaveScope = true } else { "
        + "submit(.save(validated, span: nil, eraseInk: showEraseOption && eraseInk)) } } }"

    /// 「保存」 in the toolbar at 5231309, in code only (its words blanked): enabled whenever no save runs.
    private static let saveButton5231309 = "Button(isBusy ? L.text( ) : L.text( ), action: save) .fontWeight(.semibold) .disabled(isBusy) }"

    /// What every calendar is (§3.5): the day only, `.graphical`, on the sheet's `pickerCalendar`, in `L.locale`.
    private static let calendarShape = "displayedComponents: [.date]) .datePickerStyle(.graphical) .labelsHidden() "
        + ".environment(\\.calendar, pickerCalendar) .environment(\\.locale, L.locale)"

    // MARK: - The pickers (§3.1 6, §3.5, RD-10)

    /// No compact `DatePicker` of the date and the time is left; each calendar of the sheet and of the repeat's 「日付」 is the
    /// day-only `.graphical` one on `pickerCalendar`; the dates' section places two calendars and two wheels.
    func testTheDatesHaveNoCompactPickerAndEachCalendarIsTheGraphicalOne() throws {
        for path in [Self.sheet, Self.repeatSection] {
            let code = try Self.flatCode(path)
            XCTAssertEqual(Self.count(".hourAndMinute", in: code), 0, "\(path): no picker of the time with the date")
            XCTAssertEqual(Self.count(".datePickerStyle(.compact)", in: code), 0, path)
            XCTAssertEqual(Self.count("DatePicker(", in: code), 1, "\(path): one calendar")
            XCTAssertEqual(Self.count(Self.calendarShape, in: code), Self.count("DatePicker(", in: code),
                           "\(path): every calendar is the graphical day-only one on pickerCalendar (RD-10)")
        }
        let sheet = try Self.flatCode(Self.sheet)
        let dateSection = try Self.block(after: "private var dateSection: some View {", in: sheet)
        XCTAssertEqual(Self.count("DatePicker(", in: dateSection), 0, dateSection)
        XCTAssertEqual(Self.count("dayCalendar(.startDay, startDayBinding)", in: dateSection), 1, dateSection)
        XCTAssertEqual(Self.count("dayCalendar(.endDay, endDayBinding)", in: dateSection), 1, dateSection)
        XCTAssertEqual(Self.count("timeWheel(.startTime, startTimeBinding)", in: dateSection), 1, dateSection)
        XCTAssertEqual(Self.count("timeWheel(.endTime, endTimeBinding)", in: dateSection), 1, dateSection)
    }

    /// The calendars and the wheels use the one `pickerCalendar` the sheet's `init` makes with the app's week start; the
    /// form's calendar stays the form's environment only (RD-10).
    func testTheCalendarsAndTheWheelsUseThePickerCalendar() throws {
        let sheet = try Self.flatCode(Self.sheet)
        let initBody = try Self.block(after: "onSubscribe: (() -> Void)? = nil, windowSize: CGSize? = nil ) {", in: sheet)
        let made = "pickerCalendar = WeekStartChoice.pickerCalendar(form.calendar, weekStart: WeekStartChoice.current)"
        XCTAssertEqual(Self.count(made, in: initBody), 1, initBody)
        XCTAssertEqual(Self.count("WeekStartChoice.pickerCalendar(", in: sheet), 1)
        XCTAssertEqual(Self.count("pickerCalendar =", in: sheet), 1, "made once, in init")
        XCTAssertEqual(Self.count(".environment(\\.calendar, pickerCalendar)", in: sheet), 1)
        XCTAssertEqual(Self.count(".environment(\\.calendar, form.calendar)", in: sheet), 1, "the form's, as in 1.6")

        let wheels = try Self.calls("EventTimeWheel(", in: sheet)
        XCTAssertEqual(wheels.count, 1, "\(wheels)")
        for wheel in wheels {
            XCTAssertEqual(wheel, "EventTimeWheel(date: selection, calendar: pickerCalendar, locale: L.locale)")
        }
        let section = try Self.call("EventRepeatSection(", in: sheet)
        XCTAssertTrue(section.contains("pickerCalendar: pickerCalendar,"), section)
        XCTAssertEqual(Self.count(".environment(\\.calendar, pickerCalendar)", in: try Self.flatCode(Self.repeatSection)), 1)
    }

    // MARK: - The save (§3.6, 0n-12, RD-9)

    /// `save()` and 「保存」 are 5231309's: a struck end stays savable to press and is refused by today's `save()`.
    func testSaveAndTheSaveButtonAreUnchanged() throws {
        let sheet = try Self.flatCode(Self.sheet)
        XCTAssertEqual(try Self.block(after: "private func save() {", in: sheet), Self.save5231309)
        XCTAssertEqual(try Self.block(after: "ToolbarItem(placement: .confirmationAction) {", in: sheet), Self.saveButton5231309)
        XCTAssertEqual(Self.count("endIsBeforeStart", in: sheet), 0, "the sheet does not read the strikethrough itself")
    }

    // MARK: - One open editor (§3.2, RD-7, RD-8)

    /// The sheet sets `openField` only to what `EventDateField.next` and `.after` return (its first value in `init` aside),
    /// hands it on to nothing that could set it, and the screen does not know it.
    func testOnlyNextAndAfterSetTheOpenEditor() throws {
        let sheet = try Self.flatCode(Self.sheet)
        let assignment = try NSRegularExpression(pattern: #"\bopenField\s*=(?!=)\s*(.{0,24})"#)
        let found = assignment.matches(in: sheet, range: NSRange(sheet.startIndex..., in: sheet))
        XCTAssertEqual(found.count, 6, "tapDate's next and the five afters (allDay, fieldsDisabled, repeatEndRow, refused ×2)")
        for match in found {
            let rest = try XCTUnwrap(Range(match.range(at: 1), in: sheet).map { String(sheet[$0]) })
            XCTAssertTrue(rest.hasPrefix("EventDateField.next(") || rest.hasPrefix("EventDateField.after("),
                          "openField = \(rest)… (RD-7)")
        }
        XCTAssertEqual(Self.count("openField = EventDateField.next(open: openField, tapped: field)", in: sheet), 1)
        XCTAssertEqual(Self.count("_openField = State(initialValue:", in: sheet), 1)
        let initBody = try Self.block(after: "onSubscribe: (() -> Void)? = nil, windowSize: CGSize? = nil ) {", in: sheet)
        XCTAssertEqual(Self.count("_openField = State(initialValue:", in: initBody), 1, "its first value, in init")
        XCTAssertEqual(Self.count("$openField", in: sheet), 0, "no binding of it is handed on")
        XCTAssertEqual(Self.count("openField", in: try Self.flatCode(Self.root)), 0, "the screen does not know it (F-10)")
    }

    /// The repeat section reads the sheet's `openField` and hands its tap to the sheet's `tapDate`; it keeps no open state of
    /// its own (RD-8).
    func testTheRepeatSectionReadsTheSheetsOpenEditor() throws {
        let sheet = try Self.flatCode(Self.sheet)
        let section = try Self.call("EventRepeatSection(", in: sheet)
        XCTAssertTrue(section.contains("open: openField,"), section)
        XCTAssertTrue(section.contains("onTapDate: tapDate )"), section)

        let raw = try Self.codeLines(Self.repeatSection)
        for line in raw where line.contains("@State") {
            XCTAssertFalse(line.contains("EventDateField"), "no open state of its own: \(line)")
        }
        let code = try Self.flatCode(Self.repeatSection)
        XCTAssertEqual(Self.count("var open: EventDateField?", in: code), 1)
        XCTAssertEqual(Self.count("if open == .repeatEnd {", in: code), 1, "its calendar opens by the sheet's openField")
        XCTAssertEqual(Self.count("isOpen: open == .repeatEnd,", in: code), 1)
        XCTAssertEqual(Self.count("action: { onTapDate(.repeatEnd) }", in: code), 1)
        XCTAssertEqual(Self.count("EventDateField?", in: code), 1, "only the one it reads")
    }

    /// The closers and the scroll of §3.2: 終日, frozen fields, the repeat's 「日付」 row and a refused 「保存」 go through
    /// `EventDateField.after`; a refusal then scrolls to its red text; an opened editor (and one open when the sheet
    /// appears) scrolls by `scrollTarget`, on the next run loop, and a least scroll settles (L14, L18): it is sent again
    /// after `settleDelay` and whenever the open editor's or the form's laid-out height changes, through `settleAgain`
    /// (now and after the Form's next layout pass, `layoutDelay`), which asks `EventDateSettle.sendsAgain`; the editor's
    /// height also marks its first layout (`heightReported`); a change of the form, the person's scroll and a keyboard end
    /// the settling, which is started only by `EventDateSettle.start`; a settling scroll is sent only to its rows that are out
    /// of sight (`EventDateSight.missing`; the rows, the editors and the form report where they are, inside their ids), and
    /// the form's report sends it `reportDelay` later (L21); a tap closes the keyboard and the red texts first.
    func testTheClosersAndTheScrollAreWired() throws {
        let sheet = try Self.flatCode(Self.sheet)
        for hook in [
            ".onAppear { if let open = openField { scrollToOpen(open, proxy) } }",
            ".onChange(of: openField) { _, open in if let open { scrollToOpen(open, proxy) } }",
            ".onChange(of: form.allDay) { _, on in openField = EventDateField.after(.allDay(on), open: openField) }",
            ".onChange(of: fieldsDisabled) { _, disabled in openField = EventDateField.after(.fieldsDisabled(disabled), open: openField) }",
            ".onChange(of: repeatEndRowShown) { _, shown in openField = EventDateField.after(.repeatEndRow(shown: shown), open: openField) }",
            ".onChange(of: dateError) { _, error in guard error != nil else { return } "
                + "openField = EventDateField.after(.refused, open: openField) scroll([.dateError], anchor: nil, proxy) }",
            ".onChange(of: repeatError) { _, error in guard error != nil else { return } "
                + "openField = EventDateField.after(.refused, open: openField) scroll([.repeatError], anchor: nil, proxy) }",
            // The settling (L18): the editor's height (`EventDateEditor` reports it here) and the form's send it again ...
            ".environment(\\.eventDateEditorHeightChanged, { field in "
                + "settle = settle?.heightReported(field, at: ProcessInfo.processInfo.systemUptime) settleAgain(field, proxy) })",
            ".modifier(EventDateFormWatch(heightChanged: { "
                + "DispatchQueue.main.asyncAfter(deadline: .now() + EventDateScroll.reportDelay) { "
                + "if let open = openField { settleAgain(open, proxy) } } }, personScrolled: { settle = nil }))",
            // ... to its rows that are out of sight (L21): the form gives its rows the box and reports its area ...
            ".environment(\\.eventDateSight, sight) "
                + ".onGeometryChange(for: CGRect.self, of: { $0.frame(in: .global) }) { sight.now.visible = $0 }",
            // ... and the person's touch ends it.
            ".onChange(of: form) { settle = nil }",
            ".onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in settle = nil }",
        ] {
            XCTAssertEqual(Self.count(hook, in: sheet), 1, hook)
        }
        XCTAssertEqual(Self.count(".onChange(of: titleFocused)", in: sheet), 0, "a title keeps the editor open (as Apple's Calendar)")

        XCTAssertEqual(try Self.block(after: "private var repeatEndRowShown: Bool {", in: sheet),
                       "form.repeatPick.frequency != nil && form.repeatEndKind == .date && !repeatDisabled }")
        XCTAssertEqual(try Self.block(after: "private var repeatDisabled: Bool {", in: sheet),
                       "fieldsDisabled || form.repeatNow.lock != .open }")
        XCTAssertTrue(try Self.call("EventRepeatSection(", in: sheet).contains("disabled: repeatDisabled,"))
        XCTAssertEqual(try Self.block(after: "private var roomy: Bool {", in: sheet),
                       "verticalSizeClass != .compact && !dynamicTypeSize.isAccessibilitySize }")
        // The settling (docs/R1_6_1.md L14, L18): the open starts it (`EventDateSettle.start`, nil for an anchored scroll);
        // `settleDelay` later and on each height change `settleAgain` sends the same ids and anchor again when
        // `EventDateSettle.sendsAgain` says so (a least scroll, the editor that opened, still open, within the window).
        XCTAssertEqual(try Self.block(after: "private func scrollToOpen(_ open: EventDateField, _ proxy: ScrollViewProxy) {", in: sheet),
                       "let target = EventDateField.scrollTarget(open: open, roomy: roomy) "
                       + "scroll(target.ids, anchor: target.anchor, proxy) "
                       + "settle = EventDateSettle.start(open, target: target, at: ProcessInfo.processInfo.systemUptime) "
                       + "guard target.settles else { return } "
                       + "DispatchQueue.main.asyncAfter(deadline: .now() + EventDateScroll.settleDelay) { "
                       + "settleAgain(open, proxy) } }")
        // Each settling send goes now and once more after the Form's next layout pass (`layoutDelay`): a height reported now
        // is the editor's own, and the rows below it move only in a later pass (L18).
        XCTAssertEqual(try Self.block(after: "private func settleAgain(_ field: EventDateField, _ proxy: ScrollViewProxy) {", in: sheet),
                       "sendSettling(field, proxy) "
                       + "DispatchQueue.main.asyncAfter(deadline: .now() + EventDateScroll.layoutDelay) { sendSettling(field, proxy) } }")
        XCTAssertEqual(try Self.block(after: "private func sendSettling(_ field: EventDateField, _ proxy: ScrollViewProxy) {", in: sheet),
                       "let target = EventDateField.scrollTarget(open: field, roomy: roomy) "
                       + "let now = ProcessInfo.processInfo.systemUptime "
                       + "guard let settle, settle.sendsAgain(field, open: openField, target: target, at: now) else { return } "
                       + "scroll(target.ids, anchor: target.anchor, proxy, settling: field) }")
        XCTAssertEqual(Self.count("settleAgain(", in: sheet), 4, "its declaration, the settling send and the two heights")
        XCTAssertEqual(Self.count("sendSettling(", in: sheet), 3, "its declaration and settleAgain's two sends")
        let settleSet = try NSRegularExpression(pattern: #"\bsettle\s*=(?!=)\s*(.{0,24})"#)
        let sets = settleSet.matches(in: sheet, range: NSRange(sheet.startIndex..., in: sheet)).compactMap {
            Range($0.range(at: 1), in: sheet).map { String(sheet[$0]) }
        }
        XCTAssertEqual(sets.count, 5, "started at the open, laid out, ended by the form, a scroll and a keyboard: \(sets)")
        XCTAssertEqual(sets.filter { $0.hasPrefix("EventDateSettle.start(") }.count, 1, "\(sets)")
        XCTAssertEqual(sets.filter { $0.hasPrefix("settle?.heightReported(") }.count, 1, "\(sets)")
        XCTAssertEqual(sets.filter { $0.hasPrefix("nil ") || $0 == "nil" || $0.hasPrefix("nil}") }.count, 3, "\(sets)")
        XCTAssertEqual(Self.count("@State private var settle: EventDateSettle?", in: sheet), 1)
        XCTAssertEqual(Self.count("@State private var sight = EventDateSightBox()", in: sheet), 1)
        XCTAssertEqual(Self.count("sight.now", in: sheet), 2, "the form writes its area, the settling scroll reads")
        XCTAssertEqual(Self.count("settling: field)", in: sheet), 1, "the settling scroll only: an open's and a red text's go")

        // The editor reports its laid-out height inside its row (its id stays the row's outermost modifier); the form's
        // watch reports the form's heights (iOS 18: its content and visible heights, after the Form's layout; iOS 17: its
        // frame) and every scroll a person makes (iOS 18 and later).
        let rows = try Self.flatCode(Self.rows)
        let editor = try Self.block(after: "struct EventDateEditor<Content: View>: View {", in: rows)
        XCTAssertTrue(editor.contains("@Environment(\\.eventDateEditorHeightChanged) private var heightChanged"), editor)
        XCTAssertTrue(editor.contains("VStack(spacing: 0) { content() } "
                                      + ".onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { _ in heightChanged?(field) } "
                                      + ".accessibilityElement(children: .contain)"), editor)
        XCTAssertTrue(editor.contains(".modifier(EventDateSightReport(id: .picker(field)))"), editor)
        XCTAssertTrue(try Self.block(after: "struct EventDateSightReport: ViewModifier {", in: rows)
            .contains("content .onGeometryChange(for: CGRect.self, of: { $0.frame(in: .global) }) { sight?.now.rows[id] = $0 } "
                      + ".onDisappear { sight?.now.rows[id] = nil } }"))
        let watch = try Self.block(after: "struct EventDateFormWatch: ViewModifier {", in: rows)
        XCTAssertTrue(watch.contains("if #available(iOS 18.0, *) { content "
                                     + ".onScrollGeometryChange(for: [CGFloat].self, of: { [$0.contentSize.height, $0.containerSize.height] }) "
                                     + "{ _, _ in heightChanged() } "
                                     + ".onScrollPhaseChange { _, phase in if Self.personScrolls(phase) { personScrolled() } } } "
                                     + "else { content.onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { _ in heightChanged() } }"),
                      watch)
        // A settling scroll asks which of its rows are out of sight just before its first send (L21).
        let scroll = try Self.block(after: "private func scroll(_ ids: [EventDateRowID], anchor: UnitPoint?, _ proxy: ScrollViewProxy, "
                                    + "settling field: EventDateField? = nil) {", in: sheet)
        XCTAssertEqual(scroll, "guard !ids.isEmpty else { return } DispatchQueue.main.async { "
                       + "let ids = field.map { sight.now.missing(ids, open: $0) } ?? ids "
                       + "guard let first = ids.first else { return } "
                       + "proxy.scrollTo(first, anchor: anchor) scroll(Array(ids.dropFirst()), anchor: anchor, proxy) } }")
        XCTAssertEqual(try Self.block(after: "private func tapDate(_ field: EventDateField) {", in: sheet),
                       "titleFocused = false dateError = nil repeatError = nil withAnimation(reduceMotion ? nil : .snappy) { "
                       + "openField = EventDateField.next(open: openField, tapped: field) } }")
        let pair = try Self.call("EventDateRow.pair(", in: sheet)
        XCTAssertEqual(pair, "EventDateRow.pair(form: form, titles: dateTitles, open: openField, locale: L.locale, tap: tapDate)")
    }

    /// 「開始」, 「終了」, then 「終日」 (0n-6), each open editor right under its own row, the red text last; the ids are on the
    /// rows, the editors and both red texts (the scroll's targets, §3.2).
    func testTheRowsComeInTheirOrderWithTheirIds() throws {
        let sheet = try Self.flatCode(Self.sheet)
        let dateSection = try Self.block(after: "private var dateSection: some View {", in: sheet)
        var last = -1
        for piece in ["rows.start .modifier(EventDateSightReport(id: .startRow)) .disabled(fieldsDisabled) .id(EventDateRowID.startRow)",
                      "if openField == .startDay {", "if openField == .startTime {",
                      "rows.end .modifier(EventDateSightReport(id: .endRow)) .disabled(fieldsDisabled) .id(EventDateRowID.endRow)",
                      "if openField == .endDay {", "if openField == .endTime {",
                      "Toggle(L.text( ), isOn: allDayBinding) .modifier(EventDateSightReport(id: .allDayRow)) "
                          + ".disabled(fieldsDisabled) .id(EventDateRowID.allDayRow)",
                      "if let dateError = dateError {", ".id(EventDateRowID.dateError)"] {
            let at = try Self.offset(of: piece, in: dateSection)
            XCTAssertGreaterThan(at, last, "\(piece) comes after the one before")
            XCTAssertEqual(Self.count(piece, in: dateSection), 1, piece)
            last = at
        }
        for helper in ["private func dayCalendar(_ field: EventDateField, _ selection: Binding<Date>) -> some View {",
                       "private func timeWheel(_ field: EventDateField, _ selection: Binding<Date>) -> some View {"] {
            let body = try Self.block(after: helper, in: sheet)
            XCTAssertTrue(body.hasPrefix("EventDateEditor(field: field) {"), body)
            XCTAssertTrue(body.hasSuffix(".disabled(fieldsDisabled) .id(EventDateRowID.picker(field)) }"), body)
        }
        // No modifier after a row's id: a Form row wrapped outside its `.id` is not found by `scrollTo` (a logged build
        // of 12/22 with a geometry hook after `.id(EventDateRowID.endRow)` never scrolled, docs/R1_6_1.md L18).
        let afterID = try NSRegularExpression(pattern: #"\.id\(EventDateRowID\.\w+(\(\.?\w+\))?\)\s*\."#)
        for path in [Self.sheet, Self.repeatSection] {
            let code = try Self.flatCode(path)
            let ids = Self.count(".id(EventDateRowID.", in: code)
            XCTAssertGreaterThan(ids, 0, path)
            XCTAssertEqual(afterID.numberOfMatches(in: code, range: NSRange(code.startIndex..., in: code)), 0,
                           "\(path): a modifier after a row's id")
        }
        let repeatCode = try Self.flatCode(Self.repeatSection)
        XCTAssertEqual(Self.count(".id(EventDateRowID.picker(.repeatEnd))", in: repeatCode), 1)
        XCTAssertEqual(Self.count(".id(EventDateRowID.repeatError)", in: repeatCode), 1)
        XCTAssertEqual(Self.count("EventDateEditor(field: .repeatEnd) {", in: repeatCode), 1)
    }

    // MARK: - The time wheel (§3.4)

    /// `makeUIView` is `configure` and the `.valueChanged` target; the one write of the value is the coordinator's
    /// `valueChanged`; `setDate` runs only under `needsSet`; `roundsToMinuteInterval` is not touched (one minute, 0n-35).
    func testTheWheelWritesOnlyWhenTurned() throws {
        let rows = try Self.flatCode(Self.rows)
        let wheel = try Self.block(after: "struct EventTimeWheel: UIViewRepresentable {", in: rows)
        XCTAssertEqual(try Self.block(after: "func makeUIView(context: Context) -> UIDatePicker {", in: wheel),
                       "let picker = UIDatePicker() Self.configure(picker) picker.addTarget(context.coordinator, "
                       + "action: #selector(Coordinator.valueChanged(_:)), for: .valueChanged) return picker }")
        XCTAssertEqual(try Self.block(after: "static func configure(_ picker: UIDatePicker) {", in: wheel),
                       "picker.datePickerMode = .time picker.preferredDatePickerStyle = .wheels "
                       + "picker.minuteInterval = minuteInterval }")
        XCTAssertEqual(Self.count("roundsToMinuteInterval", in: rows), 0)

        let writes = try NSRegularExpression(pattern: #"\bdate\s*=(?!=)"#)
        XCTAssertEqual(writes.numberOfMatches(in: wheel, range: NSRange(wheel.startIndex..., in: wheel)), 1, "one write: \(wheel)")
        XCTAssertEqual(Self.count("$date", in: wheel), 0)
        XCTAssertEqual(Self.count("_date", in: wheel), 0)
        XCTAssertEqual(try Self.block(after: "@objc func valueChanged(_ picker: UIDatePicker) {", in: wheel),
                       "lastSet = picker.date parent.date = picker.date }")

        XCTAssertEqual(Self.count("setDate(", in: wheel), 1)
        XCTAssertEqual(try Self.block(after: "if Self.needsSet(lastSet: coordinator.lastSet, model: date) {", in: wheel),
                       "picker.setDate(date, animated: false) coordinator.lastSet = date }")
        XCTAssertTrue(wheel.contains("func sizeThatFits(_ proposal: ProposedViewSize, uiView picker: UIDatePicker, context: Context) -> CGSize? {"))
    }

    // MARK: - The strikethrough (§3.6, RD-2)

    /// Every button is made with `isStruck: EventDatePill.isStruck(`, and the pill strikes its text by it.
    func testTheButtonsAreStruckByTheDecision() throws {
        for path in [Self.rows, Self.repeatSection] {
            let code = try Self.flatCode(path)
            let made = Self.count("EventDatePill(text:", in: code)
            XCTAssertEqual(made, 1, path)
            XCTAssertEqual(Self.count("isStruck: EventDatePill.isStruck(", in: code), made, path)
        }
        let rows = try Self.flatCode(Self.rows)
        let pill = try Self.block(after: "struct EventDatePill: View {", in: rows)
        XCTAssertEqual(Self.count(".strikethrough(isStruck)", in: pill), 1, pill)
        XCTAssertEqual(Self.count("EventDatePill(", in: try Self.flatCode(Self.sheet)), 0, "the sheet makes its buttons by EventDateRow.pair")
    }

    // MARK: - The week start (§3.5, lint L-14)

    /// The sheet, the rows and the repeat section never name a first weekday (not even in a comment): only
    /// WeekStartChoice.swift does, in `pickerCalendar`.
    func testNoFirstWeekdayOutsideWeekStartChoice() throws {
        for path in [Self.sheet, Self.rows, Self.repeatSection] {
            let text = try String(contentsOf: Self.repository.appendingPathComponent(path), encoding: .utf8)
            XCTAssertFalse(text.contains("firstWeekday"), path)
            XCTAssertFalse(text.contains("firstDayOfWeek"), path)
        }
        let weekStart = try Self.flatCode(Self.weekStart)
        let made = try Self.block(after: "static func pickerCalendar(_ base: Calendar, weekStart: WeekStart) -> Calendar {", in: weekStart)
        XCTAssertEqual(made, "var calendar = base switch weekStart { case .monday: calendar.firstWeekday = 2 "
                       + "case .sunday: calendar.firstWeekday = 1 } return calendar }")
    }

    // MARK: - The sources

    /// The file in code only (comments and strings blanked), every run of white space one space.
    private static func flatCode(_ path: String) throws -> String {
        let url = repository.appendingPathComponent(path)
        return String(WeekMemoSpanTests.codeOnly(try String(contentsOf: url, encoding: .utf8)))
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// The file in code only, line by line.
    private static func codeLines(_ path: String) throws -> [String] {
        let url = repository.appendingPathComponent(path)
        return String(WeekMemoSpanTests.codeOnly(try String(contentsOf: url, encoding: .utf8)))
            .split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
    }

    /// What follows the first `head` (which ends with its "{") in the flat `text`, to the matching "}" (included), with
    /// the space after the head dropped.
    private static func block(after head: String, in text: String) throws -> String {
        let start = try XCTUnwrap(text.range(of: head), "\(head) is in the code")
        var depth = 1
        var end = start.upperBound
        while end < text.endIndex, depth > 0 {
            if text[end] == "{" { depth += 1 } else if text[end] == "}" { depth -= 1 }
            end = text.index(after: end)
        }
        XCTAssertEqual(depth, 0, "the block of \(head) closes")
        return String(text[start.upperBound..<end].dropFirst(text[start.upperBound...].hasPrefix(" ") ? 1 : 0))
    }

    /// The first call that starts with `head` (which ends with its "("), to its matching ")" (included).
    private static func call(_ head: String, in text: String) throws -> String {
        try XCTUnwrap(try calls(head, in: text).first, "\(head) is in the code")
    }

    /// Every call that starts with `head` (which ends with its "("), each to its matching ")" (included). A name that
    /// continues another (`XEventTimeWheel(`) or a declaration (`func head(`) is not one.
    private static func calls(_ head: String, in text: String) throws -> [String] {
        var found: [String] = []
        var from = text.startIndex
        while let start = text.range(of: head, range: from..<text.endIndex) {
            from = start.upperBound
            if start.lowerBound > text.startIndex {
                let before = text[text.index(before: start.lowerBound)]
                if before.isLetter || before.isNumber || before == "_" { continue }
            }
            if text[text.startIndex..<start.lowerBound].hasSuffix("func ") { continue }
            var depth = 1
            var end = start.upperBound
            while end < text.endIndex, depth > 0 {
                if text[end] == "(" { depth += 1 } else if text[end] == ")" { depth -= 1 }
                end = text.index(after: end)
            }
            XCTAssertEqual(depth, 0, "the call \(head) closes")
            found.append(String(text[start.lowerBound..<end]))
        }
        return found
    }

    /// Where `needle` first occurs in `text` (in characters from the start).
    private static func offset(of needle: String, in text: String) throws -> Int {
        let range = try XCTUnwrap(text.range(of: needle), "\(needle) is in the code")
        return text.distance(from: text.startIndex, to: range.lowerBound)
    }

    /// How often `needle` occurs in `text`.
    private static func count(_ needle: String, in text: String) -> Int {
        text.components(separatedBy: needle).count - 1
    }
}
