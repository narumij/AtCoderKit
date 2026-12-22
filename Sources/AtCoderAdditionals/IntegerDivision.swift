extension BinaryInteger {

  /// Returns the quotient of `self` divided by `d`, rounded toward negative infinity.
  ///
  /// ```swift
  /// (-7).floor(3)  // -3
  /// ```
  ///
  /// - Precondition: `d` must be positive.
  @inlinable
  public func floor(_ d: Self) -> Self {
    precondition(d > 0)
    let (q, r) = quotientAndRemainder(dividingBy: d)
    return r < 0 ? q - 1 : q
  }

  /// Returns the quotient of `self` divided by `d`, rounded toward positive infinity.
  ///
  /// ```swift
  /// (-7).ceil(3)  // -2
  /// ```
  ///
  /// - Precondition: `d` must be positive.
  @inlinable
  public func ceil(_ d: Self) -> Self {
    precondition(d > 0)
    let (q, r) = quotientAndRemainder(dividingBy: d)
    return r > 0 ? q + 1 : q
  }

  /// Returns the nonnegative remainder of `self` divided by `d`.
  ///
  /// The result is in `0..<d`, even when `self` is negative.
  ///
  /// ```swift
  /// (-7).mod(3)  // 2
  /// ```
  ///
  /// - Precondition: `d` must be positive.
  @inlinable
  public func mod(_ d: Self) -> Self {
    precondition(d > 0)
    let r = quotientAndRemainder(dividingBy: d).remainder
    return r < 0 ? r + d : r
  }
}
