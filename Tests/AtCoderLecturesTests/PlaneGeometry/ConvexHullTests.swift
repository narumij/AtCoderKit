import Foundation
import XCTest

final class ConvexHullTests: XCTestCase {

  typealias P = SIMD2<Int>

  /// p が他の点の凸結合で表せなければ（3 点の三角形にも 2 点の線分にも含まれなければ）凸包の頂点
  private func naiveHullVertices(_ points: [P]) -> Set<P> {
    let unique = Array(Set(points))
    var result = Set<P>()
    for p in unique {
      let others = unique.filter { $0 != p }
      var covered = false
      for i in others.indices where !covered {
        for j in others.indices where j > i && !covered {
          let (a, b) = (others[i], others[j])
          if a.ccw(b, p) == .onSegment { covered = true }
          for k in others.indices where k > j && !covered {
            let c = others[k]
            if a.orientation(b, c) != 0 && p.location(inTriangle: a, b, c) != .outside { covered = true }
          }
        }
      }
      if !covered { result.insert(p) }
    }
    return result
  }

  private func randomPoints(_ count: Int, _ range: ClosedRange<Int>, _ rng: inout Xorshift) -> [P] {
    (0..<count).map { _ in P(Int.random(in: range, using: &rng), Int.random(in: range, using: &rng)) }
  }

  func test_degenerateInputs() {
    XCTAssertEqual([P]().convexHull(), [])
    XCTAssertEqual([P(3, 4)].convexHull(), [P(3, 4)])
    XCTAssertEqual([P(3, 4), P(3, 4), P(3, 4)].convexHull(), [P(3, 4)])
    // 一直線上なら両端の 2 点
    XCTAssertEqual([P(2, 2), P(0, 0), P(1, 1), P(3, 3), P(1, 1)].convexHull(), [P(0, 0), P(3, 3)])
    XCTAssertEqual([P(0, 5), P(0, -1), P(0, 2)].convexHull(), [P(0, -1), P(0, 5)])
  }

  func test_squareDropsCollinearAndInteriorPoints() {
    // 辺の途中の点と内部の点は頂点にならない
    let points = [P(0, 0), P(2, 0), P(4, 0), P(4, 2), P(4, 4), P(2, 4), P(0, 4), P(0, 2), P(2, 2), P(1, 3)]
    XCTAssertEqual(points.convexHull(), [P(0, 0), P(4, 0), P(4, 4), P(0, 4)])
    XCTAssertEqual(points.lowerConvexHull(), [P(0, 0), P(4, 0), P(4, 4)])
    XCTAssertEqual(points.upperConvexHull(), [P(0, 0), P(0, 4), P(4, 4)])
  }

  func test_randomAgainstNaive() {
    var rng = Xorshift(seed: 51)
    for _ in 0..<400 {
      // 狭い範囲に置いて、重複と同一直線上の点を多く含める
      let points = randomPoints(Int.random(in: 1...12, using: &rng), -3...3, &rng)
      let hull = points.convexHull()
      XCTAssertEqual(Set(hull), naiveHullVertices(points), "\(points)")
      XCTAssertEqual(hull.count, Set(hull).count)
      if hull.count >= 3 {
        // 反時計回りに真に曲がり続ける
        for i in hull.indices {
          let (a, b, c) = (hull[i], hull[(i + 1) % hull.count], hull[(i + 2) % hull.count])
          XCTAssertEqual(a.orientation(b, c), 1)
        }
      }
      // 辞書順で最小の点から始まる
      XCTAssertEqual(hull.first, points.min { ($0.x, $0.y) < ($1.x, $1.y) })
    }
  }

  func test_lowerAndUpperMakeTheHull() {
    // 下側と、逆順にした上側を両端の重複を除いてつなぐと凸包になる
    var rng = Xorshift(seed: 52)
    for _ in 0..<300 {
      let points = randomPoints(Int.random(in: 1...30, using: &rng), -10...10, &rng)
      let lower = points.lowerConvexHull()
      let upper = points.upperConvexHull()
      XCTAssertEqual(lower.first, upper.first)
      XCTAssertEqual(lower.last, upper.last)
      let joined = lower.count <= 1 ? lower : Array(lower.dropLast()) + Array(upper.reversed().dropLast())
      let hull = points.convexHull()
      if Set(points).count <= 2 {
        XCTAssertEqual(Set(joined), Set(hull))
      } else {
        XCTAssertEqual(joined, hull)
      }
      // すべての点は下側の上、上側の下にある
      for p in points {
        for (a, b) in zip(lower, lower.dropFirst()) where a.x <= p.x && p.x <= b.x {
          XCTAssertGreaterThanOrEqual(a.orientation(b, p), 0)
        }
        for (a, b) in zip(upper, upper.dropFirst()) where a.x <= p.x && p.x <= b.x {
          XCTAssertLessThanOrEqual(a.orientation(b, p), 0)
        }
      }
    }
  }
}

final class ArgumentSortTests: XCTestCase {

  typealias P = SIMD2<Int>

  /// atan2 による偏角を [0, 2π) にしたもの
  private func angle(_ p: P) -> Double {
    let t = atan2(Double(p.y), Double(p.x))
    return t < 0 ? t + 2 * Double.pi : t
  }

  func test_axesAndQuadrants() {
    let points = [P(0, -1), P(-1, 0), P(0, 1), P(1, 0), P(1, -1), P(-1, -1), P(-1, 1), P(1, 1), P(0, 0)]
    XCTAssertEqual(
      points.sortedByArgument(),
      [P(0, 0), P(1, 0), P(1, 1), P(0, 1), P(-1, 1), P(-1, 0), P(-1, -1), P(0, -1), P(1, -1)])
  }

  func test_matchesAtan2OnGrid() {
    // 格子上の点を並べ、atan2 の偏角が広義単調増加になることを確かめる。偏角が等しい点は近い順
    var points: [P] = []
    for x in -6...6 {
      for y in -6...6 where x != 0 || y != 0 { points.append(P(x, y)) }
    }
    var rng = Xorshift(seed: 53)
    let sorted = points.shuffled(using: &rng).sortedByArgument()
    XCTAssertEqual(sorted.count, points.count)
    for (a, b) in zip(sorted, sorted.dropFirst()) {
      if a.cross(b) == 0 && a.dot(b) > 0 {
        XCTAssertLessThan(a.lengthSquared, b.lengthSquared, "\(a) \(b)")
      } else {
        XCTAssertLessThan(angle(a), angle(b), "\(a) \(b)")
      }
    }
  }

  func test_aroundCenter() {
    let center = P(10, 20)
    let offsets = [P(-1, 0), P(1, 0), P(0, -1), P(0, 1)]
    let sorted = offsets.map { $0 &+ center }.sortedByArgument(around: center)
    XCTAssertEqual(sorted.map { $0 &- center }, [P(1, 0), P(0, 1), P(-1, 0), P(0, -1)])
  }
}
