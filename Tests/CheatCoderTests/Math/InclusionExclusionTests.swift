import AtCoderKit
import CheatCoder
import XCTest

final class InclusionExclusionTests: XCTestCase {
  func test_inclusionExclusionCountsMultiplesOnce() {
    XCTAssertEqual([2, 3, 5].inclusionExclusion { 30 / $0.reduce(1, *) }, 22)
    XCTAssertEqual([Int]().inclusionExclusion { _ in XCTFail(); return 0 }, 0)
  }
}
