import AtCoderAdditionals
import AlgorithmsExtra
import SwiftTrie
import XCTest

final class BinaryTrieTests: XCTestCase {
  #if !FLATTEN_TREE_COMPOSITION
  func testMatchesDeepBranchAndSibling() {
    var trie = BinaryTrie()
    let deep = Array(repeating: 0, count: 100_000)
    trie.insert(deep)
    trie.insert([0, 1])
    let matches = trie.matches(withPrefix: [0])
    XCTAssertEqual(Array(matches), [deep, [0, 1]])
  }
  #endif

  func testMatchesStopsAtMissingEdge() {
    var trie = BinaryTrie()
    trie.insert([0, 1])
    var prefix = [0, 0, 1].makeIterator()
    let matches = trie.matches(withPrefix: AnyIterator { prefix.next() })
    XCTAssertEqual(prefix.next(), 1)
    XCTAssertTrue(Array(matches).isEmpty)
  }

  func testMatchesResumeAndRestartFromSinglePassPrefix() {
    var trie = BinaryTrie()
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
    var trie = BinaryTrie()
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
    XCTAssertEqual(Array(matches), [[0], [0, 1, 0], [0, 1, 1]])
    XCTAssertTrue(Array(trie.matches(withPrefix: [1, 1])).isEmpty)
    trie.remove([0, 1, 0])
    XCTAssertEqual(trie.longestPrefix(of: [0, 1, 0]), [0])
    XCTAssertEqual(Array(trie.matches(withPrefix: [0, 1])), [[0, 1, 1]])
    trie.remove([0])
    XCTAssertNil(trie.longestPrefix(of: [0, 0]))
    trie.insert([])
    XCTAssertEqual(trie.longestPrefix(of: [0, 0]), [])
    XCTAssertEqual(Array(trie.matches(withPrefix: [])), [[], [0, 1, 1], [1]])
  }

  func testRemoveAllResetsWordsAndPaths() {
    var trie = BinaryTrie()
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
    var trie = BinaryTrie()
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
    var trie = BinaryTrie()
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
    var trie = BinaryTrie()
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
    var trie = BinaryTrie()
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
        XCTAssertEqual(binary[v, bit], trie._children[v][bit])
        let next = binary._advance(from: v, by: bit)
        XCTAssertEqual(next, trie._advance(from: v, by: bit))
        v = next
      }
    }
    XCTAssertEqual(trie._children.count, 511)
    XCTAssertEqual(binary._children.count, trie._children.count)
    for v in trie._children.indices {
      XCTAssertEqual(binary._children[v].zero, trie._children[v][0] ?? -1)
      XCTAssertEqual(binary._children[v].one, trie._children[v][1] ?? -1)
      for bit in 0...1 {
        XCTAssertEqual(binary[v, bit], trie._children[v][bit])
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
      ends[tree._ensureNode(bits)] = bits.map(String.init).joined() + " "
    }
    XCTAssertEqual(tree.subtreeTotals(ends, identity: "", combine: +)[0], "0 01 1 11 ")
  }

  func testPaths() {
    var trie = BinaryTrie()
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
    var trie = BinaryTrie()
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
