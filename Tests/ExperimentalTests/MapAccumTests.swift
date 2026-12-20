import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class MapAccumTests: XCTestCase {
  // DirectUnrank。次段へ渡すのは商、残したいのは余り。最後の商も使う。
  private func digits(_ widths: [Int], _ rank: Int) -> [Int]? {
    guard rank >= 0, widths.allSatisfy({ $0 > 0 }) else { return nil }
    let (rest, reversed) = widths.reversed().mapAccum(rank) { q, width in
      let (next, digit) = q.quotientAndRemainder(dividingBy: width)
      q = next
      return digit
    }
    return rest == 0 ? reversed.reversed() : nil
  }

  func testMixedRadix() {
    for n in 0...4 {
      for widths in [1, 2, 3].repeatedPermutations(ofCount: n) {
        let rows = widths.flatCollect { 0..<$0 }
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
    let routes = (0..<paths.distance).selections { (prefix: [(Int, Int)], _) in
      graph[prefix.last?.1 ?? 0].enumerated().map { ($0.offset, $0.element) }
    }.filter { $0.last?.1 == 3 }
    XCTAssertEqual(routes.count, 3)
    for (rank, route) in routes.enumerated() {
      let keys = try XCTUnwrap(paths.choices(at: rank))
      let (end, visited) = keys.mapAccum(0) { v, key in
        v = graph[v][key]
        return v
      }
      XCTAssertEqual(end, 3)
      XCTAssertEqual(keys, route.map { $0.0 })
      XCTAssertEqual(paths.path(at: rank), [0] + visited)
      XCTAssertEqual(paths.path(at: rank), keys.compactReductions(0) { graph[$0][$1] })
    }
    let best = try XCTUnwrap(paths.optimalPath(by: >) { v, key, _ in
      v == 0 && key == 2 ? 1 : 0
    })
    XCTAssertEqual(best.choices, [2, 1])
    XCTAssertEqual(best.vertices, [0, 1, 3])
  }

  func testOnePassAndThrow() {
    enum Stop: Error { case failed }
    let it = AnyIterator([1, 2, 3].makeIterator())
    XCTAssertThrowsError(try it.mapAccum(0) { total, x -> String in
      if x == 2 { throw Stop.failed }
      total += x
      return String(total)
    })
    XCTAssertEqual(it.next(), 3)
  }
}
