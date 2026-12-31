import SwiftUI

/// The notice under the header: a line of text (`lines` at the most) and a small button. The calendar's access and, on an iPhone,
/// the read-only mode are told here (`CalendarRootScreen`). A view of its own since 1.9, so `NoticeRowTests` can measure it on
/// the narrow windows in the ten languages.
struct NoticeRow: View {
    var text: String
    var buttonTitle: String?
    var lines: Int? = 2
    var action: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.circle")
                .foregroundStyle(.secondary)
            Text(text)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .lineLimit(lines)
            Spacer(minLength: 0)
            if let buttonTitle {
                Button(buttonTitle, action: action)
                    .buttonStyle(.bordered)
                    .controlSize(.small)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
        .background { StripGround(color: Color(uiColor: .secondarySystemBackground)) }
    }
}
