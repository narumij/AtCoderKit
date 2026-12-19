import XCTest

final class CandidateTests: XCTestCase {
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

  func testPerimeter() {
    func ring(_ h: Int, _ w: Int) -> [Int] {
      perimeterCoordinates(height: h, width: w).map { $0.row * w + $0.column }
    }
    XCTAssertEqual(ring(3, 4), [0, 1, 2, 3, 7, 11, 10, 9, 8, 4])
    XCTAssertEqual(ring(1, 4), [0, 1, 2, 3])
    XCTAssertEqual(ring(4, 1), [0, 1, 2, 3])
    XCTAssertEqual(ring(1, 1), [0])
    XCTAssertEqual(ring(0, 4), [])
    XCTAssertEqual(ring(4, 0), [])
  }
}
