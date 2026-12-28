import InkModel
import QuickLook
import SwiftUI
import UIKit

// 1.7 (docs/R1_7_CONTRACT.md §3.1 rows 8 and 19, §3.6, §3.9's 「大きく見る」, §3.13, §5.5 tests 1 and 4; 0q-20, 0q-25):
// the big view of a photo or a PDF (a tap on it, or the menu's 「開く」). The body on this device goes to Quick Look
// (`QLPreviewController`: zoom, and for a PDF every page and its paging), with Quick Look's markup off (§1.4: a PDF is
// never written into and saved again, `editingModeFor` → `.disabled`). Without the body:
// - not arrived yet: 「まだ届いていません」 (`preview.notArrived`) with a spinner, over the thumbnail when there is one; the
//   screen fetches the body (`ItemPreview.shouldFetch`), again as soon as iCloud has it while the view is open, and shows
//   `.ready` when it is in;
// - Low Data Mode: the body is not fetched by itself (§3.6, 0q-25): 「省データモードのため、元の写真を取っていません」
//   (`preview.lowData`) is a button, and a tap fetches it (`onFetch`);
// - not in iCloud either: 「元の写真が iCloud にありません」 (`item.missingInCloud`, P's words of the paper); the body is asked
//   for once more as the view opens (it may have come since).
// A PDF's words name the PDF (D2's X2): 「省データモードのため、元の PDF を取っていません」 (`preview.lowData.pdf`) and
// 「元の PDF が iCloud にありません」 (`item.missingInCloud.pdf`), picked by `kind` (`message(_:kind:)`).
// The screen presents it (a sheet over the paper) and decides the state with `ItemPreview.state`.

/// The big view, as the screen presents it.
struct ItemPreview: View {
    /// What the view shows.
    enum State: Equatable, Sendable {
        /// The body on this device: Quick Look.
        case ready(URL)
        /// Neither here nor known missing: the words and a spinner, while the screen fetches the body.
        case notArrived
        /// Low Data Mode: the words are a button that fetches the body.
        case lowData
        /// Not in iCloud either.
        case missingInCloud
    }

    let state: State
    /// The item's kind: a PDF's words name the PDF (`message(_:kind:)`). A photo by default.
    var kind: PaperItemKind = .photo
    /// The navigation title while the body is not here (a PDF's name, or nothing for a photo).
    var title: String = ""
    /// The thumbnail behind the words (the 512 px one), when this device has it.
    var thumbnail: CGImage? = nil
    /// Low Data Mode's tap: fetch the body now.
    var onFetch: () -> Void = {}
    /// 「完了」.
    let onDone: () -> Void

    /// The view's identifier (the UI tests see the big view open and close: §5.5 tests 1 and 4) and its 「完了」.
    static let identifier = "item.preview"
    static let doneIdentifier = "item.preview.done"
    static let messageIdentifier = "item.preview.message"

    /// The state for an item whose body is at `bodyURL` (nil: not on this device), in Low Data Mode or not, known missing
    /// from iCloud or not. The body wins: a body on this device is shown whatever the network.
    static func state(bodyURL: URL?, lowData: Bool, missingInCloud: Bool) -> State {
        if let bodyURL { return .ready(bodyURL) }
        if missingInCloud { return .missingInCloud }
        if lowData { return .lowData }
        return .notArrived
    }

    /// Does the screen fetch the body as the view opens? Whenever it is not here and Low Data Mode is off (in Low Data Mode
    /// only the tap fetches it), also when iCloud did not have it before: the other device may have sent it since.
    static func shouldFetch(_ state: State) -> Bool {
        state == .notArrived || state == .missingInCloud
    }

    /// Quick Look's title: a PDF's name, else 「写真」 (the file's own name is its hash, which says nothing).
    static func documentTitle(_ title: String) -> String {
        title.isEmpty ? L.text("paste.photo") : title
    }

    /// The words of a state without the body (nil for `.ready`).
    static func message(_ state: State) -> String? {
        switch state {
        case .ready: return nil
        case .notArrived: return L.text("preview.notArrived")
        case .lowData: return L.text("preview.lowData")
        case .missingInCloud: return L.text("item.missingInCloud")
        }
    }

