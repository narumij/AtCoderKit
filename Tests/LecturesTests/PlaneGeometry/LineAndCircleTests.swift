import XCTest

final class LineAndCircleTests: XCTestCase {
  private typealias P = SIMD2<Int64>
  private let circle = Circle2D(center: P(1, 2), radius: 5)

  func test_lengthAndAngle() {
    XCTAssertEqual(P(3, 4).length, 5)
    XCTAssertEqual(P(1, 0).angle(to: P(0, -2)), .pi / 2, accuracy: 1e-14)
    XCTAssertEqual(P(1, 1).angle(to: P(-1, -1)), .pi, accuracy: 1e-14)
  }

  func test_lines() {
    let l = Line2D(through: .zero, P(2, 2))
    XCTAssertEqual(l.intersection(with: Line2D(through: P(0, 1), P(1, 0))), .one(SIMD2(0.5, 0.5)))
    XCTAssertEqual(l.intersection(with: Line2D(through: P(1, 0), P(2, 1))), .none)
    XCTAssertEqual(l.intersection(with: Line2D(through: P(3, 3), .zero)), .coincident)
    XCTAssertEqual(l.projection(of: P(0, 2)), SIMD2(1, 1))
    XCTAssertEqual(l.reflection(of: P(0, 2)), SIMD2(2, 0))
    XCTAssertEqual(l.distance(to: P(0, 2)), 2.0.squareRoot(), accuracy: 1e-12)
  }

  func test_distances() {
    let s = (P.zero, P(4, 0))
    XCTAssertEqual(P(2, -3).distance(toSegment: s), 3)
    XCTAssertEqual(P(-3, 4).distance(toSegment: s), 5)
    XCTAssertEqual(P(7, 4).distance(toSegment: s), 5)
    XCTAssertEqual(P(3, 4).distance(toSegment: (.zero, .zero)), 5)
    XCTAssertEqual(segmentDistance(s, (P(2, -2), P(2, 2))), 0)
    XCTAssertEqual(segmentDistance(s, (P(3, 2), P(1, 2))), 2)
  }

  func test_bisectors() {
    let mid = Line2D.perpendicularBisector(of: (P(1, 1), P(4, 5)))
    XCTAssertEqual(mid.origin, SIMD2(2.5, 3))
    XCTAssertEqual(mid.direction, SIMD2(-4, 3))
    let angle = Line2D.angleBisector(at: P(1, 1), through: P(4, 1), P(1, 8))
    XCTAssertEqual(angle.origin, SIMD2(1, 1))
    XCTAssertEqual(angle.direction, SIMD2(1, 1))
  }

  func test_nearlyOppositeRaysKeepANonzeroBisector() {
    let a = P(1_000_000_000, 999_999_999)
    let b = P(-999_999_999, -999_999_998)
    for (u, v) in [(a, b), (b, a)] {
      let line = Line2D.angleBisector(at: .zero, through: u, v)
      XCTAssertLessThan(line.direction.x, 0)
      XCTAssertGreaterThan(line.direction.y, 0)
    }
  }

  func test_pointAndLineWithCircle() {
    XCTAssertEqual(circle.location(of: P(1, 2)), .inside)
    XCTAssertEqual(circle.location(of: P(4, 6)), .boundary)
    XCTAssertEqual(circle.location(of: P(5, 6)), .outside)
    func horizontal(_ y: Int64) -> Line2D { Line2D(through: P(0, y), P(2, y)) }
    XCTAssertEqual(circle.intersections(with: horizontal(8)), .none)
    XCTAssertEqual(circle.intersections(with: horizontal(7)), .one(SIMD2(1, 7)))
    XCTAssertEqual(circle.intersections(with: horizontal(5)), .two(SIMD2(-3, 5), SIMD2(5, 5)))
  }

  func test_circleIntersections() {
    func other(_ x: Int64, _ r: Int64) -> Circle2D { Circle2D(center: P(x, 2), radius: r) }
    XCTAssertEqual(circle.intersections(with: circle), .coincident)
    XCTAssertEqual(circle.intersections(with: other(1, 4)), .none)
    XCTAssertEqual(circle.intersections(with: other(2, 2)), .none)
    XCTAssertEqual(circle.intersections(with: other(9, 2)), .none)
    XCTAssertEqual(circle.intersections(with: other(8, 2)), .one(SIMD2(6, 2)))
    XCTAssertEqual(circle.intersections(with: other(4, 2)), .one(SIMD2(6, 2)))
    XCTAssertEqual(circle.intersections(with: other(7, 5)), .two(SIMD2(4, -2), SIMD2(4, 6)))
  }

  func test_integerClassificationBeforeRounding() {
    let r: Int64 = 500_000_000
    let a = Circle2D(center: .zero, radius: r)
    let b = Circle2D(center: P(2 * r, 1), radius: r)
    XCTAssertEqual(Double(b.center.lengthSquared), Double(4 * r * r))
    XCTAssertEqual(a.intersections(with: b), .none)
    XCTAssertEqual(a.location(of: P(r, 1)), .outside)
  }

  func test_tangentPoints() {
    let c = Circle2D(center: P(1, 2), radius: 3)
    XCTAssertEqual(c.tangentPoints(from: c.center), .none)
    XCTAssertEqual(c.tangentPoints(from: P(4, 2)), .one(SIMD2(4, 2)))
    guard case .two(let a, let b) = c.tangentPoints(from: P(6, 2)) else {
      return XCTFail("Expected two tangencies")
    }
    XCTAssertEqual(a.x, 2.8, accuracy: 1e-12)
    XCTAssertEqual(b.x, 2.8, accuracy: 1e-12)
    XCTAssertEqual(a.y, -0.4, accuracy: 1e-12)
    XCTAssertEqual(b.y, 4.4, accuracy: 1e-12)
  }
}
