import CoreGraphics
import ImageIO
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.8, §3.19 MP-6 and MP-10, §5.4 PhotoImportTests; 0q-62, 0q-65, 0q-68, 0q-73; RI-12): a picture
// with a place, a time and a camera in it comes out in MP-6's form (only the keys the encoder writes on its own), the
// type identifiers of this system are logged, `forceJPEG` runs both ways, the quality 0.8 is written out (read from the
// source), the orientation is baked in, large pictures are cut to 2,048 px, transparent ones lie on white, and files over
// 50 MB or 100 million pixels are refused before anything is decoded.

@MainActor
final class PhotoImportTests: XCTestCase {
    private static let heicTop: Set<String> = ["ColorModel", "ContentLightLevelInfo", "Depth", "Orientation", "PixelHeight",
                                               "PixelWidth", "PrimaryImage", "ProfileName", "{TIFF}"]
    private static let jpegTop: Set<String> = ["ColorModel", "Depth", "PixelHeight", "PixelWidth", "ProfileName", "{Exif}", "{JFIF}"]

    override func tearDown() {
        PhotoImport.forceJPEG = false
        super.tearDown()
    }

    /// A JPEG with a place, a time, a camera and an orientation, the shape of a camera's file.
    private func taggedJPEG(width: Int = 400, height: Int = 300, orientation: Int = 6) -> Data {
        let properties: [CFString: Any] = [
            kCGImagePropertyOrientation: orientation,
            kCGImagePropertyGPSDictionary: [
                kCGImagePropertyGPSLatitude: 35.68, kCGImagePropertyGPSLatitudeRef: "N",
                kCGImagePropertyGPSLongitude: 139.76, kCGImagePropertyGPSLongitudeRef: "E",
            ] as [CFString: Any],
            kCGImagePropertyTIFFDictionary: [
                kCGImagePropertyTIFFMake: "TestMake", kCGImagePropertyTIFFModel: "TestModel",
                kCGImagePropertyTIFFDateTime: "2026:12:22 10:00:00",
            ] as [CFString: Any],
            kCGImagePropertyExifDictionary: [
                kCGImagePropertyExifDateTimeOriginal: "2026:12:22 10:00:00", kCGImagePropertyExifLensModel: "TestLens",
            ] as [CFString: Any],
            kCGImagePropertyIPTCDictionary: [kCGImagePropertyIPTCCity: "TestCity"] as [CFString: Any],
        ]
        return MediaFixtures.encoded(MediaFixtures.image(width: width, height: height), type: "public.jpeg", properties: properties)
    }

    private func properties(_ url: URL) throws -> [String: Any] {
        let source = try XCTUnwrap(CGImageSourceCreateWithURL(url as CFURL, nil))
        return try XCTUnwrap(CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [String: Any])
    }

    /// MP-6 (RI-12): no `{GPS}`, `{IPTC}`, `{MakerApple}`, `{ExifAux}`; only the listed keys at the top and in `{TIFF}` and
    /// `{Exif}`; the orientation is 1. Both ways (HEIC where it can be written, JPEG forced).
    func testMetadataComesOutInTheMP6Form() throws {
        for forced in [false, true] {
            PhotoImport.forceJPEG = forced
            let folders = MediaFixtures.folders()
            let imported = try PhotoImport.importPicture(data: taggedJPEG(), folders: folders)
            let url = folders.bodyURL(sha: imported.sha, ext: imported.ext)
            let props = try properties(url)
            for personal in ["{GPS}", "{IPTC}", "{MakerApple}", "{ExifAux}"] {
                XCTAssertNil(props[personal], "\(imported.ext): \(personal)")
            }
            let allowed = imported.ext == "heic" ? Self.heicTop : Self.jpegTop
            XCTAssertTrue(Set(props.keys).isSubset(of: allowed), "\(imported.ext): \(Set(props.keys).subtracting(allowed).sorted())")
            if let tiff = props["{TIFF}"] as? [String: Any] {
                XCTAssertTrue(Set(tiff.keys).isSubset(of: ["Orientation", "TileWidth", "TileLength"]), "\(tiff.keys.sorted())")
                if let orientation = tiff["Orientation"] as? Int { XCTAssertEqual(orientation, 1) }
            }
            if let exif = props["{Exif}"] as? [String: Any] {
                XCTAssertTrue(Set(exif.keys).isSubset(of: ["PixelXDimension", "PixelYDimension", "ColorSpace"]), "\(exif.keys.sorted())")
            }
            if let orientation = props["Orientation"] as? Int { XCTAssertEqual(orientation, 1) }
            XCTAssertEqual(imported.ext, forced || !PhotoImport.canWriteHEIC ? "jpg" : "heic")
        }
    }

