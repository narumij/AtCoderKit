import SwiftGeometry
import XCTest

final class SwiftGeometryTests: XCTestCase {
  func testPlane() {
    typealias P = SIMD2<Int>
    let a = P(0, 0), b = P(4, 0), c = P(0, 4)
    let hull = [a, c, b, a, P(1, 1)].convexHull()
    XCTAssertEqual(hull, [a, b, c])
    XCTAssertEqual(hull.twiceSignedArea(), 16)
    XCTAssertEqual(SimplePolygon(hull).location(of: P(1, 1)), .inside)
    XCTAssertTrue(segmentsIntersect((a, P(4, 4)), (b, c)))
    XCTAssertEqual(Circle2D(center: .zero, radius: 5).location(of: [3, 4]), .boundary)
  }
}

extension SwiftGeometryTests {
  func testDistances() {
    let p = SIMD2<Int>(3, -4)
    XCTAssertEqual(p.distanceSquared(to: .zero), 25)
    XCTAssertEqual(p.rotatedClockwise().rotatedCounterclockwise(), p)
    XCTAssertEqual(SIMD2<Double>(3, 4).distance(to: .zero), 5)
    let q = SIMD4<Int>(1, -2, 3, -4)
    XCTAssertEqual(q.distanceSquared(to: .zero), 30)
    XCTAssertEqual(q.manhattanDistance(to: .zero), 10)
    XCTAssertEqual(q.chebyshevDistance(to: .zero), 4)
    XCTAssertEqual(SIMD4<Float>(1, 1, 1, 1).normalized(), .init(repeating: 0.5))
    XCTAssertNil(SIMD3<Double>.zero.normalized())
  }

  func testSpace() {
    let x = SIMD3<Int>(1, 0, 0), y = SIMD3<Int>(0, 1, 0), z = SIMD3<Int>(0, 0, 1)
    XCTAssertEqual(x.cross(y), z)
    XCTAssertEqual(SIMD3<Int>.zero.sixTimesSignedVolume(x, y, z), 1)
    XCTAssertEqual(SIMD3<Int>.zero.sixTimesSignedVolume(y, x, z), -1)
    XCTAssertEqual(SIMD3<Int>.zero.sixTimesSignedVolume(x, y, [3, 4, 0]), 0)
    XCTAssertEqual(SIMD3<Double>(1, 0, 0).cross([0, 1, 0]), [0, 0, 1])
  }
}
