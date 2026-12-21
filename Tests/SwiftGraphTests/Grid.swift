import SwiftGraph
import XCTest

final class GridTests: XCTestCase {
  func testMaze() {
    let g = ["S#G", "..."].map(Array.init)
    XCTAssertEqual(g.fourNeighbors(of: (0, 0)).count, 2)
    XCTAssertEqual(g.distances(from: (0, 0)) { $0 != "#" }, [[0, nil, 4], [1, 2, 3]])
    XCTAssertNil(g.distances(from: (0, 1)) { $0 != "#" }[0][0])
  }
}
