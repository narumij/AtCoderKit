import SwiftGrid
import XCTest

final class ABCGridTests: XCTestCase {
  private func grid(_ rows: String...) -> Grid {
    Grid(cells: rows.map { Array($0) })
  }

  func testABC075B() {
    let board = grid(".....", ".#.#.", ".....")
    let mines = board.masked("#")
    var result = board
    for p in mines.inverted().coordinates() {
      result[p] = Character(String(mines.eightNeighbors(of: p).count))
    }
    XCTAssertEqual((0..<3).map { String(result.row($0)) }, ["11211", "1#2#1", "11211"])
  }

  func testABC096CAnd422B() {
    let cross = grid(".#.", "###", ".#.").masked("#")
    let degrees = cross.coordinates().map { cross.fourNeighbors(of: $0).count }
    XCTAssertTrue(degrees.allSatisfy { $0 > 0 })
    XCTAssertFalse(degrees.allSatisfy { $0 == 2 || $0 == 4 })
  }

  func testABC305C() throws {
    let cake = grid("......", "..#.#.", "..###.", "..###.", "......").masked("#")
    let box = try XCTUnwrap(cake.boundingBox())
    let missing = cake.inverted().coordinates().filter {
      box.rows.contains($0.row) && box.columns.contains($0.column)
    }
    XCTAssertEqual(missing, [GridPosition(row: 1, column: 3)])
  }

  func testABC450C() {
    let white = grid(
      "##########..###", "#...#######.###", "####....###..##",
      "######.########", "########....###"
    ).masked(".")
    let holes = white.connectedComponents().filter { component in
      guard let box = component.boundingBox() else { return false }
      return box.rows.lowerBound > 0 && box.rows.upperBound < white.height
        && box.columns.lowerBound > 0 && box.columns.upperBound < white.width
    }
    XCTAssertEqual(holes.count, 2)
  }

  func testComponentBoundsAndComplement() throws {
    let gridMask = grid("#...", "##..", ".#..").masked("#")
    let component = try XCTUnwrap(gridMask.connectedComponents().first)
    XCTAssertEqual(component.boundingBox()?.rows, 0..<3)
    XCTAssertEqual(component.boundingBox()?.columns, 0..<2)
    XCTAssertEqual(component.inverted().boundingBox()?.columns, 0..<4)
  }

  func testABC464B() {
    let trimmed = grid(".....", "..#..", ".###.", ".....").trimmed()
    XCTAssertEqual((0..<trimmed.height).map { String(trimmed.row($0)) }, [".#.", "###"])
  }
}
