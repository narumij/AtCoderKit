import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class TransduceVariantsTests: XCTestCase {
  private enum Failure: Error, Equatable { case invalid(Int) }

  func testIndependentChoicesAndStateOnly() {
    for n in 0...4 {
      for axes in [[], [1], [2, 1], [1, 1]].repeatedPermutations(ofCount: n) {
        let paths = Array(axes.lazy.flatTransduce(0) { sum, axis in axis.map { (sum + $0, $0) } })
        XCTAssertEqual(paths.map { $0.outputs }, Array(axes.lazy.flatCollect { $0 }))
        let sums = axes.lazy.flatReduce(0) { sum, axis in axis.map { sum + $0 } }
        XCTAssertEqual(paths.map { $0.accumulator }, Array(sums))
      }
    }
  }

  func testFailureAndSingleChoiceAgree() throws {
    for n in 0...5 {
      for input in [-1, 0, 1].repeatedPermutations(ofCount: n) {
        // 状態は残高、出力はその時点で残高がゼロかどうか。
        let maybe = input.maybeTransduce(0) { balance, delta -> (Int, Bool)? in
          let next = balance + delta
          return next < 0 ? nil : (next, next == 0)
        }
        let checked = input.enumerated().resultTransduce(0) { balance, pair -> Result<(Int, Bool), Failure> in
          let next = balance + pair.element
          return next < 0 ? .failure(.invalid(pair.offset)) : .success((next, next == 0))
        }
        let paths = Array(input.lazy.flatTransduce(0) { x, delta -> [(Int, Bool)] in
          x + delta < 0 ? [] : [(x + delta, x + delta == 0)]
        })
        let sums = input.reductions(0, +)
        if let i = sums.dropFirst().firstIndex(where: { $0 < 0 }) {
          XCTAssertNil(maybe)
          XCTAssertTrue(paths.isEmpty)
          guard case .failure(.invalid(i - 1)) = checked else { return XCTFail() }
        } else {
          let plain = input.transduce(0) { balance, delta in
            let next = balance + delta
            return (next, next == 0)
          }
          XCTAssertEqual(paths.count, 1)
          for result in [try XCTUnwrap(maybe), try checked.get(), try XCTUnwrap(paths.first)] {
            XCTAssertEqual(result.outputs, plain.outputs)
            XCTAssertEqual(result.accumulator, plain.accumulator)
          }
        }
      }
    }
  }

  func testFailureDoesNotReadAhead() {
    let a = AnyIterator([1, 0, 3].makeIterator())
    let b = AnyIterator([1, 0, 3].makeIterator())
    XCTAssertNil(a.maybeTransduce(0) { _, x in x == 0 ? nil : (x, x) })
    let result = b.resultTransduce(0) { _, x -> Result<(Int, Int), Failure> in
      x == 0 ? .failure(.invalid(1)) : .success((x, x))
    }
    guard case .failure(.invalid(1)) = result else { return XCTFail() }
    XCTAssertEqual(a.next(), 3)
    XCTAssertEqual(b.next(), 3)
  }

  func testBranchOutputsAreOriginalEdgeIndices() throws {
    let rows = [[], [0], [1, 1], [1, 0]]
    let matrices = Array(rows.repeatedPermutations(ofCount: 2))
    for layers in matrices.repeatedPermutations(ofCount: 2) {
      let paths = layers.lazy.flatTransduce(0) { node, edges in
        edges[node].enumerated().map { ($0.element, $0.offset) }
      }
      let keys = Array(paths.filter { $0.accumulator == 1 }.map { $0.outputs })
      for rank in 0...keys.count {
        let result = try layers.flatReduceChoices(0, { v, edges in edges[v] },
                                                  at: rank, accepting: { $0 == 1 })
        XCTAssertEqual(result, rank == keys.count ? nil : keys[rank])
      }
    }
  }
}

extension TransduceVariantsTests {
  // 平行辺・行き止まり・同点を残したまま、同じ全列挙を二つの集計と比較する。
  func testEdgeScoresAgainstShortestPaths() throws {
    let graphs = [
      [[0, 1, 1, 2], [1, 3, 3], [3], []],
      [[1, 2], [2], [3], []],
      [[0, 0]],
    ]
    for graph in graphs {
      let goal = graph.count - 1
      let paths = try XCTUnwrap(ShortestPaths(from: 0, to: goal) { graph[$0] })
      for gains in [-1, 0, 1].repeatedPermutations(ofCount: 4) {
        func score(_ v: Int, _ i: Int, _ w: Int) -> Int { gains[i] }
        typealias Output = (edge: Int, gain: Int)
        let walks = (0..<paths.distance).lazy.flatTransduce(0) { v, _ -> [(Int, Output)] in
          graph[v].enumerated().map { i, w in (w, (i, score(v, i, w))) }
        }
        let routes = Array(walks.filter { $0.accumulator == goal }.map { $0.outputs })
        XCTAssertEqual(routes.count, paths.count)
        let scores = routes.map { $0.reduce(0) { $0 + $1.gain } }
        let sums = try XCTUnwrap(paths.scoreSums(score))
        for i in 0...routes.count {
          for j in i...routes.count {
            XCTAssertEqual(sums.rangeReduction(i..<j), Int128(scores[i..<j].reduce(0, +)))
          }
        }
        let best = scores.max()
        let winners = routes.indices.filter { scores[$0] == best }
        for (rank, i) in winners.enumerated() {
          let result = try XCTUnwrap(paths.optimalPath(at: rank, by: >, score: score))
          XCTAssertEqual(result.score, best)
          XCTAssertEqual(result.choices, routes[i].map { $0.edge })
        }
        XCTAssertNil(try paths.optimalPath(at: winners.count, by: >, score: score))
      }
    }
  }

  func testSplittingPreservesOrderAndDuplicateOutputs() {
    func step(_ balance: Int, _ change: Int) -> [(Int, Int)] {
      let next = balance + change
      return next < 0 ? [] : [(next, change), (balance, 0)]
    }
    for xs in [-1, 0, 1].repeatedPermutations(ofCount: 4) {
      let all = Array(xs.lazy.flatTransduce(0, step))
      for cut in 0...xs.count {
        let left = xs.prefix(cut).lazy.flatTransduce(0, step)
        let joined = left.flatMap { a in
          xs.dropFirst(cut).lazy.flatTransduce(a.accumulator, step).map { b in
            (accumulator: b.accumulator, outputs: a.outputs + b.outputs)
          }
        }
        XCTAssertEqual(all.map { $0.accumulator }, joined.map { $0.accumulator })
        XCTAssertEqual(all.map { $0.outputs }, joined.map { $0.outputs })
      }
    }
  }
}
