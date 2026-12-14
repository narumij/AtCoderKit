import Algorithms

extension Sequence where Element: AdditiveArithmetic {

  /// 先頭に 0 を含む累積和。
  @inlinable
  public func prefixSum() -> [Element] {
    reductions(.zero, +)
  }
}

extension Collection where Element: Collection {

  /// 各行の累積和を縦に足す。各行の長さは等しいこと。
  @inlinable
  public func prefixSum<T: AdditiveArithmetic>() -> [[T]] where Element.Element == T {
    let width = first?.count ?? 0
    let zeroRow = Array(repeating: T.zero, count: width + 1)
    return reductions(zeroRow) { prev, row in
      precondition(row.count == width)
      return zip(prev, row.prefixSum()).map(+)
    }
  }

  /// 各面の 2 次元累積和を奥行き方向に足す。各面は同じ形の長方形であること。
  @inlinable
  public func prefixSum<Row: Collection, T: AdditiveArithmetic>() -> [[[T]]]
  where Element.Element == Row, Row.Element == T {
    let height = first?.count ?? 0
    let width = first?.first?.count ?? 0
    let zeroRow = Array(repeating: T.zero, count: width + 1)
    let zeroPlane = Array(repeating: zeroRow, count: height + 1)
    return reductions(zeroPlane) { prev, plane in
      precondition(plane.count == height && (plane.first?.count ?? 0) == width)
      return zip(prev, plane.prefixSum()).map { zip($0, $1).map(+) }
    }
  }
}
