import SwiftGraph
import XCTest

final class AdjacencyListTests: XCTestCase {
  func testDistancesAndOrder() {
    let g = [[1, 1], [2], [], []]
    XCTAssertEqual(g.distances(from: 0), [0, 1, 2, nil])
    XCTAssertEqual(g.topologicalOrder(), [0, 3, 1, 2])
    XCTAssertNil([[1], [0]].topologicalOrder())
  }
}

extension AdjacencyListTests {
  func testShortestPaths() {
    let g = [[1, 2], [0, 3], [0, 3], [1, 2], []]
    XCTAssertEqual(g.breadthFirstParents(from: 0), [nil, 0, 0, 1, nil])
    XCTAssertEqual(g.shortestPathCounts(from: 0, modulus: 7), [1, 1, 1, 2, 0])
    XCTAssertEqual(g.shortestPathCounts(from: 0, modulus: 2)[3], 0)
  }

  func testBipartitions() throws {
    let parts = try XCTUnwrap([[1], [0, 2], [1], []].bipartitions())
    XCTAssertEqual(parts.count, 2)
    XCTAssertEqual(parts[0].left, [0, 2])
    XCTAssertEqual(parts[0].right, [1])
    XCTAssertEqual(parts[1].left, [3])
    XCTAssertNil([[1, 2], [0, 2], [0, 1]].bipartitions())
    XCTAssertNil([[0]].bipartitions())
  }

  func testSubtreeIntervals() throws {
    let g = [[1, 2], [0, 3, 4], [0], [1], [1], []]
    let (order, ranges) = g.depthFirstOrder(from: 0)
    XCTAssertEqual(order, [0, 1, 3, 4, 2])
    let subtree = try XCTUnwrap(ranges[1])
    XCTAssertEqual(Array(order[subtree]), [1, 3, 4])
    XCTAssertNil(ranges[5])
  }

  func testLexicographicOrder() {
    XCTAssertEqual([[1, 1], [], []].lexicographicallyFirstTopologicalOrder(), [0, 1, 2])
    XCTAssertNil([[1], [0]].lexicographicallyFirstTopologicalOrder())
  }
}

extension AdjacencyListTests {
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

extension AdjacencyListTests {
  func testNearestSource() {
    let g = [[1], [2], [3], [2], []]
    XCTAssertEqual(g.distances(fromAnyOf: [0, 3, 0]), [0, 1, 1, 0, nil])
    XCTAssertEqual(g.distances(fromAnyOf: []), [nil, nil, nil, nil, nil])
  }
}

extension AdjacencyListTests {
  // ABC213 D のように親へ戻る移動も記録する。
  func testDepthFirstReturnPath() {
    let g = [[1, 2], [0, 3], [0], [1], []]
    var path = [Int](), walk = [Int]()
    g.depthFirstTraversal(
      from: 0,
      onEnter: { v in
        path.append(v)
        walk.append(v)
      },
      onExit: { v in
        XCTAssertEqual(path.removeLast(), v)
        if let parent = path.last { walk.append(parent) }
      }
    )
    XCTAssertTrue(path.isEmpty)
    XCTAssertEqual(walk, [0, 1, 3, 1, 0, 2, 0])
  }

  func testDeepCycle() {
    let n = 50_000
    let g = (0..<n).map { [($0 + 1) % n] }
    let (order, ranges) = g.depthFirstOrder(from: 0)
    XCTAssertEqual(order, Array(0..<n))
    XCTAssertEqual(ranges[0], 0..<n)
    XCTAssertEqual(ranges[n - 1], (n - 1)..<n)
  }
}

extension AdjacencyListTests {
  func testSimplePathsToGoal() {
    let g = [[0, 1, 2], [0, 2, 3], [0, 1, 3], [1, 2]]
    var paths = [[Int]]()
    g.forEachSimplePath(from: 0, to: 3) {
      paths.append($0)
      return true
    }
    XCTAssertEqual(paths, [[0, 1, 2, 3], [0, 1, 3], [0, 2, 1, 3], [0, 2, 3]])
    paths.removeAll()
    g.forEachSimplePath(from: 0, to: 3, maxEdges: 2) {
      paths.append($0)
      return true
    }
    XCTAssertEqual(paths, [[0, 1, 3], [0, 2, 3]])
  }

  // ABC284 E のように始点だけの経路を含め、指定件数で探索全体を打ち切る。
  func testSimplePathCutoff() {
    let g = [[1, 1, 2], [0], []]
    var paths = [[Int]]()
    g.forEachSimplePath(from: 0) {
      paths.append($0)
      return paths.count < 3
    }
    XCTAssertEqual(paths, [[0], [0, 1], [0, 1]])
    g.forEachSimplePath(from: 0, maxEdges: 0) {
      XCTAssertEqual($0, [0])
      return true
    }
    g.forEachSimplePath(from: 0, to: 0) {
      XCTAssertEqual($0, [0])
      return true
    }
  }
}

extension AdjacencyListTests {
  func testABC435D() {
    let reverse = [[2], [0], [1], [0], [3, 1]]
    var reached = [Bool](repeating: false, count: 5)
    reverse.markReachable(from: 2, in: &reached)
    XCTAssertEqual(reached, [true, true, true, false, false])
    reverse.markReachable(from: 0, in: &reached)
    reverse.markReachable(from: 4, in: &reached)
    XCTAssertTrue(reached.allSatisfy { $0 })
  }

