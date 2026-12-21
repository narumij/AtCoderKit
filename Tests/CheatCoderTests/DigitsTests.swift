import CheatCoder
import XCTest

final class DigitsTests: XCTestCase {
  func testDigits() {
    XCTAssertEqual([Int](0, radix: 10), [0])
    XCTAssertEqual([Int](10, radix: 3, minimumWidth: 5), [0, 0, 1, 0, 1])
    XCTAssertEqual([Int](0xAF, radix: 16, minimumWidth: 1), [10, 15])
    XCTAssertEqual([Int](UInt8.max, radix: 256, minimumWidth: 2), [0, 255])
    XCTAssertEqual([Int](UInt64.max, radix: 2), Array(repeating: 1, count: 64))
  }

  func testDigitRepresentations() {
    XCTAssertEqual([Int](123, radix: 10), [1, 2, 3])
    XCTAssertEqual([Character](123, radix: 10), ["1", "2", "3"])
    XCTAssertEqual([UInt8](123, radix: 10), [49, 50, 51])
    XCTAssertEqual(String(5, radix: 2, minimumWidth: 10), "0000000101")
    XCTAssertEqual(String(123, radix: 10, minimumWidth: 1), "123")
    XCTAssertEqual([Character](0, radix: 10, minimumWidth: 2), ["0", "0"])
    XCTAssertEqual([UInt8](0xAF, radix: 16, minimumWidth: 3), [48, 97, 102])
  }
}
