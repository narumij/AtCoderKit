public extension Int {
  /// Returns the exact number of ways to choose k elements from self elements.
  ///
  /// ```swift
  /// 5.choose(2)  // 10
  /// ```
  ///
  /// Requires a nonnegative population and a result representable by Int.
  /// Returns zero for k outside 0...self. Runs in O(min(k, self - k)) time for valid k.
  @inlinable
  func choose(_ k: Int) -> Int {
    precondition(self >= 0)
    guard k >= 0 && k <= self else { return 0 }
    let r = Swift.min(k, self - k)
    var result = 1
    for i in 0..<r {
      result = Int(Int128(result) * Int128(self - i) / Int128(i + 1))
    }
    return result
  }

  /// 異なる n 個から k 個を選ぶ組合せの数
  ///
  /// 選ぶ順序を区別しない場合の数を ₙCₖ と書く。0 ≤ k ≤ n のとき、ₙCₖ = n! / (k! × (n − k)!) となる。
  /// 5 人から 2 人を順に選ぶ方法は 5 × 4 = 20 通りある。同じ 2 人を逆順でも数えているため、組合せは 20 / 2! = 10 通りとなる。
  /// n は非負とし、k が 0...n の範囲外なら 0 を返す。法を取らず、結果が Int に収まる範囲で使用する。
  ///
  /// ```swift
  /// 5.choose(2)  // 10
  /// ```
  @available(*, deprecated, renamed: "choose(_:)")
  func 組合せ数(_ k: Int) -> Int {
    choose(k)
  }

  /// Returns the exponent of the given prime in the factorial of self.
  ///
  /// ```swift
  /// 10.factorialExponent(ofPrime: 2)  // 8
  /// ```
  ///
  /// Requires a nonnegative argument and a prime divisor. Primality is not checked.
  /// Runs in O(logₚ n) time without constructing the factorial or powers of p.
  @inlinable
  func factorialExponent(ofPrime p: Int) -> Int {
    precondition(self >= 0 && p >= 2)
    var n = self
    var exponent = 0
    while n >= p {
      n /= p
      exponent += n
    }
    return exponent
  }

  /// 階乗 n! に含まれる素数 p の指数
  ///
  /// 1 から n までの整数のうち、p の倍数は少なくとも一つ、p² の倍数はさらに一つの因子 p をもつ。
  /// したがって指数は ⌊n/p⌋ + ⌊n/p²⌋ + ⌊n/p³⌋ + … となる。商が 0 になれば、それ以降の項も 0 である。
  /// 10! に含まれる 2 は、偶数から 5 個、4 の倍数からさらに 2 個、8 の倍数からさらに 1 個で、合計 8 個となる。p の素数判定は行わない。
  ///
  /// ```swift
  /// 10.factorialExponent(ofPrime: 2)  // 8
  /// ```
  @available(*, deprecated, renamed: "factorialExponent(ofPrime:)")
  func 階乗の素因数指数(_ p: Int) -> Int {
    factorialExponent(ofPrime: p)
  }
}
