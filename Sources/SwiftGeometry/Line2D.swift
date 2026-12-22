import Foundation

public enum PlaneIntersections: Equatable {
  case none
  case one(SIMD2<Double>)
  case two(SIMD2<Double>, SIMD2<Double>)
  case coincident
}

extension SIMD2 where Scalar == Int64 {
  func vector(to p: Self) -> Self {
    Self(p.x - x, p.y - y)
  }

  var real: SIMD2<Double> { SIMD2<Double>(Double(x), Double(y)) }

  public var length: Double { hypot(Double(x), Double(y)) }

  /// 2 本の非零ベクトルがなす角を 0...π のラジアンで返す。
  public func angle(to v: Self) -> Double {
    precondition(self != .zero && v != .zero)
    return atan2(abs(Double(cross(v))), Double(dot(v)))
  }

  public func distance(toSegment segment: (Self, Self)) -> Double {
    let (a, b) = segment
    let ab = a.vector(to: b)
    let ap = a.vector(to: self)
    if ab.dot(ap) <= 0 { return ap.length }
    let bp = b.vector(to: self)
    if ab.dot(bp) >= 0 { return bp.length }
    return abs(Double(ab.cross(ap))) / ab.length
  }
}

public func segmentDistance(
  _ lhs: (SIMD2<Int64>, SIMD2<Int64>),
  _ rhs: (SIMD2<Int64>, SIMD2<Int64>)
) -> Double {
  if segmentsIntersect(lhs, rhs) { return 0 }
  return min(
    lhs.0.distance(toSegment: rhs), lhs.1.distance(toSegment: rhs),
    rhs.0.distance(toSegment: lhs), rhs.1.distance(toSegment: lhs))
}

/// 整数座標の異なる 2 点を通る直線。交点や射影の座標は Double で返す。
public struct Line2D {
  public typealias Point = SIMD2<Int64>
  public let origin: Point
  public let direction: Point

  public init(through a: Point, _ b: Point) {
    precondition(a != b)
    origin = a
    direction = a.vector(to: b)
  }

  public func intersection(with other: Self) -> PlaneIntersections {
    let delta = origin.vector(to: other.origin)
    let denominator = direction.cross(other.direction)
    if denominator == 0 {
      return direction.cross(delta) == 0 ? .coincident : .none
    }
    let t = Double(delta.cross(other.direction)) / Double(denominator)
    return .one(origin.real + t * direction.real)
  }

  public func projection(of p: Point) -> SIMD2<Double> {
    let t = Double(direction.dot(origin.vector(to: p))) / Double(direction.lengthSquared)
    return origin.real + t * direction.real
  }

  public func reflection(of p: Point) -> SIMD2<Double> {
    2 * projection(of: p) - p.real
  }

  public func distance(to p: Point) -> Double {
    abs(Double(direction.cross(origin.vector(to: p)))) / direction.length
  }

  public static func perpendicularBisector(
    of segment: (Point, Point)
  ) -> (origin: SIMD2<Double>, direction: SIMD2<Double>) {
    let (a, b) = segment
    precondition(a != b)
    let d = a.vector(to: b).real
    return ((a.real + b.real) / 2, SIMD2(-d.y, d.x))
  }

  /// 非共線の 3 点について角 BAC の内角二等分線を返す。
  public static func angleBisector(
    at a: Point, through b: Point, _ c: Point
  ) -> (origin: SIMD2<Double>, direction: SIMD2<Double>) {
    let u = a.vector(to: b)
    let v = a.vector(to: c)
    let turn = u.cross(v)
    precondition(turn != 0)
    let left = u.real / u.length
    let right = v.real / v.length
    if u.dot(v) >= 0 { return (a.real, left + right) }
    // (astra) 180 度に近いときは単位ベクトルの和が丸めで消えるため、差を 90 度回す。
    let d = turn > 0 ? left - right : right - left
    return (a.real, SIMD2(-d.y, d.x))
  }
}
