import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class DirectRankTests: XCTestCase {
  func testPermutationAfterIdentityPrefix() {
    let prefix = Array(0..<10000)
    XCTAssertEqual(rankPermutation(of: 10003, positions: prefix + [10002, 10000]), 4)
    XCTAssertNil(rankPermutation(of: 10003, positions: prefix + [10002, 9999]))
    XCTAssertNil(rankPermutation(of: 10003, positions: prefix + [10002, 10002]))
    XCTAssertNil(rankPermutation(of: 10022, positions: prefix + [10001, 10000] + Array(10002..<10022)))
  }

  func testProductOrder() {
    for count in 0...4 {
      for widths in (0...4).repeatedPermutations(ofCount: count) {
        let rows = widths.map { 0..<$0 }.cartesianProduct()
        for (rank, row) in rows.enumerated() {
          XCTAssertEqual(rankProduct(widths, positions: row), rank)
          XCTAssertEqual(unrankProduct(widths, at: rank), row)
        }
        XCTAssertNil(unrankProduct(widths, at: widths.reduce(1, *)))
      }
    }
  }

  func testEnumerationOrder() {
    for n in 0...7 {
      for k in 0...n {
        let values = Array(0..<n)
        for (i, row) in values.permutations(ofCount: k).enumerated() {
          XCTAssertEqual(rankPermutation(of: n, positions: row), i)
        }
        for (i, row) in values.combinations(ofCount: k).enumerated() {
          XCTAssertEqual(rankCombination(of: n, positions: row), i)
          XCTAssertEqual(unrankCombination(of: n, taking: k, at: i), row)
        }
      }
    }
  }

  func testInvalidAndEmpty() {
    XCTAssertEqual(rankProduct([], positions: []), 0)
    XCTAssertNil(rankProduct([1], positions: []))
    XCTAssertNil(rankProduct([0], positions: [0]))
    XCTAssertNil(rankProduct([3], positions: [-1]))
    XCTAssertNil(rankPermutation(of: -1, positions: []))
    XCTAssertNil(rankPermutation(of: 3, positions: [1, 1]))
    XCTAssertNil(rankPermutation(of: 3, positions: [3]))
    XCTAssertNil(rankCombination(of: 3, positions: [2, 1]))
    XCTAssertNil(rankCombination(of: 3, positions: [1, 1]))
    XCTAssertNil(rankCombination(of: 3, positions: [-1]))
    XCTAssertNil(rankCombination(of: 3, positions: [0, 3]))
  }

  func testSkippingOneBranchAtTheRankLimit() {
    let n = Int.max
    XCTAssertEqual(rankCombination(of: n, positions: [1, 2]), n - 1)
    XCTAssertEqual(rankCombination(of: n, positions: [1, 3]), n)
    XCTAssertNil(rankCombination(of: n, positions: [2, 3]))
  }

  func testLargeRanks() throws {
    let n = Int.max
    XCTAssertEqual(rankProduct([n, n], positions: [1, 0]), n)
    XCTAssertNil(rankProduct([n, n], positions: [1, 1]))
    XCTAssertNil(rankProduct([n, n], positions: [2, 0]))
    XCTAssertEqual(rankPermutation(of: n, positions: [1, 2]), n)
    XCTAssertNil(rankPermutation(of: n, positions: [1, 3]))
    XCTAssertNil(rankCombination(of: n, positions: [1, 4]))
    XCTAssertNil(rankCombination(of: n, positions: [1, 2, 3]))
    XCTAssertEqual(rankCombination(of: n, positions: [0, 1, 2]), 0)
    // 最後の組までに約 40 億個の先頭候補を飛ばす。
    let width = 4_000_000_000
    let last = width / 2 * (width - 1) - 1
    XCTAssertEqual(unrankCombination(of: width, taking: 2, at: last), [width - 2, width - 1])
    XCTAssertNil(unrankCombination(of: width, taking: 2, at: last + 1))
    for (width, k) in [(67, 33), (100, 50), (n, 3), (5_000_000_000, 2)] {
      let row = try XCTUnwrap(unrankCombination(of: width, taking: k, at: n))
      XCTAssertEqual(rankCombination(of: width, positions: row), n)
    }
  }

  // ABC150 C
  func testCountOrder() throws {
    func rank(_ p: [Int]) throws -> Int {
      try XCTUnwrap(rankPermutation(of: p.count, positions: p.map { $0 - 1 }))
    }
    XCTAssertEqual(try abs(rank([1, 3, 2]) - rank([3, 1, 2])), 3)
  }
}
