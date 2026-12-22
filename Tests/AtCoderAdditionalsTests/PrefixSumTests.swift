import AtCoderAdditionals
import XCTest

final class PrefixSumTests: XCTestCase {

  func test_prefixSumOfSlice() {
    let values = [99, 2, -3, 4].dropFirst()
    XCTAssertEqual(values.prefixSum(), [0, 2, -1, 3])
  }

  func test_gridPrefixSums() {
    let grid = [[1, -2, 3], [4, 5, -6]]
    XCTAssertEqual(grid.prefixSum(), [[0, 0, 0, 0], [0, 1, -1, 2], [0, 5, 8, 5]])
  }

  func test_volumePrefixSums() {
    let volume: [[[Int64]]] = [
      [[1, -2, 3, 4], [5, 6, -7, 8], [9, 10, 11, 12]],
      [[-3, 1, 0, 2], [4, 5, 6, -1], [8, -2, 1, 7]],
    ]
    let sums = volume.prefixSum()
    for i in 0...2 {
      for j in 0...3 {
        for k in 0...4 {
          var expected: Int64 = 0
          for plane in volume.prefix(i) {
            for row in plane.prefix(j) {
              expected += row.prefix(k).reduce(0, +)
            }
          }
          XCTAssertEqual(sums[i][j][k], expected)
        }
      }
    }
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
