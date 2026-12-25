import CoreGraphics
import Foundation
import PDFKit

// 1.7 (docs/R1_7_CONTRACT.md §3.9, §3.17, §3.19; 0q-15, 0q-20, 0q-57, 0q-66): a PDF to a 「書類の札」 (question 1, answer
// ア). Two bodies: the original PDF (`kind` pdf, its thumbnail the first page at 512 px) and the picture of the page
// shown on the paper (`kind` image, 2,048 px on the long side, on white). The item is `tool: pdf` with `img` = the
// picture, `doc` = the original, `page` = 1, `pages`, `name`.
//
// An untrusted PDF is parsed only here: when it is pasted and when the page shown is changed, before anything is saved,
// off the main actor. The picture is drawn into a fixed 2,048 px `CGContext` (the memory is the pixels', not the page
// size's). Each page drawn is timed: over 10 s it is given up (「この PDF は貼れません」). Drawing cannot be stopped
// half-way, so the clock is read after each page; the caller shows the same turning wheel as for photos once a
// moment has passed (`slowAfter`). Other devices only ever receive the pictures. Opening the PDF is Quick Look's.

enum PDFImport {
    /// The largest PDF (MP-4: 24.96 MB was refused, MP-5: 21.9 MB).
    static let maxBytes: Int64 = 20 * 1_048_576
    /// One page may take this long to draw; over it the PDF is refused.
    static let pageSeconds: TimeInterval = 10
    /// After this long an import, a photo's as a PDF's, shows the turning wheel where the paste will lie (0q-66: by time, not by
    /// page size): long enough that a quick one shows none, short enough that nobody pastes again because nothing is seen.
    static let slowAfter: TimeInterval = 0.4
    /// The page picture's long side.
    static let pictureSide: CGFloat = 2_048
    /// The thumbnails of 「表示するページ」's grid.
    static let chooserSide: CGFloat = 256

    enum Failure: Error, Equatable {
        /// 「大きすぎて貼れません（20 MB まで）」 (`import.pdfTooLarge`).
        case tooLarge
        /// 「この PDF は貼れません」 (`import.pdfRefused`): needs a password to open, unreadable (also no page), or a page
        /// took over 10 s.
        case refused
        /// The bodies could not be written.
        case writeFailed
    }

    /// What `importPDF` made: the original and the picture of page 1.
    struct Imported: Equatable, Sendable {
        var document: MediaImported
        var picture: MediaImported
        /// The file name without its extension, at most 100 characters (`name`).
        var name: String
        /// The page shown (1).
        var page: Int
    }

    /// Checks and imports the PDF at `url` (a local file, see `PhotoImport.localCopy`); `fileName` is the picked file's
    /// name. `now` is the clock the page time is read with (the tests move it). Off the main actor.
    static func importPDF(at url: URL, fileName: String, folders: MediaFolders,
                          now: () -> Date = Date.init) throws -> Imported {
        // The size and the lock, before anything is drawn (RI-13's two checks).
        guard let bytes = try? MediaStore.byteCount(url) else { throw Failure.refused }
        guard bytes <= maxBytes else { throw Failure.tooLarge }
        guard let document = PDFDocument(url: url) else { throw Failure.refused } // unreadable, also a PDF of no page
        guard !document.isLocked else { throw Failure.refused } // needs a password (an owner-only one is fine)
        guard document.pageCount > 0 else { throw Failure.refused }
        let picture = try drawPage(document, index: 0, side: pictureSide, now: now)
        let pictureBody = try PhotoImport.write(try encodePicture(picture), ext: "jpg", use: .pdfPage, image: picture,
                                                folders: folders)
        let sha: String
        let wasHere: Bool
        do {
            sha = try PhotoImport.sha256(fileAt: url)
            let fm = FileManager.default
            try fm.createDirectory(at: folders.media, withIntermediateDirectories: true)
            let target = folders.bodyURL(sha: sha, ext: "pdf")
            wasHere = fm.fileExists(atPath: target.path)
            if !wasHere {
                try fm.copyItem(at: url, to: target)
            }
            let thumbScale = MediaStore.thumbSide / CGFloat(max(picture.width, picture.height))
            if let thumb = MediaStore.bake(picture, size: CGSize(width: CGFloat(picture.width) * thumbScale,
                                                                height: CGFloat(picture.height) * thumbScale)) {
                try PhotoImport.writeThumb(of: thumb, to: folders.thumbURL(sha: sha), folder: folders.thumbs)
            }
        } catch {
            throw Failure.writeFailed
        }
        let document17 = MediaImported(sha: sha, use: .pdf, ext: "pdf", bytes: bytes, w: 0, h: 0, pages: document.pageCount,
                                       wasHere: wasHere)
        return Imported(document: document17, picture: pictureBody, name: itemName(fileName), page: 1)
    }

