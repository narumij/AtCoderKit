import XCTest

final class BinaryTrieTests: XCTestCase {
  func test_allEightBitKeysMatchDictionaryTrie() {
    var binary = BinaryTrie()
    var trie = Trie<Int>()
    XCTAssertNil(binary[0, 0])
    XCTAssertNil(binary[0, 1])

    for i in 0..<256 {
      let value = (i * 73) % 256
      var v = 0
      for shift in (0..<8).reversed() {
        let bit = (value >> shift) & 1
        XCTAssertEqual(binary[v, bit], trie.children[v][bit])
        let next = binary.advance(from: v, by: bit)
        XCTAssertEqual(next, trie.advance(from: v, by: bit))
        v = next
      }
    }
    XCTAssertEqual(trie.children.count, 511)
    for v in trie.children.indices {
      for bit in 0...1 {
        XCTAssertEqual(binary[v, bit], trie.children[v][bit])
      }
    }
  }
}
