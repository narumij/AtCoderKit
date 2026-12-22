import AlgorithmsExtra
import XCTest

final class MaybeTransduceTests: XCTestCase {
  func testBalance() {
    func step(_ balance: Int, _ delta: Int) -> (Int, Bool)? {
      let next = balance + delta
      return next < 0 ? nil : (next, next == 0)
    }
    let empty = [Int]().maybeTransduce(7, step)
    XCTAssertEqual(empty?.accumulator, 7)
    XCTAssertEqual(empty?.outputs, [])
    let success = [2, -2, 1].maybeTransduce(0, step)
    XCTAssertEqual(success?.accumulator, 1)
    XCTAssertEqual(success?.outputs, [false, true, false])
    let input = AnyIterator([1, -2, 3].makeIterator())
    XCTAssertNil(input.maybeTransduce(0, step))
    XCTAssertEqual(input.next(), 3)
  }

  func testNilOutputKeepsTheNextState() throws {
    let result = try XCTUnwrap([1, 2].maybeTransduce(0) { sum, x -> (Int, Int?)? in
      (sum + x, x == 1 ? nil : sum)
    })
    XCTAssertEqual(result.accumulator, 3)
    XCTAssertEqual(result.outputs, [nil, 1])
  }

  func testThrowStopsBeforeNextInput() {
    enum Failure: Error { case stop }
    let input = AnyIterator([1, 2, 3].makeIterator())
    XCTAssertThrowsError(try input.maybeTransduce(0) { state, x -> (Int, Int)? in
      if x == 2 { throw Failure.stop }
      return (state, x)
    }) { error in
      XCTAssertEqual(error as? Failure, .stop)
    }
    XCTAssertEqual(input.next(), 3)
  }
}
