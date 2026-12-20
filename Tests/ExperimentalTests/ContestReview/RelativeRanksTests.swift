import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import AtCoder
import XCTest

private enum Sum: SegTreeOperator {
  static var e: Int { 0 }
  static func op(_ x: Int, _ y: Int) -> Int { x + y }
}

// 残っている位置のうち、0 始まりで rank 番目を選ぶ。
private extension SegTree where _S_op_e_ == Sum {
  func select(_ rank: Int) -> Int? {
    guard rank >= 0, rank < all_prod() else { return nil }
    return max_right(0) { $0 <= rank }
  }

  mutating func take(_ rank: Int) -> Int? {
    guard let x = select(rank) else { return nil }
    set(x, 0)
    return x
  }
}

final class RelativeRanksTests: XCTestCase {
  // ARC047 C。各段の残り候補で何番目かを、未使用の値に戻す。
  private func word(_ n: Int, _ k: Int) -> [Int] {
    let digits = productQuantile((1...n).reversed(), numerator: 1, denominator: k)!
    var available = SegTree<Sum>(Array(repeating: 1, count: n))
    return digits.map { available.take($0)! + 1 }
  }

  func testFactorialFraction() {
    for n in 1...9 {
      let total = (1...n).reduce(1, *)
      for k in 1...n {
        let row = word(n, k)
        XCTAssertEqual(rankPermutation(of: n, positions: row.map { $0 - 1 }), total / k - 1)
      }
    }
    // k = n なら先頭が 1 の最後の順列。
    let n = 100_000
    XCTAssertEqual(word(n, n), [1] + (2...n).reversed())
  }

  // ABC234 D と ARC033 C。値は 0 始まりにそろえる。
  func testPrefixKthAndDeletion() {
    for row in (0..<5).permutations() {
      var live = SegTree<Sum>(row.count)
      for (i, x) in row.enumerated() {
        live.set(x, 1)
        let expected = row.prefix(i + 1).sorted(by: >)
        for k in 1...expected.count {
          XCTAssertEqual(live.select(i + 1 - k), expected[k - 1])
        }
      }
      for x in row {
        let rank = live.prod(0, x)
        XCTAssertEqual(live.take(rank), x)
        XCTAssertNil(live.select(live.all_prod()))
      }
    }
  }

  // ARC160 A。最初に変わる位置ごとに、元より小さい枝と大きい枝を両端から取り除く。
  private func reversal(_ a: [Int], at rank: Int) -> [Int] {
    var left = rank
    var right = a.count * (a.count + 1) / 2 - 1 - rank
    var remaining = SegTree<Sum>(Array(repeating: 1, count: a.count))
    for (i, x) in a.enumerated() {
      remaining.set(x, 0)
      let smaller = remaining.prod(0, x)
      let larger = remaining.all_prod() - smaller
      if left < smaller || right < larger {
        let digit = left < smaller ? left : remaining.all_prod() - 1 - right
        let y = remaining.select(digit)!
        let j = a.firstIndex(of: y)!
        var result = a
        result[i...j].reverse()
        return result
      }
      left -= smaller
      right -= larger
    }
    return a
  }

  func testReversalsAgainstSortedIntervals() {
    for n in 1...5 {
      for row in (0..<n).permutations() {
        var expected: [[Int]] = []
        for i in row.indices {
          for j in i..<n {
            var changed = row
            changed[i...j].reverse()
            expected.append(changed)
          }
        }
        expected.sort { $0.lexicographicallyPrecedes($1) }
        for (rank, answer) in expected.enumerated() {
          XCTAssertEqual(reversal(row, at: rank), answer)
        }
      }
    }
  }
}
