import DayKit
import XCTest
@testable import TegakiCalendar

/// 1.8: an event saved into a calendar that is off in the settings' 「表示するカレンダー」 is not on the paper. On 2026-12-27 three
/// events moved to such a calendar looked lost and were made again. The event sheet now says so under the row 「カレンダー」, and
/// the toast after the save does.
@MainActor
final class HiddenCalendarTests: XCTestCase {
    private func option(_ id: String, hidden: Bool = false) -> CalendarOption {
        var option = CalendarOption(id: id, title: "Calendar \(id)", colorHex: "#000000", sourceTitle: "S", isWritable: true,
                                    isSubscribed: false, isBirthday: false)
        option.isHidden = hidden
        return option
    }

    func testOnlyACalendarOfTheListThatIsOffIsHidden() {
        let list = [option("a"), option("b", hidden: true)]
        XCTAssertFalse(list[0].isHidden, "every option of before is shown")
        XCTAssertFalse(EventCalendarRule.isHidden("a", in: list))
        XCTAssertTrue(EventCalendarRule.isHidden("b", in: list))
        XCTAssertFalse(EventCalendarRule.isHidden("c", in: list), "a calendar the list does not have is not told")
        XCTAssertFalse(EventCalendarRule.isHidden("b", in: []))
    }

    func testTheToastNamesTheHiddenCalendar() {
        let list = [option("a"), option("b", hidden: true)]
        for id in ["a", "c"] {
            let saved = EventCalendarRule.savedToast(id, in: list, else: "saved")
            XCTAssertEqual(saved.text, "saved", id)
            XCTAssertEqual(saved.duration, ToastView.duration, id)
        }
        let saved = EventCalendarRule.savedToast("b", in: list, else: "saved")
        XCTAssertEqual(saved.text, "保存しました。「Calendar b」は表示していないカレンダーなので、予定はページに出ません。")
        XCTAssertEqual(saved.duration, ToastView.errorDuration, "two sentences stay longer")
        for language in UILanguage.allCases {
            let value = L.value("toast.event.hiddenCalendar", in: language)
            XCTAssertEqual(value?.components(separatedBy: "%@").count, 2, "\(language): the calendar's name once")
            XCTAssertNotNil(L.value("event.calendarHiddenNote", in: language), "\(language)")
        }
    }

    /// The note names the setting by the words of its row, in every language.
    func testTheNoteNamesTheSetting() throws {
        for language in UILanguage.allCases {
            let note = try XCTUnwrap(L.value("event.calendarHiddenNote", in: language))
            let row = try XCTUnwrap(L.value("settings.calendar.shown", in: language))
            XCTAssertTrue(note.contains(row), "\(language): \(note)")
        }
    }

    /// The options carry the settings' choice, the default for new events stays as it was, and a rule's list keeps the mark.
    func testTheOptionsKeepTheMark() {
        let current = option("a"), off = option("b", hidden: true)
        let choices = EventCalendarRule.choices(current: current, all: [current, off], lock: .open)
        XCTAssertEqual(choices.map(\.isHidden), [false, true])
        let demo = ScreenshotMode.calendarOptions
        XCTAssertEqual(demo.filter(\.isHidden), [], "no demo calendar is hidden")
        let hidden = ScreenshotMode.CalendarShot.hidden.options(demo).filter(\.isHidden)
        XCTAssertEqual(hidden.map(\.id), ["demo-work"])
    }

    // MARK: - The wiring (read in code only: the words between quotes are blank)

    private func flatCode(_ path: String) throws -> String {
        let url = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/TegakiCalendar/" + path)
        return String(WeekMemoSpanTests.codeOnly(try String(contentsOf: url, encoding: .utf8)))
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    func testBothSavesAndTheSheetTellIt() throws {
        let screen = try flatCode("Views/CalendarRootScreen.swift")
        XCTAssertEqual(screen.components(separatedBy: "showSaved(draft, else: L.text( ))").count, 3, "a new event and a changed one")
        XCTAssertTrue(screen.contains("EventCalendarRule.savedToast(draft.calendarId, in: model.calendarOptions, else: text) "
                                      + "showToast(saved.text, duration: saved.duration)"))
        let model = try flatCode("Calendar/EventStoreModel.swift")
        XCTAssertTrue(model.contains("var option = CalendarOption(calendar: $0) option.isHidden = isHidden($0) return option"))
        let sheet = try flatCode("Views/EventEditorSheet.swift")
        XCTAssertTrue(sheet.contains("private var showsHiddenNote: Bool { !isReadOnly && EventCalendarRule.isHidden(calendarId, in: calendars) }"),
                      "a sheet that only shows the event does not tell it")
        XCTAssertTrue(sheet.contains("if showsHiddenNote { Label(L.text( ), systemImage: )"))
    }
}
