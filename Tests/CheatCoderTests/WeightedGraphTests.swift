import AtCoderLectures
@testable import CheatCoder
import XCTest

final class CheatWeightedGraphTests: XCTestCase {
  func testUndirected() throws {
    let g = WeightedGraph(vertexCount: 3, undirectedEdges: [(0, 2, 9), (0, 1, 2), (1, 2, 1)])
    let result = g.ダイクストラ法(from: 2)
    XCTAssertEqual(result.distances, [3, 1, 0])
    XCTAssertEqual(result.path(to: 0), [2, 1, 0])
    let tree = try XCTUnwrap(g.クラスカル法())
    XCTAssertEqual(tree.weight, 3)
    XCTAssertEqual(tree.edges, [2, 1])
  }

  func testDirectedAndDisconnected() {
    let g = WeightedDirectedGraph(vertexCount: 3, edges: [(0, 1, 0.5), (2, 1, 0.0)])
    let result = g.ダイクストラ法(from: 0)
    XCTAssertEqual(result.distances, [0, 0.5, nil])
    XCTAssertNil(result.path(to: 2))
    XCTAssertNil(WeightedGraph(vertexCount: 3, undirectedEdges: [(0, 1, 1)]).クラスカル法())
  }
}
