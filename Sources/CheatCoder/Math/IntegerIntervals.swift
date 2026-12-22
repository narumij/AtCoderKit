import AtCoderAdditionals

public extension ClosedRange where Bound == Int {
  /// Counts integers congruent to a given value modulo a positive divisor.
  ///
  ///     (-5...7).countCongruent(to: -1, modulo: 4)  // 4 (-5, -1, 3, 7)
  ///
  /// The result must fit in Int. Runs in constant time.
  @inlinable
  func countCongruent(to value: Int, modulo divisor: Int) -> Int {
    let d = Int128(divisor)
    let first = (Int128(lowerBound) - Int128(value)).ceil(d)
    let last = (Int128(upperBound) - Int128(value)).floor(d)
    return Int(last - first + 1)
  }

  /// 正の整数で割った余りが指定値と等しい整数の個数。負の指定値も同じ剰余類として扱う。
  @available(*, deprecated, renamed: "countCongruent(to:modulo:)")
  func 合同な整数の個数(_ value: Int, 法 divisor: Int) -> Int {
    countCongruent(to: value, modulo: divisor)
  }

  /// Counts multiples of a positive divisor, including zero if present.
  ///
  ///     (-6...3).countMultiples(of: 3)  // 4
  ///
  /// The result must fit in Int. Runs in constant time.
  @inlinable
  func countMultiples(of divisor: Int) -> Int {
    countCongruent(to: 0, modulo: divisor)
  }

  /// 区間内の倍数の個数。区間に 0 があれば 0 も数える。
  @available(*, deprecated, renamed: "countMultiples(of:)")
  func 倍数の個数(_ divisor: Int) -> Int {
    countMultiples(of: divisor)
  }
}

public extension ClosedRange where Bound: FixedWidthInteger {
  /// Counts distinct perfect squares in the interval, including zero.
  ///
  ///     (-1...9).countPerfectSquares()  // 4 (0, 1, 4, 9)
  func countPerfectSquares() -> Bound {
    guard upperBound >= 0 else { return 0 }
    let last = upperBound.integerSquareRoot()
    if lowerBound <= 0 { return last + 1 }
    return last - (lowerBound - 1).integerSquareRoot()
  }

  /// 区間内の平方数の個数。0 を含み、同じ平方数は一度だけ数える。
  @available(*, deprecated, renamed: "countPerfectSquares()")
  func 平方数の個数() -> Bound {
    countPerfectSquares()
  }
}
