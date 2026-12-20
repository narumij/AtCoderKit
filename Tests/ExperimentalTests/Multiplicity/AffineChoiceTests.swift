import AlgorithmsAdvance
import AlgorithmsExtra
import AtCoder
import XCTest

final class AffineChoiceTests: XCTestCase {
  // 各経路の x ↦ ax + b を、件数と係数の総和に射影する。
  private struct Summary: Equatable, SegTreeOperator {
    let count: Int
    let a: Int
    let b: Int

    static var e: Self { Self(count: 1, a: 1, b: 0) }

    static func op(_ left: Self, _ right: Self) -> Self {
      Self(count: left.count * right.count, a: left.a * right.a,
           b: left.b * right.a + left.count * right.b)
    }

    func total(from x: Int) -> Int { a * x + b }
  }

  private typealias Step = (a: Int, b: Int)

  private func summary(_ axis: [Step]) -> Summary {
    Summary(count: axis.count, a: axis.map { $0.a }.reduce(0, +),
            b: axis.map { $0.b }.reduce(0, +))
  }

  func testAllCuts() {
    let choices: [[Step]] = [[], [(1, 1), (2, 0)], [(0, 3)], [(-1, 1), (-1, 1)]]
    for n in 0...4 {
      for axes in choices.repeatedPermutations(ofCount: n) {
        let tree = SegTree<Summary>(axes.map(summary))
        let whole = tree.prod(0, n)
        for x in [-2, 0, 1] {
          let values = axes.productReduce(x) { v, f in f.a * v + f.b }
          let sum = values.reduce(0, +)
          XCTAssertEqual(whole.count, values.count)
          XCTAssertEqual(whole.total(from: x), sum)
          let layers = axes.frontierReductions(x, unit: 1) { v, axis in
            axis.map { $0.a * v + $0.b }
          }
          for (i, layer) in layers.enumerated() {
            let suffix = tree.prod(i, n)
            XCTAssertEqual(Summary.op(tree.prod(0, i), suffix), whole)
            XCTAssertEqual(layer.reduce(0) { $0 + $1.value * suffix.total(from: $1.key) }, sum)
          }
        }
      }
    }
  }

  func testWhichInformationCanBeDiscarded() {
    // 総和が同じでも、1 を足すと件数の差が現れる。
    let one = summary([(0, 2)])
    let two = summary([(0, 1), (0, 1)])
    let inc = summary([(1, 1)])
    XCTAssertEqual(one.b, two.b)
    XCTAssertNotEqual(Summary.op(one, inc).b, Summary.op(two, inc).b)
    // 件数と総和が同じでも、二乗和は決まらない。
    XCTAssertEqual(two, summary([(0, 0), (0, 2)]))
    func squares(_ xs: [Int]) -> Int { xs.reduce(0) { $0 + $1 * $1 } }
    XCTAssertNotEqual(squares([1, 1]), squares([0, 2]))
  }
}
