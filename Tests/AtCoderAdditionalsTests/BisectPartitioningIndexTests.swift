import AtCoderAdditionals
import func AtCoder.suffix_array
import XCTest

// AcFoundation の一括エクスポートから Bisect を外し、左右の境界探索は AtCoderAdditionals で提供する。
// Swift Algorithms の partitioningIndex を使い、swift-ac-foundation には依存を追加しない。
// 当初の移管案に含めた insortLeft・insortRight は未移管。
final class BisectPartitioningIndexTests: XCTestCase {

  func test_boundariesMatchLinearSearchOnEverySlice() {
    let values = [-2, -2, 0, 1, 1, 1, 4]
    for lower in values.startIndex...values.endIndex {
      for upper in lower...values.endIndex {
        let slice = values[lower..<upper]
        for x in -3...5 {
          XCTAssertEqual(slice.bisectLeft(x), slice.firstIndex { $0 >= x } ?? upper)
          XCTAssertEqual(slice.bisectRight(x), slice.firstIndex { $0 > x } ?? upper)
        }
      }
    }
  }

  func test_suffixArrayBoundariesMatchLinearSearchWithKey() {
    for text in ["banana", "abracadabraabracadabra"] {
      let chars = Array(text)
      let sa = suffix_array(text)
      for pattern in ["", "a", "ana", "ban", "nab", "bananas", "ab", "abra", "cad", "ra", "dabraa", "z", text] {
        let m = pattern.count
        let key: (Int) -> String = { String(chars[$0..<min($0 + m, chars.count)]) }
        let lo = sa.bisectLeft(pattern, key: key)
        let hi = sa.bisectRight(pattern, key: key)
        XCTAssertEqual(lo, sa.firstIndex { key($0) >= pattern } ?? sa.endIndex, pattern)
        XCTAssertEqual(hi, sa.firstIndex { key($0) > pattern } ?? sa.endIndex, pattern)
      }
    }
  }
}
