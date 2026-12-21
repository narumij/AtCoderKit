import XCTest

import AlgorithmsExtra
import AtCoderLectures

// 各問の入力例1。入力時に頂点番号を0始まりに変換している。
final class ABCBreadthFirstTests: XCTestCase {
  // 合流点をキューから取り出す時点で、その一つ前の層からの加算はすべて終わっている。
  private func routes<G: GraphRepresentation & NeighborEnumeration<Int>>(
    _ g: G, from start: Int, to goal: Int
  ) -> Int {
    var ways = [Int](repeating: 0, count: g.vertexCount)
    ways[start] = 1
    g.bfs(from: start) { u, v in
      ways[v] = (ways[v] + ways[u]) % 1_000_000_007
    }
    return ways[goal]
  }

  func testABC021C() {
    let g = UndirectedGraph(
      vertexCount: 7,
      edges: [
        (0, 1), (0, 2), (3, 1), (3, 2), (3, 4), (3, 5), (6, 4), (6, 5),
      ])
    XCTAssertEqual(routes(g, from: 0, to: 6), 4)
  }

  func testABC211D() {
    let g = AdjacencyList([[1, 2], [3, 0, 2], [1, 0, 3], [1, 2]])
    XCTAssertEqual(routes(g, from: 0, to: g.vertexCount - 1), 2)
  }

  func testABC168D() {
    let g = UndirectedGraph(vertexCount: 4, edges: [(0, 1), (1, 2), (2, 3), (3, 1)])
    let signs = g.bfs(from: 0).parents.dropFirst().map { $0.map { $0 + 1 } }
    XCTAssertEqual(signs, [1, 2, 2])
  }

  func testABC270C() {
    let tree = Tree(vertexCount: 5, edges: [(0, 1), (0, 2), (2, 3), (2, 4)])!
    XCTAssertEqual(tree.path(from: 1, to: 4).map { $0 + 1 }, [2, 1, 3, 5])
  }

  func testABC292E() {
    let g = DirectedGraph(vertexCount: 4, edges: [(1, 3), (2, 0), (3, 2)])
    // 最短距離が2以上なら到達可能で、直接の辺はまだない。
    let missing = (0..<g.vertexCount).reduce(0) { sum, start in
      sum + g.bfs(from: start).distances.count { ($0 ?? 0) >= 2 }
    }
    XCTAssertEqual(missing, 3)
  }

  func testABC309D() {
    let g = UndirectedGraph(
      vertexCount: 7, edges: [(0, 1), (1, 2), (3, 4), (3, 5), (0, 2), (5, 6)])
    func farthest(_ start: Int) -> Int {
      g.bfs(from: start).distances.compactMap { $0 }.max()!
    }
    XCTAssertEqual(farthest(0) + 1 + farthest(g.vertexCount - 1), 5)
  }

  func testParallelEdgesAndCycles() {
    let g = DirectedGraph(vertexCount: 5, edges: [(1, 1), (1, 2), (1, 2), (2, 1), (2, 3), (3, 1)])
    XCTAssertEqual(routes(g, from: 1, to: 3), 2)
    XCTAssertEqual(routes(g, from: 1, to: 1), 1)
    XCTAssertEqual(routes(g, from: 1, to: 0), 0)
    XCTAssertEqual(g.bfs(from: 1).path(to: 3), [1, 2, 3])
  }

  // 4頂点の単純有向グラフ全4096通りで、頂点0からの単純パスを直接列挙する。
  func testCountsAgainstSimplePaths() {
    let pairs = (0..<4).flatMap { u in (0..<4).filter { $0 != u }.map { (u, $0) } }
    let subsets = pairs.subsetReduce([(Int, Int)]()) { $0 + [$1] }
    for (mask, edges) in subsets.enumerated() {
      var rows = [[Int]](repeating: [], count: 4)
      for (u, v) in edges { rows[u].append(v) }
      var lengths = [[Int]](repeating: [], count: 4)
      func visit(_ path: [Int]) {
        let u = path.last!
        lengths[u].append(path.count - 1)
        for v in rows[u] where !path.contains(v) { visit(path + [v]) }
      }
      visit([0])
      let graph = AdjacencyList(rows)
      for v in rows.indices {
        let best = lengths[v].min()
        XCTAssertEqual(
          routes(graph, from: 0, to: v), lengths[v].count { $0 == best }, "mask=\(mask), goal=\(v)")
      }
    }
  }
}
