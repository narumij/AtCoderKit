import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class ExtraAdvanceTests: XCTestCase {
  typealias Layer = [[Int]]
  typealias Move = (edge: Int, node: Int)

  // Advance が返す局所的な枝番号を、初期状態込みの経路に戻す。
  private func replay(_ layers: [Layer], _ keys: [Int]) -> [Int]? {
    guard layers.count == keys.count else { return nil }
    return zip(layers, keys).maybeReductions(0) { node, pair -> Int? in
      let (layer, i) = pair
      return layer[node].indices.contains(i) ? layer[node][i] : nil
    }
  }

  func testBranchMultiplicityOrderAndWitnesses() throws {
    let rows = [[], [0], [1, 0], [1, 1]]
    let tables = Array(rows.repeatedPermutations(ofCount: 2))
    for depth in 0...2 {
      for layers in tables.repeatedPermutations(ofCount: depth) {
        func step(_ v: Int, _ edges: Layer) -> [Int] { edges[v] }
        let histories = layers.flatTransduce(0) { v, edges -> [(Int, Move)] in
          edges[v].enumerated().map { i, w in (w, (edge: i, node: w)) }
        }
        let leaves = Array(layers.lazy.flatReduce(0, step))
        XCTAssertEqual(leaves, histories.map(\.accumulator))
        let frontiers = Array(layers.frontierReductions(0, unit: 1, step))
        for i in 0...depth {
          let states = layers.prefix(i).lazy.flatReduce(0, step)
          XCTAssertEqual(frontiers[i], Dictionary(grouping: states, by: { $0 }).mapValues { $0.count })
        }
        let blocks = try layers.flatReduceBlocks(0, step, evaluating: { [$0] },
                                                  identity: [], combine: +)
        XCTAssertEqual(blocks == nil, leaves.isEmpty)
        for i in leaves.indices {
          XCTAssertEqual(blocks?.prefixReduction(i + 1), Array(leaves.prefix(i + 1)))
        }

        let accepted = histories.filter { $0.accumulator == 1 }.map(\.outputs)
        let paths = try layers.rankedChoices(0, step) { $0 == 1 }
        XCTAssertEqual(paths == nil, accepted.isEmpty)
        XCTAssertNil(paths?.unrank(accepted.count))
        for (i, path) in accepted.enumerated() {
          let keys = try XCTUnwrap(layers.flatReduceChoices(0, step, at: i) { $0 == 1 })
          XCTAssertEqual(keys, path.map { $0.edge })
          XCTAssertEqual(paths?.unrank(i), keys)
          XCTAssertEqual(paths?.firstRank(of: keys), i)
          XCTAssertEqual(replay(layers, keys), [0] + path.map { $0.node })
        }
        XCTAssertNil(try layers.flatReduceChoices(0, step, at: accepted.count) { $0 == 1 })

        // 辺の得点が頂点の値の差なら、合計は終点の値 − 始点の値。
        // 終点を固定すると全て同点になり、平行辺も含めて採用順が一致する。
        for rank in 0...accepted.count {
          let choice = try layers.flatReduceChoices(0, step, at: rank) { $0 == 1 }
          let best = try layers.optimalChoices(0, { v, layer in
            layer[v].map { ($0, $0 - v) }
          }, at: rank, by: >, accepting: { $0 == 1 })
          XCTAssertEqual(best?.choices, choice)
          XCTAssertEqual(best?.score, choice == nil ? nil : 1)
        }

        // 得点は状態和。同点かつ同じ終点でも辺番号を区別する。
        let scores = accepted.map { $0.map { $0.node }.reduce(0, +) }
        let maximum = scores.max()
        let winners = zip(accepted, scores).filter { $0.1 == maximum }
        func scored(_ v: Int, _ layer: Layer) -> [(Int, Int)] { layer[v].map { ($0, $0) } }
        let optimal = try layers.rankedOptimalChoices(0, scored, by: >, accepting: { $0 == 1 })
        XCTAssertEqual(optimal?.score, maximum)
        for rank in 0...winners.count {
          let result = try layers.optimalChoices(0, scored, at: rank, by: >, accepting: { $0 == 1 })
          XCTAssertEqual(optimal?.paths.unrank(rank), result?.choices)
          if let keys = result?.choices {
            XCTAssertEqual(optimal?.paths.firstRank(of: keys), rank)
          }
          if rank == winners.count {
            XCTAssertNil(result)
          } else {
            XCTAssertEqual(result?.score, winners[rank].1)
            XCTAssertEqual(result?.choices, winners[rank].0.map { $0.edge })
          }
        }
      }
    }
  }

  func testReplayRejectsTruncationAndInvalidEdges() {
    let layers = [[[1, 1], []], [[], [0]]]
    XCTAssertEqual(replay(layers, [0, 0]), replay(layers, [1, 0]))
    XCTAssertEqual(replay(layers, [0, 0]), [0, 1, 0])
    for keys in [[0], [0, 0, 0], [-1, 0], [0, 1]] {
      XCTAssertNil(replay(layers, keys))
    }
  }

  // subsetReduce のマスク順と flatReduceChoices の DFS 順を混ぜない。
  func testFilteredSubsetRanksDependOnTraversalOrder() throws {
    let weights = [1, 2, 3]
    let sums = weights.subsetReduce(0, +)
    let masks = sums.indices.filter { sums[$0] == 3 }
    XCTAssertEqual(masks, [3, 4])
    let dfs = try (0..<2).map { rank in
      let keys = try XCTUnwrap(weights.flatReduceChoices(0, { [$0, $0 + $1] }, at: rank) { $0 == 3 })
      return keys.enumerated().reduce(0) { $0 | ($1.element << $1.offset) }
    }
    XCTAssertEqual(dfs, [4, 3])
  }

  // 2手単位の直積に分けられなくても、一般の順位復元は使える。
  func testUniformBlocksAgainstGeneralUnranking() throws {
    let line = [[1], [0, 2], [1]]
    for depth in [1, 2, 3, 4, 200] {
      let layers = Array(repeating: line, count: depth)
      for rank in [0, 1, 2, 3, 4, Int.max] {
        let general = try layers.flatReduceChoices(0, { v, layer in layer[v] },
                                                   at: rank, accepting: { _ in true })
        let special = unrankUniformPath(layers, from: 0, at: rank)
        if depth.isMultiple(of: 2) {
          XCTAssertEqual(special, general)
        } else {
          XCTAssertNil(special)
          if rank == 0 { XCTAssertNotNil(general) }
        }
      }
    }
  }
}

