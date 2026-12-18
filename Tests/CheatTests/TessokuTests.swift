import XCTest

final class TessokuTests: XCTestCase {
  func test_imos() {
    XCTAssertEqual(imos([0..<2, 1..<3, 2..<2], count: 3), [1, 2, 1])
    XCTAssertEqual(imos([], count: 0), [])
  }

  func test_imos2D() {
    let rectangles = [(0..<2, 1..<3), (1..<2, 0..<2), (0..<0, 0..<3)]
    XCTAssertEqual(imos(rectangles, height: 2, width: 3), [[0, 1, 1], [1, 2, 1]])
    XCTAssertEqual(imos([], height: 2, width: 0), [[], []])
  }

  func test_maximumOutsideRange() {
    let best = [-3, -1, -5].maximumOutsideRange()
    XCTAssertEqual(best(1..<2), -3)
    XCTAssertEqual(best(0..<2), -5)
    XCTAssertEqual(best(1..<3), -3)
    XCTAssertEqual(best(1..<1), -1)
    XCTAssertNil(best(0..<3))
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
