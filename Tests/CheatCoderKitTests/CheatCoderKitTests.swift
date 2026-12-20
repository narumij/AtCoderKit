import CheatCoderKit
import XCTest

final class CheatCoderKitTests: XCTestCase {
  func testGraphFromKitImport() {
    let g = WeightedGraph(vertexCount: 3, undirectedEdges: [(0, 1, 3), (1, 2, 2)])
    XCTAssertEqual(g.dijkstra(from: 0).path(to: 2), [0, 1, 2])
    XCTAssertEqual(g.minimumSpanningTree()?.weight, 5)
    let d = WeightedDirectedGraph(vertexCount: 2, edges: [(0, 1, 0.5)])
    XCTAssertEqual(d.dijkstra(from: 1).distances, [nil, 0])
    XCTAssertEqual([1, 2].subsetReduce(0, +), [0, 1, 2, 3])
    XCTAssertEqual([".#"].coordinates { $0 == "#" }, [[0, 1]])
  }
}
