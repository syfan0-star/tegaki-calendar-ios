import PDFKit
import SwiftUI

// 1.7 (docs/R1_7_CONTRACT.md §3.9's 「表示するページ」, §3.13, §5.5 test 6; 0q-15, 0q-20): the small pages of a pasted PDF,
// to choose the one its label shows on the paper. A `LazyVGrid` makes only the cells in view (MP-4: 57 of 300 cells on an
// iPhone, 255 on an iPad 13), and each cell's picture (256 px, `PDFImport.chooserSide`) is drawn behind, one at a time
// (`PDFPageThumbnails`), by Media's own `PDFImport.chooserThumbnail` (an untrusted PDF is parsed only when it is pasted
// and here, when the page shown changes, §3.9). The page shown now is marked (VoiceOver: selected). A tap on another page
// gives it to the screen (`onChoose`, from 1), which makes the new picture (`PDFImport.choosePage`) and writes the
// label's copy and tombstone; the page shown now, or 「キャンセル」, closes the sheet with nothing changed. The original
// must be on this device first (the screen fetches it, §3.6: 「表示するページ」 takes `body`).

/// The chooser's decisions, pure (PDFPageChooserTests in LabelSheetTests).
enum PDFPageChooserLogic {
    /// A tap on `page` (from 1) while `current` is shown: the page to show, or nil (the same page, or outside the PDF).
    static func choice(_ page: Int, current: Int, pageCount: Int) -> Int? {
        guard page >= 1, page <= pageCount, page != current else { return nil }
        return page
    }

    /// The caption under a page: 「2 ページ」 (`pdf.pages.page`).
    static func caption(_ page: Int) -> String {
        L.format("pdf.pages.page", L.count(page))
    }

    /// The caption as it is shown: at the accessibility sizes the number alone (the words would break in a cell); VoiceOver
    /// always reads `caption`.
    static func shownCaption(_ page: Int, large: Bool) -> String {
        large ? L.count(page) : caption(page)
    }

    // The accessibility identifiers (§7.1: `pdf.pages.*`).
    static let gridIdentifier = "pdf.pages.grid"
    static let cancelIdentifier = "pdf.pages.cancel"
    static func pageIdentifier(_ page: Int) -> String { "pdf.pages.page.\(page)" }
}

/// The pictures of the chooser's cells: asked by the cells in view (`request`), drawn behind one at a time in the order
/// asked, forgotten when their cell left before its turn (`cancel`). Kept while the sheet is open.
@MainActor
final class PDFPageThumbnails: ObservableObject {
    /// The pictures made so far, by page (from 1).
    @Published private(set) var images: [Int: CGImage] = [:]
    /// The pages that could not be drawn (the cell shows its number only).
    @Published private(set) var failed: Set<Int> = []

    private let load: @Sendable (Int) async -> CGImage?
    private var waiting: [Int] = []
    private(set) var running: Int?
    /// How many pictures were asked of `load` (the tests count them).
    private(set) var loads = 0

    /// `load` draws page `n` (from 1); it runs off the main actor, one call at a time.
    init(load: @escaping @Sendable (Int) async -> CGImage?) {
        self.load = load
    }

    /// The pages of the PDF at `documentURL` (on this device), drawn by `PDFImport.chooserThumbnail` at 256 px.
    convenience init(documentURL: URL) {
        let pages = PDFPageSource(url: documentURL)
        self.init(load: { page in
            await Task.detached(priority: .userInitiated) { pages.picture(page: page) }.value
        })
    }

    /// A cell came into view: its picture is drawn when its turn comes (nothing when it is made or waiting already).
    func request(_ page: Int) {
        guard images[page] == nil, !failed.contains(page), running != page, !waiting.contains(page) else { return }
        waiting.append(page)
        pump()
    }

    /// A cell left the view before its picture was started: it is not drawn.
    func cancel(_ page: Int) {
        waiting.removeAll { $0 == page }
    }

    private func pump() {
        guard running == nil, !waiting.isEmpty else { return }
        let page = waiting.removeFirst()
        running = page
        loads += 1
        let load = load
        Task { @MainActor in
            let picture = await load(page)
            if let picture {
                images[page] = picture
            } else {
                failed.insert(page)
            }
            running = nil
            pump()
        }
    }
}

/// The PDF the chooser draws from, opened once on first use (off the main actor). `PDFDocument` is not `Sendable`; this
/// box is used from one drawing at a time only (`PDFPageThumbnails` runs one).
private final class PDFPageSource: @unchecked Sendable {
    private let url: URL
    private var document: PDFDocument?
    private var opened = false

    init(url: URL) {
        self.url = url
    }

    func picture(page: Int) -> CGImage? {
        if !opened {
            opened = true
            if let document = PDFDocument(url: url), !document.isLocked { self.document = document }
        }
        guard let document, page >= 1, page <= document.pageCount else { return nil }
        return PDFImport.chooserThumbnail(document, index: page - 1)
    }
}

/// 「表示するページ」's sheet.
struct PDFPageChooser: View {
    /// The PDF's name (the title's second line) and its page count.
    let name: String
    let pageCount: Int
    /// The page the label shows now (from 1).
    let current: Int
    @ObservedObject var thumbnails: PDFPageThumbnails
    /// Another page was chosen (from 1).
    let onChoose: (Int) -> Void
    /// 「キャンセル」, or the page shown now.
    let onCancel: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private let columns = [GridItem(.adaptive(minimum: 104, maximum: 160), spacing: 16)]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 18) {
                    ForEach(1...max(1, pageCount), id: \.self) { page in
                        cell(page)
                    }
                }
                .padding(16)
                .accessibilityIdentifier(PDFPageChooserLogic.gridIdentifier)
            }
            .navigationTitle(L.text("pdf.pages.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 0) {
                        Text(L.text("pdf.pages.title")).font(.headline)
                        if !name.isEmpty {
                            Text(name).font(.caption).foregroundStyle(.secondary).lineLimit(1).truncationMode(.middle)
                        }
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isHeader)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button(L.text("event.cancel"), action: onCancel)
                        .accessibilityIdentifier(PDFPageChooserLogic.cancelIdentifier)
                }
            }
        }
    }

    private func cell(_ page: Int) -> some View {
        let shown = page == current
        return Button {
            if let chosen = PDFPageChooserLogic.choice(page, current: current, pageCount: pageCount) {
                onChoose(chosen)
            } else {
                onCancel()
            }
        } label: {
            VStack(spacing: 6) {
                picture(page)
                    .frame(height: 140)
                    .frame(maxWidth: .infinity)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .strokeBorder(shown ? Color.accentColor : Color.primary.opacity(0.12), lineWidth: shown ? 3 : 1)
                    )
                Text(PDFPageChooserLogic.shownCaption(page, large: dynamicTypeSize.isAccessibilitySize))
                    .font(.footnote)
                    .foregroundStyle(shown ? Color.accentColor : Color.primary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onAppear { thumbnails.request(page) }
        .onDisappear { thumbnails.cancel(page) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(PDFPageChooserLogic.caption(page))
        .accessibilityAddTraits(shown ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier(PDFPageChooserLogic.pageIdentifier(page))
    }

    @ViewBuilder
    private func picture(_ page: Int) -> some View {
        if let image = thumbnails.images[page] {
            Image(decorative: image, scale: 1)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .background(Color.white)
        } else {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(Color(uiColor: .secondarySystemBackground))
                .aspectRatio(1 / 1.414, contentMode: .fit)
                .overlay {
                    if !thumbnails.failed.contains(page) { ProgressView() }
                }
        }
    }
}
