import Algorithms
import AlgorithmsAdvance
import XCTest

final class DirectUnrankTests: XCTestCase {
  func testLongForcedPrefix() throws {
    let n = 10000
    XCTAssertEqual(unrankPermutation(of: n, taking: n, at: 0), Array(0..<n))
    for k in [n - 5, n] {
      let row = try XCTUnwrap(unrankPermutation(of: n, taking: k, at: Int.max))
      XCTAssertEqual(Array(row.prefix(k - 21)), Array(0..<(k - 21)))
      XCTAssertEqual(rankPermutation(of: n, positions: row), Int.max)
    }
    XCTAssertEqual(unrankPermutation(of: Int.max, taking: 2, at: Int.max), [1, 2])
  }

  func testSmallProducts() throws {
    for widths in [[], [0], [1, 0, 2], [2, 1, 3], [3, 4, 5]] {
      let paths = try XCTUnwrap(rankedProduct(widths))
      for i in -1...widths.reduce(1, *) {
        XCTAssertEqual(unrankProduct(widths, at: i), paths.unrank(i))
      }
    }
    XCTAssertNil(unrankProduct([-1], at: 0))
  }

  func testPermutationWithoutMaterializingTheUniverse() throws {
    XCTAssertEqual(unrankPermutation(of: Int.max, taking: 0, at: 0), [])
    XCTAssertNil(unrankPermutation(of: Int.max, taking: 0, at: 1))
    let cases = [(0, [0, 1]), (1, [0, 2]), (Int.max - 2, [0, Int.max - 1]),
                 (Int.max - 1, [1, 0]), (Int.max, [1, 2])]
    for (rank, expected) in cases {
      let row = try XCTUnwrap(unrankPermutation(of: Int.max, taking: 2, at: rank))
      XCTAssertEqual(row, expected)
      XCTAssertEqual(rankPermutation(of: Int.max, positions: row), rank)
    }
  }

  func testSmallSelections() throws {
    for n in 0...6 {
      for k in 0...n {
        let p = try XCTUnwrap(rankedPermutations(of: n, taking: k))
        let c = try XCTUnwrap(rankedCombinations(of: n, taking: k))
        let total = (0..<k).reduce(1) { $0 * (n - $1) }
        for i in -1...total {
          XCTAssertEqual(unrankPermutation(of: n, taking: k, at: i), p.unrank(i))
          XCTAssertEqual(unrankCombination(of: n, taking: k, at: i), c.unrank(i))
        }
      }
    }
  }

  func testOrderAgainstExplicitEnumeration() {
    let values = Array(0..<5)
    for k in 0...values.count {
      for (i, expected) in values.permutations(ofCount: k).enumerated() {
        XCTAssertEqual(unrankPermutation(of: values.count, taking: k, at: i), expected)
      }
      for (i, expected) in values.combinations(ofCount: k).enumerated() {
        XCTAssertEqual(unrankCombination(of: values.count, taking: k, at: i), expected)
      }
    }
    XCTAssertEqual(unrankCombination(of: Int.max, taking: 1, at: Int.max - 1), [Int.max - 1])
    XCTAssertNil(unrankCombination(of: Int.max, taking: 1, at: Int.max))
  }

  func testLargeRanks() throws {
    XCTAssertEqual(unrankPermutation(of: Int.max, taking: 2, at: Int.max), [1, 2])
    XCTAssertEqual(unrankProduct([Int.max, Int.max], at: Int.max), [1, 0])
    XCTAssertEqual(unrankPermutation(of: 100, taking: 100, at: Int.max),
                   cappedPermutations(of: 100, taking: 100)?.unrank(Int.max))
    let choice = try XCTUnwrap(unrankCombination(of: 67, taking: 33, at: Int.max))
    XCTAssertEqual(choice.count, 33)
    // 辞書順で後ろにある組合せを、最初に異なる位置ごとに数える。
    func choose(_ n: Int, _ k: Int) -> UInt128 {
      guard k <= n else { return 0 }
      return (0..<k).reduce(UInt128(1)) { $0 * UInt128(n - $1) / UInt128($1 + 1) }
    }
    var after: UInt128 = 0
    for (i, x) in choice.enumerated() {
      after += choose(66 - x, 33 - i)
    }
    XCTAssertEqual(choose(67, 33) - after - 1, UInt128(Int.max))
  }

  func testCombinationSearchBound() {
    // 先頭の枝が 5 通り。順位 5 では探索上限と答えがともに 1。
    XCTAssertEqual(unrankCombination(of: 6, taking: 2, at: 4), [0, 5])
    XCTAssertEqual(unrankCombination(of: 6, taking: 2, at: 5), [1, 2])
    // 先頭を除くと上限は 3 から 2 に下がる。
    XCTAssertEqual(unrankCombination(of: 6, taking: 2, at: 8), [1, 5])
    XCTAssertEqual(unrankCombination(of: 6, taking: 2, at: 9), [2, 3])
    // 2 本以上飛ばせることが下限だけで分かり、上限も 2。
    XCTAssertEqual(unrankCombination(of: 6, taking: 2, at: 10), [2, 4])
    XCTAssertEqual(unrankCombination(of: 10000, taking: 9999, at: 1),
                   Array(0..<9998) + [9999])
  }

  func testCombinationBranchBoundary() {
    // 先頭が 0 の枝には C(4, 2) = 6 通りある。
    XCTAssertEqual(unrankCombination(of: 5, taking: 3, at: 5), [0, 3, 4])
    XCTAssertEqual(unrankCombination(of: 5, taking: 3, at: 6), [1, 2, 3])
    // 残り順位が 0 で、枝の件数が積を計算せずに 1 と決まる場合。
    XCTAssertEqual(unrankCombination(of: 3, taking: 3, at: 0), [0, 1, 2])
    XCTAssertNil(unrankCombination(of: 3, taking: 3, at: 1))
    XCTAssertEqual(unrankCombination(of: Int.max, taking: 2, at: Int.max), [1, 3])
  }
}
