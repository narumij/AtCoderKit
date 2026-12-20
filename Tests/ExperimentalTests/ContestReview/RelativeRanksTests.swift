import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import AtCoder
import XCTest

// 全体を q 等分したときの p 番目の区切りの直前。0 始まりで ceil(p * 総数 / q) - 1。
// 同じ段の各枝が同じ件数を持つ場合、残りの順位も同じ分母で表せる。
private func relativeDigits(_ widths: some Sequence<Int>, _ p: Int, _ q: Int) -> [Int]? {
  guard p > 0, p <= q else { return nil }
  return widths.compactTransduce(p) { carry, width in
    guard width > 0 else { return nil }
    let scaled = Int128(carry) * Int128(width) - 1
    let (digit, remainder) = scaled.quotientAndRemainder(dividingBy: Int128(q))
    carry = Int(remainder) + 1
    return Int(digit)
  }?.outputs
}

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
  func testRelativeDigitsAgainstEverySmallProduct() {
    for k in 0...4 {
      for widths in [1, 2, 3].repeatedPermutations(ofCount: k) {
        let count = widths.reduce(1, *)
        for q in 1...9 {
          for p in 1...q {
            let rank = (p * count - 1) / q
            XCTAssertEqual(relativeDigits(widths, p, q), unrankProduct(widths, at: rank))
          }
        }
      }
    }
    XCTAssertNil(relativeDigits([1, 0], 1, 1))
    XCTAssertNil(relativeDigits([], 0, 1))
    XCTAssertNil(relativeDigits([2], 2, 1))
    XCTAssertEqual(relativeDigits([Int.max, Int.max], Int.max, Int.max), [Int.max - 1, Int.max - 1])
  }

  // ARC047 C。各段の残り候補で何番目かを、未使用の値に戻す。
  private func word(_ n: Int, _ k: Int) -> [Int] {
    let digits = relativeDigits((1...n).reversed(), 1, k)!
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
