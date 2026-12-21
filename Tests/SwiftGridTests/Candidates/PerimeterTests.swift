import XCTest

final class PerimeterTests: XCTestCase {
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