    /// MP-10: the type identifiers of this system, in the log; HEIC is written where it can be, JPEG when forced.
    func testTypeIdentifiersAreLoggedAndBothWaysRun() throws {
        let line = PhotoImport.writableTypesLine()
        print(line)
        XCTAssertTrue(PhotoImport.writableTypes().contains("public.jpeg"))
        let folders = MediaFixtures.folders()
        let picture = MediaFixtures.encoded(MediaFixtures.image(width: 320, height: 240), type: "public.png")
        PhotoImport.forceJPEG = false
        let native = try PhotoImport.importPicture(data: picture, folders: folders)
        XCTAssertEqual(native.ext, PhotoImport.canWriteHEIC ? "heic" : "jpg")
        PhotoImport.forceJPEG = true
        let forced = try PhotoImport.importPicture(data: picture, folders: folders)
        XCTAssertEqual(forced.ext, "jpg")
        let head = try FileHandle(forReadingFrom: folders.bodyURL(sha: forced.sha, ext: "jpg")).read(upToCount: 2)
        XCTAssertEqual(head, Data([0xFF, 0xD8]))
        if PhotoImport.canWriteHEIC { XCTAssertNotEqual(native.sha, forced.sha, "two ways, two files") }
        for imported in [native, forced] {
            XCTAssertEqual(imported.w, 320)
            XCTAssertEqual(imported.h, 240)
            XCTAssertTrue(FileManager.default.fileExists(atPath: folders.thumbURL(sha: imported.sha).path))
        }
    }

    /// 0q-65: the quality 0.8 is given to the encoder, never left to the default.
    func testQualityIsWrittenOut() throws {
        XCTAssertEqual(PhotoImport.quality, 0.8)
        let code = try MediaFixtures.code("Sources/TegakiCalendar/Media/PhotoImport.swift")
        XCTAssertTrue(code.contains("static let quality: Double = 0.8"))
        XCTAssertTrue(code.contains("options[kCGImageDestinationLossyCompressionQuality] = quality"))
        XCTAssertTrue(code.contains("try encode(baked, sourceProperties: nil)"), "nothing of the source goes to the encoder")
    }

    func testOrientationIsBakedIn() throws {
        PhotoImport.forceJPEG = true
        let folders = MediaFixtures.folders()
        let imported = try PhotoImport.importPicture(data: taggedJPEG(width: 400, height: 200, orientation: 6), folders: folders)
        XCTAssertEqual(imported.w, 200, "turned a quarter")
        XCTAssertEqual(imported.h, 400)
        let props = try properties(folders.bodyURL(sha: imported.sha, ext: imported.ext))
        XCTAssertEqual(props["PixelWidth"] as? Int, 200)
        XCTAssertEqual((props["Orientation"] as? Int) ?? 1, 1)
    }

