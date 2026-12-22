import Algorithms
import AlgorithmsExtra
import XCTest

final class MaybeReductionsTests: XCTestCase {
  func testNestedOptionalAndEmpty() {
    let path: [Int?]? = [1, 2].maybeReductions(nil as Int?) { _, x in
      .some(x == 1 ? nil : x)
    }
    XCTAssertEqual(path, [nil, nil, 2])
    XCTAssertEqual([Int]().maybeReductions(7, +), [7])
  }

  func testStopsAtNil() {
    let input = AnyIterator([1, 0, 3].makeIterator())
    XCTAssertNil(input.maybeReductions(0) { $1 == 0 ? nil : $0 + $1 })
    XCTAssertEqual(input.next(), 3)
  }

  func testThrownError() {
    enum Failure: Error { case invalid }
    XCTAssertThrowsError(try [1].maybeReductions(0) { _, _ in throw Failure.invalid })
  }

  func testWithoutInitialValue() {
    for xs in [[], [10], [10, 3, 2]] {
      let expected = xs.reductions(-)
      XCTAssertEqual(xs.maybeReductions(-), expected)
    }
    let input = AnyIterator([1, 0, 3].makeIterator())
    XCTAssertNil(input.maybeReductions { _, _ in nil })
    XCTAssertEqual(input.next(), 3)
  }
}
