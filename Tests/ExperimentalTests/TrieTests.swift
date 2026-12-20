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
}
