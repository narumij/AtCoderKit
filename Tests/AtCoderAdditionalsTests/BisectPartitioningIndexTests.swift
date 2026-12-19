@testable import AtCoderAdditionals
import func AtCoder.suffix_array
import XCTest

// Bisect の提供経路を差し替える案（未採用）
// swift-ac-foundation の Bisect はそのまま残し、AcFoundation の一括エクスポートから外す。
// AtCoderKit はすでに Swift Algorithms に依存しているので、partitioningIndex を使って
// bisectLeft・bisectRight を実装し、insortLeft・insortRight とともに従来の呼び方で提供する。
// これなら swift-ac-foundation に依存を追加せず、二分探索の実装を自前で保守せずに済む。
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
