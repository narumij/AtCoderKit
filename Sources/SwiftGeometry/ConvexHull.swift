// (astra) 凸包（Andrew のモノトーンチェーン）
//
// (astra) 判定は SIMD2+IntegerGeometry.swift の orientation（外積の符号）だけを使い、整数で厳密に行う。
//
// (astra) - 点を (x, y) の辞書順に並べ、重複を除く。
// (astra) - 下側: 左から右へ見て、直前の 2 点と新しい点が反時計回り（orientation > 0）でなくなる間、末尾を捨てる。
// (astra) - 上側: 同じことを右から左へ行う。
// (astra) - 同一直線上の点は凸包の頂点に含めない（orientation == 0 でも捨てる）。
// (astra)   Library Checker「Static Convex Hull」と同じ約束。
//
// (astra) 解説で「x 座標順の点列の片側の凸包をスタックで保つ」形（ABC341 G、ABC469 E など）は、
// (astra) lowerConvexHull / upperConvexHull の片方だけを使う場面に当たる。

extension Sequence {

  /// 凸包の頂点を、辞書順で最小の点から反時計回りに返す。
  ///
  /// 同一直線上の点と重複は除く。点が 1 種類なら 1 点、すべて一直線上なら両端の 2 点を返す。
  public func convexHull<S>() -> [SIMD2<S>] where Element == SIMD2<S>, S: FixedWidthInteger & SignedInteger {
    let points = Self.sortedUnique(self)
    if points.count <= 2 { return points }
    let lower = Self.chain(points)
    let upper = Self.chain(points.reversed())
    // (astra) 下側と上側は両端の点を共有するので、それぞれの末尾を除いてつなぐ
    return Array(lower.dropLast()) + Array(upper.dropLast())
  }

  /// 下側の凸包。x の小さい方から大きい方へ、反時計回りに曲がる頂点の列。
  public func lowerConvexHull<S>() -> [SIMD2<S>] where Element == SIMD2<S>, S: FixedWidthInteger & SignedInteger {
    Self.chain(Self.sortedUnique(self))
  }

  /// 上側の凸包。x の小さい方から大きい方へ、時計回りに曲がる頂点の列。
  public func upperConvexHull<S>() -> [SIMD2<S>] where Element == SIMD2<S>, S: FixedWidthInteger & SignedInteger {
    Array(Self.chain(Self.sortedUnique(self).reversed()).reversed())
  }

  /// (x, y) の辞書順に並べ、重複を除く。
  static func sortedUnique<S>(_ points: Self) -> [SIMD2<S>] where Element == SIMD2<S>, S: FixedWidthInteger & SignedInteger {
    var result: [SIMD2<S>] = []
    for p in points.sorted(by: { ($0.x, $0.y) < ($1.x, $1.y) }) where result.last != p {
      result.append(p)
    }
    return result
  }

  /// 並べた順に点を見て、反時計回りに曲がり続ける列をスタックで保つ（モノトーンチェーンの片側）。
  static func chain<S, C: Collection>(_ points: C) -> [SIMD2<S>]
  where Element == SIMD2<S>, C.Element == SIMD2<S>, S: FixedWidthInteger & SignedInteger {
    var hull: [SIMD2<S>] = []
    for p in points {
      while hull.count >= 2 && hull[hull.count - 2].orientation(hull[hull.count - 1], p) <= 0 {
        hull.removeLast()
      }
      hull.append(p)
    }
    return hull
  }
}
