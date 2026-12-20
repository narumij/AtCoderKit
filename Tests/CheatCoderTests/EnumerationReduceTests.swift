@testable import CheatCoder
import XCTest

final class EnumerationReduceTests: XCTestCase {
  func testSubsetTotalsInMaskOrder() {
    XCTAssertEqual([3, 2, 3].部分集合集計(0, +), [0, 3, 2, 5, 3, 6, 5, 8])
  }

  func testCombinationTotalsInIndexOrder() {
    XCTAssertEqual(Array([3, 2, 3].組合せ集計(ofCount: 2, 0, +)), [5, 6, 5])
  }
}
