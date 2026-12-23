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

// 途中で打ち切るときは、残数の同じ接尾辞を共有する。
// 文字の並びは reduceUniquePermutations と同じ初出順。辞書順にする場合は事前に整列する。
private struct PartialWords {
  let alphabet: [Character]
  let indices: [Character: Int]
  let paths: CappedPaths<Int, Int>

  init?(_ input: String, taking k: Int) throws {
    guard k >= 0, k <= input.count else { return nil }
    let groups = input.grouped { $0 }
    let letters = Array(input.uniqued())
    alphabet = letters
    indices = letters.indices.keyed { letters[$0] }
    let counts = letters.map { groups[$0]!.count }
    // nil は使い切った文字を選んだ行き止まり。除外すると後続の枝番号がずれる。
    guard let table = try (0..<k).rankedChoices(Optional(counts), { state, _ -> [[Int]?] in
      guard let remaining = state else { return [] }
      return remaining.indices.map { i in
        guard remaining[i] > 0 else { return nil }
        var next = remaining
        next[i] -= 1
        return next
      }
    }, accepting: { $0 != nil }) else { return nil }
    paths = table
  }

  func word(at rank: Int) -> String? {
    paths.unrank(rank).map { row in String(row.map { alphabet[$0] }) }
  }

  func rank(of word: String) -> Int? {
    guard let keys = word.maybeCollect({ indices[$0] }) else { return nil }
    return paths.firstRank(of: keys)
  }
}

extension UniquePermutationRankTests {
  func testPartialWordsRespectFirstOccurrenceOrder() throws {
    for input in ["", "a", "aaa", "aab", "baa", "cbacba", "banana"] {
      for k in 0...input.count {
        let table = try XCTUnwrap(PartialWords(input, taking: k))
        let rows = input.reduceUniquePermutations(ofCount: k, "") { $0 + String($1) }
        var count = 0
        for row in rows {
          XCTAssertEqual(table.word(at: count), row)
          XCTAssertEqual(table.rank(of: row), count)
          count += 1
        }
        XCTAssertNil(table.word(at: count))
      }
    }
    let words = try XCTUnwrap(PartialWords("baa", taking: 2))
    XCTAssertEqual(words.word(at: 0), "ba")
    XCTAssertEqual(words.word(at: 1), "ab")
    XCTAssertEqual(words.word(at: 2), "aa")
    XCTAssertNil(words.rank(of: "bb"))
    XCTAssertNil(words.rank(of: "c"))
    XCTAssertNil(words.rank(of: "a"))
    XCTAssertNil(words.rank(of: "baa"))
    XCTAssertNil(try PartialWords("a", taking: 2))
  }

  func testPartialWordsWithEnoughCopiesForEveryChoice() throws {
    let table = try XCTUnwrap(PartialWords(String(repeating: "ab", count: 100), taking: 100))
    for rank in [0, 1, 100, Int.max] {
      let word = try XCTUnwrap(table.word(at: rank))
      let digits = word.map { $0 == "a" ? 0 : 1 }
      XCTAssertEqual(rankProduct(Array(repeating: 2, count: 100), positions: digits), rank)
      XCTAssertEqual(table.rank(of: word), rank)
    }
  }
}
