import AlgorithmsAdvance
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

  // ABC475 E — 正解を 0、不正解を 1 とし、同順位の最後の人まで枠に入るか調べる。
  func test_quizQualifiers() {
    func simulate(_ rows: [[Int]], _ limit: Int, _ target: Int) -> Bool {
      var pending = Array(rows.indices)
      var slots = limit
      for j in rows[target].indices {
        let correct = pending.filter { rows[$0][j] == 0 }
        if correct.count <= slots {
          if correct.contains(target) { return true }
          slots -= correct.count
          pending.removeAll { rows[$0][j] == 0 }
        } else {
          pending = correct
        }
      }
      return false
    }

    var trie = BinaryTrie()
    var counts: [Int: Int] = [:]
    var rows = [[1, 1], [0, 0], [0, 0]]
    for row in rows {
      for v in trie.insertPath(row) { counts[v, default: 0] += 1 }
    }
    // Gray code で毎回一つだけ回答を変え、全 64 盤面を通る。
    for i in 1...64 {
      let bit = i == 64 ? 5 : i.trailingZeroBitCount
      let player = bit / 2
      for v in trie.path(rows[player])! { counts[v]! -= 1 }
      rows[player][bit % 2] ^= 1
      for v in trie.insertPath(rows[player]) { counts[v, default: 0] += 1 }

      // 全件から作り直した辞書順と、変更された経路だけ更新した順位を照合する。
      var ends: [Int: Int] = [:]
      for row in rows { ends[trie.node(row)!, default: 0] += 1 }
      let sorted = trie.sortedPaths(endings: ends)
      for (index, row) in rows.enumerated() {
        var rank = 0
        var v = 0
        for key in row {
          if key == 1, let better = trie[v, 0] { rank += counts[better, default: 0] }
          v = trie[v, key]!
        }
        rank += counts[v]!
        XCTAssertEqual(sorted.bisectRight(row), rank)
        for limit in 1...rows.count {
          let pass = row.contains(0) && rank <= limit
          XCTAssertEqual(pass, simulate(rows, limit, index))
        }
      }
    }
  }

  func testOrderedSubtrees() {
    var tree = BinaryTrie()
    var ends = [0: ""]
    for bits in [[1], [0, 1], [0], [1, 1]] {
      ends[tree.ensureNode(bits)] = bits.map(String.init).joined() + " "
    }
    XCTAssertEqual(tree.subtreeTotals(ends, identity: "", combine: +)[0], "0 01 1 11 ")
  }
}
