extension SIMD4 where Scalar: BinaryFloatingPoint {
  public func dot(_ other: Self) -> Scalar {
    x * other.x + y * other.y + z * other.z + w * other.w
  }

  public var lengthSquared: Scalar { dot(self) }

  public func distanceSquared(to point: Self) -> Scalar {
    let delta = Self(point.x - x, point.y - y, point.z - z, point.w - w)
    return delta.lengthSquared
  }

  public var length: Scalar { lengthSquared.squareRoot() }

  public func distance(to point: Self) -> Scalar {
    distanceSquared(to: point).squareRoot()
  }

  public func normalized() -> Self? {
    let magnitude = length
    guard magnitude > 0, magnitude.isFinite else { return nil }
    return self / magnitude
  }
}
