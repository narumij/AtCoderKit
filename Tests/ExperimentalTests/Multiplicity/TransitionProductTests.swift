import AlgorithmsAdvance
import AlgorithmsExtra
import AtCoder
import XCTest

final class TransitionProductTests: XCTestCase {
  // 行は入口、列は出口。各桁を使わないか、二進数の末尾につないで 3 で割った余りを調べる。
  private struct Transfer: Equatable, SegTreeOperator {
    let rows: [[Int]]

    init(_ step: (Int) -> [Int]) {
      rows = (0..<3).map { start in
        step(start).reduce(into: [0, 0, 0]) { $0[$1] += 1 }
      }
    }

    private init(rows: [[Int]]) { self.rows = rows }

    static var e: Self { Self { [$0] } }

    static func digit(_ bit: Int) -> Self {
      Self { [$0, (2 * $0 + bit) % 3] }
    }

    static func op(_ a: Self, _ b: Self) -> Self {
      var result = Array(repeating: [0, 0, 0], count: 3)
      for i in 0..<3 {
        for k in 0..<3 where a.rows[i][k] != 0 {
          for j in 0..<3 {
            result[i][j] += a.rows[i][k] * b.rows[k][j]
          }
        }
      }
      return Self(rows: result)
    }
  }

  func testEveryRangeAndEntryAfterUpdates() {
    for n in 0...5 {
      for input in [0, 1].repeatedPermutations(ofCount: n) {
        var bits = input
        var tree = SegTree<Transfer>(input.map(Transfer.digit))
        for edit in 0...n {
          if edit > 0 {
            bits[edit - 1] ^= 1
            tree.set(edit - 1, .digit(bits[edit - 1]))
          }
          for i in 0...n {
            let rows = (i...n).map { tree.prod(i, $0).rows }
            for start in 0..<3 {
              let numbers = bits[i...].reduceSubsets(start) { 2 * $0 + $1 }
              let layers = bits[i...].frontierReductions(start, unit: 1) {
                [$0, (2 * $0 + $1) % 3]
              }
              var expected = [0, 0, 0]
              var processed = 0
              for (length, counts) in layers.enumerated() {
                // 先頭 length 桁だけを使う部分集合は先頭 2^length 件。
                let end = 1 << length
                for value in numbers[processed..<end] { expected[value % 3] += 1 }
                processed = end
                let row = rows[length]
                XCTAssertEqual(row[start], expected)
                XCTAssertEqual(row[start], (0..<3).map { counts[$0, default: 0] })
              }
              XCTAssertEqual(processed, numbers.count)
            }
          }
        }
      }
    }
  }

  func testReorderingDependsOnTheTransition() {
    let zero = Transfer.digit(0), one = Transfer.digit(1)
    XCTAssertEqual(Transfer.op(zero, one).rows[0], [2, 2, 0])
    XCTAssertEqual(Transfer.op(one, zero).rows[0], [2, 1, 1])
    let steps = (0..<3).map { x in Transfer { [$0, ($0 + x) % 3] } }
    for a in steps {
      for b in steps {
        XCTAssertEqual(Transfer.op(a, b), Transfer.op(b, a))
      }
    }
  }

  func testAResultForOneStartCannotStandInForATransition() {
    let a = Transfer.op(.digit(0), .digit(1))
    let b = Transfer.op(.digit(1), .digit(1))
    XCTAssertEqual(a.rows[0], b.rows[0])
    let prefix = Transfer.digit(1)
    XCTAssertEqual(Transfer.op(prefix, a).rows[0], [3, 3, 2])
    XCTAssertEqual(Transfer.op(prefix, b).rows[0], [4, 4, 0])
  }
}
