import CheatCoder
import XCTest

final class ArithmeticProgressionTests: XCTestCase {
  func test_arithmeticSum() {
    for first in -5...5 {
      for d in -5...5 {
        for n in 0...10 {
          let expected = (0..<n).reduce(0) { $0 + first + d * $1 }
          XCTAssertEqual(arithmeticSum(first: first, difference: d, count: n), expected)
        }
      }
    }
    XCTAssertEqual(arithmeticSum(first: Int.max, difference: 1, count: 1), Int.max)
    XCTAssertEqual(arithmeticSum(first: Int.min, difference: Int.max, count: 3), -3)
  }
}
