import SwiftGraph
import XCTest

final class StateGraphTests: XCTestCase {
  func testImplicitStates() {
    let d = distances(from: 0) { mask in [mask ^ 1, mask ^ 2] }
    XCTAssertEqual(d, [0: 0, 1: 1, 2: 1, 3: 2])
  }

  func testFreeSwitch() {
    // 1 への直接移動より 2 経由の方が安い。
    let edges = [[(1, 1), (2, 0)], [(3, 1)], [(1, 0), (0, 0)], []]
    let d = zeroOneDistances(from: 0) { edges[$0] }
    XCTAssertEqual(d, [0: 0, 1: 0, 2: 0, 3: 1])
  }
}

extension StateGraphTests {
  func testMultipleSources() {
    var calls = 0
    let d = distances(fromAnyOf: [0, 3, 0]) { mask in
      calls += 1
      return [mask ^ 1, mask ^ 2]
    }
    XCTAssertEqual(d, [0: 0, 1: 1, 2: 1, 3: 0])
    XCTAssertEqual(calls, 4)
  }
}

extension StateGraphTests {
  func testNearestOtherSource() {
    let g = [[1], [0, 2], [1, 3], [2]]
    let best = nearestLabels(fromAnyOf: [(0, 0), (0, 0), (2, 2), (3, 3)], limit: 2) { v, source in
      g[v].map { ($0, source) }
    }
    XCTAssertEqual(best[0]?.first { $0.label != 0 }?.distance, 2)
    XCTAssertEqual(best[1]?.map(\.distance), [1, 1])
    XCTAssertEqual(best[2]?.first { $0.label != 2 }?.distance, 1)
  }

  func testDifferentConsecutiveColors() {
    let g = [[(1, 1), (2, 2)], [(3, 1)], [(1, 3)], []]
    let best = nearestLabels(fromAnyOf: [(0, -1)], limit: 2) { v, color in
      g[v].filter { $0.1 != color }
    }
    XCTAssertEqual(best[3]?.first?.distance, 3)
  }
}

extension StateGraphTests {
  func testABC211E() {
    let g = [[1, 2], [0, 3], [0, 3], [1, 2]]
    let d = distances(fromAnyOf: g.indices.map { Set([$0]) }) { cells -> [Set<Int>] in
      guard cells.count < 3 else { return [] }
      return cells.flatMap { v in g[v].filter { !cells.contains($0) }.map { cells.union([$0]) } }
    }
    XCTAssertEqual(d.values.filter { $0 == 2 }.count, 4)
  }

  func testABC394E() {
    let a = ["-a--", "--b-", "---a", "----"].map(Array.init)
    let n = a.count
    func expand(_ state: Int) -> [Int] {
      let i = state / n, j = state % n
      var next = [Int]()
      for u in a.indices where a[u][i] != "-" {
        for v in a.indices where a[u][i] == a[j][v] { next.append(u * n + v) }
      }
      return next
    }
    let even = distances(fromAnyOf: a.indices.map { $0 * n + $0 }, neighbors: expand)
    let edges = (0..<(n * n)).filter { a[$0 / n][$0 % n] != "-" }
    let odd = distances(fromAnyOf: edges, neighbors: expand)
    XCTAssertEqual(even[0], 0)
    XCTAssertNil(even[3])
    XCTAssertEqual(odd[3].map { 2 * $0 + 1 }, 3)
    XCTAssertNil(odd[2])
  }
}
