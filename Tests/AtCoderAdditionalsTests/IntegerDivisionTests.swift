import AtCoderAdditionals
import XCTest

final class IntegerDivisionTests: XCTestCase {

  func test_roundingForPositiveDivisors() {
    for d in 1...128 {
      for n in -1000...1000 {
        let quotient = Double(n) / Double(d)
        XCTAssertEqual(n.floor(d), Int(quotient.rounded(.down)), "n = \(n), d = \(d)")
        XCTAssertEqual(n.ceil(d), Int(quotient.rounded(.up)), "n = \(n), d = \(d)")
        XCTAssertEqual(n.mod(d), (n % d + d) % d, "n = \(n), d = \(d)")
      }
    }
  }

  func test_extremesWithoutIntermediateOverflow() {
    let m = Int.max
    XCTAssertEqual(Int.min.floor(m), -2)
    XCTAssertEqual(Int.min.ceil(m), -1)
    XCTAssertEqual(Int.min.mod(m), m - 1)

    XCTAssertEqual(m.floor(m - 1), 1)
    XCTAssertEqual(m.ceil(m - 1), 2)
    XCTAssertEqual(m.mod(m - 1), 1)
  }

  func test_unsignedAndWideIntegers() {
    XCTAssertEqual(UInt.max.floor(2), UInt.max / 2)
    XCTAssertEqual(UInt.max.ceil(2), UInt.max / 2 + 1)
    XCTAssertEqual(UInt.max.mod(2), 1)

    XCTAssertEqual(Int128.min.floor(Int128.max), -2)
    XCTAssertEqual(Int128.min.ceil(Int128.max), -1)
    XCTAssertEqual(Int128.min.mod(Int128.max), Int128.max - 1)
  }
}
