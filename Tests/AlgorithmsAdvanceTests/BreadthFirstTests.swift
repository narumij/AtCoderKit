import AlgorithmsAdvance
import XCTest

final class BreadthFirstTests: XCTestCase {
  func testABC333DBranchSizes() {
    func removals(_ graph: [[Int]]) -> Int {
      let visits = breadthFirst(from: graph[0]) { graph[$0].filter { $0 != 0 } }
      var sizes: [Int: Int] = [:]
      for visit in visits { sizes[visit.source, default: 0] += 1 }
      XCTAssertEqual(sizes.values.reduce(0, +), graph.count - 1)
      return graph.count - (sizes.values.max() ?? 0)
    }
    XCTAssertEqual(removals([[1], [0]]), 1)
    XCTAssertEqual(removals([[1, 2, 3], [0], [0], [0]]), 3)
    XCTAssertEqual(removals([[1, 2], [0, 3, 4], [0, 5], [1], [1], [2]]), 3)
  }

  func testHumidifiersAndExitArrows() {
    // ABC383 C・ABC405 D の共通部分。壁を避けて左右の出口から進む。
    let grid = ["E...E", ".###.", "....."].map { Array($0) }
    typealias Cell = SIMD2<Int>
    let exits = [Cell(0, 0), Cell(0, 4)]
    func neighbors(_ v: Cell) -> [Cell] {
      [Cell(0, 1), Cell(0, -1), Cell(1, 0), Cell(-1, 0)].map { v &+ $0 }.filter {
        grid.indices.contains($0.x) && grid[$0.x].indices.contains($0.y)
          && grid[$0.x][$0.y] != "#"
      }
    }
    let near = breadthFirst(from: exits, through: 2, neighbors: neighbors)
    XCTAssertEqual(Array(near).count, 9)
    var arrows = grid
    for visit in breadthFirst(from: exits, neighbors: neighbors) {
      guard let p = visit.parent else { continue }
      let v = visit.vertex
      arrows[v.x][v.y] = p.x < v.x ? "^" : p.x > v.x ? "v" : p.y < v.y ? "<" : ">"
    }
    XCTAssertEqual(arrows.map { String($0) }, ["E<<>E", "^###^", "^<<>^"])
  }

  func testExhaustedIteratorDoesNotExpandLastVertexAgain() {
    var expanded: [Int] = []
    var visits = breadthFirst(from: [0]) { v -> [Int] in
      expanded.append(v)
      return v < 3 ? [v + 1] : []
    }.makeIterator()
    for v in 0...3 { XCTAssertEqual(visits.next()?.vertex, v) }
    XCTAssertEqual(expanded, [0, 1, 2])
    XCTAssertNil(visits.next())
    XCTAssertNil(visits.next())
    XCTAssertEqual(expanded, [0, 1, 2, 3])
  }

  func testNoExpansionBeyondLimitOrFirstMatch() {
    var expanded: [Int] = []
    func next(_ x: Int) -> [Int] {
      expanded.append(x)
      return [x, x + 1, x + 1]
    }
    let visits = breadthFirst(from: [0, 0], through: 2, neighbors: next)
    XCTAssertEqual(visits.first { $0.vertex == 1 }?.distance, 1)
    XCTAssertEqual(expanded, [0])
    expanded.removeAll()
    XCTAssertEqual(visits.map(\.vertex), [0, 1, 2])
    XCTAssertEqual(expanded, [0, 1])
    XCTAssertTrue(Array(breadthFirst(from: [], neighbors: next)).isEmpty)
    XCTAssertTrue(Array(breadthFirst(from: [0], through: -1, neighbors: next)).isEmpty)
  }

  // AGC049 A
  func test_expectedSelectionsFromReverseReachability() {
    func expected(_ rows: [String]) -> Double {
      let edges = rows.map { Array($0) }
      return edges.indices.reduce(0.0) { sum, target in
        let ancestors = breadthFirst(from: [target]) { v in
          edges.indices.filter { edges[$0][v] == "1" }
        }
        return sum + 1.0 / Double(Array(ancestors).count)
      }
    }
    XCTAssertEqual(expected(["010", "001", "010"]), 5.0 / 3.0, accuracy: 1e-12)
    XCTAssertEqual(expected(["000", "000", "000"]), 3)
  }
}
