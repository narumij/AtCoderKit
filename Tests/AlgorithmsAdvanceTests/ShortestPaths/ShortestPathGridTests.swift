import AlgorithmsAdvance
import XCTest

final class ShortestPathGridTests: XCTestCase {
  func testTwoRooms() throws {
    let grid = ["...##", "...##", ".....", "##...", "##..."].map { Array($0) }
    typealias Cell = SIMD2<Int>
    let directions = [Cell(0, 1), Cell(1, 0), Cell(0, -1), Cell(-1, 0)]
    let paths = try XCTUnwrap(ShortestPaths(from: Cell(0, 0), to: Cell(4, 4)) { v in
      directions.map { v &+ $0 }.filter {
        grid.indices.contains($0.x) && grid[$0.x].indices.contains($0.y)
          && grid[$0.x][$0.y] == "."
      }
    })
    XCTAssertEqual(paths.distance, 8)
    XCTAssertEqual(paths.count, 36)
    XCTAssertEqual(paths.mandatoryVertices, [Cell(0, 0), Cell(2, 2), Cell(4, 4)])

    let rewards: Set<Cell> = [Cell(1, 1), Cell(3, 3)]
    let all = (0..<36).compactMap { paths.path(at: $0) }
    let winners = all.filter { rewards.isSubset(of: Set($0)) }
    XCTAssertEqual(winners.count, 16)
    for (i, path) in winners.enumerated() {
      let best = try paths.optimalPath(at: i, by: >) { _, _, v in rewards.contains(v) ? 1 : 0 }
      XCTAssertEqual(best?.score, 2)
      XCTAssertEqual(best?.vertices, path)
    }
    XCTAssertNil(try paths.optimalPath(at: 16, by: >) { _, _, v in rewards.contains(v) ? 1 : 0 })
  }

  func testOriginalEdgeNumbersAndLongerDetour() throws {
    let graph = [[0, 2, 1, 1], [3], [1], []]
    let paths = try XCTUnwrap(ShortestPaths(from: 0, to: 3) { graph[$0] })
    let best = try paths.optimalPath(by: <) { v, i, _ in v == 0 ? [0, -50, 5, 2][i] : 0 }
    XCTAssertEqual(best?.score, 2)
    XCTAssertEqual(best?.choices, [3, 0])
    XCTAssertEqual(paths.mandatoryVertices, [0, 1, 3])
  }
}
