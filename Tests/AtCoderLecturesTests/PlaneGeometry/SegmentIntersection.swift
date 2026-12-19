/// 端点を含む二線分が共通点を持つかを返す。長さ 0 の線分は点として扱う。
/// 座標差と外積の計算が Scalar に収まること。
public func segmentsIntersect<Scalar: SIMDScalar & FixedWidthInteger & SignedInteger>(
  _ lhs: (SIMD2<Scalar>, SIMD2<Scalar>),
  _ rhs: (SIMD2<Scalar>, SIMD2<Scalar>)
) -> Bool {
  let (a, b) = lhs
  let (c, d) = rhs

  func overlaps(_ p: Scalar, _ q: Scalar, _ r: Scalar, _ s: Scalar) -> Bool {
    min(p, q) <= max(r, s) && min(r, s) <= max(p, q)
  }

  return overlaps(a.x, b.x, c.x, d.x)
    && overlaps(a.y, b.y, c.y, d.y)
    && a.orientation(b, c) * a.orientation(b, d) <= 0
    && c.orientation(d, a) * c.orientation(d, b) <= 0
}
