public extension Int {
  /// Returns the sum of the integers from 1 through n in constant time.
  /// Requires a nonnegative receiver and a result representable by Int.
  ///
  /// ```swift
  /// 5.triangularNumber()  // 15
  /// ```
  @inlinable
  func triangularNumber() -> Int {
    arithmeticSum(first: 1, difference: 1, count: self)
  }

  /// 第 n 三角数
  ///
  /// 1 段目に 1 個、2 段目に 2 個と、n 段目まで点を並べた三角形の点の総数を三角数という。
  /// 同じ三角形を逆向きにして組み合わせると n 行 n + 1 列の長方形になる。したがって 1 + … + n = n(n + 1)/2 となる。
  ///
  /// ```swift
  /// 5.triangularNumber()  // 15
  /// ```
  @available(*, deprecated, renamed: "triangularNumber()")
  func 三角数() -> Int {
    triangularNumber()
  }

  /// Returns the sum of the squares from 1 through n in constant time.
  /// Requires a nonnegative receiver and a result representable by Int.
  ///
  /// ```swift
  /// 5.sumOfSquares()  // 55
  /// ```
  @inlinable
  func sumOfSquares() -> Int {
    precondition(self >= 0)
    let n = Int128(self)
    return Int(n * (n + 1) * (2 * n + 1) / 6)
  }

  /// 1 から n までの整数の平方和
  ///
  /// 1² + 2² + … + n² = n(n + 1)(2n + 1)/6 となる。
  /// この式は (k + 1)³ − k³ = 3k² + 3k + 1 を k = 1 から n まで足して得られる。左辺では途中の項が消えて (n + 1)³ − 1 が残る。
  /// 例えば 1² + 2² + 3² + 4² + 5² = 55 である。
  ///
  /// ```swift
  /// 5.sumOfSquares()  // 55
  /// ```
  @available(*, deprecated, renamed: "sumOfSquares()")
  func 平方和() -> Int {
    sumOfSquares()
  }

  /// Returns the sum of the cubes from 1 through n in constant time.
  /// Requires a nonnegative receiver and a result representable by Int.
  ///
  /// ```swift
  /// 5.sumOfCubes()  // 225
  /// ```
  @inlinable
  func sumOfCubes() -> Int {
    let sum = triangularNumber()
    return sum * sum
  }

  /// 1 から n までの整数の立方和
  ///
  /// 1³ + 2³ + … + n³ は、1 から n までの和を二乗した値に等しい。
  /// 第 k 三角数を Tₖ とすると、隣り合う三角数の差は k、和は k² である。したがって二乗の差は k × k² = k³ となる。
  /// これを足すと途中の項が消え、Tₙ² が残る。例えば 1³ + … + 5³ = 15² = 225 である。
  ///
  /// ```swift
  /// 5.sumOfCubes()  // 225
  /// ```
  @available(*, deprecated, renamed: "sumOfCubes()")
  func 立方和() -> Int {
    sumOfCubes()
  }
}
