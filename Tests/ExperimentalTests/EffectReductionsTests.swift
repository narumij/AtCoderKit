import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class EffectReductionsTests: XCTestCase {
  private enum Failure: Error, Equatable { case missing(Int) }

  func testTriePathsAndPrefixes() {
    var trie = Trie<Int>()
    for keys in [[0, 1, 0], [1, 1], [1, 0, 1]] { _ = trie.insertPath(keys) }
    for n in 0...5 {
      for keys in [0, 1].repeatedPermutations(ofCount: n) {
        let path = keys.compactReductions(0) { trie[$0, $1] }
        XCTAssertEqual(path, trie.path(keys))
        XCTAssertEqual(path?.last, keys.compactReduce(0) { trie[$0, $1] })
        // 各ノードの子を 0 個か 1 個に限った DFS は、失敗する直前までの経路を返す。
        let prefix = Array(keys.flatReductions(0) { trie[$0, $1].map { [$0] } ?? [] })
        XCTAssertEqual(prefix, trie.path(keys.prefix(prefix.count - 1)))
        XCTAssertEqual(prefix.count == n + 1 ? prefix : nil, path)

        let checked = keys.enumerated().resultReductions(0) { node, pair -> Result<Int, Failure> in
          guard let next = trie[node, pair.element] else { return .failure(.missing(pair.offset)) }
          return .success(next)
        }
        XCTAssertEqual(checked, path.map { .success($0) } ?? .failure(.missing(prefix.count - 1)))
      }
    }
  }

  // Swift Algorithms 1.2.1 の先読みを比較する。ライブラリの将来の動作を規定しない。
  func testInputConsumption() {
    func input() -> AnyIterator<Int> { AnyIterator([1, 0, 9, 8].makeIterator()) }
    func step(_ x: Int, _ y: Int) -> Int? { y == 0 ? nil : x + y }

    let direct = input()
    XCTAssertNil(direct.compactReductions(0, step))
    XCTAssertEqual(direct.next(), 9)

    let checked = input()
    let result = checked.resultReductions(0) { x, y -> Result<Int, Failure> in
      y == 0 ? .failure(.missing(1)) : .success(x + y)
    }
    XCTAssertEqual(result, .failure(.missing(1)))
    XCTAssertEqual(checked.next(), 9)

    let composed = input()
    let states = composed.lazy.reductions(Optional(0)) { state, x in
      state.flatMap { step($0, x) }
    }
    XCTAssertNil(states.compactCollect())
    XCTAssertEqual(composed.next(), 8)
  }

  func testNestedOptionalAndEmpty() {
    let path: [Int?]? = [1, 2].compactReductions(nil as Int?) { _, x in
      .some(x == 1 ? nil : x)
    }
    XCTAssertEqual(path, [nil, nil, 2])
    XCTAssertEqual([Int]().compactReductions(7, +), [7])
  }

  private func multiply(_ a: Int, _ b: Int) -> Int? {
    let (p, overflow) = a.multipliedReportingOverflow(by: b)
    return overflow ? nil : p
  }

  func testSuffixCounts() {
    for n in 0...5 {
      for widths in [1, 2, 3].repeatedPermutations(ofCount: n) {
        let sizes = widths.reversed().compactReductions(1, multiply)
        XCTAssertEqual(sizes, (0...n).map { widths.suffix($0).reduce(1, *) })
        let ranked = rankedProduct(widths)!
        let total = sizes!.last!
        XCTAssertNotNil(ranked.unrank(total - 1))
        XCTAssertNil(ranked.unrank(total))
      }
    }
    for n in 0...22 {
      for k in 0...n {
        let sizes = (n - k..<n).compactReductions(1) { multiply($0, $1 + 1) }
        let ranked = rankedPermutations(of: n, taking: k)
        XCTAssertEqual(sizes == nil, ranked == nil)
        if let total = sizes?.last {
          XCTAssertNotNil(ranked?.unrank(total - 1))
          XCTAssertNil(ranked?.unrank(total))
        }
      }
    }
    // 直積の空軸を先に扱わないと、空集合と桁あふれを混同する。
    let widths = [0, 2, Int.max]
    XCTAssertNil(widths.reversed().compactReductions(1, multiply))
    XCTAssertNotNil(rankedProduct(widths))
    XCTAssertNil(rankedProduct(widths)?.unrank(0))
  }
}
