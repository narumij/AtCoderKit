import CheatCoder
import XCTest

final class CombinatoricsTests: XCTestCase {
  func test_choose() {
    var row = [1]
    for n in 0...20 {
      XCTAssertEqual((-1...n + 1).map { n.choose($0) }, [0] + row + [0])
      row = zip([0] + row, row + [0]).map(+)
    }
    XCTAssertEqual(66.choose(33), 7_219_428_434_016_265_740)
    XCTAssertEqual(Int.max.choose(Int.max - 1), Int.max)
  }

  func test_factorialExponent() {
    for p in [2, 3, 5, 7, 11] {
      var exponent = 0
      for n in 0...100 {
        if n > 0 {
          var x = n
          while x % p == 0 {
            exponent += 1
            x /= p
          }
        }
        XCTAssertEqual(n.factorialExponent(ofPrime: p), exponent)
      }
    }
    XCTAssertEqual(Int.max.factorialExponent(ofPrime: 2), Int.max - Int.max.nonzeroBitCount)
  }
}
