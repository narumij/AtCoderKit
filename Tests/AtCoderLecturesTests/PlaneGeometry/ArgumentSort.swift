// 偏角ソート
//
// 講座「多角形」「平面ベクトルの内積と外積」には偏角ソートが含まれないので、講座との対応は無い。
// atan2 を使わず、半平面の判定と外積で整数のまま厳密に比べる。
//
// - 偏角は x 軸の正の向きを 0 とし、反時計回りに [0, 2π) で測る。
// - 半平面: y > 0、または y == 0 かつ x > 0 の点が前半（偏角 [0, π)）、それ以外が後半（[π, 2π)）。
// - 同じ半平面の中では、a × b > 0 なら a の方が偏角が小さい。
// - 原点（偏角が定まらない）は先頭に置く。偏角が等しい点どうしは、原点に近い方を先にする。

extension SIMD2 where Scalar: FixedWidthInteger & SignedInteger {

  /// 偏角が [π, 2π) の側なら 1、[0, π) の側なら 0。原点は -1。
  @usableFromInline
  var argumentHalf: Int {
    if x == 0 && y == 0 { return -1 }
    return y > 0 || (y == 0 && x > 0) ? 0 : 1
  }

  /// 原点から見た偏角の順で self が other より前か。偏角が等しければ原点に近い方を前とする。
  public func precedesInArgument(_ other: Self) -> Bool {
    let (h, k) = (argumentHalf, other.argumentHalf)
    if h != k { return h < k }
    let c = cross(other)
    if c != 0 { return c > 0 }
    return lengthSquared < other.lengthSquared
  }
}

extension Sequence {

  /// center から見た偏角の順に並べる。偏角は x 軸の正の向きから反時計回りに [0, 2π)。
  ///
  /// center と同じ点は先頭に、偏角が等しい点は center に近い順に並ぶ。
  public func sortedByArgument<S>(around center: SIMD2<S> = .zero) -> [SIMD2<S>]
  where Element == SIMD2<S>, S: FixedWidthInteger & SignedInteger {
    sorted { a, b in
      SIMD2(a.x - center.x, a.y - center.y).precedesInArgument(SIMD2(b.x - center.x, b.y - center.y))
    }
  }
}
