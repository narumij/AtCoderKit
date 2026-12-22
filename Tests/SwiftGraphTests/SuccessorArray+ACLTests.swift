import SwiftGraph
import XCTest

final class SuccessorArrayACLTests: XCTestCase {
  func testSCCGraph() {
    var graph = [1, 2, 1].sccGraph()
    XCTAssertEqual(graph.scc().map(\.count), [1, 2])
    graph.add_edge(1, 0)
    XCTAssertEqual(graph.scc().count, 1)
  }
}

extension SuccessorArrayACLTests {
  func testPeelingMatchesSCC() {
    for n in 0...5 {
      let total = (0..<n).reduce(1) { x, _ in x * n }
      for code in 0..<total {
        var x = code
        let a = (0..<n).map { _ -> Int in
          defer { x /= n }
          return x % n
        }
        XCTAssertEqual(a.cycleVertices(), a.cycleVerticesUsingSCC())
        XCTAssertEqual(a.cycles(), a.cyclesUsingSCC())
        XCTAssertEqual(a.reachableCounts(), a.reachableCountsUsingSCC())
      }
    }
  }
}
