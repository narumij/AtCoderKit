import AtCoderAdditionals
import CheatCoder
import XCTest

final class PrefixReductionsTests: XCTestCase {

  func test_zeroBoundaryForRangeQueries() {
    let a = [3, 1, 4]
    XCTAssertEqual(a.prefixSum(), [0, 3, 4, 8])
    XCTAssertEqual(a.prefixXOR(), [0, 3, 2, 6])
    XCTAssertEqual([Int]().prefixSum(), [0])
    XCTAssertEqual([Int]().prefixXOR(), [0])
  }

  func test_extremaStartWithTheFirstElement() {
    XCTAssertEqual([-3, -1, -4].prefixMaxima(), [-3, -1, -1])
    XCTAssertEqual([3, 1, 4].prefixMinima(), [3, 1, 1])
    XCTAssertEqual([Int]().prefixMaxima(), [])
  }

  func test_adjacentDifferencesRecoverOffsets() {
    XCTAssertEqual([3, 1, 4].adjacentDifferences(), [-2, 3])
    XCTAssertEqual([3].adjacentDifferences(), [])
  }

  func test_doublingSquaresThePreviousTransition() {
    let next = [1, 2, 0]
    XCTAssertEqual(next.doublingTable(levels: 0), [])
    XCTAssertEqual(next.doublingTable(levels: 3), [next, [2, 0, 1], next])
  }

  #if false
  func test_pairUpperBoundsUseExclusiveEnds() {
    let a = [11, 12, 16, 22, 27, 28, 31]
    XCTAssertEqual(a.pairUpperBounds { $1 - $0 <= 10 }, [3, 4, 4, 7, 7, 7, 7])
    XCTAssertEqual(a[2...].pairUpperBounds { $1 == $0 }, [3, 4, 5, 6, 7])
  }
  #endif

  #if false
  func test_suffixMaximaIncludeTheCurrentCell() {
    let marks = [[0, 0, 2], [3, 1, 0]]
    XCTAssertEqual(marks.suffixMaxima2D(), [[3, 2, 2], [3, 1, 0]])
    XCTAssertEqual([[Int]]().suffixMaxima2D(), [])
  }
  #endif

  @available(*, deprecated)
  func testPrefixSumAliases() {
    let a = [1, 2, 3]
    let grid = [[1, 2], [3, 4]]
    let volume = [grid, grid]
    XCTAssertEqual(a.累積和(), a.prefixSum())
    XCTAssertEqual(二次元累積和(grid), grid.prefixSum())
    XCTAssertEqual(三次元累積和(volume), volume.prefixSum())
  }
}
