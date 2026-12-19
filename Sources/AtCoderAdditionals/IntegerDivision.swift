extension BinaryInteger {

  /// self / d を負の無限大方向に丸めた商。d は正の整数。
  @inlinable
  public func floor(_ d: Self) -> Self {
    precondition(d > 0)
    let (q, r) = quotientAndRemainder(dividingBy: d)
    return r < 0 ? q - 1 : q
  }

  /// self / d を正の無限大方向に丸めた商。d は正の整数。
  @inlinable
  public func ceil(_ d: Self) -> Self {
    precondition(d > 0)
    let (q, r) = quotientAndRemainder(dividingBy: d)
    return r > 0 ? q + 1 : q
  }

  /// 0 以上 d 未満のユークリッド剰余。d は正の整数。
  @inlinable
  public func mod(_ d: Self) -> Self {
    precondition(d > 0)
    let r = quotientAndRemainder(dividingBy: d).remainder
    return r < 0 ? r + d : r
  }
}
