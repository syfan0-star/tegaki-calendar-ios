// island_check <png>...: finds the Dynamic Island that SpringBoard sometimes draws into an iPhone's `simctl io screenshot`
// photo (1.5.1 V4''' 0k-56; docs/R1_5_1_CONTRACT.md §8.1 and §11; docs/ci/BUILD_YML_NOTES.md N203; tools/ci/island.sh).
// The capture leaves it out unless SpringBoard is late at that moment (locally: an app's launch or end, an appearance
// switch, SpringBoard stopped with SIGSTOP, two simctl captures at once); on the runner it came at first launches under
// load (1.5 V3, 1.5.1 V1, the trial 3 of 12/11, and older runs: at least 9 photos), and on the 6.9-inch iPhone in
// 1.5's span-shots-my iphone69-landscape-month-fit. The island is pure black (every channel <= 8), 110 px deep, 42 px
// from the edge it sits on and centred along it: on the iPhone 17 (1206x2622) 376 px long with 38,540 black px, the
// same to the pixel on the runner and locally; on the 6.9-inch iPhone (1320x2868, the iPhone 18 Pro Max) 284 px long
// with 28,420 black px (measured on a throw-away iPhone 18 Pro Max, iOS 27.2, its SpringBoard stopped; the runner's
// photo has 28,416 there). A photo has the island when, in one of its places (portrait: the top; landscape: the left or
// the right), >= 36,000 of the iPhone 17 box's 41,360 px (>= 27,000 of the 6.9-inch box's 31,240, about the same
// share) are black and <= 20 % of a 6 px ring just outside the box is black (so a dark page, black all round, is not
// an island: the island on black changes no pixel there). Only these two sizes, either way up, are checked.
// One line per file: island: <file> <yes|no|n/a|error> place=<top|left|right|-> black=<n> ring=<pct>
// Exit status: 3 when a file has the island; else 2 when a file is of another size (n/a), 1 when one could not be read,
// 0 when none has it.
import CoreGraphics
import Foundation
import ImageIO

var status: Int32 = 0
var island = false
for path in CommandLine.arguments.dropFirst() {
  guard let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil),
        let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
    print("island: \(path) error place=- black=0 ring=0%")
    status = max(status, 1)
    continue
  }
  let w = image.width, h = image.height
  let sizes = [(1206, 2622), (1320, 2868)]
  guard sizes.contains(where: { ($0.0 == w && $0.1 == h) || ($0.1 == w && $0.0 == h) }) else {
    print("island: \(path) n/a place=- black=0 ring=0%")
    status = max(status, 2)
    continue
  }
  var bytes = [UInt8](repeating: 0, count: w * h * 4)
  let drawn: Bool = bytes.withUnsafeMutableBytes { raw in
    guard let context = CGContext(data: raw.baseAddress, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                                  space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
    context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
    return true
  }
  guard drawn else {
    print("island: \(path) error place=- black=0 ring=0%")
    status = max(status, 1)
    continue
  }
  func black(_ x: Int, _ y: Int) -> Bool {
    let i = (y * w + x) * 4
    return bytes[i] <= 8 && bytes[i + 1] <= 8 && bytes[i + 2] <= 8
  }
  let sixNine = max(w, h) == 2868  // the 6.9-inch iPhone: its island is 284 px long, the iPhone 17's 376
  let long = sixNine ? 284 : 376, short = 110, edge = 42, ringWidth = 6
  let least = sixNine ? 27000 : 36000
  var places: [(String, Int, Int, Int, Int)] = []  // name, x0, y0, width, height (rows from the top of the photo)
  if h > w {
    places.append(("top", (w - long) / 2, edge, long, short))
  } else {
    places.append(("left", edge, (h - long) / 2, short, long))
    places.append(("right", w - edge - short, (h - long) / 2, short, long))
  }
  var best = ("-", 0, 0.0)
  for (name, x0, y0, bw, bh) in places {
    var n = 0
    for y in y0..<(y0 + bh) { for x in x0..<(x0 + bw) where black(x, y) { n += 1 } }
    var ringBlack = 0, ringAll = 0
    for y in max(0, y0 - ringWidth)..<min(h, y0 + bh + ringWidth) {
      for x in max(0, x0 - ringWidth)..<min(w, x0 + bw + ringWidth) {
        if x >= x0 && x < x0 + bw && y >= y0 && y < y0 + bh { continue }
        ringAll += 1
        if black(x, y) { ringBlack += 1 }
      }
    }
    let ring = ringAll > 0 ? Double(ringBlack) / Double(ringAll) : 1
    if n > best.1 { best = (name, n, ring) }
  }
  let yes = best.1 >= least && best.2 <= 0.20
  if yes { island = true }
  print(String(format: "island: %@ %@ place=%@ black=%d ring=%.0f%%", path, yes ? "yes" : "no", best.0, best.1, best.2 * 100))
}
exit(island ? 3 : status)
