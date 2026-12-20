import AlgorithmsAdvance
import XCTest

final class ShortestPathScoreTests: XCTestCase {
  func testEveryIntervalAfterMerging() throws {
    let graph = [[1, 2, 1], [3], [3], [4, 5], [6], [6], []]
    let paths = try XCTUnwrap(ShortestPaths(from: 0, to: 6) { graph[$0] })
    let sums = try XCTUnwrap(paths.scoreSums { v, i, _ in
      if v == 0 { return [1, 5, 9][i] }
      return v == 3 ? [2, 3][i] : 0
    })
    let scores: [Int128] = [3, 4, 7, 8, 11, 12]
    for i in 0...scores.count {
      for j in i...scores.count {
        XCTAssertEqual(sums.rangeReduction(i..<j), scores[i..<j].reduce(0, +))
      }
    }
    XCTAssertEqual(sums.maxRight(from: 1) { $0 <= 11 }, 3)
    XCTAssertEqual(sums.minLeft(before: 5) { $0 <= 19 }, 3)
  }

  func testAllPrefixesDifferButSuffixesAreShared() throws {
    let paths = try XCTUnwrap(ShortestPaths(from: 0, to: 60) { [$0 + 1, $0 + 1] })
    var calls = 0
    let sums = try XCTUnwrap(paths.scoreSums { v, i, _ in
      calls += 1
      return i << (59 - v)
    })
    let n = 1 << 60
    XCTAssertEqual(sums.rangeReduction(0..<n), Int128(n) * Int128(n - 1) / 2)
    XCTAssertEqual(sums.rangeReduction((n - 3)..<n), 3 * Int128(n) - 6)
    XCTAssertEqual(calls, 120)
  }

  func testEmptyRouteAndOverflow() throws {
    let zero = try XCTUnwrap(ShortestPaths(from: 0, to: 0) { _ in [Int]() })
    XCTAssertEqual(zero.scoreSums { _, _, _ in 1 }?.prefixReduction(1), 0)
    let huge = try XCTUnwrap(ShortestPaths(from: 0, to: 100) { [$0 + 1, $0 + 1] })
    XCTAssertNil(huge.scoreSums { _, _, _ in 1 })
  }

  func testScoreEachParallelEdgeOnceAcrossQueries() throws {
    let paths = try XCTUnwrap(ShortestPaths(from: 0, to: 2) { [$0 + 1, $0 + 1] })
    var calls = 0
    let sums = try XCTUnwrap(paths.scoreSums { v, key, _ in
      calls += 1
      return (v == 0 ? 10 : 1) * key
    })
    XCTAssertEqual(sums.rangeReduction(0..<4), 22)
    XCTAssertEqual(sums.rangeReduction(2..<4), 21)
    XCTAssertEqual(sums.rangeReduction(1..<2), 1)
    XCTAssertEqual(calls, 4)
  }
}
