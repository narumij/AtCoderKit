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

extension EdgeListTests {
  func testLowlinkAgainstIndividualRemovals() {
    let candidates = [(0, 1), (0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3), (2, 2)]
    for mask in 0..<(1 << candidates.count) {
      let edges = candidates.indices.filter { mask & (1 << $0) != 0 }.map { candidates[$0] }
      let result = edges.lowlink(vertexCount: 5)
      let count = edges.connectedComponents(vertexCount: 5).count
      let bridges = edges.indices.filter { i in
        var remaining = edges
        remaining.remove(at: i)
        return remaining.connectedComponents(vertexCount: 5).count > count
      }
      let after = (0..<5).map { v in
        edges.filter { $0.0 != v && $0.1 != v }.connectedComponents(vertexCount: 5).count - 1
      }
      XCTAssertEqual(result.bridges, bridges)
      XCTAssertEqual(result.articulationPoints, after.indices.filter { after[$0] > count })
      XCTAssertEqual(result.componentsAfterRemoval, after)
    }
  }
}

extension EdgeListTests {
  func testNegativeCycleInfluence() {
    let edges = [(3, 4, 1), (2, 3, 5), (1, 2, -2), (2, 1, 1), (0, 1, 3), (0, 5, -4), (6, 6, -1)]
    let result = edges.bellmanFord(vertexCount: 7, from: 0)
    XCTAssertEqual(result.distances, [0, nil, nil, nil, nil, -4, nil])
    XCTAssertEqual(result.unbounded, [false, true, true, true, true, false, false])
    XCTAssertTrue([(0, 0, -1)].bellmanFord(vertexCount: 1, from: 0).unbounded[0])
  }

  func testFiniteNegativePaths() {
    let edges = [(1, 2, -5), (0, 1, 3), (2, 1, 5)]
    let result = edges.bellmanFord(vertexCount: 3, from: 0)
    XCTAssertEqual(result.distances, [0, 3, -2])
    XCTAssertEqual(result.unbounded, [false, false, false])
  }
}
