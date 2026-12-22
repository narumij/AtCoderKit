extension SIMD4 where Scalar: FixedWidthInteger & SignedInteger {
  public func dot(_ other: Self) -> Scalar {
    x * other.x + y * other.y + z * other.z + w * other.w
  }

  public var lengthSquared: Scalar { dot(self) }

  public func distanceSquared(to point: Self) -> Scalar {
    let delta = Self(point.x - x, point.y - y, point.z - z, point.w - w)
    return delta.lengthSquared
  }

  public func manhattanDistance(to point: Self) -> Scalar {
    Swift.abs(point.x - x) + Swift.abs(point.y - y) + Swift.abs(point.z - z) + Swift.abs(point.w - w)
  }

  public func chebyshevDistance(to point: Self) -> Scalar {
    Swift.max(Swift.abs(point.x - x), Swift.abs(point.y - y), Swift.abs(point.z - z), Swift.abs(point.w - w))
  }
}
