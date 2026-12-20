import AtCoderKit
import XCTest

final class CompactTransduceTests: XCTestCase {
  func testBalance() {
    func step(_ balance: inout Int, _ delta: Int) -> Bool? {
      balance += delta
      return balance < 0 ? nil : balance == 0
    }
    let empty = [Int]().compactTransduce(7, step)
    XCTAssertEqual(empty?.state, 7)
    XCTAssertEqual(empty?.outputs, [])
    let success = [2, -2, 1].compactTransduce(0, step)
    XCTAssertEqual(success?.state, 1)
    XCTAssertEqual(success?.outputs, [false, true, false])
    let input = AnyIterator([1, -2, 3].makeIterator())
    XCTAssertNil(input.compactTransduce(0, step))
    XCTAssertEqual(input.next(), 3)
  }

  func testThrowStopsBeforeNextInput() {
    enum Failure: Error { case stop }
    let input = AnyIterator([1, 2, 3].makeIterator())
    XCTAssertThrowsError(try input.compactTransduce(0) { _, x -> Int? in
      if x == 2 { throw Failure.stop }
      return x
    }) { error in
      XCTAssertEqual(error as? Failure, .stop)
    }
    XCTAssertEqual(input.next(), 3)
  }
}
