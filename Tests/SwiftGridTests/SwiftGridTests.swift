import AlgorithmsExtra
import SwiftGrid
import XCTest

final class SwiftGridTests: XCTestCase {
  private func grid(_ rows: String...) -> Grid {
    Grid(cells: rows.map { Array($0) })
  }

  func testGridPosition() {
    var p = GridPosition(row: 1, column: 2)
    XCTAssertEqual(p, [1, 2])
    p.row = 3
    p.column = 5
    XCTAssertEqual(p &+ [-1, 2], [2, 7])
    p[0] = 0
    p[1] = 1
    XCTAssertEqual(p.row, 0)
    XCTAssertEqual(p.column, 1)
  }

  func testRowMajorCoordinates() {
    var g = grid("abc", "def")
    XCTAssertEqual(g.coordinates(), [[0, 0], [0, 1], [0, 2], [1, 0], [1, 1], [1, 2]])
    XCTAssertFalse(g.contains([-1, 1]))
    XCTAssertFalse(g.contains([2, 0]))
    XCTAssertTrue(g.contains([1, 2]))
    g[[1, 1]] = "x"
    XCTAssertEqual(g.column(1), ["b", "x"])
    XCTAssertEqual(g.row(1), Array("dxf"))
  }

  func testSingleCellPlacementsInRowMajorOrder() {
    let point = grid("...", "..#").masked("#")
    let expected: [GridPosition<Int>] = [[0, 0], [0, 1], [0, 2], [1, 0], [1, 1], [1, 2]]
    XCTAssertEqual(point.placements(height: 2, width: 3), expected.map { Set([$0]) })
    XCTAssertTrue(grid("", "").coordinates().isEmpty)
    XCTAssertTrue(grid("", "").masked("#").inverted().isEmpty)
  }

  func testInvertedComponentCount() {
    let full = grid("###", "###").masked("#").floodFill(from: [0, 0])
    XCTAssertEqual(full.count, 6)
    XCTAssertFalse(full.isEmpty)
    let empty = full.inverted()
    XCTAssertEqual(empty.count, 0)
    XCTAssertTrue(empty.isEmpty)
    XCTAssertTrue(empty.coordinates().isEmpty)
  }

  func testRectangularOrientations() {
    let g = grid("abc", "def")
    let expected: [(GridOrientation, Grid)] = [
      (.up, g), (.down, grid("fed", "cba")),
      (.left, grid("cf", "be", "ad")), (.right, grid("da", "eb", "fc")),
      (.upMirrored, grid("cba", "fed")), (.downMirrored, grid("def", "abc")),
      (.leftMirrored, grid("ad", "be", "cf")), (.rightMirrored, grid("fc", "eb", "da")),
    ]
    XCTAssertEqual(Set(GridOrientation.allCases), Set(expected.map(\.0)))
    XCTAssertEqual(GridOrientation.directions, [.up, .right, .down, .left])
    for (orientation, result) in expected {
      let actual = g.oriented(orientation)
      XCTAssertEqual(actual.height, result.height)
      XCTAssertEqual(actual.width, result.width)
      for r in 0..<actual.height { XCTAssertEqual(actual.row(r), result.row(r)) }
    }
    XCTAssertEqual(g.rotatedClockwise().rotatedCounterclockwise().row(0), Array("abc"))
  }

  func testBoundsAndTranslation() {
    let g = grid("abc", "def")
    XCTAssertEqual(g.translated(by: [1, -1]).row(1), Array("bc."))
    XCTAssertEqual(g.transformed(by: [-1, 1]).row(0), Array(".de"))
    XCTAssertEqual(g.translated(by: [Int.min, 0]).masked(".").count, 6)
    XCTAssertEqual(g.cropped(rows: -1..<1, columns: 1..<9).row(0), Array("bc"))
    XCTAssertTrue(g.cropped(rows: 2..<5, columns: 0..<1).coordinates().isEmpty)
    let padded = g.padded(by: 2, with: ".")
    XCTAssertEqual(padded.height, 6)
    XCTAssertEqual(padded.width, 7)
    XCTAssertEqual(padded.trimmed().row(1), Array("def"))
    XCTAssertTrue(grid("...").trimmed().coordinates().isEmpty)
    XCTAssertTrue(grid().rotatedClockwise().coordinates().isEmpty)
  }

  func testGridFillCharacters() {
    let g = grid(".a")
    XCTAssertEqual(g.padded(by: 1).cells, grid("....", "..a.", "....").cells)
    XCTAssertEqual(g.padded(by: 1, with: "#").trimmed(of: "#").cells, g.cells)
    XCTAssertTrue(grid("##").trimmed(of: "#").cells.isEmpty)
    XCTAssertEqual(g.translated(by: .right, fillingWith: "#").cells, grid("#.").cells)
    XCTAssertEqual(g.transformed(by: .left, fillingWith: "#").cells, grid("a#").cells)
  }

