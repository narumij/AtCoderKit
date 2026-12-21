import AcFoundation
import SwiftGrid
import TestingUtil
import XCTest

final class GridPositionTests: XCTestCase {
  func testStandardInput() throws {
    try SolverRunner {
      let p = GridPosition<Int>.stdin
      XCTAssertEqual(p.row, -2)
      XCTAssertEqual(p.column, 5)
      XCTAssertEqual([GridPosition<Int>].stdin(rows: 2), [[1, 3], [4, 0]])
      XCTAssertEqual(GridPosition<Double>.stdin, [1.5, -2.5])
    }.inputOnly("-2 5\n1 3\n4 0\n1.5 -2.5")
  }
}

extension GridPositionTests {
  func testNeighborsOutsideGrid() {
    let p = GridPosition(row: 0, column: 2)
    XCTAssertEqual(p.fourNeighbors, [[-1, 2], [0, 1], [0, 3], [1, 2]])
    XCTAssertEqual(p.diagonalNeighbors, [[-1, 1], [-1, 3], [1, 1], [1, 3]])
    XCTAssertEqual(p.eightNeighbors, [
      [-1, 1], [-1, 2], [-1, 3], [0, 1], [0, 3], [1, 1], [1, 2], [1, 3],
    ])
  }

  func testNeighborsMatchLayerOrder() {
    let grid = Grid(cells: [Array(".#."), Array("...")])
    let layer = grid.layer(".")
    for p in grid.coordinates() {
      let selected = { (q: GridPosition<Int>) in grid.contains(q) && layer[q] }
      XCTAssertEqual(p.fourNeighbors.filter(selected), layer.fourNeighbors(of: p))
      XCTAssertEqual(p.eightNeighbors.filter(selected), layer.eightNeighbors(of: p))
      XCTAssertEqual(p.diagonalNeighbors.filter(selected), layer.diagonalNeighbors(of: p))
    }
  }
}
