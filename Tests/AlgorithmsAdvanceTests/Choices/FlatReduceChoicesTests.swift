@testable import AlgorithmsAdvance
import AlgorithmsExtra
import Algorithms
import XCTest

final class FlatReduceChoicesTests: XCTestCase {
  func testDifferentStatesShareOnlyIdenticalContinuations() throws {
    let paths = try XCTUnwrap([0, 1, 2].rankedChoices(0, { state, depth in
      switch depth {
      case 0: return [1, 2, 3]
      case 1: return [state]
      default: return state == 3 ? [0, state] : [state, 0]
      }
    }) { $0 != 0 })
    let children = paths.branches(paths.root, 3).map(\.child)
    XCTAssertEqual(children[0], children[1])
    XCTAssertNotEqual(children[0], children[2])
    for (rank, path) in [[0, 0, 0], [1, 0, 0], [2, 0, 1]].enumerated() {
      XCTAssertEqual(paths.unrank(rank), path)
      XCTAssertEqual(paths.firstRank(of: path), rank)
    }
  }

  func testBoundedTableKeepsJustEnoughBranches() throws {
    let layers = [0, 1]
    func step(_ value: Int, _ depth: Int) -> [Int] { [0, 1, 2, 3] }
    let full = try XCTUnwrap(layers.rankedChoices(0, step) { $0 != 0 })
    for rank in 0..<12 {
      let prefix = try XCTUnwrap(layers.rankedChoices(0, step, through: rank) { $0 != 0 })
      XCTAssertEqual(prefix.branches(prefix.root, 12).count, rank / 3 + 1)
      for i in 0...rank { XCTAssertEqual(prefix.unrank(i), full.unrank(i)) }
    }
  }

  func testSubsetSumWithDuplicateWeights() throws {
    let weights = [0, 2, 1, 2, 0, -1]
    func step(_ sum: Int, _ weight: Int) -> [Int] { [sum, sum + weight] }
    // DFS では最後の重みが最下位ビット。部分集合を独立に列挙して順位を照合する。
    let sums = weights.reversed().reduceSubsets(0, +)
    let masks = sums.indices.grouped { sums[$0] }
    for target in -2...6 {
      let matches = masks[target] ?? []
      let paths = try weights.rankedChoices(0, step) { $0 == target }
      XCTAssertEqual(paths == nil, matches.isEmpty)
      for rank in -1...matches.count {
        let path = try weights.flatReduceChoices(0, step, at: rank) { $0 == target }
        let expected = matches.indices.contains(rank) ? matches[rank] : nil
        XCTAssertEqual(path?.reduce(0) { 2 * $0 + $1 }, expected)
        XCTAssertEqual(paths?.unrank(rank), path)
        if let path {
          XCTAssertEqual(path.count, weights.count)
          XCTAssertEqual(paths?.firstRank(of: path), rank)
        }
      }
    }
  }

  func testDeadEndsAndEmptyInput() throws {
    func step(_ x: Int, _: Int) -> [Int] { x == 0 ? [1, 0, 0] : [] }
    XCTAssertEqual(try [Int]().flatReduceChoices(0, step, at: 0) { _ in true }, [])
    XCTAssertNil(try [Int]().flatReduceChoices(0, step, at: 0) { _ in false })
    XCTAssertEqual(try [1, 2].flatReduceChoices(0, step, at: 2) { $0 == 0 }, [2, 1])
  }

  func testRejectedChoicesLeaveGapsInOriginalIndices() throws {
    let paths = try XCTUnwrap([0].rankedChoices(0, { _, _ in [0, 1, 2, 3, 1] }) { $0 % 2 == 1 })
    for (rank, key) in [1, 3, 4].enumerated() {
      XCTAssertEqual(paths.unrank(rank), [key])
      XCTAssertEqual(paths.firstRank(of: [key]), rank)
    }
    XCTAssertNil(paths.firstRank(of: [2]))
    XCTAssertNil(paths.unrank(3))
  }

  func testMoreThanIntMaxAcceptedPaths() throws {
    let path = try (0..<100).flatReduceChoices(0, { s, _ in [s, s] }, at: Int.max) { _ in true }
    let ones = Int.bitWidth - 1
    XCTAssertEqual(path, Array(repeating: 0, count: 100 - ones) + Array(repeating: 1, count: ones))
  }

  func testReuseWithDeadEndsAndParallelEdges() throws {
    var visits = 0
    let paths = try XCTUnwrap([0, 1].rankedChoices(0, { state, _ in
      visits += 1
      return state == 0 ? [1, 0, 0] : []
    }) { $0 == 0 })
    XCTAssertEqual(visits, 3)
    XCTAssertNil(paths.firstRank(of: [0]))
    XCTAssertNil(paths.firstRank(of: [1, 0]))
    for (i, path) in [[1, 1], [1, 2], [2, 1], [2, 2]].enumerated() {
      XCTAssertEqual(paths.unrank(i), path)
      XCTAssertEqual(paths.firstRank(of: path), i)
    }
    XCTAssertNil(paths.unrank(4))
    XCTAssertEqual(visits, 3)
  }
}
