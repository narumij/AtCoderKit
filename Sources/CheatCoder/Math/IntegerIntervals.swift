import AtCoderAdditionals

public extension ClosedRange where Bound == Int {
  /// Counts integers congruent to a given value modulo a positive divisor.
  ///
  /// ```swift
  /// (-5...7).countCongruent(to: -1, modulo: 4)  // 4 (-5, -1, 3, 7)
  /// ```
  ///
  /// The result must fit in Int. Runs in constant time.
  @inlinable
  func countCongruent(to value: Int, modulo divisor: Int) -> Int {
    let d = Int128(divisor)
    let first = (Int128(lowerBound) - Int128(value)).ceil(d)
    let last = (Int128(upperBound) - Int128(value)).floor(d)
    return Int(last - first + 1)
  }

  /// 閉区間内で指定した整数と合同な整数の個数
  ///
  /// 正整数 d が x − a を割り切るとき、x と a は d を法として合同であるといい、x ≡ a (mod d) と書く。
  /// x = a + kd と表せるので、L ≤ x ≤ R を満たす整数 k の範囲は ⌈(L − a)/d⌉ 以上、⌊(R − a)/d⌋ 以下となる。
  /// −5 から 7 までで −1 と 4 を法として合同な整数は、−5、−1、3、7 の 4 個である。
  ///
  /// ```swift
  /// (-5...7).countCongruent(to: -1, modulo: 4)  // 4
  /// ```
  @available(*, deprecated, renamed: "countCongruent(to:modulo:)")
  func 合同な整数の個数(_ value: Int, 法 divisor: Int) -> Int {
    countCongruent(to: value, modulo: divisor)
  }

  /// Counts multiples of a positive divisor, including zero if present.
  ///
  /// ```swift
  /// (-6...3).countMultiples(of: 3)  // 4
  /// ```
  ///
  /// The result must fit in Int. Runs in constant time.
  @inlinable
  func countMultiples(of divisor: Int) -> Int {
    countCongruent(to: 0, modulo: divisor)
  }

  /// 閉区間内の倍数の個数
  ///
  /// 正整数 d に整数 k を掛けた数を d の倍数という。k = 0 の場合も含む。
  /// L ≤ kd ≤ R の各辺を d で割ると、整数 k は ⌈L/d⌉ から ⌊R/d⌋ までの範囲をとる。
  /// −6 から 3 までの 3 の倍数は −6、−3、0、3 の 4 個である。
  ///
  /// ```swift
  /// (-6...3).countMultiples(of: 3)  // 4
  /// ```
  @available(*, deprecated, renamed: "countMultiples(of:)")
  func 倍数の個数(_ divisor: Int) -> Int {
    countMultiples(of: divisor)
  }
}

public extension ClosedRange where Bound: FixedWidthInteger {
  /// Counts distinct perfect squares in the interval, including zero.
  ///
  /// ```swift
  /// (-1...9).countPerfectSquares()  // 4 (0, 1, 4, 9)
  /// ```
  func countPerfectSquares() -> Bound {
    guard upperBound >= 0 else { return 0 }
    let last = upperBound.integerSquareRoot()
    if lowerBound <= 0 { return last + 1 }
    return last - (lowerBound - 1).integerSquareRoot()
  }

  /// 閉区間内の平方数の個数
  ///
  /// 0 以上 N 以下の平方数は 0²、1²、…、⌊√N⌋² の計 ⌊√N⌋ + 1 個である。負の数は平方数にならない。
  /// L 以上 R 以下の個数は、R 以下の個数から L − 1 以下の個数を引いて求める。
  /// 4 以上 16 以下では 0、1、4、9、16 から 0 と 1 を除き、4、9、16 の 3 個が残る。
  ///
  /// ```swift
  /// (4...16).countPerfectSquares()  // 3
  /// ```
  @available(*, deprecated, renamed: "countPerfectSquares()")
  func 平方数の個数() -> Bound {
    countPerfectSquares()
  }
}
