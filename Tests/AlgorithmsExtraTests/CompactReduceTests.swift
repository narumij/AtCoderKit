import AlgorithmsExtra
import XCTest

final class CompactReduceTests: XCTestCase {
  func testFold() {
    XCTAssertEqual([Int]().compactReduce(7, +), 7)
    XCTAssertEqual([1, 2, 3].compactReduce(0, +), 6)
    XCTAssertNil([Int.max, 2, 0].compactReduce(1) {
      let (value, overflow) = $0.multipliedReportingOverflow(by: $1)
      return overflow ? nil : value
    })
  }

  func testStopsAtNil() {
    let input = AnyIterator([1, 0, 3].makeIterator())
    XCTAssertNil(input.compactReduce(0) { $1 == 0 ? nil : $0 + $1 })
    XCTAssertEqual(input.next(), 3)
  }
}
