import AlgorithmsAdvance
import XCTest

final class BidirectionalBFSTests: XCTestCase {
  func testEveryDirectedGraphOnFourVertices() {
    for graph in fourVertexDirectedGraphs() {
      var incoming = Array(repeating: [Int](), count: 4)
      for v in graph.indices {
        for w in graph[v] { incoming[w].append(v) }
      }
      let one = ShortestPaths(from: 0, to: 3) { graph[$0] }
      let two = bidirectionalBFS(from: 0, to: 3, forward: { graph[$0] }, backward: { incoming[$0] })
      XCTAssertEqual(two?.distance, one?.distance)
      XCTAssertEqual(two?.count, one?.count)
      if let path = two?.path {
        XCTAssertEqual(path.first, 0)
        XCTAssertEqual(path.last, 3)
        for (v, w) in zip(path, path.dropFirst()) { XCTAssertTrue(graph[v].contains(w)) }
      }
    }
  }

  func testFinishBothLayersWithoutExpandingMeetingVertices() {
    var calls: [Int] = []
    let paths = bidirectionalBFS(from: 0, to: 3) { v in
      calls.append(v)
      return [[1, 1, 2], [3], [3, 3], []][v]
    } backward: { v in
      calls.append(v)
      return [[], [0, 0], [0], [1, 2, 2]][v]
    }
    XCTAssertEqual(calls, [0, 3])
    XCTAssertEqual(paths?.count, 4)
  }

  func testBackEdgesDoNotReopenEarlierLayers() {
    let graph = [[0, 1, 1], [0, 1, 2], [1, 3], [2, 4, 4], [3, 4]]
    let incoming = [[0, 1], [0, 0, 1, 2], [1, 3], [2, 4], [3, 3, 4]]
    let result = bidirectionalBFS(from: 0, to: 4, forward: { graph[$0] }, backward: { incoming[$0] })
    XCTAssertEqual(result?.path, [0, 1, 2, 3, 4])
    XCTAssertEqual(result?.count, 4)
  }

  func testZeroDistanceAndOverflow() {
    let zero = bidirectionalBFS(from: 0, to: 0, forward: { [$0] }, backward: { [$0] })
    XCTAssertEqual(zero?.path, [0])
    XCTAssertEqual(zero?.count, 1)
    let many = bidirectionalBFS(from: 0, to: 140, forward: { [$0 + 1, $0 + 1] },
                                backward: { [$0 - 1, $0 - 1] })
    XCTAssertEqual(many?.distance, 140)
    XCTAssertNil(many?.count)
  }
}
