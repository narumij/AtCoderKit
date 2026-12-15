import XCTest

final class SegmentAndPolygonTests: XCTestCase {
  private typealias Point = SIMD2<Int>

  func test_intersectionIsIndependentOfEndpointOrder() {
    let a = Point(0, 0)
    let b = Point(4, 4)
    let cases = [
      (Point(0, 4), Point(4, 0), true),
      (b, Point(5, 2), true),
      (Point(2, 2), Point(4, 1), true),
      (Point(2, 2), Point(6, 6), true),
      (Point(5, 5), Point(6, 6), false),
      (Point(0, 1), Point(3, 4), false),
      (Point(1, 1), Point(1, 1), true),
      (Point(1, 2), Point(1, 2), false),
    ]
    for (c, d, expected) in cases {
      for lhs in [(a, b), (b, a)] {
        for rhs in [(c, d), (d, c)] {
          XCTAssertEqual(segmentsIntersect(lhs, rhs), expected, "\(lhs), \(rhs)")
          XCTAssertEqual(segmentsIntersect(rhs, lhs), expected, "\(rhs), \(lhs)")
        }
      }
    }
  }

  func test_disjointCollinearSegmentsAndPoints() {
    let a = Point(0, 0)
    let b = Point(0, 1)
    XCTAssertFalse(segmentsIntersect((a, b), (Point(0, 2), Point(0, 3))))
    XCTAssertFalse(segmentsIntersect((a, a), (Point(1, 0), Point(1, 0))))
    XCTAssertTrue(segmentsIntersect((a, a), (a, a)))
  }

  func test_signedAreaOfConcavePolygon() {
    let points = [Point(1, 1), Point(5, 1), Point(5, 4), Point(3, 2), Point(1, 4)]
    for i in points.indices {
      let rotated = points[i...] + points[..<i]
      XCTAssertEqual(rotated.twiceSignedArea(), 16)
      XCTAssertEqual(rotated.reversed().twiceSignedArea(), -16)
    }
  }

  func test_halfUnitTriangleAndDegenerateInputs() {
    let points = [Point(1, 1), Point(2, 1), Point(1, 2)]
    XCTAssertEqual(points.twiceSignedArea(), 1)
    XCTAssertEqual((points + [points[0]]).twiceSignedArea(), 1)
    for n in 0...2 {
      XCTAssertEqual(points.prefix(n).twiceSignedArea(), 0)
    }
  }
}
