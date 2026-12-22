// swift-tools-version:5.9
// TegakiKit: the pure (Foundation-only) part of てがきカレンダー.
//
// DayKit    — DayKey / YearMonth (calendar-day arithmetic shared by every other target)
// Holidays  — Japanese national holidays (rule based, 2000–2099)
// Layout    — month page geometry: row heights, cell rects, all-day lanes, chips, hit testing
// InkModel  — InkPage / InkStroke, CRDT merge, JSON codec, LZFSE compression
// Access    — subscription plans, the access state machine, cache rules, paywall words and URLs
//             (M5; Foundation and DayKit only: UILanguage and KitStrings, since 1.2)
// KitChecks — an executable that re-runs the key checks on a Mac without Xcode (XCTest is not
//             shipped with the Command Line Tools), see docs/M2_CONTRACT.md §0 and §8.
//
// The compatibility test with 1.0 (K-7, docs/M7A_CONTRACT.md §1.4; none of these is a product, so
// the app never links them):
// Compat10       — the frozen copy of the 1.0 InkModel (commit a21e469) with every type renamed
//                  …V10, plus LedgerV10 / LayoutFactsV10 and Checks/Compat10Checks.swift. Foundation,
//                  CoreGraphics and Compression only: it must not depend on any TegakiKit module, or
//                  the changes of a new version would flow into the copy. Nobody edits the copy;
//                  tools/compat10/freeze.py --check proves it is what a21e469 gives.
// CompatFixtures — writes K's golden fixtures (Tests/Fixtures/compat11) with the new code.
// Compat10Tests  — XCTest of the two above (and of the new code against the copy).
// CompatSpanFixtures — 1.3: the joined pages' ledger and slots as plain values (SpanLedgerSim) and the
//                  compat-span fixtures (Tests/Fixtures/compat-span) they write through the Kit's path
//                  (docs/M7C_CONTRACT.md §4.2, §6.3); KitChecks reads them.
// CompatSpanTests — 1.3: XCTest of the compat-span fixtures through the frozen 1.0 copy and today's InkModel
//                  (§10.2 row C). It does not depend on CompatSpanFixtures: its expected values are written out.
// CompatSpan143Fixtures — 1.4.3: the compat-span-143 fixtures (Tests/Fixtures/compat-span-143: the month and the year
//                  joined sideways) written through the same joined path of the Kit as compat-span
//                  (docs/R1_4_3_CONTRACT.md §8.3, 0g-30); KitChecks reads them.
// CompatSpan143Tests — 1.4.3: XCTest of the compat-span-143 fixtures through the frozen 1.0 copy and today's InkModel,
//                  the shape of CompatSpanTests. It does not depend on CompatSpan143Fixtures: its expected values are written out.
// CompatRelief18Tests — 1.8: XCTest of the compat-relief fixtures (Tests/Fixtures/compat-relief: the pages wa-, da-, dc-, ec-,
//                  written by KitChecks --write-compat-relief) through the frozen 1.0 copy and today's InkModel, the shape of
//                  CompatSpan143Tests (docs/R1_8_CONTRACT.md §5.4). Its expected values are written out.
//
// `import Layout` (or `import Holidays`) re-exports DayKit, so app code only needs the three
// products named in the contract.
import PackageDescription

let package = Package(
    name: "TegakiKit",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "DayKit", targets: ["DayKit"]),
        .library(name: "Layout", targets: ["Layout"]),
        .library(name: "Holidays", targets: ["Holidays"]),
        .library(name: "InkModel", targets: ["InkModel"]),
        .library(name: "Access", targets: ["Access"]),
    ],
    targets: [
        .target(name: "DayKit"),
        .target(name: "Holidays", dependencies: ["DayKit"]),
        .target(name: "Layout", dependencies: ["DayKit", "Holidays"]),
        .target(name: "InkModel", dependencies: ["Layout", "Holidays"]),
        .target(name: "Access", dependencies: ["DayKit"]),
        .target(name: "Compat10", path: "Tests/Compat10",
                exclude: ["FROZEN.sha256", "ORIGIN.sha256", "ORIGIN.ranges"]),
        .target(name: "CompatFixtures", dependencies: ["InkModel", "Layout"], path: "Tests/CompatFixtures"),
        .target(name: "CompatSpanFixtures", dependencies: ["InkModel", "Layout", "CompatFixtures"], path: "Tests/CompatSpanFixtures"),
        .target(name: "CompatSpan143Fixtures", dependencies: ["InkModel", "Layout", "CompatFixtures", "CompatSpanFixtures"], path: "Tests/CompatSpan143Fixtures"),
        .executableTarget(name: "KitChecks", dependencies: ["Layout", "Holidays", "InkModel", "Access", "Compat10", "CompatFixtures", "CompatSpanFixtures", "CompatSpan143Fixtures"]),
        .testTarget(name: "LayoutTests", dependencies: ["Layout"]),
        .testTarget(name: "HolidaysTests", dependencies: ["Holidays", "Layout"]),
        .testTarget(name: "InkModelTests", dependencies: ["InkModel", "Holidays"]),
        .testTarget(name: "AccessTests", dependencies: ["Access", "DayKit"]),
        .testTarget(name: "Compat10Tests", dependencies: ["Compat10", "CompatFixtures", "InkModel", "Layout"], path: "Tests/Compat10Tests"),
        .testTarget(name: "Compat12Tests", dependencies: ["Compat10", "InkModel", "Layout"], path: "Tests/Compat12Tests"),
        .testTarget(name: "CompatSpanTests", dependencies: ["Compat10", "InkModel", "Layout"], path: "Tests/CompatSpanTests"),
        .testTarget(name: "CompatSpan143Tests", dependencies: ["Compat10", "InkModel", "Layout"], path: "Tests/CompatSpan143Tests"),
        .testTarget(name: "CompatRelief18Tests", dependencies: ["Compat10", "InkModel", "Layout"], path: "Tests/CompatRelief18Tests"),
    ],
    swiftLanguageVersions: [.v5]
)
