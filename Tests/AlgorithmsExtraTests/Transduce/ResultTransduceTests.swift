import AlgorithmsExtra
import XCTest

final class ResultTransduceTests: XCTestCase {
  private enum Failure: Error, Equatable { case deficit(Int) }

  func testBalance() throws {
    func step(_ balance: Int, _ delta: Int) -> Result<(Int, Bool), Failure> {
      let next = balance + delta
      return next < 0 ? .failure(.deficit(-next)) : .success((next, next == 0))
    }
    let empty = try [Int]().resultTransduce(7, step).get()
    XCTAssertEqual(empty.accumulator, 7)
    XCTAssertEqual(empty.outputs, [])
    let success = try [2, -2, 1].resultTransduce(0, step).get()
    XCTAssertEqual(success.accumulator, 1)
    XCTAssertEqual(success.outputs, [false, true, false])
    let input = AnyIterator([1, -2, 3].makeIterator())
    XCTAssertThrowsError(try input.resultTransduce(0, step).get()) { error in
      XCTAssertEqual(error as? Failure, .deficit(1))
    }
    XCTAssertEqual(input.next(), 3)
  }
}
