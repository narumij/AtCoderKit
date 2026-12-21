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
  func testConnectivity() {
    let edges = [(0, 1), (2, 1)]
    var sets = edges.dsu(vertexCount: 4)
    XCTAssertTrue(sets.same(0, 2))
    XCTAssertFalse(sets.same(0, 3))
    XCTAssertEqual(sets.size(1), 3)
    _ = sets.merge(2, 3)
    XCTAssertEqual(sets.size(0), 4)
    XCTAssertEqual(Set(edges.connectedComponents(vertexCount: 4).map { $0.sorted() }), [[0, 1, 2], [3]])
  }

  func testUndirectedCycles() {
    XCTAssertFalse([(0, 1), (2, 1)].hasUndirectedCycle(vertexCount: 4))
    XCTAssertTrue([(0, 1), (2, 1), (2, 0)].hasUndirectedCycle(vertexCount: 4))
    XCTAssertTrue([(0, 0)].hasUndirectedCycle(vertexCount: 1))
    XCTAssertTrue([(1, 0), (0, 1)].hasUndirectedCycle(vertexCount: 2))
  }

  func testKruskal() throws {
    let edges = [(0, 1, 7), (1, 2, 3), (0, 1, -2), (0, 0, -9), (0, 2, 4)]
    let tree = try XCTUnwrap(edges.minimumSpanningTree(vertexCount: 3))
    XCTAssertEqual(tree.weight, 1)
    XCTAssertEqual(tree.edges, [2, 1])
    XCTAssertNil(edges.minimumSpanningTree(vertexCount: 4))
    let empty = [(Int, Int, Double)]()
    XCTAssertEqual(empty.minimumSpanningTree(vertexCount: 0)?.weight, 0)
    XCTAssertEqual(empty.minimumSpanningTree(vertexCount: 1)?.edges, [])
    XCTAssertEqual([(0, 1, 1.5)].minimumSpanningTree(vertexCount: 2)?.weight, 1.5)
  }
}

extension EdgeListTests {
  func testSCCGraph() {
    var graph = [(0, 1), (1, 2)].sccGraph(vertexCount: 4)
    graph.add_edge(2, 0)
    XCTAssertEqual(graph.scc().map(\.count).sorted(), [1, 3])
  }

  func testMaxFlowAndCut() {
    let edges: [(Int, Int, Int64)] = [(0, 1, 2), (0, 1, 3)]
    var graph = edges.mfGraph(vertexCount: 3)
    XCTAssertEqual(graph.add_edge(1, 2, 4), 2)
    XCTAssertEqual(graph.flow(0, 2), 4)
    XCTAssertEqual(graph.min_cut(0), [true, true, false])
    XCTAssertEqual(graph.get_edge(1).cap, 3)
  }

  func testMinCostFlow() {
    let edges: [(Int, Int, Int, Int64)] = [(0, 1, 2, 3), (0, 2, 1, 9)]
    var graph = edges.mcfGraph(vertexCount: 3)
    XCTAssertEqual(graph.add_edge(1, 2, 2, 1), 2)
    let (amount, cost) = graph.flow(0, 2)
    XCTAssertEqual(amount, 3)
    XCTAssertEqual(cost, 17)
  }
}

extension EdgeListTests {
  func testMatchingAndRecovery() {
    let edges = [(0, 0), (0, 1), (1, 0)]
    let source = 2 + 3
    var graph = edges.mfGraph(leftCount: 2, rightCount: 3)
    XCTAssertEqual(graph.flow(source, source + 1), 2)
    let chosen = edges.indices.filter { graph.get_edge($0).flow == 1 }
    XCTAssertEqual(chosen, [1, 2])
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
