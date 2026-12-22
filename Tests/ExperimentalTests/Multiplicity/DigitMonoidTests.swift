import AlgorithmsAdvance
import AlgorithmsExtra
import AtCoder
import XCTest

final class DigitMonoidTests: XCTestCase {
  private struct Digits: Equatable, SegTreeOperator {
    let length: Int
    let scale: Int
    let polynomial: Int
    let sum: Int

    static var e: Self { Self(length: 0, scale: 1, polynomial: 0, sum: 0) }

    static func digit(_ d: Int) -> Self {
      Self(length: 1, scale: 5, polynomial: d, sum: d)
    }

    static func op(_ x: Self, _ y: Self) -> Self {
      Self(length: x.length + y.length, scale: x.scale * y.scale,
           polynomial: x.polynomial * y.scale + y.polynomial, sum: x.sum + y.sum)
    }

    var total: Int {
      guard length > 0 else { return 0 }
      return ((9 * polynomial - sum) << (length - 1)) / 8
    }
  }

  private func enumerate(_ digits: ArraySlice<Int>) -> Int {
    guard !digits.isEmpty else { return 0 }
    var result = 0
    for mask in 0..<(1 << (digits.count - 1)) {
      var term = digits.first!
      for (i, d) in digits.dropFirst().enumerated() {
        if mask & (1 << i) != 0 {
          result += term
          term = 0
        }
        term = 10 * term + d
      }
      result += term
    }
    return result
  }

  func testEqualTotalsNeedDifferentContinuations() {
    let a = [1, 5, 7].map(Digits.digit).reduce(.e, Digits.op)
    let b = [2, 1, 1].map(Digits.digit).reduce(.e, Digits.op)
    XCTAssertEqual(a.total, 250)
    XCTAssertEqual(a.total, b.total)
    XCTAssertEqual(Digits.op(a, .digit(1)).total - Digits.op(b, .digit(1)).total, 36)
  }

  func testEverySplitAndEveryRangeAfterEdits() {
    for n in 0...5 {
      for input in [1, 5, 9].repeatedPermutations(ofCount: n) {
        var digits = input
        var tree = SegTree<Digits>(digits.map(Digits.digit))
        let whole = digits.map(Digits.digit).reduce(.e, Digits.op)
        for i in 0...n {
          for j in i...n {
            let a = tree.prod(0, i), b = tree.prod(i, j), c = tree.prod(j, n)
            XCTAssertEqual(Digits.op(Digits.op(a, b), c), whole)
            XCTAssertEqual(Digits.op(a, Digits.op(b, c)), whole)
          }
        }
        for step in 0...n {
          if step > 0 {
            digits[step - 1] = 7
            tree.set(step - 1, .digit(7))
          }
          for i in 0...n {
            for j in i...n {
              XCTAssertEqual(tree.prod(i, j).total, enumerate(digits[i..<j]))
            }
          }
        }
      }
    }
  }
}
