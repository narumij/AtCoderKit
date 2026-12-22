import AlgorithmsAdvance
import AlgorithmsExtra
import SwiftGrid
import XCTest

final class GridStateTests: XCTestCase {
  private typealias Cell = GridPosition<Int>
  private func grid(_ rows: String...) -> Grid { Grid(cells: rows.map { Array($0) }) }

  func testABC308D() {
    // 同じ文字の次に来る文字は一意。何歩目かを覚える必要がない。
    func reachable(_ board: Grid) -> Bool {
      let next: [Character: Character] = ["s": "n", "n": "u", "u": "k", "k": "e", "e": "s"]
      guard board[0, 0] == "s" else { return false }
      let gridMasks = next.mapValues { board.masked($0) }
      let goal = Cell(row: board.height - 1, column: board.width - 1)
      return breadthFirst(from: [Cell.zero]) { p in
        gridMasks[board[p]]!.fourNeighbors(of: p)
      }.contains { $0.vertex == goal }
    }
    XCTAssertTrue(reachable(grid("sns", "euk")))
    XCTAssertFalse(reachable(grid("ab", "cd")))
    XCTAssertFalse(reachable(grid("sn", "ke")))
    XCTAssertTrue(reachable(grid("skunsek", "nukesnu", "ukeseku", "nsnnesn", "uekukku")))
  }

  func testABC387D() {
    struct State: Hashable {
      let cell: Cell
      let vertical: Bool
    }
    func distance(_ board: Grid) -> Int? {
      let start = board.masked("S").coordinates()[0]
      let floor = board.masked("#").inverted()
      let starts = [false, true].map { State(cell: start, vertical: $0) }
      let visits = breadthFirst(from: starts) { s in
        floor.fourNeighbors(of: s.cell).compactMap { p -> State? in
          guard (p.row != s.cell.row) == s.vertical else { return nil }
          return State(cell: p, vertical: !s.vertical)
        }
      }
      return visits.first { board[$0.vertex.cell] == "G" }?.distance
    }
    XCTAssertEqual(distance(grid(".S#.G", ".....", ".#...")), 7)
    XCTAssertNil(distance(grid("..#.G", ".....", "S#...")))
    XCTAssertEqual(distance(grid("SG")), 1)
    XCTAssertEqual(distance(grid("S", "G")), 1)
  }

  func testABC420D() {
    struct State: Hashable {
      let cell: Cell
      let toggled: Bool
    }
    func distance(_ board: Grid) -> Int? {
      let start = State(cell: board.masked("S").coordinates()[0], toggled: false)
      let floor = board.masked("#").inverted()
      let visits = breadthFirst(from: [start]) { s in
        floor.fourNeighbors(of: s.cell).compactMap { p -> State? in
          let tile = board[p]
          if tile == (s.toggled ? "o" : "x") { return nil }
          return State(cell: p, toggled: s.toggled != (tile == "?"))
        }
      }
      return visits.first { board[$0.vertex.cell] == "G" }?.distance
    }
    XCTAssertEqual(distance(grid("S.xG", "#?o.")), 5)
    XCTAssertNil(distance(grid("So?oG")))
    XCTAssertEqual(distance(grid("Sx?x?", "o#o#x", "?o?o?", "x#x#o", "?x?oG")), 10)
    // スイッチを踏んで同じ分岐点へ戻る。
    XCTAssertEqual(distance(grid("S.xG", "#?##")), 5)
  }

  private let moves: [Character: Cell] = [
    "U": Cell(row: -1, column: 0), "D": Cell(row: 1, column: 0), "L": Cell(row: 0, column: -1), "R": Cell(row: 0, column: 1),
  ]

  func testABC341C() {
    let board = grid("#######", "#...#.#", "##...##", "#.#...#", "#...#.#", "#######")
    let floor = board.masked(".")
    let steps = "LULDR".map { moves[$0]! }
    let starts = floor.coordinates().filter { start in
      steps.maybeReduce(start) { p, step in
        let q = p &+ step
        return floor[q] ? q : nil  // 外周はすべて壁
      } != nil
    }
    XCTAssertEqual(starts.count, 2)
  }

  func testABC339D() {
    struct Pair: Hashable {
      let a: Cell
      let b: Cell
    }
    func distance(_ board: Grid) -> Int? {
      let players = board.masked("P").coordinates()
      let start = Pair(a: players[0], b: players[1])
      let steps = Array(moves.values)
      func move(_ p: Cell, _ step: Cell) -> Cell {
        let q = p &+ step
        return board.contains(q) && board[q] != "#" ? q : p
      }
      let visits = breadthFirst(from: [start]) { pair in
        steps.map { step in Pair(a: move(pair.a, step), b: move(pair.b, step)) }
      }
      return visits.first { $0.vertex.a == $0.vertex.b }?.distance
    }
    XCTAssertEqual(distance(grid("....#", "#..#.", ".P...", "..P..", "....#")), 3)
    XCTAssertNil(distance(grid("P#", "#P")))
    XCTAssertEqual(distance(grid("PP", "..")), 1)
  }
}
