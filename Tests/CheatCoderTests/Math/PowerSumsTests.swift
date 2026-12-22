import CheatCoder
import XCTest

final class PowerSumsTests: XCTestCase {
  func test_powerSums() {
    for n in 0...100 {
      let values = 1..<(n + 1)
      XCTAssertEqual(n.triangularNumber(), values.reduce(0, +))
      XCTAssertEqual(n.sumOfSquares(), values.reduce(0) { $0 + $1 * $1 })
      XCTAssertEqual(n.sumOfCubes(), values.reduce(0) { $0 + $1 * $1 * $1 })
    }
    XCTAssertEqual(2_000_000.sumOfSquares(), 2_666_668_666_667_000_000)
    XCTAssertEqual(4_294_967_295.triangularNumber(), 9_223_372_034_707_292_160)
  }
}
