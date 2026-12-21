import SwiftGraph
import XCTest

final class AdjacencyListTests: XCTestCase {
  func testDistancesAndOrder() {
    let g = [[1, 1], [2], [], []]
    XCTAssertEqual(g.distances(from: 0), [0, 1, 2, nil])
    XCTAssertEqual(g.topologicalOrder(), [0, 3, 1, 2])
    XCTAssertNil([[1], [0]].topologicalOrder())
  }
}

extension AdjacencyListTests {
  func testShortestPaths() {
    let g = [[1, 2], [0, 3], [0, 3], [1, 2], []]
    XCTAssertEqual(g.breadthFirstParents(from: 0), [nil, 0, 0, 1, nil])
    XCTAssertEqual(g.shortestPathCounts(from: 0, modulus: 7), [1, 1, 1, 2, 0])
    XCTAssertEqual(g.shortestPathCounts(from: 0, modulus: 2)[3], 0)
  }

  func testBipartitions() throws {
    let parts = try XCTUnwrap([[1], [0, 2], [1], []].bipartitions())
    XCTAssertEqual(parts.count, 2)
    XCTAssertEqual(parts[0].left, [0, 2])
    XCTAssertEqual(parts[0].right, [1])
    XCTAssertEqual(parts[1].left, [3])
    XCTAssertNil([[1, 2], [0, 2], [0, 1]].bipartitions())
    XCTAssertNil([[0]].bipartitions())
  }

  func testSubtreeIntervals() throws {
    let g = [[1, 2], [0, 3, 4], [0], [1], [1], []]
    let (order, ranges) = g.depthFirstOrder(from: 0)
    XCTAssertEqual(order, [0, 1, 3, 4, 2])
    let subtree = try XCTUnwrap(ranges[1])
    XCTAssertEqual(Array(order[subtree]), [1, 3, 4])
    XCTAssertNil(ranges[5])
  }

  func testLexicographicOrder() {
    XCTAssertEqual([[1, 1], [], []].lexicographicallyFirstTopologicalOrder(), [0, 1, 2])
    XCTAssertNil([[1], [0]].lexicographicallyFirstTopologicalOrder())
  }
}
