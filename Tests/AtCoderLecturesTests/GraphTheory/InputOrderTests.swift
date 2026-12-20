import XCTest

@testable import AtCoderLectures

final class InputOrderTests: XCTestCase {
  func testInputOrderAcrossRepresentations() {
    let edges = EdgeList(vertexCount: 4, edges: [(3, 1), (0, 1), (2, 1), (3, 1), (1, 1)])
    func check<R: EdgePairInput>(_ type: R.Type) {
      let graph = R.undirected(edges)
      XCTAssertEqual(graph.incidentEdges(of: 1), [0, 1, 2, 3, 4])
      XCTAssertEqual(graph.edges(between: 3, and: 1), [0, 3])
      XCTAssertEqual(graph.bridges().sorted(), [1, 2])
      XCTAssertEqual(graph.neighbors(of: 1), [3, 0, 2, 3, 1, 1])
      XCTAssertEqual(R.directed(edges).predecessors(of: 1), [3, 0, 2, 3, 1])
    }
    check(EdgeList.self)
    check(AdjacencyList.self)
    check(AdjacencyMatrix.self)
    let list = AdjacencyList.directed(edges)
    XCTAssertEqual(list.reversed().reversed().predecessors(of: 1), list.predecessors(of: 1))
    let matrix = AdjacencyMatrix.directed(edges)
    XCTAssertEqual(matrix.reversed().successors(of: 1), list.predecessors(of: 1))
    XCTAssertEqual(matrix.reversed().representation.counts[1], [1, 1, 1, 2])
  }

  func testSpanningTreeUsesInputEdgeNumbers() {
    let edges = WeightedEdgeList(vertexCount: 3, edges: [(2, 1, 1), (0, 2, 9), (0, 1, 2)])
    let graph = WeightedAdjacencyList<Int>.undirected(edges)
    XCTAssertEqual(graph.minimumSpanningTree()?.edges, [0, 2])
    XCTAssertEqual(graph.maximumSpanningTree()?.edges, [1, 2])
  }
}
