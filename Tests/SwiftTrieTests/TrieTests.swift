import AtCoderAdditionals
import SwiftTrie
import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class TrieTests: XCTestCase {
  #if !FLATTEN_TREE_COMPOSITION
  func testMatchesDeepBranchAndSibling() {
    var trie = Trie<Int>()
    let deep = Array(repeating: 0, count: 100_000)
    trie.insert(deep)
    trie.insert([0, 1])
    let matches = trie.matches(withPrefix: [0])
    XCTAssertEqual(Set(matches), Set([deep, [0, 1]]))
  }
  #endif

  func testMatchesStopsAtMissingEdge() {
    var trie = Trie<Int>()
    trie.insert([0, 1])
    var prefix = [0, 0, 1].makeIterator()
    let matches = trie.matches(withPrefix: AnyIterator { prefix.next() })
    XCTAssertEqual(prefix.next(), 1)
    XCTAssertTrue(Array(matches).isEmpty)
  }

  func testMatchesResumeAndRestartFromSinglePassPrefix() {
    var trie = Trie<Int>()
    trie.insert([0])
    trie.insert([0, 1, 0])
    var prefix = [0].makeIterator()
    let matches = trie.matches(withPrefix: AnyIterator { prefix.next() })
    var it = matches.makeIterator()
    XCTAssertEqual(it.next(), [0])
    trie.removeAll()
    XCTAssertEqual(Array(matches), [[0], [0, 1, 0]])
    XCTAssertEqual(it.next(), [0, 1, 0])
    XCTAssertNil(it.next())
  }

  func testRegisteredPrefixSearches() {
    var trie = Trie<Int>()
    trie.insert([0])
    trie.insert([0, 1, 0])
    trie.insert([0, 1, 1])
    trie.insert([1])
    _ = trie.insertPath([0, 0])
    XCTAssertNil(trie.longestPrefix(of: []))
    XCTAssertEqual(trie.longestPrefix(of: [0, 0]), [0])
    XCTAssertEqual(trie.longestPrefix(of: [0, 1, 0]), [0, 1, 0])
    var query = [0, 1, 1, 0, 1].makeIterator()
    XCTAssertEqual(trie.longestPrefix(of: AnyIterator { query.next() }), [0, 1, 1])
    XCTAssertEqual(query.next(), 1)
    var prefix = [0].makeIterator()
    let matches = trie.matches(withPrefix: AnyIterator { prefix.next() })
    XCTAssertEqual(matches.sorted { $0.lexicographicallyPrecedes($1) }, [[0], [0, 1, 0], [0, 1, 1]])
    XCTAssertTrue(Array(trie.matches(withPrefix: [1, 1])).isEmpty)
    trie.remove([0, 1, 0])
    XCTAssertEqual(trie.longestPrefix(of: [0, 1, 0]), [0])
    XCTAssertEqual(Array(trie.matches(withPrefix: [0, 1])), [[0, 1, 1]])
    trie.remove([0])
    XCTAssertNil(trie.longestPrefix(of: [0, 0]))
    trie.insert([])
    XCTAssertEqual(trie.longestPrefix(of: [0, 0]), [])
    XCTAssertEqual(Set(trie.matches(withPrefix: [])), Set([[], [0, 1, 1], [1]]))
  }

  func testRemoveAllResetsWordsAndPaths() {
    var trie = Trie<Int>()
    trie.insert([])
    trie.insert([0])
    _ = trie.insertPath([1, 0])
    trie.removeAll()
    XCTAssertTrue(trie.isEmpty)
    XCTAssertFalse(trie.contains([]))
    XCTAssertEqual(trie._children.count, 1)
    XCTAssertNil(trie.node([0]))
    XCTAssertNil(trie.node([1, 0]))
    XCTAssertEqual(trie.insert([1]), 1)
    XCTAssertTrue(trie.contains([1]))
  }

  func testRemoveKeepsPathsAndLongerWords() {
    var trie = Trie<Int>()
    let end = trie.insert([0, 1])
    XCTAssertFalse(trie.isEmpty)
    XCTAssertFalse(trie.remove([0]))
    XCTAssertFalse(trie.remove([1]))
    trie.insert([0])
    trie.insert([0])
    XCTAssertEqual(trie.count, 2)
    XCTAssertTrue(trie.remove([0]))
    XCTAssertFalse(trie.remove([0]))
    XCTAssertFalse(trie.contains([0]))
    XCTAssertTrue(trie.contains([0, 1]))
    XCTAssertEqual(trie.count, 1)
    XCTAssertTrue(trie.remove([0, 1]))
    XCTAssertTrue(trie.isEmpty)
    XCTAssertEqual(trie.node([0, 1]), end)
    trie.insert([])
    XCTAssertTrue(trie.remove([]))
    XCTAssertEqual(trie.count, 0)
  }

  func testContainsRequiresRegisteredEndpoint() {
    var trie = Trie<Int>()
    _ = trie.insertPath([0, 1])
    XCTAssertFalse(trie.contains([0, 1]))
    trie.insert([0, 1])
    XCTAssertTrue(trie.contains([0, 1]))
    XCTAssertFalse(trie.contains([0]))
    XCTAssertFalse(trie.contains([0, 1, 0]))
    XCTAssertFalse(trie.contains([]))
    trie.insert([])
    XCTAssertTrue(trie.contains([]))
  }

  func testInsertRegistersOnlyTheEndpoint() {
    var trie = Trie<Int>()
    let path = trie.insertPath([0, 1])
    XCTAssertTrue(trie._terminals.isEmpty)
    XCTAssertEqual(trie.insert([0, 1]), path[2])
    trie.insert([0, 1])
    XCTAssertEqual(trie._terminals, [path[2]])
    XCTAssertEqual(trie.insert([0]), path[1])
    XCTAssertEqual(trie.insert([]), 0)
    XCTAssertEqual(trie._terminals, Set(path))
  }

  func testTerminalsAreIndependentOfPaths() {
    var trie = Trie<Int>()
    let path = trie.insertPath([0, 1])
    XCTAssertTrue(trie._terminals.isEmpty)
    trie._terminals.insert(path[2])
    XCTAssertFalse(trie._terminals.contains(path[1]))
    trie._terminals.insert(path[1])
    trie._terminals.insert(0)
    trie._terminals.remove(path[1])
    XCTAssertEqual(trie._terminals, [0, path[2]])
    XCTAssertEqual(trie.path([0, 1]), path)
  }

  func test_sharedPrefixesAndMissingEdge() {
    var trie = Trie<UInt8>()
    let abc = "abc".utf8.reductions(0) { trie._advance(from: $0, by: $1) }
    let abd = "abd".utf8.reductions(0) { trie._advance(from: $0, by: $1) }
    XCTAssertEqual(abc, [0, 1, 2, 3])
    XCTAssertEqual(abd, [0, 1, 2, 4])
    XCTAssertEqual("abc".utf8.reduce(0) { trie._advance(from: $0, by: $1) }, abc.last)
    XCTAssertNil(trie._children[0][UInt8(ascii: "x")])
    XCTAssertEqual(trie._children.count, 5)
  }

  // ABC353 E — 根を除き、同じ接頭辞を通った既出語の数を足す。
  func test_pairwisePrefixLengths() {
    let words = ["abc", "abd", "ab", "abc", "", "x"]
    var trie = Trie<Character>()
    var count: [Int: Int] = [:]
    var sum = 0
    var expected = 0
    for (i, word) in words.enumerated() {
      let path = trie.insertPath(word)
      for v in path.dropFirst() {
        sum += count[v, default: 0]
        count[v, default: 0] += 1
      }
      for previous in words.prefix(i) {
        expected += zip(previous, word).prefix { $0 == $1 }.count
      }
      XCTAssertEqual(sum, expected)
    }
  }

  // ABC437 E — 親の終点から一歩進め、同じ列の番号は入力順に残す。
  // ABC377 G — 深さ d の接頭辞を残し、末尾だけを削除・追加する。
  func test_editToMatch() {
    let words = ["abc", "ab", "abd", "x", "abc", "abcd", "ab"]
    var trie = Trie<Character>()
    var shortest = [0: 0]
    for (i, word) in words.enumerated() {
      let n = word.count
      var best = n
      for (depth, v) in trie.insertPath(word).enumerated() {
        if let m = shortest[v] {
          best = min(best, n + m - 2 * depth)
        }
        shortest[v] = min(shortest[v] ?? n, n)
      }

      let expected = words.prefix(i).reduce(n) { cost, previous in
        let common = zip(previous, word).prefix { $0 == $1 }.count
        return min(cost, n + previous.count - 2 * common)
      }
      XCTAssertEqual(best, expected)
    }
    XCTAssertEqual(trie.path("abc"), trie.path("abcd").map { Array($0.dropLast()) })
    let size = trie._children.count
    XCTAssertNil(trie.path("abz"))
    XCTAssertEqual(trie._children.count, size)
    XCTAssertEqual(trie.path(""), [0])
  }

  // ABC403 E — 有効な語の通過数を持ち、禁止した部分木の件数だけ祖先から引く。
  func test_forbiddenPrefixes() {
    enum Query {
      case forbid(String)
      case add(String)
    }
    let queries: [Query] = [
      .add("abc"), .add("abc"), .add("ab"), .add("a"), .forbid("abc"),
      .forbid("abc"), .forbid("ab"), .add("abd"), .add("ac"), .forbid("a"),
      .forbid("ac"), .add("a"), .forbid("x"), .add("xy"), .add("y"),
    ]
    var trie = Trie<Character>()
    var blocked = Set<Int>()
    var counts: [Int: Int] = [:]
    var forbidden: [String] = []
    var words: [String] = []
    for query in queries {
      switch query {
      case .add(let word):
        words.append(word)
        let path = trie.insertPath(word)
        if !path.contains(where: blocked.contains) {
          for v in path { counts[v, default: 0] += 1 }
        }
      case .forbid(let prefix):
        forbidden.append(prefix)
        let path = trie.insertPath(prefix)
        if !path.contains(where: blocked.contains) {
          let v = path.last!
          blocked.insert(v)
          let removed = counts[v, default: 0]
          for u in path { counts[u, default: 0] -= removed }
        }
      }
      let expected = words.filter { word in
        !forbidden.contains(where: word.hasPrefix)
      }.count
      XCTAssertEqual(counts[0, default: 0], expected)
    }
  }

  // ABC353 E。子を先に集計できるのは、現在の Trie が親より後に子を作るため。
  func testPrefixCountsInReverseCreationOrder() {
    let vocabulary = ["", "a", "ab", "b", "ac"]
    for length in 0...4 {
      for words in vocabulary.repeatedPermutations(ofCount: length) {
        var trie = Trie<Character>()
        var endings: [Int: Int] = [:]
        for word in words {
          endings[trie._ensureNode(word), default: 0] += 1
        }
        let counts = trie.subtreeTotals(endings, identity: 0, combine: +)
        for prefix in vocabulary {
          let actual = trie.node(prefix).map { counts[$0] } ?? 0
          XCTAssertEqual(actual, words.filter { $0.hasPrefix(prefix) }.count)
        }
        let sorted = trie.sortedPaths(endings: endings)
        let reference = words.sorted()
        for prefix in vocabulary {
          let left = reference.prefix { $0 < prefix }.count
          let right = left + reference.filter { $0.hasPrefix(prefix) }.count
          XCTAssertEqual(sorted.prefixRange(prefix), left..<right)
          XCTAssertEqual(sorted.bisectLeft(prefix), left)
          XCTAssertEqual(sorted.bisectRight(prefix), reference.prefix { $0 <= prefix }.count)
        }
        for (i, word) in reference.enumerated() {
          XCTAssertEqual(sorted.unrank(i), Array(word))
        }
        let answer = counts.dropFirst().reduce(0) { $0 + $1 * ($1 - 1) / 2 }
        var expected = 0
        for i in words.indices {
          for j in 0..<i {
            expected += zip(words[i], words[j]).prefix { $0 == $1 }.count
          }
        }
        XCTAssertEqual(answer, expected)
      }
    }
  }

  // ABC377 G の既出語の最短長を、登録のたびに終点から再集計した結果と照合する。
  func testShortestLengthsAfterEachInsertion() {
    var trie = Trie<Character>()
    var online: [Int: Int] = [:]
    var endings: [Int: Int] = [:]
    for word in ["abcd", "b", "ab", "ace", "ab", "", "ba"] {
      let path = trie.insertPath(word)
      for v in path {
        online[v] = min(online[v] ?? Int.max, word.count)
      }
      endings[path.last!] = word.count
      let shortest = trie.subtreeTotals(endings, identity: Int.max, combine: min)
      XCTAssertEqual(shortest, trie._children.indices.map { online[$0]! })
    }
  }

  func testSnapshotWithUnusedBranches() {
    var trie = Trie<Character>()
    _ = trie._ensureNode("ab")
    var ends = [trie._ensureNode("b"): 2]
    let saved = trie.sortedPaths(endings: ends)
    ends[trie._ensureNode("a")] = 1
    ends[trie._ensureNode("c")] = 1
    XCTAssertEqual(saved.prefixRange("a"), 0..<0)
    XCTAssertEqual(saved.prefixRange(""), 0..<2)
    XCTAssertEqual(saved.rank("b"), 0..<2)
    XCTAssertEqual(trie.sortedPaths(endings: ends).rank("b"), 1..<3)
  }

  func testPaths() {
    var trie = Trie<Int>()
    XCTAssertEqual(trie.path([]), [0])
    XCTAssertEqual(trie.insertPath([]), [0])
    XCTAssertNil(trie.path([1]))
    XCTAssertNil(trie[0, 1])

    let first = trie.insertPath([1, 0, 1])
    XCTAssertEqual(first.count, 4)
    XCTAssertEqual(first.first, 0)
    XCTAssertEqual(trie.path([1, 0]), Array(first.prefix(3)))
    XCTAssertEqual(trie.insertPath([1, 0, 1]), first)

    var keys = [1, 1, 0].makeIterator()
    let stream = AnySequence { AnyIterator { keys.next() } }
    XCTAssertNil(trie.path(stream))
    XCTAssertEqual(keys.next(), 0)
    XCTAssertNil(trie[first[1], 1])

    let second = trie.insertPath([1, 1])
    XCTAssertEqual(second.prefix(2), first.prefix(2))
    XCTAssertNotEqual(second.last, first[2])
    XCTAssertEqual(trie.path([1, 0, 1]), first)
    XCTAssertEqual(trie.path([1, 1]), second)
  }

  func testEndpoints() {
    var trie = Trie<Int>()
    XCTAssertEqual(trie._ensureNode([]), 0)
    XCTAssertEqual(trie.node([]), 0)
    let end = trie._ensureNode([0, 1])
    XCTAssertEqual(trie.node([0]), trie.path([0, 1])?[1])
    XCTAssertEqual(trie.node([0, 1]), end)
    XCTAssertEqual(trie.insertPath([0, 1]).last, end)

    var input = [0, 0, 1].makeIterator()
    XCTAssertNil(trie.node(AnyIterator { input.next() }))
    XCTAssertEqual(input.next(), 1)
    XCTAssertNil(trie.path([0, 0]))
  }
}
