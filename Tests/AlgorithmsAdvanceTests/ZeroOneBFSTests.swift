import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class ZeroOneBFSTests: XCTestCase {
  // 最小費用を保つ辺で BFS すると、費用が同じ経路のうち歩数最小のものだけが残る。
  private func routes(_ g: [[(Int, Int)]]) -> (Int, ShortestPaths<Int>)? {
    let d = zeroOneBFS(from: [0]) { g[$0] }
    let goal = g.count - 1
    guard let cost = d[goal] else { return nil }
    let paths = ShortestPaths(from: 0, to: goal) { v in
      g[v].compactMap { w, weight in d[v]! + weight == d[w] ? w : nil }
    }
    return paths.map { (cost, $0) }
  }

  func testCostBeforeSteps() throws {
    let graph = [[(3, 1), (1, 0), (2, 0)], [(2, 0), (3, 0)], [(1, 0), (3, 0)], []]
    let (cost, paths) = try XCTUnwrap(routes(graph))
    XCTAssertEqual(cost, 0)
    XCTAssertEqual(paths.distance, 2)
    XCTAssertEqual(paths.count, 2)
    XCTAssertEqual(paths.path(at: 0), [0, 1, 3])
    XCTAssertEqual(paths.path(at: 1), [0, 2, 3])
    let fewest = try XCTUnwrap(ShortestPaths(from: 0, to: 3) { graph[$0].map { $0.0 } })
    XCTAssertEqual(fewest.path(), [0, 3])
  }

  func testEveryThreeVertexGraphIncludingLoops() {
    let rows = [nil, 0, 1].repeatedPermutations(ofCount: 3).map { weights in
      weights.enumerated().compactMap { v, weight in weight.map { (v, $0) } }
    }
    for g in rows.repeatedPermutations(ofCount: 3) {
      var all: [(cost: Int, path: [Int])] = []
      func visit(_ path: [Int], _ cost: Int) {
        let v = path.last!
        if v == 2 { all.append((cost, path)); return }
        for (w, weight) in g[v] where !path.contains(w) {
          visit(path + [w], cost + weight)
        }
      }
      visit([0], 0)
      let best = all.min { ($0.cost, $0.path.count) < ($1.cost, $1.path.count) }
      let actual = routes(g)
      XCTAssertEqual(actual?.0, best?.cost)
      XCTAssertEqual(actual?.1.path(), best?.path)
    }
  }

  func testMultipleStartsAndStaleEntries() {
    let graph = [[(1, 1)], [], [(1, 0)]]
    var visits = [0, 0, 0]
    let distances = zeroOneBFS(from: [0, 0, 2]) { v in
      visits[v] += 1
      return graph[v]
    }
    XCTAssertEqual(distances, [0: 0, 1: 0, 2: 0])
    XCTAssertEqual(visits, [1, 1, 1])
  }

  // ABC277 E
  func test_switchesChangeTheAvailableEdgesAtNoCost() {
    typealias State = SIMD2<Int>
    let edges = [(1, 3, 0), (2, 3, 1), (5, 4, 1), (2, 1, 1), (1, 4, 0)]
    var graph: [State: [(State, Int)]] = [:]
    for (a, b, mode) in edges {
      graph[State(a, mode), default: []].append((State(b, mode), 1))
      graph[State(b, mode), default: []].append((State(a, mode), 1))
    }
    for city in [3, 4] {
      for mode in 0...1 {
        graph[State(city, mode), default: []].append((State(city, 1 - mode), 0))
      }
    }
    let distances = zeroOneBFS(from: [State(1, 1)]) { graph[$0] ?? [] }
    XCTAssertEqual(distances[State(5, 1)], 5)
    XCTAssertNil(distances[State(5, 0)])
  }
}
