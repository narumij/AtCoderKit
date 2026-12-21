import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class RankedEnumerationTests: XCTestCase {
  private func check<State, Rows: Sequence>(
    _ paths: RankedPaths<State, Int>, _ rows: Rows
  ) where Rows.Element == [Int] {
    var count = 0
    for row in rows {
      XCTAssertEqual(paths.rank(row), count..<(count + 1))
      XCTAssertEqual(paths.unrank(count), row)
      count += 1
    }
    XCTAssertNil(paths.unrank(count))
  }

  func test_fixedLengthPermutationsAndCombinations() throws {
    for n in 0...7 {
      for k in 0...n {
        let positions = 0..<n
        check(try XCTUnwrap(rankedPermutations(of: n, taking: k)), positions.permutations(ofCount: k))
        check(try XCTUnwrap(rankedCombinations(of: n, taking: k)), positions.combinations(ofCount: k))
      }
    }
  }

  func test_cartesianProducts() throws {
    for widths in [[], [0], [2, 0, 3], [2, 3, 4], [3, 1, 2, 2]] {
      check(try XCTUnwrap(rankedProduct(widths)), widths.map { 0..<$0 }.cartesianProduct())
    }
  }

  func testShortSelectionsFromLargeUniverses() throws {
    let empty = try XCTUnwrap(rankedPermutations(of: Int.max, taking: 0))
    XCTAssertEqual(empty.rank([]), 0..<1)
    XCTAssertEqual(empty.unrank(0), [])
    XCTAssertNil(empty.unrank(1))

    let pairs = try XCTUnwrap(rankedPermutations(of: 10_000, taking: 2))
    let last = 10_000 * 9_999 - 1
    XCTAssertEqual(pairs.unrank(last), [9_999, 9_998])
    XCTAssertEqual(pairs.rank([9_999, 9_998]), last..<(last + 1))
  }

  func testLargeCombinationBranchCounts() throws {
    let paths = try XCTUnwrap(rankedCombinations(of: 66, taking: 33))
    let last = 7_219_428_434_016_265_739
    for rank in [0, 1, last / 2, last - 1, last] {
      let row = try XCTUnwrap(paths.unrank(rank))
      XCTAssertEqual(rankCombination(of: 66, positions: row), rank)
      XCTAssertEqual(paths.rank(row), rank..<(rank + 1))
    }
    XCTAssertNil(paths.unrank(last + 1))
  }

  func test_invalidPathsAndSizes() throws {
    let permutations = try XCTUnwrap(rankedPermutations(of: 4, taking: 2))
    XCTAssertNil(permutations.rank([0]))
    XCTAssertNil(permutations.rank([0, 0]))
    XCTAssertNil(permutations.rank([0, 1, 2]))
    XCTAssertNil(rankedCombinations(of: 4, taking: 2)?.rank([2, 1]))
    XCTAssertNil(rankedProduct([2, 3])?.rank([0, 3]))
    XCTAssertNil(rankedPermutations(of: 21, taking: 21))
    XCTAssertNil(rankedCombinations(of: 67, taking: 33))
    XCTAssertNil(rankedProduct([Int.max, 2]))
  }

  // ABC468 C — 順列そのものは列挙せず、両端の順位から開区間の長さを求める。
  func test_betweenPermutations() throws {
    let paths = try XCTUnwrap(rankedPermutations(of: 20, taking: 20))
    let p = try XCTUnwrap(paths.rank(0..<20))
    let q = try XCTUnwrap(paths.rank((0..<20).reversed()))
    XCTAssertEqual(q.lowerBound - p.upperBound, 2_432_902_008_176_639_998)
    XCTAssertEqual(paths.unrank(q.lowerBound), Array((0..<20).reversed()))
  }

  // ABC202 D
  func test_lexicographicOrderOfTwoLetters() throws {
    func word(_ a: Int, _ b: Int, at k: Int) throws -> String {
      let paths = try XCTUnwrap(rankedCombinations(of: a + b, taking: a))
      let positions = Set(try XCTUnwrap(paths.unrank(k - 1)))
      return String((0..<(a + b)).map { positions.contains($0) ? Character("a") : "b" })
    }
    XCTAssertEqual(try word(2, 2, at: 4), "baab")
    XCTAssertEqual(
      try word(30, 30, at: 118_264_581_564_861_424),
      String(repeating: "b", count: 30) + String(repeating: "a", count: 30))
  }

  func testEmptyAxisPrecedesOverflow() throws {
    for widths in [[0, Int.max, 2], [Int.max, 2, 0]] {
      let paths = try XCTUnwrap(rankedProduct(widths))
      XCTAssertNil(paths.unrank(0))
    }
    XCTAssertNil(rankedProduct([0, -1]))
  }
}
