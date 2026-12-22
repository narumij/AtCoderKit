import CheatCoder
import XCTest

final class SearchTests: XCTestCase {
  @available(*, deprecated)
  func test_boundsDistinguishEqualValues() {
    let values = [1, 2, 2, 4]
    XCTAssertEqual(values.下限境界(2), 1)
    XCTAssertEqual(values.上限境界(2), 3)
    XCTAssertEqual(values.下限境界(5), values.endIndex)
  }

  @available(*, deprecated)
  func test_firstSatisfyingIndex() {
    let values = 2..<10
    XCTAssertEqual(values.答えで二分探索 { $0 * $0 >= 30 }, 6)
    XCTAssertEqual(values.答えで二分探索 { $0 > 10 }, values.endIndex)
  }
}
