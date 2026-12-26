import CoreGraphics
import CryptoKit
import Foundation
import ImageIO

// 1.7 (docs/R1_7_CONTRACT.md §3.8, §3.17, §3.19; 0q-19, 0q-57, 0q-62, 0q-63, 0q-65, 0q-67, 0q-68): one photo or picture
// file to a body. `PhotosPicker` hands a file (`FileRepresentation`, `preferredItemEncoding: .current`, the location
// removed by `.photosPickerMetadataOptions` where it exists: the picker's part is `PasteMenuButton`, role G);
// `fileImporter` hands a picture file. Either way this:
//
// 1. refuses a picture file over 50 MB (`fileImporter` only: a picker's 48 MP ProRAW is 75 MB and more) or any picture
//    over 100 million pixels before decoding anything (the pixel count from the properties);
// 2. decodes at most 2,048 px on the long side with the orientation applied (`CGImageSourceCreateThumbnailAtIndex`; a
//    smaller picture keeps its size);
// 3. bakes it into a plain 8-bit sRGB bitmap on white (`MediaStore.bake`): a picture made from a HEIC stays undecoded
//    otherwise and decodes its source again on every use (MP-1);
// 4. writes only the pixels, HEIC at quality 0.8 (JPEG at 0.8 when HEIC cannot be written, or `forceJPEG`): nothing of
//    the source's properties is given to the encoder, so the place, the time and the camera are gone (§3.19's MP-6 form
//    lists the keys the encoder writes on its own);
// 5. names it by its sha256 (`media/<sha>.heic`) and writes the 512 px JPEG thumbnail.
//
// It runs off the main actor (one photo at a time, the caller's task); `MediaStore.adopt` takes the result in on main.

enum PhotoImport {
    /// A picture file is refused above this many bytes (the picker's photos are not limited by it: `Origin`).
    static let maxFileBytes: Int64 = 50 * 1_048_576
    /// …and above this many pixels (a decompression bomb), read before decoding.
    static let maxPixels: Int64 = 100_000_000
    /// The long side of a stored picture.
    static let longSide: CGFloat = 2_048
    /// HEIC and JPEG quality, written out (0q-65: the default happens to be the same today, but is the OS's to change).
    static let quality: Double = 0.8
    /// At most this many photos per pick (the picker's `maxSelectionCount`).
    static let maxPerPick = 10

    /// Where a picture comes from (§3.8): the 50 MB limit is the picture files' (`fileImporter`); a photo from the picker
    /// (`PhotosPicker`'s `FileRepresentation`) has only the 100 million pixel limit.
    enum Origin: Sendable {
        case picker
        case file
    }

    enum Failure: Error, Equatable {
        /// 「この画像は大きすぎて貼れません」 (`import.imageTooLarge`).
        case tooLarge
        /// 「この写真は貼れません」 (`import.photoFailed`): not a picture ImageIO can read.
        case unreadable
        /// The body could not be written.
        case writeFailed
    }

    #if DEBUG
    /// Tests only (MP-10's CI half): write JPEG even where HEIC can be written, so both ways run. Not in a release build.
    nonisolated(unsafe) static var forceJPEG = false
    #endif

    /// `forceJPEG`, false in a release build.
    private static var jpegForced: Bool {
        #if DEBUG
        return forceJPEG
        #else
        return false
        #endif
    }

    /// The type identifiers this system's ImageIO can write (`CGImageDestinationCopyTypeIdentifiers`).
    static func writableTypes() -> [String] {
        (CGImageDestinationCopyTypeIdentifiers() as? [String]) ?? []
    }

    /// True when HEIC can be written here.
    static var canWriteHEIC: Bool {
        writableTypes().contains("public.heic")
    }

    /// One line for the test log (MP-10): how many types, whether HEIC, the list.
    static func writableTypesLine() -> String {
        let types = writableTypes()
        return "CGImageDestinationCopyTypeIdentifiers n=\(types.count) heic=\(types.contains("public.heic")) "
            + types.joined(separator: ",")
    }

