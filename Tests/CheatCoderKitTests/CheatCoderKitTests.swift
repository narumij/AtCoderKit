import AlgorithmsAdvance
import AtCoderLectures
import CheatCoderKit
import SwiftGrid
import XCTest

final class CheatCoderKitTests: XCTestCase {
  func testWeightedGraph() {
    let g = WeightedGraph(vertexCount: 3, undirectedEdges: [(0, 1, 3), (1, 2, 2)])
    XCTAssertEqual(g.dijkstra(from: 0).path(to: 2), [0, 1, 2])
    XCTAssertEqual(g.minimumSpanningTree()?.weight, 5)
    let d = WeightedDirectedGraph(vertexCount: 2, edges: [(0, 1, 0.5)])
    XCTAssertEqual(d.dijkstra(from: 1).distances, [nil, 0])
    XCTAssertEqual([1, 2].subsetReduce(0, +), [0, 1, 2, 3])
    XCTAssertEqual([".#"].coordinates { $0 == "#" }, [[0, 1]])
  }

  func testGridAndGraph() {
    let grid = Grid(cells: [Array("S#"), Array(".G")])
    let graph = GridGraph(grid.masked("#").inverted())
    XCTAssertEqual(graph.distance(from: [0, 0], to: [1, 1]), 2)
    let g = UndirectedGraph(vertexCount: 3, edges: [(0, 1), (1, 2)])
    XCTAssertEqual(g.bfs(from: 0).path(to: 2), [0, 1, 2])
    XCTAssertEqual(PrimeSieve.primes(upTo: 5), [2, 3, 5])
  }

  func testDirectGraphAlgorithms() {
    let g = UndirectedGraph(vertexCount: 4, edges: [(0, 1), (1, 2), (1, 2)])
    let links = g.lowlink()
    XCTAssertEqual(links.bridges, [0])
    XCTAssertEqual(links.cuts, [1])
    let search = breadthFirst(g, 0)
    XCTAssertEqual(search.order, [0, 1, 2])
    XCTAssertEqual(search.result.distances, [0, 1, 2, nil])
    let rows = [[1], [0, 2], [1], []]
    XCTAssertEqual(depthFirstPath(rows, 0, 2), [0, 1, 2])
    XCTAssertEqual(components(rows.indices) { rows[$0] }, [[0, 1, 2], [3]])
  }

  func testWeightedAlgorithmsFromRepresentations() {
    let rows = [[(1, 4), (2, 9)], [(2, 1)], []]
    let result = shortestDistances(WeightedAdjacencyList(rows), 0)
    XCTAssertEqual(result.path(to: 2), [0, 1, 2])
    XCTAssertEqual(allDistances(rows)[0], result.distances)
    let edges = [(0, 1, 4), (0, 2, 9), (1, 2, 1)]
    XCTAssertEqual(spanningTree(3, edges, <)?.weight, 5)
    XCTAssertEqual(spanningTree(3, edges, >)?.weight, 13)
    XCTAssertNil(spanningTree(4, edges, <))
    let dag = DirectedGraph(vertexCount: 3, edges: [(0, 2), (0, 1)])
    XCTAssertEqual(orderedVertices(dag, lex: true), [0, 1, 2])
  }

  func testDirectHelpers() throws {
    XCTAssertEqual(Array(gridPositions(height: 2, width: 1)), [[0, 0], [1, 0]])
    XCTAssertEqual(restored(1, [nil, 2, 0]), [0, 2, 1])
    let sum: Int = try memoizedDFS(3, expand: { n in
      (context: n, children: n > 0 ? [n - 1] : [])
    }, combine: { _, n, children in children.reduce(n, +) })
    XCTAssertEqual(sum, 6)
  }
}
