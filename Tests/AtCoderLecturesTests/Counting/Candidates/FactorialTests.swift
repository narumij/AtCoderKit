import XCTest

final class FactorialTests: XCTestCase {
  @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
  func testFactorialTable() {
    XCTAssertEqual(factorial(0), 1)
    var expected: Int128 = 1
    for n in 1...33 {
      expected *= Int128(n)
      XCTAssertEqual(factorial(n), expected)
    }
    XCTAssertEqual(factorial(33), 8683317618811886495518194401280000000)
  }
}
