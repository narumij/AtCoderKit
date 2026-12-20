@testable import AtCoderLectures
import XCTest

final class FunctionalGraphTests: XCTestCase {
  func testCyclesFollowSuccessorsAndExcludeTails() {
    let next = [2, 2, 4, 2, 3, 5, 7, 6]
    let cycles = FunctionalGraph(next).cycles()
    XCTAssertEqual(cycles.count, 3)
    XCTAssertTrue(cycles.allSatisfy { !$0.isEmpty })
    XCTAssertEqual(cycles.flatMap { $0 }.sorted(), [2, 3, 4, 5, 6, 7])
    for cycle in cycles {
      for i in cycle.indices {
        XCTAssertEqual(next[cycle[i]], cycle[(i + 1) % cycle.count])
      }
    }
  }

  func testEmptyAndSelfLoop() {
    XCTAssertEqual(FunctionalGraph([]).cycles(), [])
    XCTAssertEqual(SuccessorArray([0]).cycles(), [[0]])
  }

  func testChristmasWishExchange() {
    for (a, expected) in [([2, 3, 1, 3, 4], 3), ([2, 1], 2), ([6, 3, 5, 7, 2, 4, 4, 7, 3], 5)] {
      let graph = FunctionalGraph(a.map { $0 - 1 })
      XCTAssertEqual(graph.cycles().reduce(0) { $0 + $1.count }, expected)
    }
  }

  func testLongTail() {
    let graph = FunctionalGraph(Array(1..<200_000) + [199_998])
    XCTAssertEqual(graph.cycles().map { $0.count }, [2])
  }
}
