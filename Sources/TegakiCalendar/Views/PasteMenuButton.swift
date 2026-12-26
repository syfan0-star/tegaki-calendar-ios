import Layout
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers
private func mutationAsksForThePhotos() { PHPhotoLibrary.requestAuthorization(for: .readWrite) { _ in } } // MUTATION RI-35
// 1.7 (docs/R1_7_CONTRACT.md §2, §3.1 rows 1–6, §3.8, §3.9, §3.12, §3.14; 0q-18, 0q-19; the lead's L287 decisions 2 and
// 12): 「貼る」 on the toolbar and the two pickers behind it. Three parts, so the screen (role G's core half) wires them
// without this file knowing the page:
//
// - `PasteMenuButton`: the button `ToolbarView` lays at the end of its row and of its column (`paste:`, L287 decision 2).
//   A press asks the screen (`press`, `PasteMenuLogic.press`): on the year page, while read only and on a full page it
//   refuses (`onRefused`, no menu: §3.1 rows 5 and 6, §3.14 — paste is `GatedAction.draw`); else a small menu opens
//   (a `confirmationDialog`, a popover from the button on an iPad, as 「動かす」's) with 「写真」「ファイル（PDF・画像）」
//   「文字の札」, and a choice goes to `onChoose`.
// - `PastePickers` (`.pastePickers(...)`): the photo picker and the file picker, on a view of the screen that stays (not
//   on the toolbar, which can fold while a picker is up). `PhotosPicker` runs in its own process and asks for no access to
//   the library (no authorisation call here or anywhere: ItemWiringTests, RI-35); up to 10 photos in the order chosen,
//   handed over as files (`FileRepresentation`, never `Data`: a 48 MP or ProRAW photo would be decoded whole), the HEIC
//   kept as it is (`preferredItemEncoding: .current`, MP-5) and the place removed where the system offers it
//   (`photosPickerMetadataOptions([.removeLocation])`, iOS 27). The file picker takes one PDF or picture file.
// - `PasteFile` / `PasteImport`: which import a picked file goes to and with which origin (L287 decision 12): a photo of the
//   picker is `PhotoImport.Origin.picker` (no 50 MB limit), a file of the file picker `.file` (the 50 MB limit), a PDF goes
//   to `PDFImport`. The screen places the result (§3.5's target page, the frame and the spinner) and shows the toasts
//   (`PasteMenuLogic.failureText`, `skippedText`, `pageChangedText`).

/// The three entries of 「貼る」's menu, in their order (§3.1 row 1).
enum PasteChoice: String, CaseIterable, Identifiable, Sendable {
    case photo, file, label

    var id: String { rawValue }

    /// The menu's words: `paste.photo` 「写真」, `paste.file` 「ファイル」, `paste.label` 「文字の札」 (§7.1).
    var title: String {
        switch self {
        case .photo: return L.text("paste.photo")
        case .file: return L.text("paste.file")
        case .label: return L.text("paste.label")
        }
    }

    /// The UI tests' handle of the entry (`toolbar.paste.photo` …).
    var identifier: String { "\(PasteMenuButton.identifier).\(rawValue)" }
}

/// Why a press of 「貼る」 opened no menu (§3.1 rows 5 and 6, §3.14).
enum PasteRefusal: Equatable, Sendable {
    /// The year page has no place for an item: 「年のページには貼れません。…」 (`paste.yearRefused`).
    case yearPage
    /// Read only (no subscription): the screen's `blocked(.draw)` (the paywall once, then the read-only toast; no new key).
    case readOnly
    /// The page holds `PaperItems.maxPerPage` items: 「このページにはこれ以上貼れません（30 個まで）」 (`paste.full`).
    case full
    /// The paste before is still on its way: 「取り込んでいます…」 (`import.progress.reading`).
    case importing

    /// The operation the subscription gates for a paste (§3.14: paste is drawing).
    static let gatedAction: GatedAction = .draw

    /// The toast's words; nil for `readOnly`, which goes the screen's `blocked(gatedAction)` way.
    var toastText: String? {
        switch self {
        case .yearPage: return L.text("paste.yearRefused")
        case .full: return L.text("paste.full")
        case .importing: return L.text("import.progress.reading")
        case .readOnly: return nil
        }
    }
}

/// What a press of 「貼る」 does.
enum PastePress: Equatable, Sendable {
    case menu
    case refuse(PasteRefusal)
}

/// One picked file on its way to an import (L287 decision 12).
struct PasteFile: Equatable, Sendable {
    enum Kind: Equatable, Sendable {
        /// A photo or a picture file: `PhotoImport`.
        case picture
        /// `PDFImport` (a 「書類の札」, §3.9).
        case pdf
    }

