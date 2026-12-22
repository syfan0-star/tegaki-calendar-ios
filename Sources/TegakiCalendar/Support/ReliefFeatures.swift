import Foundation

/// 1.8 (docs/R1_8_CONTRACT.md §8.5, 0r-44; the shape of 1.5's `EventFeatures`): the parts of the raised cells that can be left out of
/// a release by themselves. False takes the part's way in away (the recogniser, the band's canvas, the margin, the map, the
/// section of the other pages' handwriting); the rest stays 1.8's.
enum ReliefFeatures {
    static let stopUp = true
    static let bandInk = true
    static let cardInk = true
    static let map = true
    static let gatherOtherPages = true
}
