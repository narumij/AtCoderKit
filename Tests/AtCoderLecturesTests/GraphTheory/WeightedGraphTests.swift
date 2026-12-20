import XCTest

@testable import AtCoderLectures

final class WeightedGraphTests: XCTestCase {
  func testNegativeSelfLoop() {
    let g = WeightedDirectedGraph(vertexCount: 1, edges: [(0, 0, Int.min)])
    XCTAssertNil(g.floydWarshall())
  }

  func testNegativeCycleScope() {
    let g = WeightedDirectedGraph(
      vertexCount: 4, edges: [(0, 1, 5), (0, 1, 1), (2, 3, -2), (3, 2, 1)])
    XCTAssertNil(g.floydWarshall())
    XCTAssertEqual(g.bellmanFord(from: 0)!, [0, 1, nil, nil])
    XCTAssertNil(g.bellmanFord(from: 2))
    XCTAssertEqual(g.reversed().bellmanFord(from: 1)!, [1, 0, nil, nil])
  }
  func testShortestPaths() {
    let g = WeightedDirectedGraph(
      from: WeightedAdjacencyMatrix<Double>([
        [nil, 0, 9, nil], [nil, nil, 1.5, nil], [nil, nil, nil, nil], [nil, nil, nil, nil],
      ]))
    let d = g.floydWarshall()!
    for s in d.indices {
      XCTAssertEqual(g.dijkstra(from: s).distances, d[s])
      XCTAssertEqual(g.bellmanFord(from: s), d[s])
    }
    XCTAssertEqual(g.dijkstra(from: 0).path(to: 2), [0, 1, 2])
    XCTAssertNil(g.dijkstra(from: 0).path(to: 3))
    XCTAssertEqual(g.reversed().dijkstra(from: 2).distances[0], 1.5)
  }
  func testSpanningTrees() {
    let edges = WeightedEdgeList(
      vertexCount: 3, edges: [(0, 1, 4), (0, 1, 2), (1, 2, 1), (2, 0, 3), (2, 2, 100)])
    let g = WeightedGraph(from: edges)
    XCTAssertEqual(g.minimumSpanningTree()?.edges, [2, 1])
    XCTAssertEqual(g.maximumSpanningTree()?.weight, 7)
    XCTAssertEqual(edges.kruskal(by: <), 3)
    XCTAssertEqual(g.floydWarshall()[2], [3, 1, 0])
    XCTAssertEqual(g.dijkstra(from: 1).distances, [2, 0, 1])
    let list = WeightedAdjacencyList([[(1, 3), (1, 2)], [(0, 3), (0, 2)]])
    XCTAssertEqual(WeightedGraph(from: list).minimumSpanningTree()?.weight, 2)
    XCTAssertNil(WeightedGraph(vertexCount: 3, undirectedEdges: [(1, 2, 1)]).minimumSpanningTree())
  }
  func testComplete() {
    for n in 1...12 {
      let g = CompleteGraph(vertexCount: n)
      let rounds = g.edgeColoring()
      XCTAssertEqual(rounds.count, n == 1 ? 0 : n - 1 + n % 2)
      var seen = Set<SIMD2<Int>>()
      for edges in rounds {
        var vertices = Set<Int>()
        for (a, b) in edges {
          XCTAssertTrue(vertices.insert(a).inserted && vertices.insert(b).inserted)
          XCTAssertTrue(seen.insert(SIMD2(min(a, b), max(a, b))).inserted)
        }
      }
      XCTAssertEqual(seen.count, g.edgeCount)
      XCTAssertEqual(
        g.minimumSpanningTree { abs($0 - $1) }.reduce(0) { $0 + abs($1.0 - $1.1) }, n - 1)
    }
  }
}
