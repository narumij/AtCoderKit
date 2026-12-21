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

extension GridPositionTests {
  func testDirections() {
    let p = GridPosition(row: 2, column: 5)
    XCTAssertEqual(p &+ .up, [1, 5])
    XCTAssertEqual(p &+ .down, [3, 5])
    XCTAssertEqual(p &+ .left, [2, 4])
    XCTAssertEqual(p &+ .right, [2, 6])
  }

  func testMoved() {
    let p = GridPosition(row: 2, column: 5)
    XCTAssertEqual(p.moved(.upLeft), [1, 4])
    XCTAssertEqual(p.moved(.upRight), [1, 6])
    XCTAssertEqual(p.moved(.downLeft), [3, 4])
    XCTAssertEqual(p.moved(.downRight), p.moved(.down).moved(.right))
    XCTAssertEqual(p.moved([2, -3]), [4, 2])
    XCTAssertEqual(GridPosition<Double>.up.moved(.downRight), .right)
  }

  func testDistances() {
    let p = GridPosition(row: -1, column: 3)
    let q = GridPosition(row: 2, column: -1)
    XCTAssertEqual(p.manhattanDistance(to: q), 7)
    XCTAssertEqual(p.chebyshevDistance(to: q), 4)
    XCTAssertEqual(p.squaredDistance(to: q), 25)
    XCTAssertEqual(p.distance(to: q), 5)
    XCTAssertEqual(p.distance(to: p), 0)
    XCTAssertEqual(GridPosition<Int>(row: .max, column: 0).distance(to: [.max - 1, 0]), 1)
    XCTAssertEqual(GridPosition<Int8>.up.distance(to: [127, 0]), 128)
    XCTAssertEqual(GridPosition<Double>.left.distance(to: [0.5, -1]), 0.5)
    XCTAssertEqual(GridPosition<Double>().distance(to: [3e200, 4e200]), 5e200, accuracy: 1e186)
  }
}
