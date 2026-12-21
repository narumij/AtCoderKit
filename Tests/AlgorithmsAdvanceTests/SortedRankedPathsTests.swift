@testable import AlgorithmsAdvance
import XCTest

final class SortedRankedPathsTests: XCTestCase {
  private func makePaths(_ words: [String]) -> SortedRankedPaths<Int, Character> {
    var trie = Trie<Character>()
    var ends: [Int: Int] = [:]
    for word in words {
      ends[trie.ensureNode(word), default: 0] += 1
    }
    return trie.sortedPaths(endings: ends)
  }

  func test_trieCountsTerminalsBeforeChildren() {
    let words = ["ab", "a", "", "ab", "apple", "b"]
    let sorted = makePaths(words)
    XCTAssertEqual(sorted.prefixRange("a"), 1..<5)
    XCTAssertEqual(sorted.prefixRange("ap"), 4..<5)
    XCTAssertEqual(sorted.prefixRange(""), 0..<6)
    let paths = sorted.ranking
    for (i, word) in words.sorted().enumerated() {
      XCTAssertEqual(paths.unrank(i), Array(word))
      XCTAssertTrue(paths.rank(word)?.contains(i) == true)
    }
    XCTAssertNil(paths.unrank(-1))
    XCTAssertNil(paths.unrank(words.count))
    XCTAssertEqual(paths.rank("ab"), 2..<4)
    XCTAssertNil(paths.rank("ap"))
    XCTAssertNil(paths.rank("z"))
  }

  func testMissingEdgeStopsAtInsertionPoint() {
    let paths = makePaths(["a", "aa", "aa", "ac", "b"])
    var input = "abx".makeIterator()
    XCTAssertNil(paths.ranking.rank(AnyIterator { input.next() }))
    XCTAssertEqual(input.next(), "x")

    input = "abx".makeIterator()
    XCTAssertEqual(paths.prefixRange(AnyIterator { input.next() }), 3..<3)
    XCTAssertEqual(input.next(), "x")
  }

  func test_exactMatchAndPrefix() {
    let paths = makePaths(["a", "ab", "abc", "abd", "b"])
    XCTAssertEqual(paths.bisectLeft("ab"), 1)
    XCTAssertEqual(paths.bisectRight("ab"), 2)
    XCTAssertEqual(paths.prefixRange("ab"), 1..<4)
    XCTAssertEqual(paths.prefixRange("abb"), 2..<2)
    XCTAssertEqual(paths.prefixRange(""), 0..<5)
    XCTAssertEqual(makePaths([]).prefixRange(""), 0..<0)
  }

  func test_duplicatesAndInsertionPoints() {
    let words = ["", "", "a", "aa", "aa", "abc", "b"]
    let paths = makePaths(words)
    let ranked = paths.ranking
    for key in ["", "0", "a", "aa", "ab", "abc", "abcd", "b", "c"] {
      let lo = paths.bisectLeft(key)
      let hi = paths.bisectRight(key)
      XCTAssertEqual(lo, words.filter { $0 < key }.count)
      XCTAssertEqual(hi, words.filter { $0 <= key }.count)
      XCTAssertEqual(ranked.rank(key), lo == hi ? nil : lo..<hi)
      XCTAssertEqual(Array(words[paths.prefixRange(key)]), words.filter { $0.hasPrefix(key) })
    }
  }

  func testRankingsOmitInactiveBranchesWithoutChangingEitherTrie() {
    var trie = Trie<Int>()
    var binary = BinaryTrie()
    for word in [[0, 1], [1, 0], [1, 1]] {
      _ = trie.ensureNode(word)
      _ = binary.ensureNode(word)
    }
    let a = trie.sortedPaths(endings: [0: 1, trie.node([1, 1])!: 2])
    let b = binary.sortedPaths(endings: [0: 1, binary.node([1, 1])!: 2])
    for paths in [a, b] {
      XCTAssertEqual(paths.ranking.branches(0).map(\.key), [1])
      XCTAssertEqual(paths.prefixRange([0]), 1..<1)
      XCTAssertEqual(paths.prefixRange([1, 0]), 1..<1)
      XCTAssertEqual(paths.ranking.rank([1, 1]), 1..<3)
      XCTAssertEqual(paths.ranking.unrank(2), [1, 1])
    }
    XCTAssertNotNil(trie.node([0, 1]))
    XCTAssertNotNil(binary.node([0, 1]))
  }

  func test_skipPrunedBranchesAndStopAtMissingKey() {
    let paths = SortedRankedPaths<Int, Int>(root: 0, endings: { $0 == 0 ? 0 : 1 }) { v in
      XCTAssertEqual(v, 0)
      return [(0, 1, 1), (1, 2, 0), (2, 3, 1)]
    }
    var iterator = [1, 2].makeIterator()
    let stream = AnySequence { AnyIterator { iterator.next() } }
    XCTAssertEqual(paths.prefixRange(stream), 1..<1)
    XCTAssertEqual(iterator.next(), 2)
    XCTAssertEqual(paths.bisectRight([1]), 1)
    XCTAssertEqual(paths.prefixRange([2]), 1..<2)
  }

  // ABC362 G — 接尾辞のうち検索語で始まるものを、重なる出現も含めて数える。
  func test_suffixes() {
    for text in ["aaaa", "banana", "abracadabra"] {
      let suffixes = text.indices.map { String(text[$0...]) }.sorted()
      let paths = makePaths(suffixes)
      for pattern in ["a", "aa", "ana", "abra", "banana", "q"] {
        let range = paths.prefixRange(pattern)
        XCTAssertEqual(range.lowerBound, suffixes.filter { $0 < pattern }.count)
        XCTAssertEqual(range.count, suffixes.filter { $0.hasPrefix(pattern) }.count)
      }
    }
  }

  // ABC387 C — 桁数、先頭の数字、残りの数字の順に枝を選ぶ。
  func test_snakeNumbers() {
    typealias State = (left: Int, limit: Int)
    func power(_ base: Int, _ exponent: Int) -> Int {
      (0..<exponent).reduce(1) { value, _ in value * base }
    }
    let paths = SortedRankedPaths<State, Int>(root: (-1, 0), endings: { $0.left == 0 ? 1 : 0 }) { s in
      if s.left < 0 {
        return (2...19).map { length in
          let size = (1...9).reduce(0) { $0 + power($1, length - 1) }
          return (length, (length, 0), size)
        }
      }
      if s.left == 0 { return [] }
      if s.limit == 0 {
        return (1...9).map { d in (d, (s.left - 1, d), power(d, s.left - 1)) }
      }
      let size = power(s.limit, s.left - 1)
      return (0..<s.limit).map { d in (d, (s.left - 1, s.limit), size) }
    }

    func key(_ n: Int) -> [Int] {
      let digits = String(n).map { $0.wholeNumberValue! }
      return [digits.count] + digits
    }
    XCTAssertEqual(paths.bisectRight(key(202)) - paths.bisectLeft(key(35)), 42)
    var count = 0
    for n in 0...1_000 {
      let digits = key(n).dropFirst()
      XCTAssertEqual(paths.bisectLeft(key(n)), count)
      if n >= 10 && digits.dropFirst().allSatisfy({ $0 < digits.first! }) { count += 1 }
      XCTAssertEqual(paths.bisectRight(key(n)), count)
    }
    let upper = key(1_000_000_000_000_000_000)
    XCTAssertEqual(paths.bisectRight(upper) - paths.bisectLeft(upper), 1)
  }
}
