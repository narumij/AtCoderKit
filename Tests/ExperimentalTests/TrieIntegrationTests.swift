import Algorithms
@testable import AlgorithmsAdvance
import AlgorithmsExtra
import SwiftTrie
import XCTest

final class TrieIntegrationTests: XCTestCase {
  private enum Failure: Error, Equatable { case missing(Int) }

  func test_lexicographicOrderFromParentIndices() {
    let input = [(0, 2), (0, 1), (2, 3), (0, 1), (4, 2), (3, 1)]
    var trie = Trie<Int>()
    var node = [0]
    var ids: [Int: [Int]] = [:]
    for (parent, key) in input {
      let v = trie._advance(from: node[parent], by: key)
      ids[v, default: []].append(node.count)
      node.append(v)
    }
    let order = (0...).lazy.flatten(tree: 0) { v, _ in
      trie._children[v].sorted { $0.key < $1.key }.map(\.value)
    }
    XCTAssertEqual(order.flatMap { ids[$0] ?? [] }, [2, 4, 5, 3, 6, 1])
  }

  func testTriePathsAndPrefixes() {
    var trie = Trie<Int>()
    for keys in [[0, 1, 0], [1, 1], [1, 0, 1]] { _ = trie.insertPath(keys) }
    for n in 0...5 {
      for keys in [0, 1].repeatedPermutations(ofCount: n) {
        let path = keys.maybeReductions(0) { trie[$0, $1] }
        XCTAssertEqual(path, trie.path(keys))
        XCTAssertEqual(path?.last, keys.maybeReduce(0) { trie[$0, $1] })
        // 各ノードの子を 0 個か 1 個に限った DFS は、失敗する直前までの経路を返す。
        let prefix = Array(keys.lazy.flatten(tree: 0) { trie[$0, $1].map { [$0] } ?? [] })
        XCTAssertEqual(prefix, trie.path(keys.prefix(prefix.count - 1)))
        XCTAssertEqual(prefix.count == n + 1 ? prefix : nil, path)

        let checked = keys.enumerated().resultReductions(0) { node, pair -> Result<Int, Failure> in
          guard let next = trie[node, pair.element] else { return .failure(.missing(pair.offset)) }
          return .success(next)
        }
        XCTAssertEqual(checked, path.map { .success($0) } ?? .failure(.missing(prefix.count - 1)))
      }
    }
  }

  private func makePaths(_ words: [String]) -> SortedRankedPaths<Int, Character> {
    var trie = Trie<Character>()
    var ends: [Int: Int] = [:]
    for word in words {
      ends[trie._ensureNode(word), default: 0] += 1
    }
    let counts = trie.subtreeTotals(ends, identity: 0, combine: +)
    return SortedRankedPaths(root: 0, endings: { ends[$0] ?? 0 }) { v in
      trie._children[v].map { ($0.key, $0.value, counts[$0.value]) }.sorted { $0.0 < $1.0 }
    }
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
}
