import AlgorithmsAdvance
import XCTest

final class TriePathsTests: XCTestCase {
  func test_pathsOnBothRepresentations() {
    checkPaths(Trie<Int>())
    checkPaths(BinaryTrie())
  }

  private func checkPaths<T: TrieProtocol>(_ empty: T) where T.Key == Int {
    var trie = empty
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
}
