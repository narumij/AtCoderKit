import CheatCoderKit
import XCTest

final class RangeTests: XCTestCase {
  func testStrides() {
    XCTAssertEqual(Array(3 ..<= 1), [])
    XCTAssertEqual(Array(1 ..<= 3), [1, 2, 3])
    XCTAssertEqual(Array(3 ..>= 1), [3, 2, 1])
    XCTAssertEqual(Array(3 ..> 1), [3, 2])
  }
}
