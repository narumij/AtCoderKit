import XCTest

final class IntegerPredicateTests: XCTestCase {
  private typealias P = SIMD2<Int>

  func test_vectorRelations() {
    let a = P(3, 4)
    XCTAssertTrue(a.isParallel(to: P(-6, -8)))
    XCTAssertFalse(a.isParallel(to: P(4, 3)))
    XCTAssertTrue(a.isPerpendicular(to: P(-4, 3)))
    XCTAssertFalse(a.isPerpendicular(to: a))
  }

  func test_fiveTurns() {
    let a = P(2, 4)
    let b = P(2, 0)
    XCTAssertEqual(a.ccw(b, P(3, 1)), .counterclockwise)
    XCTAssertEqual(a.ccw(b, P(1, 1)), .clockwise)
    XCTAssertEqual(a.ccw(b, P(2, 5)), .behind)
    XCTAssertEqual(a.ccw(b, P(2, -1)), .beyond)
    for p in [a, b, P(2, 2)] {
      XCTAssertEqual(a.ccw(b, p), .onSegment)
    }
    XCTAssertEqual(P.zero.ccw(P(1, 1), P(-1, -1)), .behind)
    XCTAssertEqual(P.zero.ccw(P(1, 1), P(2, 2)), .beyond)
  }

  func test_triangleInBothDirections() {
    let a = P.zero
    let b = P(4, 0)
    let c = P(0, 4)
    for (u, v) in [(b, c), (c, b)] {
      XCTAssertEqual(P(1, 1).location(inTriangle: a, u, v), .inside)
      XCTAssertEqual(P(2, 2).location(inTriangle: a, u, v), .boundary)
      XCTAssertEqual(a.location(inTriangle: a, u, v), .boundary)
      XCTAssertEqual(P(4, 4).location(inTriangle: a, u, v), .outside)
      XCTAssertEqual(P(5, 0).location(inTriangle: a, u, v), .outside)
    }
  }

  func test_segmentIntersectionCount() {
    let s = (P(0, 4), P.zero)
    XCTAssertEqual(segmentIntersectionCount(s, (P(-1, 1), P(1, 1))), .one)
    XCTAssertEqual(segmentIntersectionCount(s, (P(0, 4), P(0, 6))), .one)
    XCTAssertEqual(segmentIntersectionCount(s, (P(0, 3), P(0, 6))), .infinite)
    XCTAssertEqual(segmentIntersectionCount(s, (P(0, 5), P(0, 6))), .zero)
    XCTAssertEqual(segmentIntersectionCount(s, (P(0, 2), P(0, 2))), .one)
    XCTAssertEqual(segmentIntersectionCount((P.zero, P(3, 0)), (P(2, 0), P.zero)), .infinite)
  }
}