  func testABC037D() {
    let values = [1, 4, 5, 2, 4, 9]
    var g = [[Int]](repeating: [], count: values.count)
    for i in values.indices {
      let (r, c) = (i / 3, i % 3)
      for (y, x) in [(r - 1, c), (r + 1, c), (r, c - 1), (r, c + 1)]
      where (0..<2).contains(y) && (0..<3).contains(x) {
        let j = y * 3 + x
        if values[i] < values[j] { g[i].append(j) }
      }
    }
    var paths = [Int](repeating: 1, count: g.count)
    for v in g.topologicalOrder()! {
      for u in g[v] { paths[u] = (paths[u] + paths[v]) % 1_000_000_007 }
    }
    XCTAssertEqual(paths.reduce(0, +) % 1_000_000_007, 18)
  }

  func testABC146D() {
    let edges = [(0, 1), (1, 2), (1, 3), (1, 4), (3, 6), (4, 5), (5, 7)]
    let g = edges.adjacencyList(vertexCount: 8, directed: false)
    let parent = g.breadthFirstParents(from: 0)
    var color = [Int](repeating: 0, count: g.count)
    for v in g.depthFirstOrder(from: 0).order {
      var next = 1
      for u in g[v] where parent[u] == v {
        if next == color[v] { next += 1 }
        color[u] = next
        next += 1
      }
    }
    XCTAssertEqual(edges.map { parent[$0] == $1 ? color[$0] : color[$1] }, [1, 2, 3, 4, 1, 1, 2])
  }
}

extension AdjacencyListTests {
  func testLimitedBreadthFirstOrder() {
    let g = [[2, 1, 2], [3], [0, 3], [4], [], []]
    XCTAssertEqual(g.breadthFirstOrder(from: 0, maxDepth: 0), [0])
    XCTAssertEqual(g.breadthFirstOrder(from: 0, maxDepth: 1), [0, 2, 1])
    XCTAssertEqual(g.breadthFirstOrder(from: 0), [0, 2, 1, 3, 4])
  }

  func testWinningStates() {
    let g = [[], [0, 1], [1, 1], [3], [1, 3], [2, 3]]
    XCTAssertEqual(g.winningStates(), [false, true, false, nil, nil, true])
  }
}

extension AdjacencyListTests {
  func testNeighborSums() {
    let g = [[1], [0, 2], [1], []]
    // ABC212 E。全体から自分と禁止された移動先を除く。
    let dp = [1, 2, 3, 4]
    let total = dp.reduce(0, +)
    let excluded = g.neighborSums(dp)
    XCTAssertEqual(g.indices.map { total - dp[$0] - excluded[$0] }, [7, 4, 5, 6])
    // ABC244 E。特別な頂点への到着時だけ偶奇を反転する。
    var even = [1, 0, 0, 0], odd = [0, 0, 0, 0]
    for _ in 0..<2 {
      even = g.neighborSums(even)
      odd = g.neighborSums(odd)
      swap(&even[1], &odd[1])
    }
    XCTAssertEqual(odd, [1, 0, 1, 0])
  }

  func testDistanceSumsAgainstBFS() {
    let g = [[1, 2], [0, 3, 4], [0], [1], [1]]
    let weights = [2, 8, 1, 3, 5]
    let sums = g.distanceSums(vertexWeights: weights)
    for v in g.indices {
      let d = g.distances(from: v)
      XCTAssertEqual(sums[v], g.indices.reduce(0) { $0 + d[$1]! * weights[$1] })
    }
    XCTAssertEqual([[Int]]().distanceSums(vertexWeights: []), [])
  }
}

extension AdjacencyListTests {
  func testOddCycle() throws {
    let g = [[], [2], [1, 3, 4], [2, 4], [2, 3]]
    let cycle = try XCTUnwrap(g.oddCycle())
    XCTAssertEqual(Set(cycle), [2, 3, 4])
    XCTAssertEqual(cycle.count, 3)
    for i in cycle.indices { XCTAssertTrue(g[cycle[i]].contains(cycle[(i + 1) % cycle.count])) }
    XCTAssertNil([[1], [0], []].oddCycle())
    XCTAssertEqual([[0]].oddCycle(), [0])
  }

  func testPeeling() {
    let g = [[1, 2], [0, 2], [0, 1, 3], [2]]
    XCTAssertEqual(g.removalOrder(vertexWeights: [1, 1, 1, 1], atMost: 1), [3])
    XCTAssertEqual(g.removalOrder(vertexWeights: [1, 2, 3, 4], atMost: 3).count, 4)
  }
}

extension AdjacencyListTests {
  // ABC303 E。葉から隣の中心まで一歩、隣り合う星の中心間は三歩。
  func testStarCenters() {
    let g = [[1], [0, 2], [1, 3], [2, 4], [3, 5, 6], [4], [4]]
    let d = g.distances(from: g.firstIndex { $0.count == 1 }!)
    XCTAssertEqual(g.indices.filter { d[$0]! % 3 == 1 }.map { g[$0].count }.sorted(), [2, 3])
  }
}
