import AtCoderAdditionals
import func AtCoder.suffix_array
import XCTest

// AcFoundation の一括エクスポートから Bisect を外し、左右の境界探索は AtCoderAdditionals で提供する。
// Swift Algorithms の partitioningIndex を使い、swift-ac-foundation には依存を追加しない。
// insortLeft・insortRight はそれぞれの境界に挿入する。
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

  func testInsertAtEqualValues() {
    struct Item: Comparable {
      let value: Int
      let id: Int
      static func == (lhs: Self, rhs: Self) -> Bool { lhs.value == rhs.value }
      static func < (lhs: Self, rhs: Self) -> Bool { lhs.value < rhs.value }
    }

    var items = [Item(value: 2, id: 1), Item(value: 2, id: 2)]
    items.insortLeft(Item(value: 2, id: 0))
    items.insortRight(Item(value: 2, id: 3))
    XCTAssertEqual(items.map(\.id), [0, 1, 2, 3])
  }

  func testInsertAtEqualKeysInSlice() {
    var items = ["0", "1", "2a", "2b", "3"].dropFirst()
    items.insortLeft("2L") { $0.prefix(1) }
    items.insortRight("2R") { $0.prefix(1) }
    XCTAssertEqual(items, ["1", "2L", "2a", "2b", "2R", "3"])
  }

  func testInsertWithStringIndex() {
    var text = ""
    text.insortRight("b")
    text.insortLeft("a")
    text.insortRight("c")
    XCTAssertEqual(text, "abc")
  }
}
