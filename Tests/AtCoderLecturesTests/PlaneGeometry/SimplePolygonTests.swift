import XCTest

final class SimplePolygonTests: XCTestCase {
  private typealias P = SIMD2<Int>
  private let vertices = [P(0, 0), P(3, 0), P(3, 1), P(1, 1), P(1, 3), P(0, 3)]

  func test_rayThroughReflexVertexAndClosedInput() {
    for v in [vertices, Array(vertices.reversed()), vertices + [vertices[0]]] {
      let polygon = SimplePolygon(v)
      XCTAssertEqual(polygon.location(of: P(1, 1)), .boundary)
      XCTAssertEqual(polygon.location(of: P(2, 1)), .boundary)
      XCTAssertEqual(polygon.location(of: P(-1, 1)), .outside)
      XCTAssertEqual(polygon.location(of: P(2, 2)), .outside)
      XCTAssertEqual(polygon.locations(of: (P(0, 2), P(2, 0))), [.inside, .boundary])
      XCTAssertEqual(polygon.locations(of: (P(1, 2), P(2, 1))), [.outside, .boundary])
    }
  }

  func test_gridSegmentsAgainstLShape() {
    let polygon = SimplePolygon(vertices)
    let grid = (-1...4).flatMap { x in (-1...4).map { P(x, $0) } }
    // 各軸の移動量は最大 5。格子線との交点は 60 等分点にあり、120 等分でその間も拾える。
    for a in grid {
      for b in grid {
        var expected = Set<PointLocation>()
        for t in 0...120 {
          let x = a.x * (120 - t) + b.x * t
          let y = a.y * (120 - t) + b.y * t
          if x > 0 && y > 0 && x < 360 && y < 360 && min(x, y) < 120 {
            expected.insert(.inside)
          } else if x >= 0 && y >= 0 && x <= 360 && y <= 360 && min(x, y) <= 120 {
            expected.insert(.boundary)
          } else {
            expected.insert(.outside)
          }
        }
        XCTAssertEqual(polygon.locations(of: (a, b)), expected, "\(a) → \(b)")
      }
    }
  }

  func test_polygonRelations() {
    let l = SimplePolygon(vertices)
    let bridge = SimplePolygon([P.zero, P(3, 0), P(0, 3)])
    XCTAssertFalse(l.contains(bridge))
    XCTAssertTrue(l.contains(l))
    XCTAssertTrue(l.contains(SimplePolygon([P.zero, P(1, 0), P(1, 1)])))
    let surrounding = SimplePolygon([P(-1, -1), P(4, -1), P(4, 4), P(-1, 4)])
    XCTAssertTrue(surrounding.intersects(l))
    XCTAssertTrue(surrounding.contains(l))
    XCTAssertFalse(l.intersects(SimplePolygon([P(2, 2), P(3, 2), P(3, 3)])))
    XCTAssertTrue(l.intersects(SimplePolygon([P(3, 1), P(4, 1), P(4, 2)])))
    let crossing = SimplePolygon([P(2, -1), P(3, -1), P(2, 2)])
    XCTAssertTrue(crossing.intersects(l))
    XCTAssertTrue(l.intersects(crossing))
  }
}
