@testable import CheatCoder
import XCTest

final class SearchTests: XCTestCase {

  func test_lisIsStrictAndAllowsGaps() {
    XCTAssertEqual([3, 1, 2, 2, 4].lisLength(), 3)
    XCTAssertEqual([2, 2, 2].lisLength(), 1)
    XCTAssertEqual([Int]().lisLength(), 0)
  }
}
