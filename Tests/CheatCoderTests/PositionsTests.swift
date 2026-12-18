@testable import CheatCoder
import XCTest

final class PositionsTests: XCTestCase {

  func test_positionsPreserveSliceIndices() {
    let a = [0, 7, 3, 7][1...]
    XCTAssertEqual(a.positions(), [7: [1, 3], 3: [2]])
    XCTAssertEqual(a.firstPositions(), [7: 1, 3: 2])
    XCTAssertEqual(a.lastPositions(), [7: 3, 3: 2])
  }

  func test_ranksAreDenseAndPreserveTies() {
    XCTAssertEqual([7, 3, 3, 7, 5].compressedRanks(), [2, 0, 0, 2, 1])
    XCTAssertEqual([Int]().compressedRanks(), [])
  }

  func test_extremaUseFirstMinimumAndLastMaximum() {
    let indices = [3, 1, 1, 3].minAndMaxIndices()
    XCTAssertEqual(indices?.min, 1)
    XCTAssertEqual(indices?.max, 3)
    XCTAssertNil([Int]().minAndMaxIndices())
  }

  func test_equalValuesStayInTheSameRun() {
    XCTAssertEqual([1, 1, 3, 2, 2, 1].nondecreasingRuns().map(Array.init), [[1, 1, 3], [2, 2], [1]])
  }

  func test_inversionCountExcludesEqualPairs() {
    XCTAssertEqual([Int]().inversionCount(), 0)
    XCTAssertEqual([3, 1, 3, 2].inversionCount(), 3)
    XCTAssertEqual([-5, -5, 2].inversionCount(), 0)
    XCTAssertEqual([9, 4, 0, -8].dropFirst().inversionCount(), 3)
  }
}
