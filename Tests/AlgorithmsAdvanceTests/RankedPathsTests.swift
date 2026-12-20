import AlgorithmsAdvance
import XCTest

final class RankedPathsTests: XCTestCase {
  private func check<State, Key>(
    _ paths: RankedPaths<State, Key>, _ expected: [[Key]]
  ) {
    XCTAssertNil(paths.unrank(-1))
    XCTAssertNil(paths.unrank(expected.count))
    var start = 0
    while start < expected.count {
      var end = start + 1
      while end < expected.count && expected[start] == expected[end] { end += 1 }
      XCTAssertEqual(paths.rank(expected[start]), start..<end)
      for i in start..<end { XCTAssertEqual(paths.unrank(i), expected[i]) }
      start = end
    }
  }

  func test_prunedBranchesAreSkipped() {
    let paths = RankedPaths<Int, Int>(root: 0, endings: { $0 == 2 ? 1 : 0 }) { v in
      XCTAssertEqual(v, 0)
      return [(1, 1, 0), (2, 2, 1)]
    }
    XCTAssertEqual(paths.unrank(0), [2])
    XCTAssertNil(paths.rank([1]))
    XCTAssertEqual(paths.rank([2]), 0..<1)
  }

  // ABC416 C — 単語の選択順と連結後の辞書順は異なるので、一文字ずつ枝を選ぶ。
  func test_rankConcatenationsByCharacter() {
    let words = ["a", "aa", "b"]
    let k = 2
    let alphabet = Set(words.joined()).sorted()
    let powers = (0..<k).reductions(1) { count, _ in count * words.count }

    // prefix で始まる件数と、ちょうど prefix で終わる件数を区別する。
    func counts(_ prefix: Substring, _ left: Int) -> (total: Int, ends: Int) {
      if prefix.isEmpty { return (powers[left], left == 0 ? 1 : 0) }
      if left == 0 { return (0, 0) }
      var total = 0
      var ends = 0
      for word in words {
        if prefix.starts(with: word) {
          let rest = counts(prefix.dropFirst(word.count), left - 1)
          total += rest.total
          ends += rest.ends
        } else if word.starts(with: prefix) {
          total += powers[left - 1]
        }
      }
      return (total, ends)
    }

    let paths = RankedPaths<String, Character>(
      root: "",
      endings: { counts($0[...], k).ends }
    ) { prefix in
      alphabet.map { c in
        let child = prefix + String(c)
        return (c, child, counts(child[...], k).total)
      }
    }

    // "a" + "aa" と "aa" + "a" はどちらも "aaa"。
    XCTAssertEqual(paths.rank("aaa"), 1..<3)
    XCTAssertEqual(paths.unrank(3), Array("aaaa"))
    let expected = words.flatMap { a in words.map { a + $0 } }
    check(paths, expected.sorted().map { Array($0) })
  }

  func testRankUsesBranchOrderAndStopsAtMissingKey() {
    let paths = RankedPaths<Int, Int>(root: 0, endings: { [1, 2, 3][$0] }) { v in
      v == 0 ? [(8, 1, 2), (3, 2, 3)] : []
    }
    check(paths, [[], [8], [8], [3], [3], [3]])
    let input = AnyIterator([3, 4, 5].makeIterator())
    XCTAssertNil(paths.rank(input))
    XCTAssertEqual(input.next(), 5)
  }
}
