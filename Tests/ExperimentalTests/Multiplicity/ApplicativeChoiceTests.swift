import AlgorithmsAdvance
import Algorithms
import AlgorithmsExtra
import XCTest

final class ApplicativeChoiceTests: XCTestCase {
  private typealias Step = (Int) -> Int

  private func apply(_ fs: [Step], _ xs: [Int]) -> [Int] {
    product(fs, xs).map { f, x in f(x) }
  }

  func testListApplicationLaws() {
    let inc: Step = { $0 + 1 }
    let twice: Step = { $0 * 2 }
    let families: [[Step]] = [[], [inc], [twice, inc], [inc, inc]]
    for fs in families {
      for x in -2...2 {
        XCTAssertEqual(apply(fs, [x]), fs.map { $0(x) })
        for f in fs {
          XCTAssertEqual(apply([f], [x]), [f(x)])
        }
      }
      for xs in [[], [1], [2, 1, 2]] {
        XCTAssertEqual(apply([{ $0 }], xs), xs)
        for gs in families {
          let composed: [Step] = product(fs, gs).map { f, g in { x in f(g(x)) } }
          XCTAssertEqual(apply(composed, xs), apply(fs, apply(gs, xs)))
        }
      }
    }
  }

  // 値は途中で決まるが、選べる操作は先に並べられる。
  func testIndependentInstructions() {
    let steps: [Step] = [{ $0 + 1 }, { $0 * 2 }]
    for n in 0...6 {
      let axes = Array(repeating: steps, count: n)
      let prefixes = Array(axes.productReductions(1) { x, f in f(x) })
      for depth in 0...n {
        let states = (0..<depth).lazy.flatReduce(1) { x, _ in [x + 1, x * 2] }
        XCTAssertEqual(prefixes[depth], Array(states))
      }
      for cut in 0...n {
        let left = axes.prefix(cut).productReduce(1) { x, f in f(x) }
        let identity: Step = { $0 }
        let right = axes.dropFirst(cut).productReduce(identity) { f, g in { x in g(f(x)) } }
        let joined = product(left, right).map { x, f in f(x) }
        XCTAssertEqual(joined, prefixes[n])
      }
    }
  }

  func testVariableBranchCount() {
    let states = (0..<2).lazy.flatReduce(2) { x, _ in x.isMultiple(of: 2) ? [x + 1, x * 2] : [x + 1] }
    XCTAssertEqual(Array(states), [4, 5, 8])
    let padded = [[0, 1], [0, 1]].productReduce(2) { x, i in
      i == 0 || !x.isMultiple(of: 2) ? x + 1 : x * 2
    }
    XCTAssertEqual(padded, [4, 4, 5, 8])
  }
}
