import AlgorithmsAdvance
import AtCoderLectures
import SwiftGrid
import XCTest

final class GridSearchTests: XCTestCase {
  private func grid(_ rows: String...) -> Grid {
    Grid(cells: rows.map { Array($0) })
  }

  func testDiagonalContact() {
    let black = grid("#.", ".#").masked("#")
    let cells = black.coordinates()
    XCTAssertEqual(components(cells, black.fourNeighbors).count, 2)
    XCTAssertEqual(components(cells, black.eightNeighbors).count, 1)
    let start = [GridPosition(row: 0, column: 0)]
    XCTAssertEqual(breadthFirst(from: start, neighbors: black.fourNeighbors).map(\.distance), [0])
    XCTAssertEqual(
      breadthFirst(from: start, neighbors: black.eightNeighbors).map(\.distance), [0, 1])
  }

  func testABC325C() {
    let sensors = grid(".##...", "...#..", "....##", "#.#...", "..#...").masked("#")
    let groups = components(sensors.coordinates(), sensors.eightNeighbors)
    XCTAssertEqual(groups.map(\.count).sorted(), [1, 2, 5])
  }

  func testABC383C() {
    let board = grid("H...", "#..H", ".#.#")
    let floor = board.masked("#").inverted()
    let humid = breadthFirst(
      from: board.masked("H").coordinates(), through: 1, neighbors: floor.fourNeighbors)
    XCTAssertEqual(humid.count(where: { _ in true }), 5)
  }

  func testABC472D() {
    let board = grid("#..", "...", "..#")
    let bombs = board.masked("#").coordinates()
    let rows = Set(bombs.map(\.row))
    let columns = Set(bombs.map(\.column))
    let floor = board.masked(".")
    let safe = floor.coordinates().filter { !rows.contains($0.row) && !columns.contains($0.column) }
    let reachable = breadthFirst(from: safe, through: 1, neighbors: floor.fourNeighbors)
    XCTAssertEqual(reachable.count(where: { _ in true }), 5)
  }

  func testABC405D() {
    let board = grid("...E", ".#..", "....")
    let exits = board.masked("E").coordinates()
    let floor = board.masked("#").inverted()
    let arrows: [GridPosition<Int>: Character] = [
      GridPosition(row: -1, column: 0): "^", GridPosition(row: 1, column: 0): "v", GridPosition(row: 0, column: -1): "<", GridPosition(row: 0, column: 1): ">",
    ]
    var result = board
    for visit in breadthFirst(from: exits, neighbors: floor.fourNeighbors) {
      if let parent = visit.parent {
        result[visit.vertex] = arrows[parent &- visit.vertex]!
      }
    }
    // 最短経路が複数あるので、どの矢印でも出口までの距離が1減ればよい。
    let distances = [[3, 2, 1, 0], [4, -1, 2, 1], [5, 4, 3, 2]]
    for p in floor.coordinates() where board[p] != "E" {
      guard let step = arrows.first(where: { $0.value == result[p] })?.key else {
        return XCTFail("矢印がないマス: \(p)")
      }
      let next = p &+ step
      XCTAssertEqual(distances[next.row][next.column], distances[p.row][p.column] - 1)
    }
    XCTAssertEqual(result[0, 3], "E")
    XCTAssertEqual(result[1, 1], "#")
  }
}

extension GridSearchTests {
  func testABC276E() {
    // S を除いても、異なる二つの出口がつながっていれば一周できる。
    func hasCycle(_ board: Grid) -> Bool {
      let start = board.masked("S").coordinates()[0]
      let road = board.masked(".")
      let exits = Set(road.fourNeighbors(of: start))
      return components(road.coordinates(), road.fourNeighbors).contains {
        exits.intersection($0).count >= 2
      }
    }
    XCTAssertTrue(hasCycle(grid("....", "#.#.", ".S..", ".##.")))
    XCTAssertFalse(hasCycle(grid("S.", ".#")))
  }

  func testABC351D() {
    // 磁石の隣は到達数に含めるが、そこから別の領域へは進めない。
    func freedom(_ board: Grid) -> Int {
      let magnets = board.masked("#")
      let floor = magnets.inverted()
      let safe = Set(floor.coordinates().filter { magnets.fourNeighbors(of: $0).isEmpty })
      let regions = components(safe) { floor.fourNeighbors(of: $0).filter(safe.contains) }
      return regions.map { region in
        Set(region).union(region.flatMap(floor.fourNeighbors)).count
      }.max() ?? (floor.isEmpty ? 0 : 1)
    }
    XCTAssertEqual(freedom(grid(".#...", ".....", ".#..#")), 9)
    XCTAssertEqual(freedom(grid("..#", "#..", "..#")), 1)
    // 中央下の停止マスは左右どちらからも到達できる。
    XCTAssertEqual(freedom(grid(".#.", "...")), 3)
  }
}
