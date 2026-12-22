extension SIMD2 where Scalar: BinaryFloatingPoint {
  public func dot(_ other: Self) -> Scalar {
    x * other.x + y * other.y
  }

  public var lengthSquared: Scalar { dot(self) }

  public func distanceSquared(to point: Self) -> Scalar {
    let delta = Self(point.x - x, point.y - y)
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

  public func cross(_ other: Self) -> Scalar {
    x * other.y - y * other.x
  }

  /// y 軸が上向きの座標系で原点を中心に反時計回りに 90 度回転した点
  public func rotatedCounterclockwise() -> Self { Self(-y, x) }

  public func rotatedClockwise() -> Self { Self(y, -x) }
}
