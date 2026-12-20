import AlgorithmsExtra
import XCTest

final class CompactReductionsTests: XCTestCase {
  func testNestedOptionalAndEmpty() {
    let path: [Int?]? = [1, 2].compactReductions(nil as Int?) { _, x in
      .some(x == 1 ? nil : x)
    }
    XCTAssertEqual(path, [nil, nil, 2])
    XCTAssertEqual([Int]().compactReductions(7, +), [7])
  }

  func testStopsAtNil() {
    let input = AnyIterator([1, 0, 3].makeIterator())
    XCTAssertNil(input.compactReductions(0) { $1 == 0 ? nil : $0 + $1 })
    XCTAssertEqual(input.next(), 3)
  }

  func testThrownError() {
    enum Failure: Error { case invalid }
    XCTAssertThrowsError(try [1].compactReductions(0) { _, _ in throw Failure.invalid })
  }
}