    var url: URL
    var kind: Kind
    /// `.picker` for the photo picker's files (no 50 MB limit), `.file` for the file picker's (§3.8).
    var origin: PhotoImport.Origin
    /// The URL is the file picker's (security-scoped): the import copies it first (`PhotoImport.localCopy`).
    var copy: Bool
    /// The file is this app's own copy of a picked photo (`PasteMenuLogic.keep`): removed once it is imported.
    var temporary: Bool

    /// A photo of `PhotosPicker`, copied out of the picker's hands (`PickedPhotoFile`).
    static func fromPicker(_ url: URL) -> PasteFile {
        PasteFile(url: url, kind: .picture, origin: .picker, copy: false, temporary: true)
    }

    /// The file of `fileImporter`: a PDF by its type, anything else a picture (ImageIO refuses what it cannot read).
    static func fromImporter(_ url: URL) -> PasteFile {
        PasteFile(url: url, kind: PasteMenuLogic.isPDF(url) ? .pdf : .picture, origin: .file, copy: true, temporary: false)
    }
}

/// What the pickers handed over.
enum PastePick: Equatable, Sendable {
    /// The photos to paste in the order chosen (at most the page's room), how many were chosen beyond the room
    /// (`skipped`: 「n 枚は貼りませんでした」 `paste.someSkipped`) and how many could not be read (`import.photoFailed`).
    case photos([PasteFile], skipped: Int, failed: Int)
    /// The one file of the file picker.
    case file(PasteFile)
}

/// The decisions of 「貼る」, pure (PasteMenuTests).
enum PasteMenuLogic {
    /// At most this many photos per pick (§3.1 row 2; `PhotosPicker`'s `maxSelectionCount`).
    static let maxPhotos = PhotoImport.maxPerPick
    /// The file picker's types (§3.1 row 3): a PDF or a picture file, one at a time.
    static let fileTypes: [UTType] = [.pdf, .image]
    /// The folder the picked photos are copied to before the picker removes them (under the app's temporary folder).
    static let keepFolderName = "tegaki-paste"

    /// A press of 「貼る」 on a page of `kind`, with editing allowed or not (`AccessState.canEdit`), when `room` more items
    /// fit on the target page (`PaperItems.room`). The year page refuses first (no item can go there whatever the
    /// subscription), then read only (the paywall's way), then a full page.
    static func press(kind: PageKind, canEdit: Bool, room: Int) -> PastePress {
        if kind == .year { return .refuse(.yearPage) }
        if !canEdit { return .refuse(.readOnly) }
        if room <= 0 { return .refuse(.full) }
        return .menu
    }

    /// Of `picked` photos, how many go on a page with `room` left, and how many are left out (§3.1 row 6: 10 chosen with 3
    /// left → 3 pasted and a toast for 7).
    static func split(picked: Int, room: Int) -> (take: Int, skipped: Int) {
        let take = max(0, min(picked, room))
        return (take, max(0, picked - take))
    }

    /// The toast for photos left out (`paste.someSkipped`, a plural); nil when none was.
    static func skippedText(_ skipped: Int) -> String? {
        guard skipped > 0 else { return nil }
        return L.plural("paste.someSkipped", count: skipped, L.count(skipped))
    }

    /// The toast for photos not pasted because the page shown changed while they were read (§3.5, `paste.pageChanged`, a
    /// plural); nil when none was.
    static func pageChangedText(_ count: Int) -> String? {
        guard count > 0 else { return nil }
        return L.plural("paste.pageChanged", count: count, L.count(count))
    }

    /// Which toast an import that failed shows (§3.8, §3.9, §7.1): a picture over 50 MB or 100 million pixels →
    /// `import.imageTooLarge`; a PDF over 20 MB → `import.pdfTooLarge`; a PDF that needs a password, cannot be read, has no
    /// page or took over 10 s → `import.pdfRefused`; anything else (a photo that cannot be read or written, a picker that
    /// handed nothing) → `import.photoFailed`.
    static func failure(_ error: Error) -> ImportFailure {
        if let failure = error as? PhotoImport.Failure, failure == .tooLarge { return .imageTooLarge }
        if let failure = error as? PDFImport.Failure {
            return failure == .tooLarge ? .pdfTooLarge : .pdfRefused
        }
        return .photoFailed
    }

    /// The toast of an import that failed.
    static func failureText(_ error: Error) -> String {
        failure(error).text
    }

    /// The four toasts of a failed import (§7.1).
    enum ImportFailure: Equatable, Sendable {
        case imageTooLarge, pdfTooLarge, pdfRefused, photoFailed

        var text: String {
            switch self {
            case .imageTooLarge: return L.text("import.imageTooLarge")
            case .pdfTooLarge: return L.text("import.pdfTooLarge")
            case .pdfRefused: return L.text("import.pdfRefused")
            case .photoFailed: return L.text("import.photoFailed")
            }
        }
    }

