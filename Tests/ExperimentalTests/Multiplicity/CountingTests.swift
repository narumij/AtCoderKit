import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

// 小さい入力の検算用。剰余を取らずに各内訳を比較する。
final class CountingTests: XCTestCase {
  private func choose(_ n: Int, _ k: Int) -> Int {
    (0..<k).reduce(1) { $0 * (n - $1) / ($1 + 1) }
  }

  // ARC116 C。同じ値の連続を縮めた列を直接作り、切れ目の選び方を数える。
  private func chains(length: Int, limit: Int) -> [[Int]: Int] {
    var result: [[Int]: Int] = [:]
    func visit(_ chain: [Int], endingAt x: Int) {
      result[chain] = choose(length - 1, chain.count - 1)
      if chain.count == length { return }
      for y in stride(from: 2 * x, through: limit, by: x) {
        visit(chain + [y], endingAt: y)
      }
    }
    for x in 1...limit { visit([x], endingAt: x) }
    return result
  }

  // 同じ問題で末尾だけを固定する。各素因数の指数を初項と隣接項の比に配る。
  private func count(length: Int, endingAt x: Int) -> Int {
    var rest = x
    var ways = 1
    var p = 2
    while p <= rest / p {
      var e = 0
      while rest % p == 0 {
        rest /= p
        e += 1
      }
      ways *= choose(length + e - 1, e)
      p += 1
    }
    return rest == 1 ? ways : ways * length
  }

  func testARC116C() {
    for n in 1...5 {
      for m in 1...8 {
        var expected: [[Int]: Int] = [:]
        for a in (1...m).repeatedPermutations(ofCount: n) {
          guard a.adjacentPairs().allSatisfy({ $1 % $0 == 0 }) else { continue }
          expected[a.chunked(on: { $0 }).map { $0.0 }, default: 0] += 1
        }
        let actual = chains(length: n, limit: m)
        XCTAssertEqual(actual, expected)
        for x in 1...m {
          let ways = actual.filter { $0.key.last == x }.values.reduce(0, +)
          XCTAssertEqual(ways, count(length: n, endingAt: x))
        }
      }
    }
  }

  // AGC028 B。i を消す時点で j の重さも加算される回数を数える。
  func testAGC028B() {
    for n in 1...7 {
      var hits = Array(repeating: Array(repeating: 0, count: n), count: n)
      for order in (0..<n).permutations() {
        var alive = Array(repeating: true, count: n)
        for i in order {
          var left = i
          var right = i
          while left > 0 && alive[left - 1] { left -= 1 }
          while right + 1 < n && alive[right + 1] { right += 1 }
          for j in left...right { hits[i][j] += 1 }
          alive[i] = false
        }
      }
      // i と j の間（両端を含む）で最初に消えるのが i ならよい。
      let orders = (1...n).reduce(1, *)
      for i in 0..<n {
        for j in 0..<n {
          XCTAssertEqual(hits[i][j], orders / (abs(i - j) + 1))
        }
      }
    }
  }

  // AGC038 C。GCD が同じでも LCM は異なる。件数の代わりに積の和を残す。
  private func productsByGCD(_ a: [Int]) -> [Int] {
    let m = a.max()!
    var frequencies = Array(repeating: 0, count: m + 1)
    for x in a { frequencies[x] += 1 }
    var sums = Array(repeating: 0, count: m + 1)
    for d in (1...m).reversed() {
      var total = 0
      var squares = 0
      for x in stride(from: d, through: m, by: d) {
        total += frequencies[x] * x
        squares += frequencies[x] * x * x
      }
      sums[d] = (total * total - squares) / 2
      for x in stride(from: d * 2, through: m, by: d) {
        sums[d] -= sums[x]
      }
    }
    return sums
  }

  func testAGC038C() {
    for a in (1...6).repeatedPermutations(ofCount: 4) {
      var expected = Array(repeating: 0, count: a.max()! + 1)
      for i in a.indices {
        for j in (i + 1)..<a.count {
          let x = a[i], y = a[j]
          let d = (1...min(x, y)).last { x % $0 == 0 && y % $0 == 0 }!
          expected[d] += x / d * y
        }
      }
      let sums = productsByGCD(a)
      for d in 1..<sums.count {
        XCTAssertEqual(sums[d], expected[d] * d)
      }
    }
  }
}
