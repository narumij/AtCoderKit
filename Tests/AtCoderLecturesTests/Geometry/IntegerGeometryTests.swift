import XCTest

final class IntegerGeometryTests: XCTestCase {

  func test_dotAndLengthSquared() {
    let a = SIMD2<Int>(3, -4)
    XCTAssertEqual(a.dot(SIMD2(4, 3)), 0)
    XCTAssertEqual(a.dot(SIMD2(-2, 1)), -10)
    XCTAssertEqual(a.lengthSquared, 25)
    XCTAssertEqual(SIMD2<Int>.zero.lengthSquared, 0)
  }

  func test_cross() {
    let a = SIMD2<Int64>(1, 2)
    let b = SIMD2<Int64>(3, 4)
    XCTAssertEqual(a.cross(b), -2)
    XCTAssertEqual(b.cross(a), 2)
    XCTAssertEqual(a.cross(a), 0)
  }

  func test_orientation() {
    let a = SIMD2<Int>(2, 3)
    let b = SIMD2<Int>(4, 5)
    let c = SIMD2<Int>(2, 7)
    XCTAssertEqual(a.orientation(b, c), 1)
    XCTAssertEqual(a.orientation(c, b), -1)
    XCTAssertEqual(b.orientation(c, a), 1)
    XCTAssertEqual(a.orientation(b, SIMD2(6, 7)), 0)
    XCTAssertEqual(a.orientation(a, c), 0)
  }

  func test_orientationAtLargeCoordinates() {
    let n: Int64 = 1_000_000_000
    let a = SIMD2(-n, -n)
    XCTAssertEqual(a.orientation(SIMD2(n, -n), SIMD2(-n, n)), 1)
  }
}
