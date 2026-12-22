import AlgorithmsExtra
import XCTest

final class TransduceApplicationsTests: XCTestCase {
  // FlatReduceChoices の combine。総数は打ち切っても、各辺の情報はすべて残す。
  func testCappedCountsAndEdges() {
    for counts in repeatElement([UInt(0), 1, 3, 5], count: 4).cartesianProduct() {
      for limit in UInt(1)...5 {
        let children = counts.enumerated().map { (id: 10 + $0.offset, count: min(limit, $0.element)) }
        let (total, edges) = children.enumerated().transduce(UInt(0)) { sum, pair in
          let (i, child) = pair
          let next = sum + min(limit - sum, child.count)
          return (next, (key: i, child: child.id, count: child.count))
        }
        XCTAssertEqual(total, min(limit, counts.reduce(0, +)))
        XCTAssertEqual(edges.map { $0.key }, Array(counts.indices))
        XCTAssertEqual(edges.map { $0.child }, children.map { $0.id })
        XCTAssertEqual(edges.map { $0.count }, children.map { $0.count })
      }
    }
  }

  // ShortestPaths.scoreSums。各枝を展開せず、子の得点和と件数から親の得点和を作る。
  func testSuffixSumAndTransitions() {
    let tails = [[3, -2], [0], [4, 4, 1]]
    let suffix = tails.map { Int128($0.reduce(0, +)) }
    let edges = [2, 0, 2, 1]
    for gains in repeatElement([-1, 0, 2], count: edges.count).cartesianProduct() {
      let (total, transitions) = edges.enumerated().transduce(Int128(0)) { sum, pair in
        let (key, child) = pair
        let gain = Int128(gains[key])
        let size = tails[child].count
        let next = sum + (suffix[child] + gain * Int128(size))
        return (next, (child, gain, size))
      }
      let expected = edges.enumerated().flatMap { key, child in
        tails[child].map { $0 + gains[key] }
      }
      XCTAssertEqual(total, Int128(expected.reduce(0, +)))
      XCTAssertEqual(transitions.map { $0.0 }, edges)
      XCTAssertEqual(transitions.map { $0.1 }, gains.map { Int128($0) })
      XCTAssertEqual(transitions.map { $0.2 }, edges.map { tails[$0].count })
    }
  }
}
