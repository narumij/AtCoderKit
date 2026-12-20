/// 半径は正。交点数を整数で判定し、交点の座標は Double で返す。
public struct Circle2D {
  public typealias Point = SIMD2<Int64>
  public let center: Point
  public let radius: Int64

  public init(center: Point, radius: Int64) {
    precondition(radius > 0)
    self.center = center
    self.radius = radius
  }

  public func location(of p: Point) -> PointLocation {
    let d = center.vector(to: p).lengthSquared
    let r = radius * radius
    if d == r { return .boundary }
    return d < r ? .inside : .outside
  }

  public func intersections(with line: Line2D) -> PlaneIntersections {
    let d = line.direction
    let n = d.lengthSquared
    let area = Int128(d.cross(line.origin.vector(to: center)))
    let delta = Int128(radius) * Int128(radius) * Int128(n) - area * area
    if delta < 0 { return .none }
    let foot = line.projection(of: center)
    if delta == 0 { return .one(foot) }
    let along = d.real * (Double(delta).squareRoot() / Double(n))
    return .two(foot - along, foot + along)
  }

  public func intersections(with other: Self) -> PlaneIntersections {
    let d = center.vector(to: other.center)
    if d == .zero { return radius == other.radius ? .coincident : .none }
    let n = Int128(d.lengthSquared)
    let sum = Int128(radius) + Int128(other.radius)
    let difference = Int128(radius) - Int128(other.radius)
    let outer = sum * sum - n
    let inner = n - difference * difference
    if outer < 0 || inner < 0 { return .none }
    let t = Double(n + sum * difference) / (2 * Double(n))
    let foot = center.real + t * d.real
    if outer == 0 || inner == 0 { return .one(foot) }
    let scale = (Double(outer) * Double(inner)).squareRoot() / (2 * Double(n))
    return pair(around: foot, perpendicularTo: d, scale: scale)
  }

  /// p を通る接線の接点。円周上なら p 自身、内部なら接点なし。
  public func tangentPoints(from p: Point) -> PlaneIntersections {
    let d = center.vector(to: p)
    let n = d.lengthSquared
    let r2 = radius * radius
    if n < r2 { return .none }
    if n == r2 { return .one(p.real) }
    let foot = center.real + (Double(r2) / Double(n)) * d.real
    let scale = Double(radius) * Double(n - r2).squareRoot() / Double(n)
    return pair(around: foot, perpendicularTo: d, scale: scale)
  }

  private func pair(
    around foot: SIMD2<Double>, perpendicularTo d: Point, scale: Double
  ) -> PlaneIntersections {
    let offset = SIMD2<Double>(-Double(d.y), Double(d.x)) * scale
    return .two(foot - offset, foot + offset)
  }
}
