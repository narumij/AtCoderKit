import XCTest

final class AlphabetTests: XCTestCase {
  func testAlphabet() {
    for (i, c) in "ABCDEFGHIJKLMNOPQRSTUVWXYZ".enumerated() {
      XCTAssertEqual(Character(alphabetIndex: i, uppercase: true), c)
      XCTAssertEqual(c.alphabetIndex, i)
    }
    for (i, c) in "abcdefghijklmnopqrstuvwxyz".enumerated() {
      XCTAssertEqual(Character(alphabetIndex: i, uppercase: false), c)
      XCTAssertEqual(c.alphabetIndex, i)
    }
    XCTAssertNil(Character(alphabetIndex: -1, uppercase: false))
    XCTAssertNil(Character(alphabetIndex: 26, uppercase: true))
    XCTAssertNil(Character(".").alphabetIndex)
    XCTAssertNil(Character("Ａ").alphabetIndex)
  }
}
