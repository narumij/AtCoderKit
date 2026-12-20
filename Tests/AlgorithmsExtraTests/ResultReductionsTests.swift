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
}
