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

private extension Trie {
  // 子の列挙順に依存しない集計を、親より後に子が作られる Trie で試す。
  func subtreeTotals<Value>(
    _ endings: [Int: Value], identity: Value, combine: (Value, Value) -> Value
  ) -> [Value] {
    var totals = Array(repeating: identity, count: children.count)
    for v in children.indices.reversed() {
      totals[v] = children[v].values.reduce(endings[v] ?? identity) {
        combine($0, totals[$1])
      }
    }
    return totals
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
        let counts = trie.subtreeTotals(endings, identity: 0, combine: +)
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
      XCTAssertEqual(shortest, trie.children.indices.map { online[$0]! })
    }
  }
}
