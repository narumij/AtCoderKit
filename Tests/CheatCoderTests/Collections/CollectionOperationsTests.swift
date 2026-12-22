import CheatCoder
import AtCoderKit
import XCTest

final class CollectionOperationsTests: XCTestCase {

  func test_allEqual() {
    XCTAssertTrue([Int]().allEqual())
    XCTAssertTrue([7].allEqual())
    XCTAssertTrue([7, 7, 7].allEqual())
    XCTAssertFalse([7, 3, 7].allEqual())
  }

  #if false
  func test_groupedMinAndMax() {
    let bounds = [1, 4, 5, 2].groupedMinAndMax { $0 % 2 }
    XCTAssertEqual(bounds[1]?.min, 1)
    XCTAssertEqual(bounds[1]?.max, 5)
    XCTAssertEqual(bounds[0]?.min, 2)
    XCTAssertEqual(bounds[0]?.max, 4)
    XCTAssertTrue([Int]().groupedMinAndMax { $0 }.isEmpty)
  }
  #endif

  func test_adjacentPairsAndDescendingSort() {
    let a = [3, 1, 4]
    XCTAssertEqual(a.adjacentPairs().map { [$0, $1] }, [[3, 1], [1, 4]])
    XCTAssertEqual(a.sorted(by: >), [4, 3, 1])
  }

  func test_enumeratedRestartsAtZeroAndIndexedPreservesSliceIndices() {
    let s = [10, 20, 30, 40, 50][2...]
    XCTAssertEqual(s.enumerated().map { $0.0 }, [0, 1, 2])
    XCTAssertEqual(s.indexed().map { $0.0 }, [2, 3, 4])
    for (i, element) in s.indexed() {
      XCTAssertEqual(s[i], element)
    }
  }
}
