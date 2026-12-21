@testable import AtCoderAdditionals
import XCTest

final class TriePathsTests: XCTestCase {
  private func makePaths(_ words: [String]) -> TriePaths<Character> {
    var trie = Trie<Character>()
    var ends: [Int: Int] = [:]
    for word in words {
      ends[trie._ensureNode(word), default: 0] += 1
    }
    return trie.sortedPaths(endings: ends)
  }

  func test_trieCountsTerminalsBeforeChildren() {
    let words = ["ab", "a", "", "ab", "apple", "b"]
    let sorted = makePaths(words)
    XCTAssertEqual(sorted.prefixRange("a"), 1..<5)
    XCTAssertEqual(sorted.prefixRange("ap"), 4..<5)
    XCTAssertEqual(sorted.prefixRange(""), 0..<6)
    let paths = sorted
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
    XCTAssertNil(paths.rank(AnyIterator { input.next() }))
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
    for key in ["", "0", "a", "aa", "ab", "abc", "abcd", "b", "c"] {
      let lo = paths.bisectLeft(key)
      let hi = paths.bisectRight(key)
      XCTAssertEqual(lo, words.filter { $0 < key }.count)
      XCTAssertEqual(hi, words.filter { $0 <= key }.count)
      XCTAssertEqual(paths.rank(key), lo == hi ? nil : lo..<hi)
      XCTAssertEqual(Array(words[paths.prefixRange(key)]), words.filter { $0.hasPrefix(key) })
    }
  }

  func testRankingsOmitInactiveBranchesWithoutChangingEitherTrie() {
    var trie = Trie<Int>()
    var binary = BinaryTrie()
    for word in [[0, 1], [1, 0], [1, 1]] {
      _ = trie._ensureNode(word)
      _ = binary._ensureNode(word)
    }
    let a = trie.sortedPaths(endings: [0: 1, trie.node([1, 1])!: 2])
    let b = binary.sortedPaths(endings: [0: 1, binary.node([1, 1])!: 2])
    for paths in [a, b] {
      XCTAssertEqual(paths.branches[0].map(\.key), [1])
      XCTAssertEqual(paths.prefixRange([0]), 1..<1)
      XCTAssertEqual(paths.prefixRange([1, 0]), 1..<1)
      XCTAssertEqual(paths.rank([1, 1]), 1..<3)
      XCTAssertEqual(paths.unrank(2), [1, 1])
    }
    XCTAssertNotNil(trie.node([0, 1]))
    XCTAssertNotNil(binary.node([0, 1]))
  }
}
