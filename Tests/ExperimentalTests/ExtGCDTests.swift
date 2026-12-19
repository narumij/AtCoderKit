import XCTest

final class ExtGCDTests: XCTestCase {
  func testCoefficientsForSignedInputsAndZero() {
    for a in -32...32 {
      for b in -32...32 {
        var u = abs(a), v = abs(b)
        while v != 0 { (u, v) = (v, u % v) }
        let (x, y) = extgcd(a, b)
        XCTAssertEqual(abs(a * x + b * y), u, "a = \(a), b = \(b)")
      }
    }
  }
}
