import XCTest

@testable import AtCoderLectures

final class SearchTests: XCTestCase {
  func testStateSearchStopsAtGoal() {
    let g = StateGraph<Int>(neighbors: { [$0 + 1, $0 + 2] })
    XCTAssertEqual(g.distance(from: 0, to: 7), 4)
    XCTAssertEqual(g.firstReachable(from: 0) { $0 >= 10 }, 10)
    XCTAssertEqual(g.shortestPath(from: 1, to: 1), [1])
    let f = NeighborFunction<String> { s in s == "a" ? ["b"] : [] }
    XCTAssertNil(f.shortestPath(from: "a", to: "c"))
  }
  func testStateSearchDoesNotExpandGoal() {
    var expanded = [Int]()
    let g = StateGraph<Int> { v in
      expanded.append(v)
      return [v, v + 1, v + 1]
    }
    XCTAssertEqual(g.distance(from: 0, to: 3), 3)
    XCTAssertEqual(expanded, [0, 1, 2])
    expanded.removeAll()
    XCTAssertEqual(g.firstReachable(from: 5) { $0 >= 5 }, 5)
    XCTAssertTrue(expanded.isEmpty)
    XCTAssertEqual(g.shortestPath(from: 0, to: 3), [0, 1, 2, 3])
    XCTAssertEqual(expanded, [0, 1, 2])
  }

  func testGrid() {
    let g = GridGraph([Array("..#"), Array(".#.")], wall: "#")
    XCTAssertEqual(g.connectedComponents().map { $0.count }, [3, 1])
    XCTAssertEqual(g.eightNeighbors(of: [0, 1]).count, 3)
    XCTAssertEqual(g.fourNeighbors(of: [0, 1]).count, 1)
    XCTAssertNil(g.shortestPath(from: [0, 0], to: [1, 2]))
    XCTAssertNil(g.distance(from: [-1, 0], to: [0, 0]))
    XCTAssertEqual(g.shortestPath(from: [1, 0], to: [0, 1]), [[1, 0], [0, 0], [0, 1]])
    XCTAssertNil(g.distance(from: [1, 1], to: [1, 1]))
    XCTAssertEqual(g.distance(from: [1, 0], to: [0, 1]), 2)
  }
  func testPath() {
    let edges = EdgeList(vertexCount: 4, edges: [(0, 1), (1, 2), (0, 2)])
    XCTAssertEqual(edges.outDegrees(), [2, 1, 0, 0])
    XCTAssertEqual(edges.inDegrees(), [0, 1, 2, 0])
    XCTAssertEqual(edges.undirectedDegrees(), [2, 2, 2, 0])
    let g = UndirectedGraph(from: edges)
    XCTAssertEqual(g.bfs(from: 0).path(to: 2), [0, 2])
    XCTAssertEqual(g.dfsPath(from: 0, to: 2), [0, 1, 2])
    XCTAssertNil(g.bfs(from: 0).path(to: 3))
  }
}
