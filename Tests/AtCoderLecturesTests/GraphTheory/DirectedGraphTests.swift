import XCTest

import AlgorithmsExtra
import AtCoderLectures

final class DirectedGraphTests: XCTestCase {
  func testCycleStopsAtFirstBackEdge() {
    struct Graph: DirectedGraphProtocol, NeighborEnumeration {
      let vertexCount = 3
      func neighbors(of vertex: Int) -> AnySequence<Int> {
        XCTAssertEqual(vertex, 0)
        return AnySequence([0, 1].lazy.map { v in
          XCTAssertEqual(v, 0)
          return v
        })
      }
    }
    XCTAssertEqual(Graph().cycle(), [0, 0])
  }

  func testIncomingOrder() {
    let g = DirectedGraph(vertexCount: 3, edges: [(2, 1), (0, 1), (2, 1)])
    XCTAssertEqual(g.predecessors(of: 1), [2, 0, 2])
    XCTAssertEqual(g.reversed().successors(of: 1), [2, 0, 2])
  }

  func testSCCRepresentations() {
    XCTAssertEqual(AdjacencyList([]).stronglyConnectedComponents(), [])
    let rows = AdjacencyList([[1, 1], [0, 2], [2]])
    let graph = DirectedGraph(from: rows)
    XCTAssertEqual(rows.stronglyConnectedComponents().map { $0.sorted() }, [[0, 1], [2]])
    XCTAssertEqual(graph.stronglyConnectedComponents().map { $0.sorted() }, [[0, 1], [2]])
  }

  func testThreeVertices() {
    let pairs = (0..<3).flatMap { u in (0..<3).map { (u, $0) } }
    let subsets = pairs.reduceSubsets([(Int, Int)]()) { $0 + [$1] }
    for edges in subsets {
      let g = DirectedGraph(vertexCount: 3, edges: edges)
      var reach = [[Bool]](repeating: [Bool](repeating: false, count: 3), count: 3)
      for (u, v) in edges { reach[u][v] = true }
      for k in 0..<3 {
        for i in 0..<3 { for j in 0..<3 where reach[i][k] && reach[k][j] { reach[i][j] = true } }
      }
      let cyclic = (0..<3).contains { reach[$0][$0] }
      XCTAssertEqual(g.cycle() != nil, cyclic)
      XCTAssertEqual(g.topologicalOrder() == nil, cyclic)
      if let path = g.cycle() {
        XCTAssertEqual(path.first, path.last)
        for (u, v) in zip(path, path.dropFirst()) { XCTAssertTrue(g.successors(of: u).contains(v)) }
      }
      let (dag, ids) = g.condensation()
      XCTAssertEqual(ids, g.stronglyConnectedComponentIDs())
      XCTAssertEqual(dag.topologicalOrder(), Array(0..<dag.vertexCount))
      for i in 0..<dag.vertexCount {
        let targets = edges.filter { ids[$0.0] == i }.map { ids[$0.1] }.filter { $0 != i }
        XCTAssertEqual(dag.successors(of: i).sorted(), Set(targets).sorted())
      }
      for (u, v) in edges { XCTAssertLessThanOrEqual(ids[u], ids[v]) }
      for u in 0..<3 {
        for v in 0..<3 {
          XCTAssertEqual(ids[u] == ids[v], u == v || (reach[u][v] && reach[v][u]))
          if ids[u] != ids[v] {
            XCTAssertEqual(dag.bfs(from: ids[u]).distances[ids[v]] != nil, reach[u][v])
          }
        }
      }
    }
  }
  func testDAG() {
    let g = DAG(vertexCount: 5, edges: [(0, 3), (1, 2), (2, 3)])!
    XCTAssertEqual(g.lexicographicallyFirstTopologicalOrder(), [0, 1, 2, 3, 4])
    XCTAssertEqual(g.longestPath(), [1, 2, 3])
    XCTAssertEqual(g.longestDistances(from: 1), [nil, 0, 1, 2, nil])
    XCTAssertEqual(g.sources, [0, 1, 4])
    XCTAssertEqual(g.sinks, [3, 4])
    XCTAssertEqual(DAG(vertexCount: 0, edges: [])!.longestPath(), [])
  }
  func testFunctional() {
    let g = DirectedGraph(from: SuccessorArray([1, 2, 1]))
    XCTAssertEqual(g.reversed().successors(of: 1), [0, 2])
    let f = g.asFunctionalGraph()!
    XCTAssertEqual(f.successor(of: 0, steps: Int.max), 1)
    XCTAssertEqual(f.distance(from: 0, to: 2), 2)
    XCTAssertNil(f.distance(from: 1, to: 0))
    XCTAssertEqual(f.reachableCount(from: 0), 3)
    XCTAssertNil(FunctionalGraph(from: AdjacencyList([[0, 0]])))
  }
  func testTournament() {
    XCTAssertNil(Tournament(vertexCount: 3, edges: [(0, 1), (1, 0), (2, 0)]))
    let t = Tournament(vertexCount: 3, edges: [(0, 1), (1, 2), (2, 0)])!
    let path = t.hamiltonianPath()
    XCTAssertEqual(Set(path), [0, 1, 2])
    for (u, v) in zip(path, path.dropFirst()) { XCTAssertTrue(t.beats(u, v)) }
  }
}
