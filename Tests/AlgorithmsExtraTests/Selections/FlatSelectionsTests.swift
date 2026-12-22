import Algorithms
import AlgorithmsExtra
import XCTest

final class FlatSelectionsTests: XCTestCase {
  func test_eachInputLimitsTheNextChoice() {
    let rows = [2, 3].lazy.flatSelections { prefix, limit in
      (1...limit).filter { prefix.reduce(0, +) + $0 <= 3 }
    }
    XCTAssertEqual(Array(rows), [[1, 1], [1, 2], [2, 1]])
    let letters = ["ab", "c"].lazy.flatSelections { _, word in word }
    XCTAssertEqual(letters.map { String($0) }, ["ac", "bc"])
  }

  // ABC335 B — x + y + z が n 以下になる範囲だけを調べる。
  func test_boundedTriples() {
    let n = 4
    let triples = (0..<3).lazy.flatSelections { (prefix: [Int], _) in
      0...(n - prefix.reduce(0, +))
    }
    var expected = [[Int]]()
    for x in 0...n {
      for y in 0...(n - x) {
        for z in 0...(n - x - y) {
          expected.append([x, y, z])
        }
      }
    }
    XCTAssertEqual(Array(triples), expected)
  }

  // ABC302 C — 未使用で直前の語と一文字だけ違うものを次の候補にする。
  func test_wordChain() {
    let words = ["abc", "acc", "bcc", "bcd"]
    func adjacent(_ i: Int, _ j: Int) -> Bool {
      zip(words[i], words[j]).filter { $0 != $1 }.count == 1
    }
    var visited = [[Int]]()
    let paths = (0..<words.count).lazy.flatSelections { (path: [Int], _) in
      visited.append(path)
      return words.indices.filter { i in
        !path.contains(i) && (path.last.map { adjacent($0, i) } ?? true)
      }
    }
    let expected = words.indices.permutations().filter { $0.adjacentPairs().allSatisfy(adjacent) }
    XCTAssertEqual(Array(paths), expected)
    XCTAssertFalse(visited.contains([0, 2]))
  }

  func test_emptyAndDeadEnd() {
    XCTAssertEqual(Array((0..<0).lazy.flatSelections { _, _ in [1] }), [[]])
    let rows = (0..<2).lazy.flatSelections { (prefix: [Int], _) in
      prefix == [1] ? [] : [1, 2]
    }
    XCTAssertEqual(Array(rows), [[2, 1], [2, 2]])
  }

  func test_stopsAtFirstResult() {
    var calls = 0
    let rows = (0..<10).lazy.flatSelections { _, _ in
      calls += 1
      return 0...9
    }
    XCTAssertEqual(Array(rows.prefix(1)), [Array(repeating: 0, count: 10)])
    XCTAssertEqual(calls, 10)
  }

  func testLongSinglePath() {
    let n = 4096
    let paths = (0..<n).lazy.flatSelections { (prefix: [Int], i) in [i + (prefix.last ?? 0)] }
    var it = paths.makeIterator()
    XCTAssertEqual(it.next(), (0..<n).map { $0 * ($0 + 1) / 2 })
    XCTAssertNil(it.next())
  }
}
