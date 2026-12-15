/// 座標差や積を含め、計算の途中でも Scalar の範囲に収まること。
extension SIMD2 where Scalar: FixedWidthInteger & SignedInteger {

  public func dot(_ other: Self) -> Scalar {
    x * other.x + y * other.y
  }

  public func cross(_ other: Self) -> Scalar {
    x * other.y - y * other.x
  }

  public var lengthSquared: Scalar {
    dot(self)
  }

  /// 自身を a とし、外積 (b − a) × (c − a) の符号を返す。
  ///
  /// x 軸が右向き、y 軸が上向きのとき、a から b に向かって c が左側なら 1、
  /// 右側なら -1、直線上なら 0 を返す。a と b が同じ点の場合も 0 を返す。
  /// UIKit のように y 軸が下向きの座標系では、画面上の左右の解釈が逆になる。
  public func orientation(_ b: Self, _ c: Self) -> Scalar {
    let ab = Self(b.x - x, b.y - y)
    let ac = Self(c.x - x, c.y - y)
    return ab.cross(ac).signum()
  }
}
