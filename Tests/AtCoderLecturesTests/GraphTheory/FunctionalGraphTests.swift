import AlgorithmsAdvance
import AlgorithmsExtra
import AtCoderLectures
import XCTest

final class FunctionalGraphTests: XCTestCase {
  func testUnorderedEdgesAndFirstArrival() throws {
    XCTAssertNil(FunctionalGraph(from: EdgeList(vertexCount: 2, edges: [(0, 0), (0, 1)])))
    XCTAssertNil(FunctionalGraph(from: EdgeList(vertexCount: 2, edges: [(0, 1)])))
    for next in (0..<4).repeatedPermutations(ofCount: 4) {
      let edges = next.indices.reversed().map { ($0, next[$0]) }
      let graph = try XCTUnwrap(FunctionalGraph(from: EdgeList(vertexCount: 4, edges: edges)))
      for start in next.indices {
        let path = Array(sequence(first: start) { next[$0] }.prefix(next.count))
        for goal in next.indices {
          XCTAssertEqual(graph.distance(from: start, to: goal), path.firstIndex(of: goal))
        }
      }
    }
  }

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

  // ABC357 E。全始点の到達数を足すと、到達可能な順序対の数になる。
  func testReachablePairs() {
    let graph = FunctionalGraph([1, 2, 1, 2, 4])
    XCTAssertEqual(graph.reachableCounts(), [3, 2, 2, 3, 1])
    XCTAssertEqual(graph.reachableCounts().reduce(0, +), 11)
    XCTAssertEqual(SuccessorArray([]).reachableCounts(), [])
  }

  func testEveryFourVertexFunction() {
    for next in (0..<4).repeatedPermutations(ofCount: 4) {
      let graph = FunctionalGraph(next)
      let expected = next.indices.map { start in
        Set(sequence(first: start) { next[$0] }.prefix(4)).count
      }
      XCTAssertEqual(graph.reachableCounts(), expected)
      XCTAssertEqual(next.indices.map(graph.reachableCount(from:)), expected)
    }
  }

  func testLongTail() {
    let graph = FunctionalGraph(Array(1..<200_000) + [199_998])
    XCTAssertEqual(graph.cycles().map { $0.count }, [2])
    let counts = graph.reachableCounts()
    XCTAssertEqual(counts.first, 200_000)
    XCTAssertEqual(counts.last, 2)
  }
}
