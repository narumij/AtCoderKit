import SwiftGraph
import XCTest

final class SuccessorArrayTests: XCTestCase {
  func testCycles() {
    let a = [1, 2, 4, 2, 3, 6, 4, 7]
    XCTAssertEqual(a.cycleVertices(), [2, 3, 4, 7])
    XCTAssertEqual(a.cycles(), [[2, 4, 3], [7]])
    XCTAssertEqual(a.successor(of: 0, steps: 0), 0)
    XCTAssertEqual(a.successor(of: 0, steps: 1), 1)
    XCTAssertEqual(a.successor(of: 0, steps: 1_000_000_000), 3)
    XCTAssertEqual(a.successor(of: 7, steps: Int.max), 7)
    XCTAssertEqual([Int]().cycles(), [])
  }
}

extension SuccessorArrayTests {
  func testReachableCounts() {
    for n in 1...5 {
      let total = (0..<n).reduce(1) { x, _ in x * n }
      for code in 0..<total {
        var x = code
        let a = (0..<n).map { _ -> Int in
          defer { x /= n }
          return x % n
        }
        let expected = a.indices.map { start in
          var v = start
          var seen = Set<Int>()
          while seen.insert(v).inserted { v = a[v] }
          return seen.count
        }
        XCTAssertEqual(a.reachableCounts(), expected)
      }
    }
  }
}

extension SuccessorArrayTests {
  func testLongPathToSelfLoop() {
    let n = 100_000
    let a = Array(1..<n) + [n - 1]
    XCTAssertEqual(a.cycleVertices(), [n - 1])
    XCTAssertEqual(a.reachableCounts(), Array((1...n).reversed()))
  }
}

extension SuccessorArrayTests {
  func testSCCGraph() {
    var graph = [1, 2, 1].sccGraph()
    XCTAssertEqual(graph.scc().map(\.count), [1, 2])
    graph.add_edge(1, 0)
    XCTAssertEqual(graph.scc().count, 1)
  }
}
