extension SIMD3 where Scalar: BinaryFloatingPoint {
  public func dot(_ other: Self) -> Scalar {
    x * other.x + y * other.y + z * other.z
  }

  public var lengthSquared: Scalar { dot(self) }

  public func distanceSquared(to point: Self) -> Scalar {
    let delta = Self(point.x - x, point.y - y, point.z - z)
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

  public func cross(_ other: Self) -> Self {
    let i = y * other.z - z * other.y
    let j = z * other.x - x * other.z
    let k = x * other.y - y * other.x
    return Self(i, j, k)
  }

  /// 自身を A とする四面体 ABCD の符号付き体積の 6 倍
  ///
  /// AB と AC の外積が指す側に D があれば正、同一平面上なら 0
  public func sixTimesSignedVolume(_ b: Self, _ c: Self, _ d: Self) -> Scalar {
    let ab = Self(b.x - x, b.y - y, b.z - z)
    let ac = Self(c.x - x, c.y - y, c.z - z)
    let ad = Self(d.x - x, d.y - y, d.z - z)
    return ab.cross(ac).dot(ad)
  }
}
