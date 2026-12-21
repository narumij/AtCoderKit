import SwiftGrid
import XCTest

final class GridPatternTests: XCTestCase {
  private func grid(_ rows: String...) -> Grid {
    Grid(cells: rows.map { Array($0) })
  }

  // ABC054 B は有無、ABC391 B は左上の位置を答える。
  private func firstMatch(in board: Grid, pattern: Grid, usingCrop: Bool) -> GridPosition<Int>? {
    guard pattern.height <= board.height, pattern.width <= board.width else { return nil }
    let rows = 0..<pattern.height
    for r in 0...(board.height - pattern.height) {
      for c in 0...(board.width - pattern.width) {
        let columns = c..<(c + pattern.width)
        if usingCrop {
          let part = board.cropped(to: (r..<(r + pattern.height), columns))
          if rows.allSatisfy({ part.row($0) == pattern.row($0) }) { return GridPosition(row: r, column: c) }
        } else if rows.allSatisfy({ board.row(r + $0)[columns].elementsEqual(pattern.row($0)) }) {
          return GridPosition(row: r, column: c)
        }
      }
    }
    return nil
  }

  func testABC054BAnd391B() {
    for crop in [false, true] {
      XCTAssertNotNil(
        firstMatch(in: grid("#.#", ".#.", "#.#"), pattern: grid("#.", ".#"), usingCrop: crop))
      XCTAssertEqual(
        firstMatch(in: grid("#.#", "..#", "##."), pattern: grid(".#", "#."), usingCrop: crop),
        GridPosition(row: 1, column: 1))
      XCTAssertNil(firstMatch(in: grid("..#", "#.."), pattern: grid("##"), usingCrop: crop))
      XCTAssertNil(firstMatch(in: grid("#"), pattern: grid("##"), usingCrop: crop))
    }
  }
}
