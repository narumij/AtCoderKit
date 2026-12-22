import CheatCoder
import SwiftGrid
import XCTest

final class GridTests: XCTestCase {
  @available(*, deprecated)
  func testGridTransforms() {
    let grid = Grid(cells: [Array("abc"), Array("def")])
    XCTAssertEqual(grid.転置().cells, grid.transposed().cells)
    XCTAssertEqual(grid.右90度回転().cells, grid.rotatedClockwise().cells)
    XCTAssertEqual(grid.左90度回転().cells, grid.rotatedCounterclockwise().cells)
    XCTAssertEqual(grid.上下反転().cells, grid.flippedVertically().cells)
    XCTAssertEqual(grid.左右反転().cells, grid.flippedHorizontally().cells)
    XCTAssertEqual(grid.右90度回転().cells, ["da", "eb", "fc"].map { Array($0) })
    XCTAssertEqual(grid.左90度回転().cells, ["cf", "be", "ad"].map { Array($0) })
    XCTAssertEqual(grid.右90度回転().左90度回転().cells, grid.cells)
    XCTAssertTrue(Grid(cells: []).右90度回転().cells.isEmpty)
    XCTAssertEqual(grid.cells, [Array("abc"), Array("def")])
  }

  @available(*, deprecated)
  func testPositionNeighborsPreserveOrderAndIncludeOutsidePositions() {
    let p: Grid.Position = [0, 0]
    XCTAssertEqual(p.四近傍, [[-1, 0], [0, -1], [0, 1], [1, 0]])
    XCTAssertEqual(Set(p.八近傍).count, 8)
    XCTAssertFalse(p.八近傍.contains(p))
    XCTAssertEqual(Set(p.四近傍 + p.斜め四近傍), Set(p.八近傍))
    XCTAssertEqual(p.八近傍, p.eightNeighbors)
    XCTAssertEqual(p.斜め四近傍, p.diagonalNeighbors)
  }

  @available(*, deprecated)
  func testMaskOperations() {
    let grid = Grid(cells: [Array("##."), Array("..#")])
    let mask = grid.masked("#")
    XCTAssertEqual(mask.座標列挙(), [[0, 0], [0, 1], [1, 2]])
    XCTAssertEqual(mask.外接矩形()?.rows, 0..<2)
    XCTAssertEqual(mask.外接矩形()?.columns, 0..<3)
    XCTAssertEqual(mask.配置列挙(height: 3, width: 4), mask.placements(height: 3, width: 4))
    XCTAssertEqual(mask.連結成分分解().map { $0.count }, [2, 1])
    XCTAssertEqual(mask.塗りつぶし(from: [0, 0]).座標列挙(), [[0, 0], [0, 1]])
    XCTAssertTrue(mask.塗りつぶし(from: [0, 2]).isEmpty)
    XCTAssertEqual(mask.inverted().座標列挙(), [[0, 2], [1, 0], [1, 1]])
    XCTAssertTrue(grid.masked("x").座標列挙().isEmpty)
    XCTAssertNil(grid.masked("x").外接矩形())
  }
}
