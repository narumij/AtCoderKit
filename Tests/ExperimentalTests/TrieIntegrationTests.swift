import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import SwiftTrie
import XCTest

final class TrieIntegrationTests: XCTestCase {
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
    let order = (0...).lazy.flatten(tree: 0) { v, _ in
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
        let prefix = Array(keys.lazy.flatten(tree: 0) { trie[$0, $1].map { [$0] } ?? [] })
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
}
