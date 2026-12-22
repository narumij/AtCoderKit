import SwiftGraph
import XCTest

final class AdjacencyListACLTests: XCTestCase {
  func testACLAdapters() {
    let g = [[1], [0, 2], [], []]
    var sets = g.dsu()
    XCTAssertEqual(sets.size(0), 3)
    XCTAssertFalse(sets.same(0, 3))
    var graph = g.sccGraph()
    XCTAssertEqual(graph.scc().count, 3)
    graph.add_edge(2, 0)
    XCTAssertEqual(graph.scc().map(\.count).sorted(), [1, 3])
  }
}

final class AdjacencyListSCCTests: XCTestCase {
  func test_stronglyConnectedComponentsIncludeIsolatedVertices() {
    let g = [[1], [0, 2], [2], []]
    XCTAssertEqual(g.stronglyConnectedComponents().map { $0.sorted() }.sorted { $0[0] < $1[0] },
                   [[0, 1], [2], [3]])
  }
}
