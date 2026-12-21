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

extension GridTests {
  func testNearestHumidifier() {
    // ABC383 C。加湿器の位置をすべて距離 0 とする。
    let g = ["H.#.H", "..#.."].map(Array.init)
    let d = g.distances(fromAnyOf: [(0, 0), (0, 4), (0, 2), (-1, 0)]) { $0 != "#" }
    XCTAssertEqual(d, [[0, 1, nil, 1, 0], [1, 2, nil, 2, 1]])
    XCTAssertEqual(d.joined().compactMap { $0 }.count { $0 <= 1 }, 6)
  }
}

extension GridTests {
  func testSensorComponents() {
    let grid = ["#..#", ".#..", ".#.."].map(Array.init)
    XCTAssertEqual(grid.eightNeighbors(of: (0, 0)).count, 3)
    XCTAssertEqual(grid.eightNeighbors(of: (1, 1)).count, 8)
    XCTAssertEqual(grid.connectedComponents { $0 == "#" }.map(\.count), [1, 1, 2])
    let sensors = grid.connectedComponents(includingDiagonals: true) { $0 == "#" }
    XCTAssertEqual(sensors.map(\.count), [3, 1])
    XCTAssertTrue(grid.connectedComponents { $0 == "X" }.isEmpty)
  }
}
