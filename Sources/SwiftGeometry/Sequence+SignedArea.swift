extension Sequence {

  /// 末尾と先頭を結び、符号付き面積の 2 倍を返す。頂点が 3 個未満なら 0。
  /// x 軸が右向き、y 軸が上向きのとき、反時計回りの単純多角形で正になる。
  /// 外積と累積和が Scalar に収まること。
  public func twiceSignedArea<Scalar: SIMDScalar & FixedWidthInteger & SignedInteger>() -> Scalar
  where Element == SIMD2<Scalar> {
    var vertices = makeIterator()
    guard let first = vertices.next() else { return 0 }
    var previous = first
    var sum: Scalar = 0
    while let vertex = vertices.next() {
      sum += previous.cross(vertex)
      previous = vertex
    }
    return sum + previous.cross(first)
  }
}