extension ExtraAdvanceTests {
  func testSelectionOrderAgainstDirectRanks() {
    for n in 0...6 {
      for k in 0...n {
        let xs = Array(0..<n)
        let permutations = xs.permutationReduce(ofCount: k, [Int]()) { $0 + [$1] }
        let combinations = xs.combinationReduce(ofCount: k, [Int]()) { $0 + [$1] }
        for (rank, row) in permutations.enumerated() {
          XCTAssertEqual(unrankPermutation(of: n, taking: k, at: rank), row)
        }
        for (rank, row) in combinations.enumerated() {
          XCTAssertEqual(unrankCombination(of: n, taking: k, at: rank), row)
        }
      }
    }
  }
}

extension ExtraAdvanceTests {
  func testIndependentAxesCanBeCountedByLayer() {
    for axes in [[], [0], [1, 0], [1, 1]].repeatedPermutations(ofCount: 4) {
      let rows = Array(axes.productReductions(0, +))
      let counts = Array(axes.frontierReductions(0, unit: 1) { value, axis in
        axis.map { value + $0 }
      })
      XCTAssertEqual(rows.map { Dictionary(grouping: $0, by: { $0 }).mapValues { $0.count } },
                     counts)
    }
    let a = [[0, 1], [1, 0]]
    let b = [[0, 1], [0, 1]]
    func layers(_ axes: [[Int]]) -> [[Int: Int]] {
      Array(axes.frontierReductions(0, unit: 1) { x, axis in axis.map { x + $0 } })
    }
    XCTAssertEqual(layers(a), layers(b))
    XCTAssertNotEqual(Array(a.productReduce(0, +)), Array(b.productReduce(0, +)))
  }
}
