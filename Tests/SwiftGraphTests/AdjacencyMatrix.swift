import SwiftGraph
import XCTest

final class AdjacencyMatrixTests: XCTestCase {
  func testDistances() {
    let inf = Int.max
    let g = [[inf, 5, 9], [inf, inf, -2], [inf, inf, inf]]
    XCTAssertEqual(g.allPairsDistances(infinity: inf), [[0, 5, 3], [inf, 0, -2], [inf, inf, 0]])
  }
}