    /// The words of a state for an item of `kind`: a PDF's name the PDF, not the photo (D2's X2); a photo's (and the words
    /// that name neither) are `message(_:)`'s.
    static func message(_ state: State, kind: PaperItemKind) -> String? {
        guard kind == .pdf else { return message(state) }
        switch state {
        case .lowData: return L.text("preview.lowData.pdf")
        case .missingInCloud: return L.text("item.missingInCloud.pdf")
        case .ready, .notArrived: return message(state)
        }
    }

    var body: some View {
        Group {
            if case .ready(let url) = state {
                QuickLookPreview(url: url, title: Self.documentTitle(title), onDone: onDone)
                    .ignoresSafeArea()
            } else {
                waiting
            }
        }
        .accessibilityIdentifier(Self.identifier)
    }

    /// The body is not here: the thumbnail (dimmed) and the words.
    private var waiting: some View {
        NavigationStack {
            ZStack {
                Color(uiColor: .systemBackground).ignoresSafeArea()
                if let thumbnail {
                    Image(decorative: thumbnail, scale: 1)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .opacity(0.35)
                        .padding(24)
                        .accessibilityHidden(true)
                }
                message
                    .padding(24)
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L.text("event.close"), action: onDone)
                        .accessibilityIdentifier(Self.doneIdentifier)
                }
            }
        }
    }

    @ViewBuilder
    private var message: some View {
        let words = Self.message(state, kind: kind) ?? ""
        switch state {
        case .lowData:
            Button(action: onFetch) {
                Label(words, systemImage: "icloud.and.arrow.down")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier(Self.messageIdentifier)
        case .notArrived:
            VStack(spacing: 12) {
                ProgressView()
                Text(words).font(.body).multilineTextAlignment(.center)
            }
            .padding(16)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            // The words alone: combined with the wheel VoiceOver reads its value (「1」) after them.
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(words)
            .accessibilityAddTraits(.isStaticText)
            .accessibilityIdentifier(Self.messageIdentifier)
        case .missingInCloud, .ready:
            Text(words)
                .font(.body)
                .multilineTextAlignment(.center)
                .padding(16)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .accessibilityIdentifier(Self.messageIdentifier)
        }
    }
}

/// `QLPreviewController` for one file, in a navigation controller with 「完了」 on the left; Quick Look's markup is off.
struct QuickLookPreview: UIViewControllerRepresentable {
    let url: URL
    var title: String? = nil
    let onDone: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(url: url, title: title, onDone: onDone)
    }

    func makeUIViewController(context: Context) -> UINavigationController {
        let preview = QLPreviewController()
        preview.dataSource = context.coordinator
        preview.delegate = context.coordinator
        let done = UIBarButtonItem(barButtonSystemItem: .done, target: context.coordinator, action: #selector(Coordinator.done))
        done.accessibilityIdentifier = ItemPreview.doneIdentifier
        preview.navigationItem.leftBarButtonItem = done
        let navigation = UINavigationController(rootViewController: preview)
        navigation.view.accessibilityIdentifier = ItemPreview.identifier
        return navigation
    }

    func updateUIViewController(_ navigation: UINavigationController, context: Context) {
        context.coordinator.onDone = onDone
        if context.coordinator.url != url {
            context.coordinator.url = url
            (navigation.viewControllers.first as? QLPreviewController)?.reloadData()
        }
    }

    /// The data source (one item: the file) and the delegate (no markup).
    final class Coordinator: NSObject, QLPreviewControllerDataSource, QLPreviewControllerDelegate {
        var url: URL
        /// The title Quick Look shows (nil: the file's name).
        let title: String?
        var onDone: () -> Void

        init(url: URL, title: String? = nil, onDone: @escaping () -> Void) {
            self.url = url
            self.title = title
            self.onDone = onDone
        }

        func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
            1
        }

        func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> any QLPreviewItem {
            Item(url: url, title: title)
        }

        /// The file with the title to show.
        private final class Item: NSObject, QLPreviewItem {
            let previewItemURL: URL?
            let previewItemTitle: String?

            init(url: URL, title: String?) {
                previewItemURL = url
                previewItemTitle = title
            }
        }

        /// §1.4: nothing pasted is written into and saved again (MP-5: no markup button showed).
        func previewController(_ controller: QLPreviewController, editingModeFor previewItem: any QLPreviewItem)
            -> QLPreviewItemEditingMode {
            .disabled
        }

        @objc func done() {
            onDone()
        }
    }
}
