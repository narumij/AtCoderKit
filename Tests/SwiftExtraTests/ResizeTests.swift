@testable import SwiftExtra
import XCTest

final class ResizeTests: XCTestCase {

  func test_resizeAndResizedMatchForEveryLength() {
    for count in 0...12 {
      let original = Array(1..<(count + 1))
      for n in 0...12 {
        let expected = (0..<n).map { $0 < count ? original[$0] : -1 }
        var values = original
        values.resize(n, -1)
        XCTAssertEqual(values, expected)
        XCTAssertEqual(original.resized(n, -1), expected)
      }
    }
  }

  func test_resizeSliceWithNonzeroStartIndex() {
    var slice = [99, 1, 2, 3].dropFirst()
    slice.resize(2)
    XCTAssertEqual(Array(slice), [1, 2])
    slice.resize(4)
    XCTAssertEqual(Array(slice), [1, 2, 0, 0])
    XCTAssertEqual(slice.startIndex, 1)
  }

  func test_resizedPadsWithZeroOrAnExplicitValue() {
    XCTAssertEqual((1...3).resized(5), [1, 2, 3, 0, 0])
    XCTAssertEqual(["a"].resized(3, "b"), ["a", "b", "b"])
    XCTAssertEqual((1...).resized(3), [1, 2, 3])
  }
}
