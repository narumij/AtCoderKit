extension SIMD2 where Scalar: FixedWidthInteger & SignedInteger {
  public func distanceSquared(to point: Self) -> Scalar {
    let delta = Self(point.x - x, point.y - y)
    return delta.lengthSquared
  }

  public func manhattanDistance(to point: Self) -> Scalar {
    Swift.abs(point.x - x) + Swift.abs(point.y - y)
  }

  public func chebyshevDistance(to point: Self) -> Scalar {
    Swift.max(Swift.abs(point.x - x), Swift.abs(point.y - y))
  }

  /// y 軸が上向きの座標系で原点を中心に反時計回りに 90 度回転した点
  public func rotatedCounterclockwise() -> Self { Self(-y, x) }

  public func rotatedClockwise() -> Self { Self(y, -x) }
}
