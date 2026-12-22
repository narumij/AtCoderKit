import SwiftGraph
import XCTest

final class AdjacencyMatrixTests: XCTestCase {
  func testDistances() {
    let inf = Int.max
    let g = [[inf, 5, 9], [inf, inf, -2], [inf, inf, inf]]
    XCTAssertEqual(g.allPairsDistances(infinity: inf), [[0, 5, 3], [inf, 0, -2], [inf, inf, 0]])
  }
}

extension AdjacencyMatrixTests {
  func testABC208D() {
    let inf = Int.max
    let g = [[inf, 3, inf], [inf, inf, 2], [inf, inf, inf]]
    var sums = [Int]()
    let final = g.allPairsDistances(infinity: inf) { k, d in
      XCTAssertEqual(k, sums.count)
      sums.append(d.joined().filter { $0 != inf }.reduce(0, +))
    }
    XCTAssertEqual(sums, [5, 10, 10])
    XCTAssertEqual(sums.reduce(0, +), 25)
    XCTAssertEqual(final, g.allPairsDistances(infinity: inf))
  }
}

extension AdjacencyMatrixTests {
  func testIncrementalDistances() {
    let inf = Int.max
    var g = [[Int]](repeating: [Int](repeating: inf, count: 5), count: 5)
    var d = g.allPairsDistances(infinity: inf)
    for (u, v, w) in [(0, 1, 4), (2, 3, 3), (1, 2, -1), (3, 0, 2), (1, 2, 1), (0, 1, 1)] {
      g[u][v] = min(g[u][v], w)
      d.addEdgeToDistances(from: u, to: v, weight: w, infinity: inf)
      XCTAssertEqual(d, g.allPairsDistances(infinity: inf))
    }
  }

  // ABC286 E。1 歩の費用を全土産の総和より大きくし、到着先の価値を引く。
  func testShortestPathWithSouvenirs() {
    let value = [8, 4, 9, 1]
    let unit = value.reduce(0, +) + 1
    var g = [[Int]](repeating: [Int](repeating: .max, count: 4), count: 4)
    for (u, v) in [(0, 1), (0, 2), (1, 3), (2, 3), (2, 1)] { g[u][v] = unit - value[v] }
    let cost = g.allPairsDistances(infinity: Int.max)[0][3]
    let steps = (cost + unit - 1) / unit
    XCTAssertEqual(steps, 2)
    XCTAssertEqual(steps * unit - cost + value[0], 18)
  }
}

extension AdjacencyMatrixTests {
  func test_distanceStagesMatchCallbackAndPreserveEarlierMatrices() {
    let inf = Int.max
    let graph = [[inf, 2, 8, inf], [inf, inf, -1, inf], [inf, inf, inf, 4], [inf, inf, inf, inf]]
    let initial = [[0, 2, 8, inf], [inf, 0, -1, inf], [inf, inf, 0, 4], [inf, inf, inf, 0]]
    var expected = [initial]
    let final = graph.allPairsDistances(infinity: inf) { _, d in expected.append(d) }
    let stages = Array(graph.allPairsDistanceStages(infinity: inf))
    XCTAssertEqual(stages, expected)
    XCTAssertEqual(stages.last, final)
    XCTAssertEqual(stages[2][0][2], 1)
    XCTAssertEqual(final[0][3], 5)
    XCTAssertEqual(Array([[Int]]().allPairsDistanceStages(infinity: inf)), [[]])
  }
}
