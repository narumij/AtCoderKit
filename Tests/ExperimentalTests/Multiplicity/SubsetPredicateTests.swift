import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class SubsetPredicateTests: XCTestCase {
  private func gcd(_ x: Int, _ y: Int) -> Int {
    y == 0 ? x : gcd(y, x % y)
  }

  // 空集合は除外。同じ値でも位置が違えば別の選択とする。
  private func ways(_ xs: [Int], _ accepts: (Int) -> Bool) -> Int {
    (1 << xs.count(where: accepts)) - 1
  }

  func testMaximumAndGCD() {
    let universe = [1, 2, 3, 4, 6]
    let phi = (1...6).map { d in (1...d).count { gcd($0, d) == 1 } }
    for n in 0...5 {
      for xs in universe.repeatedPermutations(ofCount: n) {
        let maxima = xs.reduceSubsets(0, max).dropFirst()
        let divisors = xs.reduceSubsets(0, gcd).dropFirst()
        var previous = 0
        var maximumSum = 0
        var exact = Array(repeating: 0, count: 7)
        var gcdSum = 0
        for t in 1...6 {
          let below = ways(xs) { $0 <= t }
          let divisible = ways(xs) { $0.isMultiple(of: t) }
          XCTAssertEqual(below - previous, maxima.count { $0 == t })
          XCTAssertEqual(divisible, divisors.count { $0.isMultiple(of: t) })
          maximumSum += t * (below - previous)
          exact[t] = divisible
          gcdSum += phi[t - 1] * divisible
          previous = below
        }
        for d in (1...6).reversed() {
          for multiple in stride(from: 2 * d, through: 6, by: d) {
            exact[d] -= exact[multiple]
          }
          XCTAssertEqual(exact[d], divisors.count { $0 == d })
        }
        XCTAssertEqual(maximumSum, maxima.reduce(0, +))
        XCTAssertEqual(gcdSum, divisors.reduce(0, +))
      }
    }
  }

  func testSumThresholdIsNotElementwise() {
    let xs = [2, 2]
    XCTAssertEqual(ways(xs) { $0 <= 3 }, 3)
    XCTAssertEqual(xs.reduceSubsets(0, +).dropFirst().count { $0 <= 3 }, 2)
  }
}
