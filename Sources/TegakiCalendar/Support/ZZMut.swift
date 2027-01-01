import Foundation

// The mutation branch of 1.9 (tools/mutations/apply.py wrote this file): it is never merged and never shipped. Whoever builds this tree without
// .github/workflows/mutants.yml's flag gets no app: build.yml of any branch it was merged into, TestFlight's archive, Xcode on a Mac.
#if !TEGAKI_MUTANTS
#error("the mutation branch of 1.9: never merged, never shipped (tools/mutations/renew.sh)")
#endif

/// Is the mutation `id` on in this launch? One at a time at most: its name stands in build/mutants/on.txt of the checkout, read once a launch (an app
/// on a simulator reads the Mac's files, as the unit tests do). seen.txt gets a line when the launch read it and one when the place was reached,
/// so a test that stays green tells a mutation nobody saw from one that never ran.
func MUT(_ id: String) -> Bool {
    guard mutOn == id else { return false }
    _ = mutReached
    return true
}

/// S3: an arrow has opened a page since the launch.
var mutMoved = false

private let mutFolder = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    .deletingLastPathComponent().appendingPathComponent("build/mutants")

private let mutOn: String = {
    let id = ((try? String(contentsOf: mutFolder.appendingPathComponent("on.txt"), encoding: .utf8)) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    mutNote("read \(id.isEmpty ? "-" : id)")
    return id
}()

private let mutReached: Void = mutNote("reached \(mutOn)")

private func mutNote(_ line: String) {
    guard let file = FileHandle(forWritingAtPath: mutFolder.appendingPathComponent("seen.txt").path) else { return }
    file.seekToEndOfFile()
    file.write(Data((line + "\n").utf8))
    file.closeFile()
}