    /// Imports the picture at `url` (a local file: see `localCopy`) into `folders`. Off the main actor. A picture file
    /// (`.file`) over 50 MB is refused by its size; every picture over 100 million pixels by its header.
    static func importPicture(at url: URL, folders: MediaFolders, origin: Origin = .file) throws -> MediaImported {
        guard let bytes = try? MediaStore.byteCount(url) else { throw Failure.unreadable }
        guard origin == .picker || bytes <= maxFileBytes else { throw Failure.tooLarge }
        guard let source = CGImageSourceCreateWithURL(url as CFURL, [kCGImageSourceShouldCache: false] as CFDictionary) else {
            throw Failure.unreadable
        }
        return try importPicture(source: source, folders: folders)
    }

    /// The same from bytes in memory (the screenshot mode's drawn pictures, the tests).
    static func importPicture(data: Data, folders: MediaFolders) throws -> MediaImported {
        guard Int64(data.count) <= maxFileBytes else { throw Failure.tooLarge }
        guard let source = CGImageSourceCreateWithData(data as CFData, [kCGImageSourceShouldCache: false] as CFDictionary) else {
            throw Failure.unreadable
        }
        return try importPicture(source: source, folders: folders)
    }

    /// Steps 1–5 on an image source.
    static func importPicture(source: CGImageSource, folders: MediaFolders) throws -> MediaImported {
        guard CGImageSourceGetCount(source) > 0 else { throw Failure.unreadable }
        // 1. The pixel count, before anything is decoded (only these two numbers are read from the properties).
        let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any]
        let width = (properties?[kCGImagePropertyPixelWidth] as? NSNumber)?.int64Value ?? 0
        let height = (properties?[kCGImagePropertyPixelHeight] as? NSNumber)?.int64Value ?? 0
        guard width > 0, height > 0 else { throw Failure.unreadable }
        guard width * height <= maxPixels else { throw Failure.tooLarge }
        // 2. At most 2,048 px, the orientation applied.
        let side = min(longSide, CGFloat(max(width, height)))
        let options: [CFString: Any] = [
            kCGImageSourceThumbnailMaxPixelSize: Int(side),
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceShouldCacheImmediately: true,
        ]
        guard let decoded = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary),
              // 3. Baked into a plain bitmap.
              let baked = MediaStore.bake(decoded) else { throw Failure.unreadable }
        // 4. Only the pixels: nothing of the source's properties goes to the encoder (RI-12's line).
        let (data, ext) = try encode(baked, sourceProperties: properties) // MUTATION RI-12
        return try write(data, ext: ext, use: .photo, image: baked, folders: folders)
    }

    /// The pixels of `image` as HEIC (or JPEG), quality 0.8. `sourceProperties` is always nil in the app (the importer
    /// copies nothing of the source); it is there so the one line that decides it is plain to read.
    static func encode(_ image: CGImage, sourceProperties: [CFString: Any]?) throws -> (Data, String) {
        if !jpegForced, let heic = encode(image, type: "public.heic", sourceProperties: sourceProperties) { return (heic, "heic") }
        if let jpeg = encode(image, type: "public.jpeg", sourceProperties: sourceProperties) { return (jpeg, "jpg") }
        throw Failure.writeFailed
    }

    /// One encoding; nil when this system cannot write `type`. The encoder gets the quality and nothing else (plus
    /// `sourceProperties` when given, which the app never does).
    static func encode(_ image: CGImage, type: String, sourceProperties: [CFString: Any]? = nil) -> Data? {
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(data as CFMutableData, type as CFString, 1, nil) else { return nil }
        var options: [CFString: Any] = sourceProperties ?? [:]
        options[kCGImageDestinationLossyCompressionQuality] = quality
        CGImageDestinationAddImage(destination, image, options as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return data as Data
    }

    /// Names `data` by its sha256, writes it to `media/<sha>.<ext>` (atomic; the same bytes already there are kept) and
    /// the 512 px thumbnail of `image` to `thumbs/<sha>.jpg`.
    static func write(_ data: Data, ext: String, use: MediaUse, image: CGImage, folders: MediaFolders) throws -> MediaImported {
        let sha = sha256(data)
        let fm = FileManager.default
        var wasHere = false
        do {
            try fm.createDirectory(at: folders.media, withIntermediateDirectories: true)
            let target = folders.bodyURL(sha: sha, ext: ext)
            wasHere = fm.fileExists(atPath: target.path)
            if !wasHere {
                try data.write(to: target, options: [.atomic])
            }
            try writeThumb(of: image, to: folders.thumbURL(sha: sha), folder: folders.thumbs)
        } catch {
            throw Failure.writeFailed
        }
        return MediaImported(sha: sha, use: use, ext: ext, bytes: Int64(data.count), w: image.width, h: image.height, pages: 0,
                             wasHere: wasHere)
    }

    /// The 512 px JPEG (quality 0.8) of `image`.
    static func writeThumb(of image: CGImage, to url: URL, folder: URL) throws {
        let scale = min(1, MediaStore.thumbSide / CGFloat(max(image.width, image.height)))
        let size = CGSize(width: CGFloat(image.width) * scale, height: CGFloat(image.height) * scale)
        guard let small = MediaStore.bake(image, size: size), let jpeg = encode(small, type: "public.jpeg") else {
            throw Failure.writeFailed
        }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try jpeg.write(to: url, options: [.atomic])
    }

    /// A thumbnail made again from a body on this device (the Caches were purged before the body was sent).
    static func remakeThumb(sha: String, bodyURL: URL, folders: MediaFolders) -> Bool {
        if MediaStore.sniffExtension(bodyURL) == "pdf" {
            return PDFImport.remakeThumb(sha: sha, documentURL: bodyURL, folders: folders)
        }
        guard let picture = MediaStore.decode(url: bodyURL, longSide: MediaStore.thumbSide) else { return false }
        return (try? writeThumb(of: picture, to: folders.thumbURL(sha: sha), folder: folders.thumbs)) != nil
    }

    /// The lower-case hexadecimal sha256 of `data`.
    static func sha256(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    /// The sha256 of a file, read in pieces (a 20 MB PDF is not read whole).
    static func sha256(fileAt url: URL) throws -> String {
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }
        var hasher = SHA256()
        while let chunk = try handle.read(upToCount: 1 << 20), !chunk.isEmpty {
            hasher.update(data: chunk)
        }
        return hasher.finalize().map { String(format: "%02x", $0) }.joined()
    }

    /// A copy of a picked file (a security-scoped URL is open only while it is copied) in `folders.incoming`.
    static func localCopy(of url: URL, folders: MediaFolders) throws -> URL {
        let fm = FileManager.default
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        try fm.createDirectory(at: folders.incoming, withIntermediateDirectories: true)
        let ext = url.pathExtension.isEmpty ? "" : "." + url.pathExtension.lowercased()
        let copy = folders.incoming.appendingPathComponent(UUID().uuidString.lowercased() + ext, isDirectory: false)
        try fm.copyItem(at: url, to: copy)
        return copy
    }

    /// Imports a picked photo (`.picker`) or picture file (`.file`) and takes it into `store` (the heavy part off the main
    /// actor). The caller says which: only a picture file has the 50 MB limit.
    @MainActor
    static func importPicture(at url: URL, store: MediaStore, copy: Bool, origin: Origin) async throws -> MediaImported {
        let imported = try await readPicture(at: url, store: store, copy: copy, origin: origin)
        store.adopt(imported)
        return imported
    }

    /// The same without the last step: the files are written, the table does not know them and nothing is sent, until the
    /// caller keeps the photo (`MediaStore.adopt`) or lets it go (`MediaStore.letGo`).
    @MainActor
    static func readPicture(at url: URL, store: MediaStore, copy: Bool, origin: Origin) async throws -> MediaImported {
        let folders = store.folders
        return try await Task.detached(priority: .userInitiated) { () throws -> MediaImported in
            let local = copy ? try localCopy(of: url, folders: folders) : url
            defer { if copy { try? FileManager.default.removeItem(at: local) } }
            return try importPicture(at: local, folders: folders, origin: origin)
        }.value
    }
}