  func testPlacementsIgnoreMarginsAndKeepOrientation() {
    let g = grid("....", ".##.", ".#..", "....")
    let shape = g.masked("#")
    XCTAssertEqual(shape.boundingBox()?.rows, 1..<3)
    XCTAssertEqual(shape.boundingBox()?.columns, 1..<3)
    let placements = shape.placements(height: 3, width: 4)
    XCTAssertEqual(placements.count, 6)
    XCTAssertEqual(placements.first, Set([[0, 0], [0, 1], [1, 0]]))
    XCTAssertEqual(placements.last, Set([[1, 2], [1, 3], [2, 2]]))
    XCTAssertTrue(shape.placements(height: 1, width: 4).isEmpty)
    XCTAssertTrue(g.masked("x").placements(height: 4, width: 4).isEmpty)
    XCTAssertNil(g.masked("x").boundingBox())
    XCTAssertEqual(
      g.rotatedClockwise().masked("#").placements(height: 2, width: 2),
      [Set([[0, 0], [0, 1], [1, 1]])])
  }

  func testFourNeighborRegions() {
    let gridMask = grid("S.#", "##.", "..G").masked("#").inverted()
    XCTAssertEqual(gridMask.coordinates(), [[0, 0], [0, 1], [1, 2], [2, 0], [2, 1], [2, 2]])
    XCTAssertEqual(gridMask.diagonalNeighbors(of: [0, 1]), [[1, 2]])
    XCTAssertEqual(gridMask.fourNeighbors(of: [0, 1]), [[0, 0]])
    XCTAssertEqual(gridMask.eightNeighbors(of: [0, 1]), [[0, 0], [1, 2]])
    let parts = gridMask.connectedComponents()
    XCTAssertEqual(parts.map(\.count), [2, 4])
    XCTAssertEqual(gridMask.floodFill(from: [2, 2]).coordinates(), parts.last?.coordinates())
    XCTAssertTrue(gridMask.floodFill(from: [-1, 0]).isEmpty)
    XCTAssertTrue(gridMask.floodFill(from: [1, 1]).isEmpty)
    XCTAssertEqual(gridMask.floodFill(from: [0, 0]).inverted().count, 7)
  }

  func testDilationAndErosion() {
    let point = grid("...", ".#.", "...").masked("#")
    let cross = point.dilated()
    XCTAssertEqual(cross.coordinates(), [[0, 1], [1, 0], [1, 1], [1, 2], [2, 1]])
    XCTAssertEqual(cross.eroded().coordinates(), [[1, 1]])
    XCTAssertTrue(point.eroded().isEmpty)
    XCTAssertEqual(grid("#.", "..").masked("#").dilated().count, 3)
    XCTAssertTrue(grid().masked(".").inverted().dilated().isEmpty)
  }
}

extension SwiftGridTests {
  func testAllThreeByThreeMasks() {
    typealias Cell = GridPosition<Int>
    let cells = grid("...", "...", "...").coordinates()
    func adjacent(_ p: Cell, _ q: Cell) -> Bool {
      abs(p.row - q.row) + abs(p.column - q.column) == 1
    }
    let selections = cells.reduceSubsets(Set<Cell>()) { $0.union([$1]) }
    for (mask, chosen) in selections.enumerated() {
      var g = grid("...", "...", "...")
      for p in chosen { g[p] = "#" }
      let gridMask = g.masked(".").inverted()
      let grown = cells.filter { p in chosen.contains(p) || chosen.contains { adjacent(p, $0) } }
      let shrunk = cells.filter { p in chosen.contains(p) && chosen.count { adjacent(p, $0) } == 4 }
      XCTAssertEqual(gridMask.dilated().coordinates(), grown, "mask=\(mask)")
      XCTAssertEqual(gridMask.eroded().coordinates(), shrunk, "mask=\(mask)")

      var remaining = chosen
      var expected = [Set<Cell>]()
      for start in cells where remaining.contains(start) {
        var group: Set<Cell> = [start]
        while let next = remaining.first(where: { p in
          !group.contains(p) && group.contains { adjacent(p, $0) }
        }) { group.insert(next) }
        remaining.subtract(group)
        expected.append(group)
        XCTAssertEqual(Set(gridMask.floodFill(from: start).coordinates()), group)
      }
      XCTAssertEqual(gridMask.connectedComponents().map { Set($0.coordinates()) }, expected)
    }
  }
}
