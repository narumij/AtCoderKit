@testable import CheatCoder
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
    XCTAssertEqual(Array([5, 6, 7].bitMasks()), Array(0..<8))
    XCTAssertEqual(Array([Int]().bitMasks()), [0])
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

extension GridAndGraphTests {
  func testWeightedEdgesKeepMultiplicityAndDirection() {
    let edges = [(0, 1, 2.5), (0, 1, 0.5), (1, 1, -1.0)]
    let g = 重み付き隣接リスト(count: 3, weightedEdges: edges, directed: false)
    XCTAssertEqual(g[1].map { $0.to }, [0, 0, 1, 1])
    XCTAssertEqual(g[1].map { $0.weight }, [2.5, 0.5, -1, -1])
    XCTAssertTrue(g[2].isEmpty)
    let d = adjacencyList(count: 3, weightedEdges: edges, directed: true)
    XCTAssertEqual(d[1].map { $0.to }, [1])
    XCTAssertEqual(adjacencyList(count: 1, edges: [], directed: true), [[]])
  }

  func testMatchingCoordinates() {
    let grid = ["S.#", "", "#.G"]
    XCTAssertEqual(grid.座標列挙 { $0 == "#" }, [[0, 2], [2, 0]])
    XCTAssertEqual(grid.coordinates { $0 != "#" }, [[0, 0], [0, 1], [2, 1], [2, 2]])
    XCTAssertTrue(grid.coordinates { $0 == "X" }.isEmpty)
    XCTAssertEqual(grid.dropFirst().coordinates { $0 == "#" }, [[1, 0]])
  }
}
