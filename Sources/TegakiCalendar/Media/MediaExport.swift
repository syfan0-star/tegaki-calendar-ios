import Foundation
import InkModel

// 1.7 (docs/R1_7_CONTRACT.md §3.11; 0q-27, the terms' article 8 (2) 「書き出す手段」): 「写真と PDF を書き出す」. Every body
// on this device that a page points at goes into one folder with `items.json` (which item of which page is which body,
// the labels' words included), and `NSFileCoordinator`'s `.forUploading` makes the zip `tegaki-media-YYYY-MM-DD.zip`
// for the share sheet. A body not on this device (and not fetched for the export) is left out and counted for the
// done text. The JSON export is not changed (the items already travel in it). No import from the zip (a later version).

enum MediaExport {
    struct Outcome: Equatable, Sendable {
        /// The zip.
        var url: URL
        /// Bodies in the zip.
        var included: Int
        /// Bodies pages point at that are not on this device (`export.media.missing`).
        var missing: Int
    }

    enum Failure: Error, Equatable {
        case zipFailed
    }

    /// `tegaki-media-YYYY-MM-DD` (the date in this device's calendar, Western digits).
    static func baseName(date: Date, calendar: Calendar = .current) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        let y = parts.year ?? 1970, m = parts.month ?? 1, d = parts.day ?? 1
        return "tegaki-media-" + String(format: "%04d-%02d-%02d", y, m, d)
    }

    static func fileName(date: Date, calendar: Calendar = .current) -> String {
        baseName(date: date, calendar: calendar) + ".zip"
    }

    /// The bodies the pages' items point at (pictures and originals), sorted.
    static func shas(in pages: [InkPage]) -> [String] {
        var out = Set<String>()
        for page in pages {
            out.formUnion(MediaSync.uses(in: page).keys)
        }
        return out.sorted()
    }

    /// `items.json`: every item of every page (its stored keys, the label's words included), with its page and the file
    /// names of its bodies in the zip (`files`; a body not in the zip is not named).
    static func itemsJSON(pages: [InkPage], files: [String: String], exported: String) throws -> Data {
        struct Entry: Encodable {
            var page: String
            var item: JSONValue
            var files: [String]
        }
        struct Top: Encodable {
            var v = 1
            var exported: String
            var items: [Entry]
        }
        var entries: [Entry] = []
        for page in pages.sorted(by: { $0.pageId < $1.pageId }) {
            for item in PaperItems.items(in: page) {
                let names = [item.img, item.doc].compactMap { $0 }.compactMap { files[$0] }
                entries.append(Entry(page: page.pageId, item: item.jsonValue, files: names))
            }
        }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return try encoder.encode(Top(exported: exported, items: entries))
    }

    /// Builds the zip in `folder` (a temporary folder when nil; the zip of the export before is removed from it first, so
    /// only the last one stays). `fetch` may fetch a body that is not here (the export is the person's ask:
    /// `MediaSync.fetchBody(sha:userAsked: true)`); without it, missing bodies are only counted.
    @MainActor
    static func export(pages: [InkPage], store: MediaStore, date: Date = Date(), calendar: Calendar = .current,
                       folder: URL? = nil, fetch: ((String) async -> Bool)? = nil) async throws -> Outcome {
        let base = baseName(date: date, calendar: calendar)
        var sources: [(sha: String, url: URL)] = []
        var missing = 0
        for sha in shas(in: pages) {
            if store.fileURL(sha: sha) == nil, let fetch {
                _ = await fetch(sha)
            }
            if let url = store.fileURL(sha: sha) {
                sources.append((sha, url))
            } else {
                missing += 1
            }
        }
        var files: [String: String] = [:]
        for source in sources {
            files[source.sha] = "\(source.sha).\(source.url.pathExtension)"
        }
        let json = try itemsJSON(pages: pages, files: files, exported: String(base.dropFirst("tegaki-media-".count)))
        let output = folder ?? defaultOutput
        if folder == nil { try? FileManager.default.removeItem(at: output) }
        let copied = sources
        let zip = try await Task.detached(priority: .userInitiated) { () throws -> URL in
            try makeZip(base: base, sources: copied, itemsJSON: json, output: output)
        }.value
        SyncTimeLog.note("media export \(sources.count) files \(missing) missing")
        return Outcome(url: zip, included: sources.count, missing: missing)
    }

    /// Where the share sheet's zip is made when no folder is given (one zip at a time: `export` empties it first).
    static var defaultOutput: URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("tegaki-media-export", isDirectory: true)
    }

    /// Links (or, across volumes, copies) the bodies and `items.json` into `<tmp>/<base>/` and zips that folder into
    /// `output/<base>.zip`. A hard link takes no room of its own: the export needs the media's size once (the zip), not
    /// twice.
    static func makeZip(base: String, sources: [(sha: String, url: URL)], itemsJSON: Data, output: URL) throws -> URL {
        let fm = FileManager.default
        let work = fm.temporaryDirectory.appendingPathComponent("tegaki-media-stage-" + UUID().uuidString.lowercased(), isDirectory: true)
        let stage = work.appendingPathComponent(base, isDirectory: true)
        defer { try? fm.removeItem(at: work) }
        try fm.createDirectory(at: stage, withIntermediateDirectories: true)
        for source in sources {
            let staged = stage.appendingPathComponent("\(source.sha).\(source.url.pathExtension)", isDirectory: false)
            do {
                try fm.linkItem(at: source.url, to: staged)
            } catch {
                try fm.copyItem(at: source.url, to: staged)
            }
        }
        try itemsJSON.write(to: stage.appendingPathComponent("items.json", isDirectory: false), options: [.atomic])
        try fm.createDirectory(at: output, withIntermediateDirectories: true)
        let target = output.appendingPathComponent(base + ".zip", isDirectory: false)
        if fm.fileExists(atPath: target.path) { try fm.removeItem(at: target) }
        var coordinationError: NSError?
        var copyError: Error?
        NSFileCoordinator().coordinate(readingItemAt: stage, options: [.forUploading], error: &coordinationError) { zipped in
            do { try fm.copyItem(at: zipped, to: target) } catch { copyError = error }
        }
        if coordinationError != nil || copyError != nil || !fm.fileExists(atPath: target.path) { throw Failure.zipFailed }
        return target
    }

    /// The done text: `export.media.done`, and `export.media.missing` (plural) when some bodies were not here.
    static func doneText(_ outcome: Outcome) -> String {
        let done = L.text("export.media.done")
        guard outcome.missing > 0 else { return done }
        return done + "\n" + L.plural("export.media.missing", count: outcome.missing, L.count(outcome.missing))
    }
}
