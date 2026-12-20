import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

private extension TrieProtocol {
  mutating func ensureNode(_ keys: some Sequence<Key>) -> Int {
    keys.reduce(0) { advance(from: $0, by: $1) }
  }

  func node(_ keys: some Sequence<Key>) -> Int? {
    keys.compactReduce(0) { self[$0, $1] }
  }
}

final class TrieCompositionTests: XCTestCase {
  func testEndpoints() {
    func check<T: TrieProtocol>(_ empty: T) where T.Key == Int {
      var trie = empty
      XCTAssertEqual(trie.ensureNode([]), 0)
      XCTAssertEqual(trie.node([]), 0)
      let end = trie.ensureNode([0, 1])
      XCTAssertEqual(trie.node([0]), trie.path([0, 1])?[1])
      XCTAssertEqual(trie.node([0, 1]), end)
      XCTAssertEqual(trie.insertPath([0, 1]).last, end)

      var input = [0, 0, 1].makeIterator()
      XCTAssertNil(trie.node(AnyIterator { input.next() }))
      XCTAssertEqual(input.next(), 1)
      XCTAssertNil(trie.path([0, 0]))
    }
    check(Trie<Int>())
    check(BinaryTrie())
  }

  // ABC353 E。子を先に集計できるのは、現在の Trie が親より後に子を作るため。
  func testPrefixCountsInReverseCreationOrder() {
    let vocabulary = ["", "a", "ab", "b", "ac"]
    for length in 0...4 {
      for words in vocabulary.repeatedPermutations(ofCount: length) {
        var trie = Trie<Character>()
        var endings: [Int: Int] = [:]
        for word in words {
          endings[trie.ensureNode(word), default: 0] += 1
        }
        var counts = [Int](repeating: 0, count: trie.children.count)
        for v in trie.children.indices.reversed() {
          counts[v] = trie.children[v].values.reduce(endings[v, default: 0]) {
            $0 + counts[$1]
          }
        }
        for prefix in vocabulary {
          let actual = trie.node(prefix).map { counts[$0] } ?? 0
          XCTAssertEqual(actual, words.filter { $0.hasPrefix(prefix) }.count)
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
}
