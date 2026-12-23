import AlgorithmsExtra
import SwiftGrid
import XCTest

final class GridShapeTests: XCTestCase {
  private typealias Shape = Set<GridPosition<Int>>
  private func grid(_ rows: String...) -> Grid { Grid(cells: rows.map { Array($0) }) }

  func testABC218C() {
    func congruent(_ a: Grid, _ b: Grid) -> Bool {
      let target = b.trimmed().masked("#").coordinates()
      let shape = a.trimmed()
      return GridOrientation.directions.contains { shape.oriented($0).masked("#").coordinates() == target }
    }
    XCTAssertTrue(
      congruent(
        grid(".....", "..#..", ".###.", ".....", "....."),
        grid(".....", ".....", "....#", "...##", "....#")))
    XCTAssertFalse(
      congruent(
        grid("#####", "##..#", "#..##", "#####", "....."),
        grid("#####", "#..##", "##..#", "#####", ".....")))
  }

  func testABC404B() {
    let a = grid("###.", "..#.", "..#.", "..#.")
    let b = grid("...#", "...#", "###.", "....")
    let target = Shape(b.masked("#").coordinates())
    let costs = GridOrientation.directions.enumerated().map { steps, turn in
      steps + target.symmetricDifference(a.oriented(turn).masked("#").coordinates()).count
    }
    XCTAssertEqual(costs.min(), 2)
  }

  func testABC307C() {
    // 回転不可。黒同士は重なってもよい。
    func covers(_ a: Grid, _ b: Grid, _ target: Grid) -> Bool {
      let goal = Shape(target.masked("#").coordinates())
      let choices = [a, b].map { piece in
        piece.masked("#").placements(height: target.height, width: target.width)
          .filter { $0.isSubset(of: goal) }
      }
      return choices.reduceProduct(Shape()) { $0.union($1) }.contains(goal)
    }
    XCTAssertTrue(
      covers(
        grid("#.#..", ".....", ".#..."), grid("#.", ".#"), grid("...", "#.#", ".#.", ".#.", "...")))
    XCTAssertTrue(covers(grid("#"), grid("#"), grid("#")))
    XCTAssertFalse(covers(grid("#.", ".#"), grid("#.", ".#"), grid("##", "##")))
    XCTAssertFalse(covers(grid("#"), grid("##"), grid("#")))
  }

  func testABC322D() {
    // 回転可。重なる配置の先は探索しない。
    func tiles(_ pieces: [Grid]) -> Bool {
      guard pieces.map({ $0.masked("#").count }).reduce(0, +) == 16 else { return false }
      let choices = pieces.map { piece in
        GridOrientation.directions.flatMap { piece.oriented($0).masked("#").placements(height: 4, width: 4) }
      }
      let complete = choices.lazy.flatReduce(Shape()) { occupied, placements in
        placements.lazy.filter { occupied.isDisjoint(with: $0) }.map { occupied.union($0) }
      }
      return complete.contains { $0.count == 16 }
    }
    XCTAssertTrue(
      tiles([
        grid("....", "###.", ".#..", "...."), grid("....", ".###", ".##.", "...."),
        grid("..#.", ".##.", ".##.", ".##."),
      ]))
    XCTAssertFalse(
      tiles([
        grid("##..", "#..#", "####", "...."), grid("....", "##..", ".##.", "...."),
        grid(".#..", ".#..", ".#..", ".#.."),
      ]))
    // 面積は16だが、3×3と2×2は必ず重なる。
    XCTAssertFalse(
      tiles([
        grid("###.", "###.", "###.", "...."), grid("##..", "##..", "....", "...."),
        grid("###.", "....", "....", "...."),
      ]))
  }
}
