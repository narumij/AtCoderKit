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
