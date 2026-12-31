// Is the demo handwriting of a CI photo all drawn? (docs/M7D_CONTRACT.md §3.5 (f); docs/M7D.md, D0b)
// In D0 (run 44632524223) photos of the image 20261119 (macOS 27.2 hosts) lacked some of their handwriting: whole
// PencilKit tiles (512 lu) not shown, the strokes all in the canvas. tools/shots/ink_retake.sh runs this after each
// photo of build.yml's and ja-baseline.yml's photo steps and of l10n-shots, and takes a short photo again.
//
//   swiftc -O tools/shots/ink_check.swift -o <program>
//   <program> ref <photo.png> <name>          prints the reference line of a complete photo (stdout)
//   <program> <photo.png> <ref.tsv> [<name>]  checks a photo against its reference line (name: the file's name by default)
//   <program> --self-test                     the strip that is left out, on made-up photos (1.9)
//
// A reference line is "<name>\t<width>x<height>\t<top mask>\t<x>,<y>,<class>,<count>;…": per 48 px tile, the
// pixels of each ink class (dark: max(R,G,B) < 110; yellow marker: R > 200, G > 170, B < 140, R - B > 90; red: R > 170,
// G < 100, B < 100; blue: B > 170, R < 110, G < 150, B - R > 90), for tiles with at least 20 of a class. The top rows
// (the status bar) are left out, and on the iPhone Duo's outer screen the tiles right of the paper where the simulator now and then
// draws the camera, a black disc (1.9: px 1200,48-1343,239; no ink can be there, and in 1.8's store photos the disc read as ink that
// the photos without it were missing, so the photo with it was kept). tools/duo/shot_checks.py's `camera` finds the disc itself. The lines are in tools/shots/ink_ref.tsv (its head says which photos they come from).
// A photo fails when the tiles whose count fell to less than half of the reference (and by at least 8) miss 30 pixels or
// more together. A tile's count includes what its 8 neighbours of the same class gained over their reference, so ink
// that moved a few pixels over a tile edge is not counted as lost (1.3's iphone-landscape-year.png: the "•••" markers
// of the year cells sit about 8 px lower than on iOS 27.2); a PencilKit tile that is not shown (512 lu, several
// 48 px tiles) loses ink without neighbours gaining it. Exit status: 0 complete (or no reference line for this name: nothing to say), 1 handwriting missing,
// 2 the photo could not be read or has another size. One line on stdout either way; a checked photo's line has
// "<n> px short" (the pixels missing from the tiles that fell short), which tools/shots/ink_retake.sh reads.
// About 0.1 s a photo.
import Foundation
import CoreGraphics
import ImageIO

