import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class EffectReductionsTests: XCTestCase {
  private enum Failure: Error, Equatable { case missing(Int) }

  // Swift Algorithms 1.2.1 の先読みを比較する。ライブラリの将来の動作を規定しない。
  func testInputConsumption() {
    func input() -> AnyIterator<Int> { AnyIterator([1, 0, 9, 8].makeIterator()) }
    func step(_ x: Int, _ y: Int) -> Int? { y == 0 ? nil : x + y }

    let direct = input()
    XCTAssertNil(direct.maybeReductions(0, step))
    XCTAssertEqual(direct.next(), 9)

    let checked = input()
    let result = checked.resultReductions(0) { x, y -> Result<Int, Failure> in
      y == 0 ? .failure(.missing(1)) : .success(x + y)
    }
    XCTAssertEqual(result, .failure(.missing(1)))
    XCTAssertEqual(checked.next(), 9)

    let composed = input()
    let states = composed.lazy.reductions(Optional(0)) { state, x in
      state.flatMap { step($0, x) }
    }
    XCTAssertNil(states.maybeCollect { $0 })
    XCTAssertEqual(composed.next(), 8)
  }

  private func multiply(_ a: Int, _ b: Int) -> Int? {
    let (p, overflow) = a.multipliedReportingOverflow(by: b)
    return overflow ? nil : p
  }

  func testSuffixCounts() {
    for n in 0...5 {
      for widths in [1, 2, 3].repeatedPermutations(ofCount: n) {
        let sizes = widths.reversed().maybeReductions(1, multiply)
        XCTAssertEqual(sizes, (0...n).map { widths.suffix($0).reduce(1, *) })
        let ranked = rankedProduct(widths)!
        let total = sizes!.last!
        XCTAssertNotNil(ranked.unrank(total - 1))
        XCTAssertNil(ranked.unrank(total))
      }
    }
    for n in 0...22 {
      for k in 0...n {
        let sizes = (n - k..<n).maybeReductions(1) { multiply($0, $1 + 1) }
        let ranked = rankedPermutations(of: n, taking: k)
        XCTAssertEqual(sizes == nil, ranked == nil)
        if let total = sizes?.last {
          XCTAssertNotNil(ranked?.unrank(total - 1))
          XCTAssertNil(ranked?.unrank(total))
        }
      }
    }
    // 直積の空軸を先に扱わないと、空集合と桁あふれを混同する。
    let widths = [0, 2, Int.max]
    XCTAssertNil(widths.reversed().maybeReductions(1, multiply))
    XCTAssertNotNil(rankedProduct(widths))
    XCTAssertNil(rankedProduct(widths)?.unrank(0))
  }
}
