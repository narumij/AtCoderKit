import CheatCoder
import XCTest

final class SequenceDPTests: XCTestCase {
  func test_lisIsStrictAndAllowsGaps() {
    XCTAssertEqual([3, 1, 2, 2, 4].lisLength(), 3)
    XCTAssertEqual([2, 2, 2].lisLength(), 1)
    XCTAssertEqual([Int]().lisLength(), 0)
  }

  func test_lcsLength() {
    XCTAssertEqual("abcde".lcsLength("ace"), 3)
    XCTAssertEqual([1, 2, 1].lcsLength([1, 1, 2]), 2)
    XCTAssertEqual("".lcsLength("abc"), 0)
  }

  func test_editDistance() {
    XCTAssertEqual("kitten".editDistance(to: "sitting"), 3)
    XCTAssertEqual("".editDistance(to: "abc"), 3)
    XCTAssertEqual([1, 2].editDistance(to: []), 2)
    XCTAssertEqual("abc".editDistance(to: "abc"), 0)
  }
}