    /// Is the file a PDF (by its extension's type)? A file of no known type is a picture.
    static func isPDF(_ url: URL) -> Bool {
        guard let type = UTType(filenameExtension: url.pathExtension) else { return false }
        return type.conforms(to: .pdf)
    }

    /// The folder `keep` copies into.
    static func keepFolder(in base: URL = FileManager.default.temporaryDirectory) -> URL {
        base.appendingPathComponent(keepFolderName, isDirectory: true)
    }

    /// A copy of the picker's file (valid only while the picker's call lasts) under a new name of its own, with the file's
    /// extension (ImageIO reads the type from the bytes either way).
    static func keep(_ file: URL, in base: URL = FileManager.default.temporaryDirectory) throws -> URL {
        let folder = keepFolder(in: base)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let ext = file.pathExtension.isEmpty ? "" : "." + file.pathExtension.lowercased()
        let copy = folder.appendingPathComponent(UUID().uuidString.lowercased() + ext, isDirectory: false)
        try FileManager.default.copyItem(at: file, to: copy)
        return copy
    }
}

/// 「貼る」 (§3.12): `ToolbarView` gives it the tool buttons' face (`withFace`) and lays it at the end of its row and column.
/// VoiceOver reads 「貼る」 with the hint 「写真・ファイル・文字の札を貼ります」; the identifier is `toolbar.paste` (§7.1).
struct PasteMenuButton: View {
    /// What a press does now (`PasteMenuLogic.press` with the page's kind, `canEdit` and the room).
    var press: () -> PastePress
    /// The press opened no menu: the screen's toast or `blocked(.draw)`.
    var onRefused: (PasteRefusal) -> Void
    /// An entry of the menu: `.photo` and `.file` open the pickers (`PastePickers`), `.label` the label sheet (`LabelSheet`).
    var onChoose: (PasteChoice) -> Void
    /// The menu is shown: the screen's state when it passes one (a photo can open it), else the button's own.
    var menuShown: Binding<Bool>?
    /// The paste before is still on its way: a turning wheel stands in the face's place, a press says so (`press` refuses with
    /// `.importing`).
    var busy: Bool
    /// The face `ToolbarView` draws (`withFace`); nothing until then.
    private(set) var face = AnyView(EmptyView())

    @State private var ownMenuShown = false

    /// The UI tests' handle and the accessibility identifier (§7.1, not translated).
    static let identifier = "toolbar.paste"
    /// The face's mark (SF Symbols).
    static let symbol = "photo.badge.plus"
    /// 「貼る」 (`toolbar.paste`) and its hint (`toolbar.paste.hint`).
    static var title: String { L.text("toolbar.paste") }
    static var hint: String { L.text("toolbar.paste.hint") }

    init(press: @escaping () -> PastePress, onRefused: @escaping (PasteRefusal) -> Void,
         onChoose: @escaping (PasteChoice) -> Void, menuShown: Binding<Bool>? = nil, busy: Bool = false) {
        self.press = press
        self.onRefused = onRefused
        self.onChoose = onChoose
        self.menuShown = menuShown
        self.busy = busy
    }

    /// The same button drawn with `face` (the toolbar's face of a tool button).
    func withFace<Face: View>(_ face: Face) -> PasteMenuButton {
        var button = self
        button.face = AnyView(face)
        return button
    }

    private var shown: Binding<Bool> {
        menuShown ?? $ownMenuShown
    }

    var body: some View {
        Button(action: pressed) {
            face
                .opacity(busy ? 0 : 1)
                .overlay {
                    if busy {
                        PasteBusyWheel()
                    }
                }
                // The hidden face takes no touch of its own.
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Self.title)
        .accessibilityValue(busy ? L.text("import.progress.reading") : "")
        .accessibilityHint(Self.hint)
        .accessibilityIdentifier(Self.identifier)
        .confirmationDialog(Self.title, isPresented: shown, titleVisibility: .hidden) {
            ForEach(PasteChoice.allCases) { choice in
                Button(choice.title) { onChoose(choice) }
                    .accessibilityIdentifier(choice.identifier)
            }
            Button(L.text("event.cancel"), role: .cancel) {}
        }
    }

    /// Returns once the menu has left the screen, after `least` s at the earliest. A sheet or a picker asked for while the menu
    /// still comes up or closes is refused by UIKit or goes with it, and the photo picker then comes no more. After `most` s it
    /// returns whatever lies there.
    @MainActor
    static func menuHasGone(least: Double, most: Double = 3) async {
        let deadline = Date().addingTimeInterval(most)
        try? await Task.sleep(for: .seconds(least))
        var free = 0
        while free < 2, Date() < deadline {
            let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            let scene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
            let window = scene?.windows.first(where: \.isKeyWindow) ?? scene?.windows.first
            free = window?.rootViewController?.presentedViewController == nil ? free + 1 : 0
            try? await Task.sleep(for: .milliseconds(30))
        }
    }

