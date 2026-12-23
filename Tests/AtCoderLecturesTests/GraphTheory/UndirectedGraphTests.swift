import XCTest

import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import AtCoderLectures

final class UndirectedGraphTests: XCTestCase {
  func testOddCycleExcludesSharedApproach() {
    let g = UndirectedGraph(vertexCount: 5, edges: [(0, 1), (1, 2), (2, 3), (2, 4), (3, 4)])
    XCTAssertFalse(g.isBipartite)
    XCTAssertNil(g.bipartition())
    XCTAssertEqual(g.oddCycle(), [2, 3, 4, 2])
  }

  func testParallelAndLoop() {
    let g = UndirectedGraph(vertexCount: 3, edges: [(0, 1), (0, 1), (1, 1)])
    XCTAssertEqual(g.incidentEdges(of: 1), [0, 1, 2])
    XCTAssertEqual(g.neighbors(of: 1), [0, 0, 1, 1])
    XCTAssertTrue(g.isCycle(from: 0, edges: [0, 1]))
    XCTAssertFalse(g.isCycle(from: 0, edges: [0, 0]))
    XCTAssertTrue(g.isCycle(from: 1, edges: [2]))
    XCTAssertNil(g.walk(from: 0, edges: [0, 2, 2, 1, 2]))
    XCTAssertEqual(g.walk(from: 0, edges: []), [0])
    XCTAssertEqual(g.walk(from: 0, edges: [0, 2, 1]), [0, 1, 1, 0])
    XCTAssertNil(g.walk(from: 3, edges: []))
    XCTAssertNil(g.walk(from: 0, edges: [-1]))
    XCTAssertNil(g.walk(from: 0, edges: [0, 3]))
    XCTAssertFalse(g.isIndependentSet([1]))
    XCTAssertEqual(g.oddCycle(), [1, 1])
    XCTAssertTrue(g.bridges().isEmpty)
    let m = Multigraph(from: g.representation)
    let trail = m.eulerTrail(from: 0)!
    XCTAssertEqual(trail.sorted(), [0, 1, 2])
    XCTAssertEqual(g.walk(from: 0, edges: trail)?.last, 0)
    XCTAssertNil(m.eulerTrail(from: 2))
    XCTAssertEqual(m.simplified().edgeCount, 1)
  }
  func testLowlinkAgainstDeletion() {
    let n = 5
    let colorings = Array([false, true].repeatedPermutations(ofCount: n))
    let pairs = (0..<n).flatMap { u in ((u + 1)..<n).map { (u, $0) } }
    let subsets = pairs.reduceSubsets([(Int, Int)]()) { $0 + [$1] }
    for edges in subsets {
      let g = UndirectedGraph(vertexCount: n, edges: edges)
      func count(_ e: [(Int, Int)]) -> Int {
        var labels = Array(0..<n)
        for (a, b) in e {
          let x = labels[a]
          let y = labels[b]
          labels = labels.map { $0 == x ? y : $0 }
        }
        return Set(labels).count
      }
      let c = count(edges)
      XCTAssertEqual(g.connectedComponents().count, c)
      let bridges = edges.indices.filter { i in
        var e = edges
        e.remove(at: i)
        return count(e) > c
      }
      let cuts = (0..<n).filter { v in count(edges.filter { $0.0 != v && $0.1 != v }) - 1 > c }
      XCTAssertEqual(g.bridges(), bridges)
      XCTAssertEqual(g.articulationPoints(), cuts)
      let possible = colorings.contains { colors in
        edges.allSatisfy { u, v in colors[u] != colors[v] }
      }
      XCTAssertEqual(g.isBipartite, possible)
      if let p = g.oddCycle() {
        XCTAssertEqual(p.first, p.last)
        XCTAssertEqual(p.count % 2, 0)
        for (u, v) in zip(p, p.dropFirst()) { XCTAssertTrue(g.neighbors(of: u).contains(v)) }
      } else {
        XCTAssertTrue(possible)
      }
    }
  }
  func testRepresentationAndRelabeling() {
    let list = AdjacencyList([[2, 1], [0, 2], [1, 0]])
    let g = UndirectedGraph(from: list)
    XCTAssertEqual(g.neighbors(of: 2), [1, 0])
    XCTAssertTrue(g.isClique([0, 1, 2]))
    XCTAssertEqual(g.complement().edgeCount, 0)
    let sub = g.inducedSubgraph(on: [2, 0])
    XCTAssertEqual(sub.neighbors(of: 0), [1])
    let matrix = AdjacencyMatrix(counts: [[1, 2], [2, 0]])
    let h = UndirectedGraph(from: matrix)
    XCTAssertEqual(h.degree(of: 0), 4)
    XCTAssertEqual(h.edgeCount, 3)
    XCTAssertEqual(h.inducedSubgraph(on: [0]).representation.multiplicity(from: 0, to: 0), 1)
  }
  func testEulerAndMatching() {
    let path = Multigraph(vertexCount: 3, edges: [(0, 1), (1, 2)])
    XCTAssertNil(path.eulerTrail(from: 1))
    XCTAssertEqual(path.eulerTrail(from: 2), [1, 0])
    let pairs = Array(product(0..<3, 0..<3))
    let sides = (0..<3).reduceSubsets(Set<Int>()) { $0.union([$1]) }
    let subsets = pairs.reduceSubsets([(Int, Int)]()) { $0 + [$1] }
    for edges in subsets {
      let g = BipartiteGraph(left: 3, right: 3, edges: edges)
      let m = g.maximumMatching()
      let (l, r) = g.minimumVertexCover()
      let (a, b) = g.maximumIndependentSet()
      // 左で覆わなかった辺の右端だけを追加すれば、固定した左集合での最小被覆になる。
      let size = sides.lazy.map { left in
        let required = edges.lazy.filter { !left.contains($0.0) }.map { $0.1 }
        return left.count + Set(required).count
      }.min()!
      XCTAssertEqual(m.count, size)
      XCTAssertEqual(Set(m.map { $0.left }).count, size)
      XCTAssertEqual(Set(m.map { $0.right }).count, size)
      XCTAssertEqual(l.count + r.count, size)
      XCTAssertEqual(a.count + b.count, 6 - size)
      XCTAssertTrue(
        edges.allSatisfy { x, y in
          (l.contains(x) || r.contains(y)) && !(a.contains(x) && b.contains(y))
        })
    }
  }
}
