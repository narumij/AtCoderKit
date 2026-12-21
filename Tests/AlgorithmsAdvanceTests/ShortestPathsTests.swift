import Algorithms
import AlgorithmsAdvance
import XCTest

final class ShortestPathsTests: XCTestCase {
  func testEveryDirectedGraphOnFourVertices() {
    for graph in fourVertexDirectedGraphs() {
      var all: [[Int]] = []
      func visit(_ path: [Int]) {
        let v = path.last!
        if v == 3 { all.append(path); return }
        for w in graph[v] where !path.contains(w) { visit(path + [w]) }
      }
      visit([0])
      let length = all.map(\.count).min()
      let expected = all.filter { $0.count == length }
      let paths = ShortestPaths(from: 0, to: 3) { graph[$0] }
      XCTAssertEqual(paths?.distance, length.map { $0 - 1 })
      XCTAssertEqual(paths?.count ?? 0, expected.count)
      for (i, path) in expected.enumerated() {
        XCTAssertEqual(paths?.path(at: i), path)
        let keys = zip(path, path.dropFirst()).map { graph[$0].firstIndex(of: $1)! }
        XCTAssertEqual(paths?.rank(of: keys), i)
        XCTAssertEqual(paths?.ranking?.rank(keys), i..<(i + 1))
      }
      XCTAssertNil(paths?.path(at: expected.count))
    }
  }

  func testParallelEdgesAndDeadBranches() throws {
    let graph = [[0, 2, 1, 2, 4], [3], [1, 3], [], [5], []]
    var calls: [Int] = []
    let paths = try XCTUnwrap(ShortestPaths(from: 0, to: 3) { v in
      calls.append(v)
      return graph[v]
    })
    XCTAssertEqual(calls, [0, 2, 1, 4])
    XCTAssertEqual(paths.layers, [[0], [2, 1], [3]])
    XCTAssertEqual(paths.count, 3)
    XCTAssertEqual((0..<3).compactMap(paths.choices), [[1, 1], [2, 0], [3, 1]])
    XCTAssertNil(paths.path(at: -1))
  }

  func testPrunesDeadChainsAcrossMultipleLayers() throws {
    let graph = [[1, 2], [3], [4, 5], [6], [7], [8, 8], [], [], []]
    let paths = try XCTUnwrap(ShortestPaths(from: 0, to: 8) { graph[$0] })
    XCTAssertEqual(paths.layers, [[0], [2], [5], [8]])
    XCTAssertEqual(paths.count, 2)
    XCTAssertEqual(paths.choices(at: 1), [1, 1, 1])
    XCTAssertNil(paths.rank(of: [0, 0, 0]))
  }

  func testOptimalPathScoresOnlySurvivingEdgesOnce() throws {
    let graph = [[3, 1, 1], [0, 2], [], []]
    let paths = try XCTUnwrap(ShortestPaths(from: 0, to: 2) { graph[$0] })
    var calls: [Int] = []
    let best = try XCTUnwrap(paths.optimalPath(by: >) { _, key, _ in
      calls.append(key)
      return key
    })
    XCTAssertEqual(calls, [1, 2, 1])
    XCTAssertEqual(best.choices, [2, 1])
    XCTAssertEqual(best.vertices, [0, 1, 2])
    XCTAssertEqual(best.score, 3)
  }

  func testImpossibleRankSkipsScoring() throws {
    let paths = try XCTUnwrap(ShortestPaths(from: 0, to: 2) { [$0 + 1, $0 + 1] })
    for rank in [-1, 4, Int.max] {
      XCTAssertNil(try paths.optimalPath(at: rank, by: >) { _, _, _ -> Int in
        XCTFail("Rank outside all shortest paths")
        return 0
      })
    }
    XCTAssertNil(try paths.optimalPath(at: 1, by: >) { _, key, _ in key })
  }

  func testZeroDistanceAndHugeCount() throws {
    let zero = try XCTUnwrap(ShortestPaths(from: 1, to: 1) { _ -> [Int] in
      XCTFail(); return []
    })
    XCTAssertEqual(zero.path(), [1])
    XCTAssertEqual(zero.count, 1)
    XCTAssertNil(zero.path(at: 1))
    let paths = try XCTUnwrap(ShortestPaths(from: 0, to: 100) { [$0 + 1, $0 + 1] })
    XCTAssertNil(paths.count)
    XCTAssertNil(paths.ranking)
    let last = try XCTUnwrap(paths.choices(at: Int.max))
    XCTAssertEqual(paths.rank(of: last), Int.max)
    XCTAssertNil(paths.rank(of: last.dropLast()))
    XCTAssertNil(paths.rank(of: [1] + Array(repeating: 0, count: 99)))
    XCTAssertEqual(paths.path(at: Int.max), Array(0...100))
    XCTAssertEqual(paths.choices(at: Int.max)?.reduce(0) { $0 * 2 + $1 }, Int.max)
  }

  func testVerticesMatchOriginalEdgesAfterPruning() throws {
    let graph = [[0, 2, 1, 2, 4], [3], [1, 3], [], [5], []]
    let paths = try XCTUnwrap(ShortestPaths(from: 0, to: 3) { graph[$0] })
    for rank in 0..<3 {
      let keys = try XCTUnwrap(paths.choices(at: rank))
      let vertices = keys.reductions(0) { graph[$0][$1] }
      XCTAssertEqual(paths.path(at: rank), vertices)
      let best = try XCTUnwrap(paths.optimalPath(at: rank, by: >) { _, _, _ in 0 })
      XCTAssertEqual(best.vertices, vertices)
      XCTAssertEqual(best.choices, keys)
    }
    XCTAssertNil(paths.path(at: -1))
    XCTAssertNil(paths.path(at: 3))
  }
}
