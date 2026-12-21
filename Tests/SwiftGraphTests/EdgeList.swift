import SwiftGraph
import XCTest

final class EdgeListTests: XCTestCase {
  func testAdjacencyList() {
    let edges = [(0, 1), (1, 2)]
    XCTAssertEqual(edges.adjacencyList(vertexCount: 4, directed: false), [[1], [0, 2], [1], []])
    XCTAssertEqual(edges.adjacencyList(vertexCount: 3, directed: true), [[1], [2], []])
    let g = [(0, 1, 2.5)].adjacencyList(vertexCount: 2, directed: false)
    XCTAssertEqual(g[1][0].0, 0)
    XCTAssertEqual(g[1][0].1, 2.5)
  }
}