    func testLargePicturesAreCutTo2048AndSmallOnesKept() throws {
        PhotoImport.forceJPEG = true
        let folders = MediaFixtures.folders()
        let large = MediaFixtures.encoded(MediaFixtures.image(width: 3_000, height: 1_500), type: "public.jpeg")
        let cut = try PhotoImport.importPicture(data: large, folders: folders)
        XCTAssertEqual(cut.w, 2_048)
        XCTAssertEqual(cut.h, 1_024)
        let small = MediaFixtures.encoded(MediaFixtures.image(width: 300, height: 200), type: "public.jpeg")
        let kept = try PhotoImport.importPicture(data: small, folders: folders)
        XCTAssertEqual(kept.w, 300)
        XCTAssertEqual(kept.h, 200)
        let thumb = try XCTUnwrap(MediaStore.decode(url: folders.thumbURL(sha: cut.sha), longSide: 4_096))
        XCTAssertEqual(max(thumb.width, thumb.height), 512, "the thumbnail's long side")
    }

    func testTransparentPicturesLieOnWhite() throws {
        let folders = MediaFixtures.folders()
        let clear = MediaFixtures.encoded(MediaFixtures.image(width: 64, height: 64, alpha: 0), type: "public.png")
        let imported = try PhotoImport.importPicture(data: clear, folders: folders)
        let picture = try XCTUnwrap(MediaStore.decode(url: folders.bodyURL(sha: imported.sha, ext: imported.ext), longSide: 64))
        let pixel = Self.pixel(picture, x: 32, y: 32)
        XCTAssertGreaterThan(pixel.r, 245)
        XCTAssertGreaterThan(pixel.g, 245)
        XCTAssertGreaterThan(pixel.b, 245)
    }

    func testJPEGIsTheFallback() throws {
        let picture = MediaFixtures.image(width: 32, height: 32)
        XCTAssertNil(PhotoImport.encode(picture, type: "public.no-such-type"))
        PhotoImport.forceJPEG = true
        let (data, ext) = try PhotoImport.encode(picture, sourceProperties: nil)
        XCTAssertEqual(ext, "jpg")
        XCTAssertEqual(data.prefix(2), Data([0xFF, 0xD8]))
    }

    func testTenPhotosPerPick() {
        XCTAssertEqual(PhotoImport.maxPerPick, 10)
    }

    /// Over 50 MB: refused by the size alone.
    func testFilesOver50MBAreRefused() throws {
        XCTAssertEqual(PhotoImport.maxFileBytes, 50 * 1_048_576)
        let folders = MediaFixtures.folders()
        try FileManager.default.createDirectory(at: folders.media, withIntermediateDirectories: true)
        let url = folders.media.appendingPathComponent("big.png")
        let png = MediaFixtures.encoded(MediaFixtures.image(width: 8, height: 8), type: "public.png")
        try MediaFixtures.sparseFile(url, bytes: 51 * 1_048_576, head: png)
        XCTAssertThrowsError(try PhotoImport.importPicture(at: url, folders: folders)) { error in
            XCTAssertEqual(error as? PhotoImport.Failure, .tooLarge)
        }
    }

