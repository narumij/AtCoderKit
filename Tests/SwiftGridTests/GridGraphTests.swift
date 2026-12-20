import AtCoderLectures
@testable import SwiftGrid
import TestingUtil
import XCTest

final class GridGraphTests: XCTestCase {
  func testConsecutiveGrids() throws {
    try SolverRunner {
      let grid = Grid.stdin(rows: 2, columns: 3)
      let graph = GridGraph(grid.layer("."))
      XCTAssertEqual(graph.distance(from: [0, 0], to: [1, 2]), 3)
      let second = Grid.stdin(rows: 2)
      XCTAssertEqual(GridGraph(second.layer("#")).connectedComponents().count, 2)
    }.inputOnly("..#\n#..\n#..\n..#")
  }

  func testSelectedCharacterDefinesPassability() {
    let cells = [Array("..S"), Array("#..")]
    var grid = Grid(cells: cells)
    let graph = GridGraph(grid.layer("."))
    XCTAssertEqual(graph.height, 2)
    XCTAssertEqual(graph.width, 3)
    XCTAssertEqual(graph.distance(from: [0, 0], to: [1, 2]), 3)
    XCTAssertNil(graph.distance(from: [0, 0], to: [0, 2]))
    XCTAssertEqual(graph.connectedComponents(), GridGraph(cells) { $0 == "." }.connectedComponents())
    XCTAssertEqual(GridGraph(grid.layer("S")).connectedComponents(), [[[0, 2]]])
    grid[0, 1] = "#"
    XCTAssertEqual(graph.distance(from: [0, 0], to: [1, 2]), 3)
    XCTAssertNil(GridGraph(grid.layer(".")).distance(from: [0, 0], to: [1, 2]))
  }

  func testInvertedWallLayer() {
    let cells = [Array("S#G"), Array("...")]
    let walls = Grid(cells: cells).layer("#")
    let graph = GridGraph(walls.inverted())
    XCTAssertEqual(graph.distance(from: [0, 0], to: [0, 2]), 4)
    XCTAssertEqual(graph.connectedComponents(), GridGraph(cells, wall: "#").connectedComponents())
    XCTAssertTrue(walls[0, 1])
    XCTAssertFalse(walls[0, 0])
    XCTAssertEqual(GridGraph(walls.inverted().inverted()).connectedComponents(), [[[0, 1]]])
    XCTAssertTrue(GridGraph(Grid(cells: []).layer("#").inverted()).connectedComponents().isEmpty)
  }

  func testEmptyLayer() {
    let graph = GridGraph(Grid(cells: []).layer("."))
    XCTAssertTrue(graph.connectedComponents().isEmpty)
    XCTAssertNil(graph.distance(from: [0, 0], to: [0, 0]))
  }

  func testGraphReadsOnlyInBoundsOnDemand() {
    final class Probe: GridRepresentation {
      let height = 2
      let width = 3
      var reads = 0
      subscript(_ row: Int, _ column: Int) -> Bool {
        XCTAssertTrue((0..<height).contains(row) && (0..<width).contains(column))
        reads += 1
        return true
      }
    }
    let grid = Probe()
    let graph = GridGraph(grid)
    XCTAssertEqual(grid.reads, 0)
    XCTAssertEqual(graph.fourNeighbors(of: [0, 0]).count, 2)
    XCTAssertEqual(grid.reads, 2)
  }
}