let tile = 48
func load(_ path: String) -> CGImage? {
    guard let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil) else { return nil }
    return CGImageSourceCreateImageAtIndex(source, 0, nil)
}
/// 1.9: the tiles of a photo that are never ink: the camera's place right of the paper, on the Duo's outer screen in portrait only.
func leftOut(_ w: Int, _ h: Int, x: Int, y: Int) -> Bool {
    w == 1398 && h == 2034 && (25...27).contains(x) && (1...4).contains(y)
}
func counts(_ image: CGImage, top: Int) -> [String: Int] {
    let w = image.width, h = image.height
    var p = [UInt8](repeating: 0, count: w * h * 4)
    p.withUnsafeMutableBytes { b in
        let ctx = CGContext(data: b.baseAddress, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1)); ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
    }
    var out: [String: Int] = [:]
    for y in top..<h {
        for x in 0..<w {
            let i = (y * w + x) * 4
            let r = Int(p[i]), g = Int(p[i + 1]), b = Int(p[i + 2])
            let c: Int
            if max(r, g, b) < 110 { c = 0 }
            else if r > 200 && g > 170 && b < 140 && r - b > 90 { c = 1 }
            else if r > 170 && g < 100 && b < 100 { c = 2 }
            else if b > 170 && r < 110 && g < 150 && b - r > 90 { c = 3 }
            else { continue }
            if leftOut(w, h, x: x / tile, y: y / tile) { continue }
            out["\(x / tile),\(y / tile),\(c)", default: 0] += 1
        }
    }
    return out
}
func topMask(_ w: Int, _ h: Int) -> Int {
    switch (w, h) {
    case (1206, 2622): return 180          // iPhone 17
    case (1320, 2868): return 186          // iPhone 18 Pro Max / 17 Pro Max
    case (2622, 1206), (2868, 1320): return 0
    default: return 64                     // iPads
    }
}
/// 1.9: a white photo with a black disc of 55 px radius at each of `discs`.
func made(_ w: Int, _ h: Int, discs: [(Int, Int)]) -> CGImage {
    let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1)); ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))
    ctx.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1))
    for (x, y) in discs { ctx.fillEllipse(in: CGRect(x: x - 55, y: h - y - 55, width: 110, height: 110)) }
    return ctx.makeImage()!
}
let args = CommandLine.arguments
if args.count == 2, args[1] == "--self-test" {
    // The camera's place (its middle at 1255,143) and the same disc on the paper, at the strip's left and below it, and at other sizes.
    let paper = counts(made(1398, 2034, discs: [(600, 900)]), top: 64)
    let cases: [(String, Bool)] = [
        ("the camera's disc on the Duo's outer screen is no ink", counts(made(1398, 2034, discs: [(1255, 143)]), top: 64).isEmpty),
        ("a photo with it counts as the same photo without it", counts(made(1398, 2034, discs: [(600, 900), (1255, 143)]), top: 64) == paper),
        ("the same disc on the paper is ink", (9000...10000).contains(paper.values.reduce(0, +))),
        ("left of the strip and below it too", !counts(made(1398, 2034, discs: [(1140, 143)]), top: 64).isEmpty && !counts(made(1398, 2034, discs: [(1255, 300)]), top: 64).isEmpty),
        ("on an iPhone's and an iPad's photo nothing more is left out", [(1320, 2868), (2064, 2752)].allSatisfy { !counts(made($0.0, $0.1, discs: [(1255, 300)]), top: topMask($0.0, $0.1)).isEmpty }
            && !counts(made(2064, 2752, discs: [(1255, 143)]), top: 64).isEmpty),
    ]
    for (what, ok) in cases { print("\(ok ? "ok  " : "FAIL") \(what)") }
    print("ink_check self-test: \(cases.filter { !$0.1 }.count) checks failed")
    exit(cases.allSatisfy { $0.1 } ? 0 : 1)
}
if args.count >= 4, args[1] == "ref" {
    guard let image = load(args[2]) else { print("ink: cannot read \(args[2])"); exit(2) }
    let top = topMask(image.width, image.height)
    let tiles = counts(image, top: top).filter { $0.value >= 20 }.sorted { $0.key < $1.key }
    print("\(args[3])\t\(image.width)x\(image.height)\t\(top)\t" + tiles.map { "\($0.key),\($0.value)" }.joined(separator: ";"))
    exit(0)
}
guard args.count >= 3 else { print("usage: ink_check <photo.png> <ref.tsv> [<name>] | ink_check ref <photo.png> <name>"); exit(2) }
let name = args.count >= 4 ? args[3] : URL(fileURLWithPath: args[1]).lastPathComponent
guard let text = try? String(contentsOfFile: args[2], encoding: .utf8) else { print("ink: no reference file"); exit(0) }
guard let line = text.split(separator: "\n").first(where: { $0.hasPrefix(name + "\t") }) else { print("ink: \(name): no reference"); exit(0) }
let fields = line.split(separator: "\t", omittingEmptySubsequences: false)
guard fields.count == 4, let top = Int(fields[2]) else { print("ink: \(name): bad reference line"); exit(0) }
guard let image = load(args[1]) else { print("ink: \(name): cannot read the photo"); exit(2) }
guard "\(image.width)x\(image.height)" == String(fields[1]) else { print("ink: \(name): \(image.width)x\(image.height), the reference is \(fields[1])"); exit(2) }
let now = counts(image, top: top)
var missing = 0, tilesShort = 0
var box = (x0: Int.max, y0: Int.max, x1: -1, y1: -1)
let items = fields[3].split(separator: ";").map { $0.split(separator: ",").compactMap { Int($0) } }.filter { $0.count == 4 }
var refs: [String: Int] = [:]
for v in items { refs["\(v[0]),\(v[1]),\(v[2])"] = v[3] }
for v in items {
    let key = "\(v[0]),\(v[1]),\(v[2])"
    var gained = 0  // what the 8 neighbours of the same class hold over their reference
    for dy in -1...1 {
        for dx in -1...1 where dx != 0 || dy != 0 {
            let near = "\(v[0] + dx),\(v[1] + dy),\(v[2])"
            gained += max(0, (now[near] ?? 0) - (refs[near] ?? 0))
        }
    }
    let ref = v[3], got = (now[key] ?? 0) + gained
    if ref - got >= 8 && got * 2 < ref {
        missing += ref - got; tilesShort += 1
        box = (min(box.x0, v[0] * tile), min(box.y0, v[1] * tile), max(box.x1, v[0] * tile + tile - 1), max(box.y1, v[1] * tile + tile - 1))
    }
}
if missing >= 30 {
    print("ink: \(name): handwriting missing (\(missing) px short in \(tilesShort) tiles, px box \(box.x0),\(box.y0)-\(box.x1),\(box.y1))")
    exit(1)
}
print("ink: \(name): complete (\(missing) px short)")
exit(0)