    /// §3.8: the 50 MB limit is the picture files' (`fileImporter`). A picker's photo of 60 MB (a 48 MP ProRAW is 75 MB
    /// and more) is not refused by its size; the same file from the file importer is.
    func testOnlyPictureFilesHaveThe50MBLimit() async throws {
        let folders = MediaFixtures.folders()
        try FileManager.default.createDirectory(at: folders.media, withIntermediateDirectories: true)
        let url = folders.media.deletingLastPathComponent().appendingPathComponent("picked.png")
        let png = MediaFixtures.encoded(MediaFixtures.image(width: 8, height: 8), type: "public.png")
        try MediaFixtures.sparseFile(url, bytes: 60 * 1_048_576, head: png)
        XCTAssertThrowsError(try PhotoImport.importPicture(at: url, folders: folders, origin: .file)) { error in
            XCTAssertEqual(error as? PhotoImport.Failure, .tooLarge)
        }
        let store = MediaStore(folders: folders)
        let picked = try await PhotoImport.importPicture(at: url, store: store, copy: true, origin: .picker)
        XCTAssertEqual(picked.w, 8, "taken by its pixels, not refused by its size")
        XCTAssertEqual(store.phase(picked.sha), .local)
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path), "the picked file is copied, not moved")
    }

    /// Over 100 million pixels: refused from the header, before decoding (a small JPEG whose frame header says 12000 ×
    /// 9000, padded to 1 MB so that ImageIO reports the size; with no padding ImageIO itself reports no size → unreadable).
    func testPicturesOver100MegapixelsAreRefusedBeforeDecoding() throws {
        XCTAssertEqual(PhotoImport.maxPixels, 100_000_000)
        let folders = MediaFixtures.folders()
        let started = Date()
        XCTAssertThrowsError(try PhotoImport.importPicture(data: Self.claimedJPEG(width: 12_000, height: 9_000, padding: 1_048_576),
                                                           folders: folders)) { error in
            XCTAssertEqual(error as? PhotoImport.Failure, .tooLarge, "refused from the header, not by a failed decode")
        }
        XCTAssertThrowsError(try PhotoImport.importPicture(data: Self.claimedJPEG(width: 12_000, height: 9_000, padding: 0),
                                                           folders: folders)) { error in
            let failure = error as? PhotoImport.Failure
            XCTAssertTrue(failure == .tooLarge || failure == .unreadable, "\(error)")
        }
        XCTAssertLessThan(Date().timeIntervalSince(started), 2)
        XCTAssertFalse(FileManager.default.fileExists(atPath: folders.media.path), "nothing was written")
        // Under the line the same kind of file is taken (its size is read the same way).
        XCTAssertEqual(try? PhotoImport.importPicture(data: Self.claimedJPEG(width: 16, height: 16, padding: 0), folders: folders).w, 16)
    }

    func testUnreadableFilesAreRefused() {
        XCTAssertThrowsError(try PhotoImport.importPicture(data: Data("not a picture".utf8), folders: MediaFixtures.folders())) { error in
            XCTAssertEqual(error as? PhotoImport.Failure, .unreadable)
        }
    }

    // MARK: - Helpers

    static func pixel(_ image: CGImage, x: Int, y: Int) -> (r: Int, g: Int, b: Int) {
        var bytes = [UInt8](repeating: 0, count: 4)
        let space = CGColorSpace(name: CGColorSpace.sRGB)!
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4, space: space,
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.draw(image, in: CGRect(x: -x, y: -(image.height - 1 - y), width: image.width, height: image.height))
        }
        return (Int(bytes[0]), Int(bytes[1]), Int(bytes[2]))
    }

    /// A 16 × 16 JPEG whose frame header (SOF0) is changed to say `width` × `height`, with `padding` bytes of APP15
    /// segments after its start (ImageIO reports the size of a large claim only when the file is not tiny).
    static func claimedJPEG(width: Int, height: Int, padding: Int) -> Data {
        var bytes = [UInt8](MediaFixtures.encoded(MediaFixtures.image(width: 16, height: 16), type: "public.jpeg"))
        if let sof = (0..<(bytes.count - 9)).first(where: { bytes[$0] == 0xFF && bytes[$0 + 1] == 0xC0 }) {
            bytes[sof + 5] = UInt8(height >> 8)
            bytes[sof + 6] = UInt8(height & 0xFF)
            bytes[sof + 7] = UInt8(width >> 8)
            bytes[sof + 8] = UInt8(width & 0xFF)
        }
        var pad: [UInt8] = []
        var left = padding
        while left > 0 {
            let n = min(left, 65_000)
            pad += [0xFF, 0xEF, UInt8((n + 2) >> 8), UInt8((n + 2) & 0xFF)] + [UInt8](repeating: 0x20, count: n)
            left -= n
        }
        return Data(Array(bytes[0..<2]) + pad + Array(bytes[2...]))
    }
}