    /// The picture of page `page` (from 1) of the original PDF on this device, for 「表示するページ」: a new body.
    static func pagePicture(documentURL: URL, page: Int, folders: MediaFolders,
                            now: () -> Date = Date.init) throws -> MediaImported {
        guard let document = PDFDocument(url: documentURL), !document.isLocked,
              page >= 1, page <= document.pageCount else { throw Failure.refused }
        let picture = try drawPage(document, index: page - 1, side: pictureSide, now: now)
        return try PhotoImport.write(try encodePicture(picture), ext: "jpg", use: .pdfPage, image: picture, folders: folders)
    }

    /// The picture of page `index` (from 0) in a fixed context of at most `side` px on its long side, on white, the
    /// page's rotation applied. Over `pageSeconds` → `.refused`.
    static func drawPage(_ document: PDFDocument, index: Int, side: CGFloat, now: () -> Date = Date.init) throws -> CGImage {
        guard let page = document.page(at: index) else { throw Failure.refused }
        let started = now()
        let box = page.bounds(for: .cropBox)
        let turned = (page.rotation % 180) != 0
        let size = turned ? CGSize(width: box.height, height: box.width) : box.size
        guard size.width > 0, size.height > 0, size.width.isFinite, size.height.isFinite else { throw Failure.refused }
        let scale = side / max(size.width, size.height)
        let width = max(1, Int((size.width * scale).rounded()))
        let height = max(1, Int((size.height * scale).rounded()))
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
            throw Failure.refused
        }
        context.setFillColor(CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        context.scaleBy(x: CGFloat(width) / size.width, y: CGFloat(height) / size.height)
        page.draw(with: .cropBox, to: context)
        guard now().timeIntervalSince(started) <= pageSeconds else { throw Failure.refused }
        guard let image = context.makeImage() else { throw Failure.refused }
        return image
    }

    /// The page picture is a JPEG at quality 0.8 (a page is mostly flat colour and letters; JPEG keeps it small and every
    /// version reads it).
    static func encodePicture(_ image: CGImage) throws -> Data {
        guard let data = PhotoImport.encode(image, type: "public.jpeg") else { throw Failure.writeFailed }
        return data
    }

    /// 「表示するページ」's thumbnail of page `index` (from 0), 256 px, made on demand off the main actor.
    static func chooserThumbnail(_ document: PDFDocument, index: Int) -> CGImage? {
        try? drawPage(document, index: index, side: chooserSide)
    }

    /// The original's thumbnail made again (page 1 at 512 px).
    static func remakeThumb(sha: String, documentURL: URL, folders: MediaFolders) -> Bool {
        guard let document = PDFDocument(url: documentURL), !document.isLocked, document.pageCount > 0,
              let picture = try? drawPage(document, index: 0, side: MediaStore.thumbSide) else { return false }
        return (try? PhotoImport.writeThumb(of: picture, to: folders.thumbURL(sha: sha), folder: folders.thumbs)) != nil
    }

    /// The item's `name`: the file name without its extension, cut to 100 characters (`PaperItem.maxNameLength`).
    static func itemName(_ fileName: String) -> String {
        let base = (fileName as NSString).deletingPathExtension
        return String(base.prefix(100))
    }

    /// Imports a picked PDF (a copy is made of a security-scoped URL) and takes both bodies into `store`.
    @MainActor
    static func importPDF(at url: URL, store: MediaStore) async throws -> Imported {
        let imported = try await readPDF(at: url, store: store)
        store.adopt(imported.document)
        store.adopt(imported.picture)
        return imported
    }

    /// The same without the last step (as `PhotoImport.readPicture`): the caller keeps the two bodies or lets them go.
    @MainActor
    static func readPDF(at url: URL, store: MediaStore) async throws -> Imported {
        let folders = store.folders
        let fileName = url.lastPathComponent
        return try await Task.detached(priority: .userInitiated) { () throws -> Imported in
            let local = try PhotoImport.localCopy(of: url, folders: folders)
            defer { try? FileManager.default.removeItem(at: local) }
            return try importPDF(at: local, fileName: fileName, folders: folders)
        }.value
    }

    /// 「表示するページ」: the picture of `page` of the original `documentSha` (on this device), taken into `store`.
    @MainActor
    static func choosePage(documentSha: String, page: Int, store: MediaStore) async throws -> MediaImported {
        let picture = try await readPage(documentSha: documentSha, page: page, store: store)
        store.adopt(picture)
        return picture
    }

    /// The same without the last step.
    @MainActor
    static func readPage(documentSha: String, page: Int, store: MediaStore) async throws -> MediaImported {
        guard let url = store.fileURL(sha: documentSha) else { throw Failure.refused }
        let folders = store.folders
        return try await Task.detached(priority: .userInitiated) { () throws -> MediaImported in
            try pagePicture(documentURL: url, page: page, folders: folders)
        }.value
    }
}
