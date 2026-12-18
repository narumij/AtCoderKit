import AtCoderKit
import XCTest

final class GridAndGraphTests: XCTestCase {

  func test_transposeSwapsRowsAndColumns() {
    XCTAssertEqual([[1, 2, 3], [4, 5, 6]].transposed(), [[1, 4], [2, 5], [3, 6]])
    XCTAssertEqual([[1, 2, 3], [4, 5]].transposed(), [[1, 4], [2, 5]])
  }

  func test_fourNeighborsAreTheOrthogonalHalfOfEight() {
    let four = fourNeighborOffsets()
    XCTAssertEqual(four.count, 4)
    XCTAssertTrue(four.allSatisfy { abs($0.0) + abs($0.1) == 1 })
    let eight = Set(eightNeighborOffsets().map { $0 * 3 + $1 })
    XCTAssertTrue(Set(four.map { $0 * 3 + $1 }).isSubset(of: eight))
  }

  func test_adjacencyList() {
    let edges = [(0, 1), (1, 2)]
    XCTAssertEqual(adjacencyList(count: 3, edges: edges, directed: false), [[1], [0, 2], [1]])
    XCTAssertEqual(adjacencyList(count: 3, edges: edges, directed: true), [[1], [2], []])
    XCTAssertEqual(adjacencyList(count: 2, edges: [(Int, Int)](), directed: false), [[], []])
  }

  func test_bitSearchAliasEnumeratesAllMasks() {
    let subsets = Array([5, 6, 7].allSubsets())
    XCTAssertEqual(subsets.count, 1 << 3)
    let masks = Set(subsets.map { $0.reduce(0) { $0 | 1 << $1 } })
    XCTAssertEqual(masks, Set(0..<(1 << 3)))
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
}