    /// A press: the menu, or the refusal (no menu).
    private func pressed() {
        switch press() {
        case .menu:
            guard shown.wrappedValue else {
                shown.wrappedValue = true
                return
            }
            // The button was reached, so no menu lies over the screen: one that still counts as shown is not there. Setting true
            // again would do nothing.
            shown.wrappedValue = false
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(50))
                shown.wrappedValue = true
            }
        case .refuse(let refusal):
            onRefused(refusal)
        }
    }
}

/// A photo of the picker as a file (`FileRepresentation`): the picker's file lasts only for the call, so it is copied to
/// this app's own temporary file at once (`PasteMenuLogic.keep`).
struct PickedPhotoFile: Transferable {
    let url: URL

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(importedContentType: .image) { received in
            PickedPhotoFile(url: try PasteMenuLogic.keep(received.file))
        }
    }
}

/// The photo picker and the file picker of 「貼る」, on a view of the screen that stays while they are up.
struct PastePickers: ViewModifier {
    /// `.photo` shows the photo picker, `.file` the file picker; set back to nil when it closes. (`.label` is the screen's
    /// label sheet and shows nothing here.)
    @Binding var shown: PasteChoice?
    /// How many more items fit on the target page now (`PaperItems.room`): the photos beyond it are not loaded.
    var room: () -> Int
    /// Photos were chosen and are being handed over; `onPicked` always follows.
    var onPicking: () -> Void
    var onPicked: (PastePick) -> Void
    /// The file picker failed (not a cancel).
    var onFailed: (Error) -> Void

    @State private var selection: [PhotosPickerItem] = []

    func body(content: Content) -> some View {
        withoutPlace(
            content.photosPicker(isPresented: showing(.photo), selection: $selection,
                                 maxSelectionCount: PasteMenuLogic.maxPhotos, selectionBehavior: .ordered,
                                 matching: .images, preferredItemEncoding: .current)
        )
        .fileImporter(isPresented: showing(.file), allowedContentTypes: PasteMenuLogic.fileTypes) { result in
            switch result {
            case .success(let url):
                onPicked(.file(PasteFile.fromImporter(url)))
            case .failure(let error):
                onFailed(error)
            }
        }
        .onChange(of: selection) {
            picked()
        }
    }

    /// The picker removes the place of the photos where the system can (iOS 27; below, the import writes the pixels only).
    @ViewBuilder
    private func withoutPlace<V: View>(_ view: V) -> some View {
        if #available(iOS 27, *) {
            view.photosPickerMetadataOptions([.removeLocation])
        } else {
            view
        }
    }

    private func showing(_ choice: PasteChoice) -> Binding<Bool> {
        Binding(get: { shown == choice }, set: { if !$0, shown == choice { shown = nil } })
    }

    /// The chosen photos, loaded one by one in their order as files (at most the room; the rest counted as skipped).
    private func picked() {
        let items = selection
        guard !items.isEmpty else { return }
        selection = []
        let split = PasteMenuLogic.split(picked: items.count, room: room())
        let report = onPicked
        onPicking()
        Task { @MainActor in
            var files: [PasteFile] = []
            var failed = 0
            for item in items.prefix(split.take) {
                if let photo = try? await item.loadTransferable(type: PickedPhotoFile.self) {
                    files.append(PasteFile.fromPicker(photo.url))
                } else {
                    failed += 1
                }
            }
            report(.photos(files, skipped: split.skipped, failed: failed))
        }
    }
}

extension View {
    /// 「貼る」's photo and file pickers (`PastePickers`).
    func pastePickers(shown: Binding<PasteChoice?>, room: @escaping () -> Int, onPicking: @escaping () -> Void = {},
                      onPicked: @escaping (PastePick) -> Void, onFailed: @escaping (Error) -> Void) -> some View {
        modifier(PastePickers(shown: shown, room: room, onPicking: onPicking, onPicked: onPicked, onFailed: onFailed))
    }
}

/// The imports of a picked file (L287 decision 12): the origin is the file's own (`PasteFile`), never the caller's.
enum PasteImport {
    /// A photo or a picture file → a body in `store`; this app's own copy of a picked photo is removed afterwards.
    @MainActor
    static func importPicture(_ file: PasteFile, store: MediaStore) async throws -> MediaImported {
        defer {
            if file.temporary { try? FileManager.default.removeItem(at: file.url) }
        }
        return try await PhotoImport.importPicture(at: file.url, store: store, copy: file.copy, origin: file.origin)
    }

    /// A PDF of the file picker → its two bodies in `store` (`PDFImport` copies the security-scoped file itself).
    @MainActor
    static func importPDF(_ file: PasteFile, store: MediaStore) async throws -> PDFImport.Imported {
        try await PDFImport.importPDF(at: file.url, store: store)
    }
}
