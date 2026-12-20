import AlgorithmsAdvance
import Algorithms
import AlgorithmsExtra
import XCTest

final class TrieTests: XCTestCase {
  func test_sharedPrefixesAndMissingEdge() {
    var trie = Trie<UInt8>()
    let abc = "abc".utf8.reductions(0) { trie.advance(from: $0, by: $1) }
    let abd = "abd".utf8.reductions(0) { trie.advance(from: $0, by: $1) }
    XCTAssertEqual(abc, [0, 1, 2, 3])
    XCTAssertEqual(abd, [0, 1, 2, 4])
    XCTAssertEqual("abc".utf8.reduce(0) { trie.advance(from: $0, by: $1) }, abc.last)
    XCTAssertNil(trie.children[0][UInt8(ascii: "x")])
    XCTAssertEqual(trie.children.count, 5)
  }

  // ABC353 E — 根を除き、同じ接頭辞を通った既出語の数を足す。
  func test_pairwisePrefixLengths() {
    let words = ["abc", "abd", "ab", "abc", "", "x"]
    var trie = Trie<Character>()
    var count: [Int: Int] = [:]
    var sum = 0
    var expected = 0
    for (i, word) in words.enumerated() {
      let path = word.reductions(0) { trie.advance(from: $0, by: $1) }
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
  func test_lexicographicOrderFromParentIndices() {
    let input = [(0, 2), (0, 1), (2, 3), (0, 1), (4, 2), (3, 1)]
    var trie = Trie<Int>()
    var node = [0]
    var ids: [Int: [Int]] = [:]
    for (parent, key) in input {
      let v = trie.advance(from: node[parent], by: key)
      ids[v, default: []].append(node.count)
      node.append(v)
    }
    let order = (0...).flatReductions(0) { v, _ in
      trie.children[v].sorted { $0.key < $1.key }.map(\.value)
    }
    XCTAssertEqual(order.flatMap { ids[$0] ?? [] }, [2, 4, 5, 3, 6, 1])
  }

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
    let size = trie.children.count
    XCTAssertNil(trie.path("abz"))
    XCTAssertEqual(trie.children.count, size)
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

  func test_trieCountsTerminalsBeforeChildren() {
    let words = ["ab", "a", "", "ab", "apple", "b"]
    var trie = Trie<Character>()
    var totals: [Int: Int] = [:]
    var ends: [Int: Int] = [:]
    for word in words {
      let path = trie.insertPath(word)
      for v in path { totals[v, default: 0] += 1 }
      ends[path.last!, default: 0] += 1
    }
    let paths = RankedPaths<Int, Character>(root: 0, endings: { ends[$0] ?? 0 }) { v in
      trie.children[v].sorted { $0.key < $1.key }.map { key, child in
        (key, child, totals[child]!)
      }
    }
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
}
