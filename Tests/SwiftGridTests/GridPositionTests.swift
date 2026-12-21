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
