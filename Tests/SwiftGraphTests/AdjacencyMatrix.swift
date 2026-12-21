import SwiftGraph
import XCTest

final class AdjacencyMatrixTests: XCTestCase {
  func testDistances() {
    let inf = Int.max
    let g = [[inf, 5, 9], [inf, inf, -2], [inf, inf, inf]]
    XCTAssertEqual(g.allPairsDistances(infinity: inf), [[0, 5, 3], [inf, 0, -2], [inf, inf, 0]])
  }
}

extension AdjacencyMatrixTests {
  func testABC208D() {
    let inf = Int.max
    let g = [[inf, 3, inf], [inf, inf, 2], [inf, inf, inf]]
    var sums = [Int]()
    let final = g.allPairsDistances(infinity: inf) { k, d in
      XCTAssertEqual(k, sums.count)
      sums.append(d.joined().filter { $0 != inf }.reduce(0, +))
    }
    XCTAssertEqual(sums, [5, 10, 10])
    XCTAssertEqual(sums.reduce(0, +), 25)
    XCTAssertEqual(final, g.allPairsDistances(infinity: inf))
  }
}
