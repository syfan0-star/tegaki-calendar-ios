import SwiftUI

/// 1.7 (docs/R1_7_CONTRACT.md §3.11): where 「写真と PDF を書き出す」 is: the zip being made (the bodies not on this device are
/// fetched first), the zip made (`MediaExport.doneText`, the share sheet), or the words of a failure.
enum MediaExportPhase: Equatable, Identifiable {
    case building
    case done(MediaExport.Outcome)
    case failed(String)

    /// One sheet for every phase: the sheet stays while the phase changes.
    var id: String { "media-export" }

    var isInProgress: Bool { self == .building }
}

/// The sheet of 「写真と PDF を書き出す」, the look of the export sheet (`ExportSheet`): a spinner while the zip is made, then the
/// words of what went in and the share button (`ShareLink`, the iPad's popover from the button), or the failure in red.
struct MediaExportSheet: View {
    let phase: MediaExportPhase
    let onClose: () -> Void

    var body: some View {
        NavigationStack {
            // At the largest text sizes the words and the two buttons are taller than the sheet: they scroll then.
            ViewThatFits(in: .vertical) {
                page
                ScrollView { page }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationTitle(L.text("settings.media.export"))
            .navigationBarTitleDisplayMode(.inline)
        }
        .interactiveDismissDisabled(phase.isInProgress)
        .presentationDetents([.medium])
    }

    private var page: some View {
        VStack(spacing: 20) {
            Spacer(minLength: 0)
            content
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 32)
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var content: some View {
        switch phase {
        case .building:
            ProgressView()
                .progressViewStyle(.circular)
                .controlSize(.large)
        case .done(let outcome):
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 44))
                .foregroundStyle(Color.green)
            Text(MediaExport.doneText(outcome))
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            ShareLink(item: outcome.url, preview: SharePreview(outcome.url.lastPathComponent, image: Image(systemName: "doc.zipper"))) {
                Label(ExportSheet.shareTitle, systemImage: "square.and.arrow.up")
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, 8)
            Button(ExportSheet.closeTitle, action: onClose)
                .buttonStyle(.bordered)
        case .failed(let message):
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 44))
                .foregroundStyle(Color.red)
            Text(message)
                .font(.body)
                .foregroundStyle(Color.red)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Button(ExportSheet.closeTitle, action: onClose)
                .buttonStyle(.borderedProminent)
                .padding(.top, 8)
        }
    }
}

/// Presents `MediaExportSheet` while `phase` is set (its 「閉じる」 sets it to nil). A modifier of its own, so the screen keeps
/// its one `.sheet(item:)` (the event editor's, counted by the frozen `EventFetchWiringTests`).
struct MediaExportPresenter: ViewModifier {
    @Binding var phase: MediaExportPhase?

    func body(content: Content) -> some View {
        content.sheet(item: $phase) { shown in
            MediaExportSheet(phase: shown) { phase = nil }
        }
    }
}
