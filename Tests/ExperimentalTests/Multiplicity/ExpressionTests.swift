import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class ExpressionTests: XCTestCase {
  // ARC017 C。後ろから数えると、前から一品選んだ後の件数が引ける。
  private func packings(_ weights: [Int], target: Int) -> RankedPaths<(Int, Int), Int> {
    let ways = Array(weights.reversed().frontierReductions(0, unit: 1) { [$0, $0 + $1] })
    return RankedPaths(root: (weights.count, target), endings: { state in
      state == (0, 0) ? 1 : 0
    }) { state in
      let (n, need) = state
      guard n > 0 else { return [] }
      let weight = weights[weights.count - n]
      return [0, 1].map { bit in
        let rest = need - bit * weight
        return (bit, (n - 1, rest), ways[n - 1][rest, default: 0])
      }
    }
  }

  func testReverseFrontiersProvideBranchCounts() {
    for n in 0...4 {
      for weights in [-1, 0, 2].repeatedPermutations(ofCount: n) {
        let sums = weights.reversed().subsetReductions(0, +)
        for target in -n...2 * n {
          let paths = packings(weights, target: target)
          let masks = sums.indices.filter { sums[$0] == target }
          for (rank, mask) in masks.enumerated() {
            let bits = weights.indices.reversed().map { (mask >> $0) & 1 }
            XCTAssertEqual(paths.unrank(rank), bits)
            XCTAssertEqual(paths.rank(bits), rank..<(rank + 1))
          }
          XCTAssertNil(paths.unrank(masks.count))
        }
      }
    }
  }

  // ARC061 C。1件の式にも、複数の式の合計にも同じ二つの操作を施す。
  private struct Expressions: Equatable {
    let count: Int
    let settled: Int
    let last: Int
    var total: Int { settled + last }

    func appending(_ digit: Int) -> [Self] {
      let d = digit * count
      return [
        Self(count: count, settled: settled, last: 10 * last + d),
        Self(count: count, settled: settled + last, last: d),
      ]
    }

    static let zero = Self(count: 0, settled: 0, last: 0)

    static func + (a: Self, b: Self) -> Self {
      Self(count: a.count + b.count, settled: a.settled + b.settled, last: a.last + b.last)
    }
  }

  func testSumBeforeOrAfterBranching() {
    for n in 1...6 {
      for digits in [1, 9].repeatedPermutations(ofCount: n) {
        let start = Expressions(count: 1, settled: 0, last: digits[0])
        let rest = digits.dropFirst()
        let enumerated = rest.flatReduce(start) { $0.appending($1) }.reduce(.zero, +)
        let combined = rest.reduce(start) { $0.appending($1).reduce(.zero, +) }
        XCTAssertEqual(combined, enumerated)
        XCTAssertEqual(combined.count, 1 << (n - 1))
      }
    }
    let start = Expressions(count: 1, settled: 0, last: 1)
    let sum = [2, 5].reduce(start) { $0.appending($1).reduce(.zero, +) }
    XCTAssertEqual(sum.total, 125 + (12 + 5) + (1 + 25) + (1 + 2 + 5))
  }

  func testEqualTotalsCanBranchDifferently() {
    let onePlusTwo = Expressions(count: 1, settled: 1, last: 2)
    let three = Expressions(count: 1, settled: 0, last: 3)
    XCTAssertEqual(onePlusTwo.total, three.total)
    XCTAssertEqual(onePlusTwo.appending(4).reduce(.zero, +).total, 32)
    XCTAssertEqual(three.appending(4).reduce(.zero, +).total, 41)
  }
}
