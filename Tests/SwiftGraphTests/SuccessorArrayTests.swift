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

extension SuccessorArrayTests {
  func testOrbitStartsAtCycleEntry() {
    let a = [4, 2, 3, 1, 3, 5]
    let orbit = a.orbit(from: 0)
    XCTAssertEqual(orbit.prefix, [0, 4])
    XCTAssertEqual(orbit.cycle, [3, 1, 2])
    XCTAssertEqual(a.orbit(from: 2).cycle, [2, 3, 1])
    XCTAssertTrue(a.orbit(from: 5).prefix.isEmpty)
    XCTAssertEqual(a.orbit(from: 5).cycle, [5])
  }

  func testSimultaneousSteps() {
    XCTAssertEqual([Int]().successors(steps: 0), [])
    XCTAssertEqual([1, 0].successors(steps: Int.max), [1, 0])
    for x in 0..<256 {
      let a = (0..<4).map { (x >> (2 * $0)) & 3 }
      var expected = Array(a.indices)
      for k in 0...16 {
        XCTAssertEqual(a.successors(steps: k), expected)
        expected = expected.map { a[$0] }
      }
    }
  }
}
