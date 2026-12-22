import AtCoderKit
import CheatCoder
import XCTest

final class GraphTests: XCTestCase {
  func test_adjacencyList() {
    let edges = [(0, 1), (1, 2)]
    XCTAssertEqual(adjacencyList(count: 3, edges: edges, directed: false), [[1], [0, 2], [1]])
    XCTAssertEqual(adjacencyList(count: 3, edges: edges, directed: true), [[1], [2], []])
    XCTAssertEqual(adjacencyList(count: 2, edges: [(Int, Int)](), directed: false), [[], []])
  }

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
}
