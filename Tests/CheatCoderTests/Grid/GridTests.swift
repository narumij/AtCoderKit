import AtCoderKit
import CheatCoder
import XCTest

final class GridTests: XCTestCase {
  func test_transposeSwapsRowsAndColumns() {
    XCTAssertEqual([[1, 2, 3], [4, 5, 6]].transposed(), [[1, 4], [2, 5], [3, 6]])
    XCTAssertEqual([[1, 2, 3], [4, 5]].transposed(), [[1, 4], [2, 5]])
  }

  func test_rotatedClockwise() {
    XCTAssertEqual([[Int]]().rotatedClockwise(), [])
    let grid = [[1, 2, 3], [4, 5, 6]]
    let right = grid.rotatedClockwise()
    XCTAssertEqual(right, [[4, 1], [5, 2], [6, 3]])
    XCTAssertEqual(right.rotatedClockwise().rotatedClockwise().rotatedClockwise(), grid)
  }

  func test_rotatedCounterclockwise() {
    XCTAssertEqual([[Int]]().rotatedCounterclockwise(), [])
    let grid = [[1, 2, 3], [4, 5, 6]]
    let left = grid.rotatedCounterclockwise()
    XCTAssertEqual(left, [[3, 6], [2, 5], [1, 4]])
    XCTAssertEqual(left.rotatedClockwise(), grid)
    XCTAssertEqual(grid.rotatedClockwise().rotatedCounterclockwise(), grid)
  }

  func testMatchingCoordinates() {
    let grid = ["S.#", "", "#.G"]
    XCTAssertEqual(grid.座標列挙 { $0 == "#" }, [[0, 2], [2, 0]])
    XCTAssertEqual(grid.coordinates { $0 != "#" }, [[0, 0], [0, 1], [2, 1], [2, 2]])
    XCTAssertTrue(grid.coordinates { $0 == "X" }.isEmpty)
    XCTAssertEqual(grid.dropFirst().coordinates { $0 == "#" }, [[1, 0]])
  }

  func test_eightNeighborsExcludeTheCenter() {
    let offsets = eightNeighborOffsets()
    XCTAssertEqual(offsets.count, 8)
    XCTAssertEqual(Set(offsets.map { $0 * 3 + $1 }), [-4, -3, -2, -1, 1, 2, 3, 4])
  }

  func test_fourNeighborsAreTheOrthogonalHalfOfEight() {
    let four = fourNeighborOffsets()
    XCTAssertEqual(four.count, 4)
    XCTAssertTrue(four.allSatisfy { abs($0.0) + abs($0.1) == 1 })
    let eight = Set(eightNeighborOffsets().map { $0 * 3 + $1 })
    XCTAssertTrue(Set(four.map { $0 * 3 + $1 }).isSubset(of: eight))
  }
}
