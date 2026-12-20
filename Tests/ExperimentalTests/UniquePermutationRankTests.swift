import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

// 同じ値を区別せず、全要素を使い切る順列を値の辞書順に扱う。
private func permutationPaths<Key: Hashable & Comparable>(
  _ values: [Key]
) -> CappedPaths<[Int], Key> {
  let groups = values.grouped { $0 }
  let keys = groups.keys.sorted()
  let counts = keys.map { groups[$0]!.count }
  return CappedPaths(root: counts, endings: { $0.allSatisfy { $0 == 0 } ? 1 : 0 }) {
    remaining, limit in
    keys.indices.compactMap { i in
      guard remaining[i] > 0 else { return nil }
      var next = remaining
      next[i] -= 1
      return (keys[i], next, arrangements(next, upTo: limit))
    }
  }
}

// 同じ文字の j 個目を加える。挿入位置は全長通りだが、同じ結果を j 回ずつ数える。
// 件数は減らないので、上限に達した時点で残りの文字を調べなくてよい。
private func arrangements(_ counts: [Int], upTo limit: UInt) -> UInt {
  var length = 0
  var ways: UInt128 = 1
  for count in counts {
    for j in 0..<count {
      length += 1
      ways = ways * UInt128(length) / UInt128(j + 1)
      if ways >= UInt128(limit) { return limit }
    }
  }
  return UInt(ways)
}

final class UniquePermutationRankTests: XCTestCase {
  // ABC215 C
  func testDistinctWords() throws {
    let paths = permutationPaths(Array("baa"))
    XCTAssertEqual(String(try XCTUnwrap(paths.unrank(1))), "aba")
    XCTAssertEqual(paths.firstRank(of: "baa"), 2)
    XCTAssertNil(paths.firstRank(of: "aaa"))
    XCTAssertNil(paths.firstRank(of: "ab"))
    XCTAssertNil(paths.unrank(3))
  }

  func testAgainstSortedUniquePermutations() {
    for n in 0...7 {
      for input in [0, 1, 2].repeatedCombinations(ofCount: n) {
        let paths = permutationPaths(Array(input.reversed()))
        let rows = Set(input.permutations()).sorted { $0.lexicographicallyPrecedes($1) }
        for (rank, row) in rows.enumerated() {
          XCTAssertEqual(paths.firstRank(of: row), rank)
          XCTAssertEqual(paths.unrank(rank), row)
        }
        XCTAssertNil(paths.unrank(rows.count))
      }
    }
  }

  // ABC150 C のように全要素が異なる場合。
  func testAllDistinct() {
    let paths = permutationPaths(Array(0..<6))
    for p in (0..<6).permutations() {
      XCTAssertEqual(paths.firstRank(of: p), rankPermutation(of: 6, positions: p))
    }
  }

  // ABC202 D のように 2 種類なら、小さい文字を置く位置の組合せに一致する。
  func testTwoLettersBeyondInt() throws {
    let paths = permutationPaths(Array(String(repeating: "ba", count: 50)))
    for rank in [0, 1, 999, Int.max] {
      let row = try XCTUnwrap(paths.unrank(rank))
      let positions = row.indices.filter { row[$0] == "a" }
      XCTAssertEqual(positions, unrankCombination(of: 100, taking: 50, at: rank))
      XCTAssertEqual(paths.firstRank(of: row), rank)
    }
    XCTAssertNil(paths.firstRank(of: String(repeating: "b", count: 50) + String(repeating: "a", count: 50)))
  }
}
