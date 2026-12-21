import AtCoderAdditionals
import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class EffectReductionsTests: XCTestCase {
  private enum Failure: Error, Equatable { case missing(Int) }

  func test_lexicographicOrderFromParentIndices() {
    let input = [(0, 2), (0, 1), (2, 3), (0, 1), (4, 2), (3, 1)]
    var trie = Trie<Int>()
    var node = [0]
    var ids: [Int: [Int]] = [:]
    for (parent, key) in input {
      let v = trie._advance(from: node[parent], by: key)
      ids[v, default: []].append(node.count)
      node.append(v)
    }
    let order = (0...).lazy.flatExpand(preorder: 0) { v, _ in
      trie._children[v].sorted { $0.key < $1.key }.map(\.value)
    }
    XCTAssertEqual(order.flatMap { ids[$0] ?? [] }, [2, 4, 5, 3, 6, 1])
  }

  func testTriePathsAndPrefixes() {
    var trie = Trie<Int>()
    for keys in [[0, 1, 0], [1, 1], [1, 0, 1]] { _ = trie.insertPath(keys) }
    for n in 0...5 {
      for keys in [0, 1].repeatedPermutations(ofCount: n) {
        let path = keys.maybeReductions(0) { trie[$0, $1] }
        XCTAssertEqual(path, trie.path(keys))
        XCTAssertEqual(path?.last, keys.maybeReduce(0) { trie[$0, $1] })
        // 各ノードの子を 0 個か 1 個に限った DFS は、失敗する直前までの経路を返す。
        let prefix = Array(keys.lazy.flatExpand(preorder: 0) { trie[$0, $1].map { [$0] } ?? [] })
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
    XCTAssertNil(direct.maybeReductions(0, step))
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
    XCTAssertNil(states.maybeCollect())
    XCTAssertEqual(composed.next(), 8)
  }

  private func multiply(_ a: Int, _ b: Int) -> Int? {
    let (p, overflow) = a.multipliedReportingOverflow(by: b)
    return overflow ? nil : p
  }

  func testSuffixCounts() {
    for n in 0...5 {
      for widths in [1, 2, 3].repeatedPermutations(ofCount: n) {
        let sizes = widths.reversed().maybeReductions(1, multiply)
        XCTAssertEqual(sizes, (0...n).map { widths.suffix($0).reduce(1, *) })
        let ranked = rankedProduct(widths)!
        let total = sizes!.last!
        XCTAssertNotNil(ranked.unrank(total - 1))
        XCTAssertNil(ranked.unrank(total))
      }
    }
    for n in 0...22 {
      for k in 0...n {
        let sizes = (n - k..<n).maybeReductions(1) { multiply($0, $1 + 1) }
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
    XCTAssertNil(widths.reversed().maybeReductions(1, multiply))
    XCTAssertNotNil(rankedProduct(widths))
    XCTAssertNil(rankedProduct(widths)?.unrank(0))
  }
}
