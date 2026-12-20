import AlgorithmsExtra
import XCTest

final class MaybeReduceTests: XCTestCase {
  func testFold() {
    XCTAssertEqual([Int]().maybeReduce(7, +), 7)
    XCTAssertEqual([1, 2, 3].maybeReduce(0, +), 6)
    XCTAssertNil([Int.max, 2, 0].maybeReduce(1) {
      let (value, overflow) = $0.multipliedReportingOverflow(by: $1)
      return overflow ? nil : value
    })
  }

  func testStopsAtNil() {
    let input = AnyIterator([1, 0, 3].makeIterator())
    XCTAssertNil(input.maybeReduce(0) { $1 == 0 ? nil : $0 + $1 })
    XCTAssertEqual(input.next(), 3)
  }
}
