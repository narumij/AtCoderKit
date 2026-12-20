import AlgorithmsAdvance
import XCTest

final class BidirectionalBFSTests: XCTestCase {
  func testEveryDirectedGraphOnFourVertices() {
    let arcs = (0..<4).flatMap { i in (0..<4).filter { i != $0 }.map { (i, $0) } }
    for mask in 0..<4096 {
      var graph = Array(repeating: [Int](), count: 4)
      var incoming = graph
      for (i, arc) in arcs.enumerated() where mask & (1 << i) != 0 {
        graph[arc.0].append(arc.1)
        incoming[arc.1].append(arc.0)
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
