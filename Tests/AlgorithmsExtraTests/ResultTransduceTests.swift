import AtCoderKit
import XCTest

final class ResultTransduceTests: XCTestCase {
  private enum Failure: Error, Equatable { case deficit(Int) }

  func testBalance() throws {
    func step(_ balance: inout Int, _ delta: Int) -> Result<Bool, Failure> {
      balance += delta
      return balance < 0 ? .failure(.deficit(-balance)) : .success(balance == 0)
    }
    let empty = try [Int]().resultTransduce(7, step).get()
    XCTAssertEqual(empty.state, 7)
    XCTAssertEqual(empty.outputs, [])
    let success = try [2, -2, 1].resultTransduce(0, step).get()
    XCTAssertEqual(success.state, 1)
    XCTAssertEqual(success.outputs, [false, true, false])
    let input = AnyIterator([1, -2, 3].makeIterator())
    XCTAssertThrowsError(try input.resultTransduce(0, step).get()) { error in
      XCTAssertEqual(error as? Failure, .deficit(1))
    }
    XCTAssertEqual(input.next(), 3)
  }
}
