import SwiftExtra
import XCTest

final class TransposedTests: XCTestCase {

  func test_emptyInputOrEmptyRowHasNoColumns() {
    XCTAssertEqual([[Int]]().transposed(), [])
    XCTAssertEqual([[1, 2], [], [3]].transposed(), [])
  }

  func test_stopsAtShortestRow() {
    let rows = [[1, 2, 3], [4, 5], [6, 7, 8, 9]]
    XCTAssertEqual(rows.transposed(), [[1, 4, 6], [2, 5, 7]])
  }

  func test_eachRowCanBeASinglePassSequence() {
    let rows = [AnyIterator((1...3).makeIterator()), AnyIterator((4...6).makeIterator())]
    XCTAssertEqual(rows.transposed(), [[1, 4], [2, 5], [3, 6]])
  }

  func test_doesNotAdvanceLaterRowsAfterAnEarlierRowEnds() {
    let last = AnyIterator((4...6).makeIterator())
    let rows = [AnyIterator((1...1).makeIterator()), last]
    XCTAssertEqual(rows.transposed(), [[1, 4]])
    XCTAssertEqual(last.next(), 5)
  }

  func test_nilElementDoesNotEndARow() {
    let rows: [[Int?]] = [[nil, 1, 2], [3, nil]]
    XCTAssertEqual(rows.transposed(), [[nil, 3], [1, nil]])
    XCTAssertEqual([[nil, 1], [2], [3, 4]].transposed(), [[nil, 2, 3]])
  }
}
