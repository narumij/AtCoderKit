@testable import AtCoderAdditionals
import Recipes
import XCTest

final class PrefixSumTests: XCTestCase {

  func test_prefixSumOfSlice() {
    let values = [99, 2, -3, 4].dropFirst()
    XCTAssertEqual(values.prefixSum(), [0, 2, -1, 3])
  }

  func test_gridMatchesRecipes() {
    let grid = [[1, -2, 3], [4, 5, -6]]
    XCTAssertEqual(grid.prefixSum(), Recipes.prefixSum(grid))
  }

  func test_volumeMatchesRecipes() {
    let volume: [[[Int64]]] = [
      [[1, -2, 3, 4], [5, 6, -7, 8], [9, 10, 11, 12]],
      [[-3, 1, 0, 2], [4, 5, 6, -1], [8, -2, 1, 7]],
    ]
    XCTAssertEqual(volume.prefixSum(), Recipes.prefixSum(volume))
  }

  func test_emptyAxesKeepZeroBoundaries() {
    let row: [Int] = []
    let plane: [[Int]] = []
    let volume: [[[Int]]] = []
    XCTAssertEqual(row.prefixSum(), [0])
    XCTAssertEqual(plane.prefixSum(), [[0]])
    XCTAssertEqual(volume.prefixSum(), [[[0]]])
    XCTAssertEqual([row, row].prefixSum(), [[0], [0], [0]])
    XCTAssertEqual([plane].prefixSum(), [[[0]], [[0]]])
  }
}
