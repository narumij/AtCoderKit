import Algorithms
import AlgorithmsExtra
import XCTest

final class ResultReductionsTests: XCTestCase {
  private enum Failure: Error { case invalid, overflow }
  private typealias Number = Result<Int, Failure>

  func testSuccess() {
    XCTAssertEqual([1, 2].resultReductions(7) { sum, x in Number.success(sum + x) }, .success([7, 8, 10]))
    XCTAssertEqual([Int]().resultReductions(7) { sum, x in Number.success(sum + x) }, .success([7]))
  }

  func testStopsAtFirstFailure() {
    let input = AnyIterator([1, 0, 3].makeIterator())
    let result = input.resultReductions(7) { sum, x -> Number in
      x == 0 ? .failure(.invalid) : .success(sum + x)
    }
    XCTAssertEqual(result, .failure(.invalid))
    XCTAssertEqual(input.next(), 3)
  }

  func testWithoutInitialValue() {
    for xs in [[], [10], [10, 3, 2]] {
      let expected = xs.reductions(-)
      XCTAssertEqual(xs.resultReductions { Number.success($0 - $1) }, .success(expected))
    }
    let input = AnyIterator([1, 0, 3].makeIterator())
    XCTAssertEqual(input.resultReductions { _, _ in Number.failure(.invalid) }, .failure(.invalid))
    XCTAssertEqual(input.next(), 3)
  }
}
