import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class TransduceIntegrationTests: XCTestCase {
  // DirectUnrank。次段へ渡すのは商、残したいのは余り。最後の商も使う。
  private func digits(_ widths: [Int], _ rank: Int) -> [Int]? {
    guard rank >= 0, widths.allSatisfy({ $0 > 0 }) else { return nil }
    let (rest, reversed) = widths.reversed().transduce(rank) { q, width in
      let (next, digit) = q.quotientAndRemainder(dividingBy: width)
      return (next, digit)
    }
    return rest == 0 ? reversed.reversed() : nil
  }

  func testMixedRadix() {
    for n in 0...4 {
      for widths in [1, 2, 3].repeatedPermutations(ofCount: n) {
        let rows = widths.lazy.flatCollect { 0..<$0 }
        for (rank, row) in rows.enumerated() {
          XCTAssertEqual(digits(widths, rank), row)
          XCTAssertEqual(unrankProduct(widths, at: rank), row)
        }
        XCTAssertNil(digits(widths, widths.reduce(1, *)))
      }
    }
    XCTAssertNil(digits([2, 0], 0))
    XCTAssertNil(digits([1], -1))
    XCTAssertEqual(digits([Int.max, 2], Int.max), [Int.max / 2, 1])
  }

  // 枝刈り後の添字ではなく元の辺番号を残す。平行辺なら頂点列だけで復元できない。
  func testShortestPaths() throws {
    let graph = [[0, 1, 1, 2], [1, 3], [3], []]
    let paths = try XCTUnwrap(ShortestPaths(from: 0, to: 3) { graph[$0] })
    let steps = 0..<paths.distance
    let routes = Array(steps.lazy.flatTransduce(0) { v, _ in
      graph[v].enumerated().map { ($0.element, $0.offset) }
    }.filter { $0.accumulator == 3 })
    let histories = Array(steps.lazy.flatReductions(0) { v, _ in graph[v] }.filter { $0.last == 3 })
    XCTAssertEqual(histories, [[0, 1, 3], [0, 1, 3], [0, 2, 3]])
    XCTAssertEqual(routes.count, 3)
    for (rank, route) in routes.enumerated() {
      let keys = try XCTUnwrap(paths.choices(at: rank))
      let (end, visited) = keys.transduce(0) { v, key in
        let next = graph[v][key]
        return (next, next)
      }
      XCTAssertEqual(end, 3)
      XCTAssertEqual(keys, route.outputs)
      XCTAssertEqual(paths.path(at: rank), histories[rank])
      XCTAssertEqual(paths.path(at: rank), [0] + visited)
      XCTAssertEqual(paths.path(at: rank), keys.maybeReductions(0) { graph[$0][$1] })
    }
    let best = try XCTUnwrap(paths.optimalPath(by: >) { v, key, _ in
      v == 0 && key == 2 ? 1 : 0
    })
    XCTAssertEqual(best.choices, [2, 1])
    XCTAssertEqual(best.vertices, [0, 1, 3])
  }
}
