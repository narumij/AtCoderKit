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
        let sums = weights.reversed().reduceSubsets(0, +)
        let masksBySum = sums.indices.grouped { sums[$0] }
        for target in -n...2 * n {
          let paths = packings(weights, target: target)
          let masks = masksBySum[target, default: []]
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
        let enumerated = rest.lazy.flatReduce(start) { $0.appending($1) }.reduce(.zero, +)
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

extension ExpressionTests {
  // ARC061 C の追加実験。残りの桁をすべて処理した後の総和を、今の三つの値から求める。
  private struct Suffix: Equatable {
    let settled: Int
    let last: Int
    let count: Int

    func callAsFunction(_ group: Expressions) -> Int {
      settled * group.settled + last * group.last + count * group.count
    }

    // 三つの入力を一つずつ1にして、左側と同じ操作に通す。
    func usingForwardStep(_ digit: Int) -> Self {
      func coefficient(_ basis: Expressions) -> Int {
        self(basis.appending(digit).reduce(.zero, +))
      }
      return Self(
        settled: coefficient(Expressions(count: 0, settled: 1, last: 0)),
        last: coefficient(Expressions(count: 0, settled: 0, last: 1)),
        count: coefficient(Expressions(count: 1, settled: 0, last: 0))
      )
    }

    func prepending(_ digit: Int) -> Self {
      Self(settled: 2 * settled, last: settled + 10 * last, count: 2 * (count + digit * last))
    }
  }

  // 各隙間について [連結する式の総和, + を入れる式の総和] を返す。
  private func sumsByGap(_ digits: [Int]) -> [[Int]] {
    let start = Expressions(count: 1, settled: 0, last: digits[0])
    let rest = digits.dropFirst()
    let left = rest.reductions(start) { $0.appending($1).reduce(.zero, +) }
    let end = Suffix(settled: 1, last: 1, count: 0)
    let right = rest.reversed().reductions(end) { $0.usingForwardStep($1) }.reversed()
    return zip(zip(left, rest), right.dropFirst()).map { pair, finish in
      let (prefix, digit) = pair
      return prefix.appending(digit).map { finish($0) }
    }
  }

  func testSuffixCoefficientsFromForwardStep() {
    for digits in [1, 5, 9].repeatedPermutations(ofCount: 5) {
      var finish = Suffix(settled: 1, last: 1, count: 0)
      for digit in digits.reversed() {
        let calculated = finish.usingForwardStep(digit)
        finish = finish.prepending(digit)
        XCTAssertEqual(calculated, finish)
      }
    }
  }

  func testEveryGapAgainstAllExpressions() {
    XCTAssertEqual(sumsByGap([1, 2, 5]), [[142, 34], [151, 25]])
    for n in 1...6 {
      for digits in [1, 9].repeatedPermutations(ofCount: n) {
        var expected = Array(repeating: [0, 0], count: n - 1)
        for gaps in [0, 1].repeatedPermutations(ofCount: n - 1) {
          var text = String(digits[0])
          for gap in expected.indices {
            if gaps[gap] == 1 { text += "+" }
            text += String(digits[gap + 1])
          }
          let value = text.split(separator: "+").reduce(0) { $0 + Int($1)! }
          for gap in expected.indices { expected[gap][gaps[gap]] += value }
        }
        XCTAssertEqual(sumsByGap(digits), expected)
      }
    }
  }
}

extension ExpressionTests {
  // ARC061 C。各桁が全ての式で何倍されるかは桁数だけで決まる。
  private func coefficients(length n: Int) -> [Int] {
    precondition(n > 0)
    let count = 1 << (n - 1)
    // 右隣との間で区切ると1倍、つなぐと右隣の位の10倍。それぞれ半数ずつ。
    return (1..<n).reductions(count) { next, _ in count / 2 + 5 * next }.reversed()
  }

  func testDigitEdits() {
    let digits = [1, 2, 5]
    let weights = coefficients(length: digits.count)
    XCTAssertEqual(weights, [112, 22, 4])
    let total = zip(digits, weights).reduce(0) { $0 + $1.0 * $1.1 }
    XCTAssertEqual(total, 176)
    XCTAssertEqual(total + (7 - 2) * weights[1], 175 + (17 + 5) + (1 + 75) + (1 + 7 + 5))
  }

  func testSuccessiveEditsAgainstEnumeration() {
    for n in 1...6 {
      let weights = coefficients(length: n)
      for initial in [1, 9].repeatedPermutations(ofCount: n) {
        var digits = initial
        var total = zip(digits, weights).reduce(0) { $0 + $1.0 * $1.1 }
        for i in Array(digits.indices) + digits.indices.reversed() {
          let replacement = digits[i] == 5 ? initial[i] : 5
          total += (replacement - digits[i]) * weights[i]
          digits[i] = replacement
          let start = Expressions(count: 1, settled: 0, last: digits[0])
          let all = digits.dropFirst().lazy.flatReduce(start) { $0.appending($1) }
          XCTAssertEqual(total, all.reduce(0) { $0 + $1.total })
        }
      }
    }
  }
}
