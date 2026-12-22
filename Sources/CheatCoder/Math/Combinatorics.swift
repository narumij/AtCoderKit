public extension Int {
  /// Returns the exact number of ways to choose k elements from self elements.
  ///
  ///     5.choose(2)  // 10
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

  /// n 個から k 個を選ぶ組合せの数。法を取らず、結果が Int に収まる範囲で使用する。
  @available(*, deprecated, renamed: "choose(_:)")
  func 組合せ数(_ k: Int) -> Int {
    choose(k)
  }

  /// Returns the exponent of the given prime in the factorial of self.
  ///
  ///     10.factorialExponent(ofPrime: 2)  // 8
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

  /// n! の素因数分解における素数 p の指数。p の素数判定は省略する。
  @available(*, deprecated, renamed: "factorialExponent(ofPrime:)")
  func 階乗の素因数指数(_ p: Int) -> Int {
    factorialExponent(ofPrime: p)
  }
}
