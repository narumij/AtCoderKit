import AlgorithmsExtra
import XCTest

final class ResultCollectTests: XCTestCase {
  private enum Failure: Error { case invalid, overflow }
  private typealias Number = Result<Int, Failure>

  func testSuccess() {
    XCTAssertEqual([1, 2].resultCollect { x in Number.success(x) }, .success([1, 2]))
    XCTAssertEqual([Int]().resultCollect { x in Number.success(x) }, .success([]))
  }

  func testStopsAtFirstFailure() {
    let input = AnyIterator([1, 0, 3].makeIterator())
    let result = input.resultCollect { x -> Number in
      x == 0 ? .failure(.invalid) : .success(x)
    }
    XCTAssertEqual(result, .failure(.invalid))
    XCTAssertEqual(input.next(), 3)
  }

  func testIdentity() {
    let values: [Number] = [.success(1), .success(2)]
    XCTAssertEqual(values.resultCollect { $0 }, .success([1, 2]))
    XCTAssertEqual([Number]().resultCollect { $0 }, .success([]))
    XCTAssertEqual([Number.failure(.invalid), .failure(.overflow)].resultCollect { $0 },
                   .failure(.invalid))
    XCTAssertEqual([1, 2].resultCollect { Number.success(2 * $0) }, .success([2, 4]))
  }
}
