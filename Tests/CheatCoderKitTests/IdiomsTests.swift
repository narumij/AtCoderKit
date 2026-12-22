import CheatCoderKit
import XCTest

final class IdiomsTests: XCTestCase {
  func testModulus() {
    XCTAssertEqual(MOD_998_244_353, 998_244_353)
  }

  func testYes() {
    XCTAssertEqual(Yes(true), "Yes")
    XCTAssertEqual(Yes(false), "No")
  }
}
