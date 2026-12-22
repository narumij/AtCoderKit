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

public extension Int {
  /// Counts ordered selections without replacement in O(k) time.
  /// Requires a nonnegative receiver and a result representable by Int.
  ///
  /// ```swift
  /// 5.permutationCount(2)  // 20
  /// ```
  @inlinable
  func permutationCount(_ k: Int) -> Int {
    precondition(self >= 0)
    guard k >= 0 && k <= self else { return 0 }
    return (0..<k).reduce(1) { $0 * (self - $1) }
  }

  /// 順序を区別し、重複を許さない順列の数
  ///
  /// 異なる n 個から k 個を順に選ぶ方法を ₙPₖ と書く。1 番目は n 通り、2 番目は n − 1 通りと、選ぶたびに候補が一つずつ減る。
  /// 5 人から委員長と副委員長を 1 人ずつ選ぶ方法は 5 × 4 = 20 通りである。
  ///
  /// ```swift
  /// 5.permutationCount(2)  // 20
  /// ```
  @available(*, deprecated, renamed: "permutationCount(_:)")
  func 順列数(_ k: Int) -> Int {
    permutationCount(k)
  }

  /// Returns the factorial of a nonnegative integer in O(n) time.
  /// Requires a nonnegative receiver and a result representable by Int.
  ///
  /// ```swift
  /// 5.factorial()  // 120
  /// ```
  @inlinable
  func factorial() -> Int {
    permutationCount(self)
  }

  /// 非負整数の階乗
  ///
  /// 1 から n までの整数の積を n! と書く。異なる n 個をすべて並べる順列の数に等しい。
  /// 5! = 5 × 4 × 3 × 2 × 1 = 120 となる。何も並べない方法は 1 通りなので 0! = 1 と定める。
  ///
  /// ```swift
  /// 5.factorial()  // 120
  /// ```
  @available(*, deprecated, renamed: "factorial()")
  func 階乗() -> Int {
    factorial()
  }

  /// Counts unordered selections with replacement in O(min(k, n)) time.
  /// Requires a nonnegative receiver and a result representable by Int.
  ///
  /// ```swift
  /// 5.multichoose(2)  // 15
  /// ```
  @inlinable
  func multichoose(_ k: Int) -> Int {
    precondition(self >= 0)
    if k == 0 { return 1 }
    guard self > 0 && k > 0 else { return 0 }
    return (self - 1 + k).choose(k)
  }

  /// 重複を許す組合せの数
  ///
  /// n 種類から重複を許して k 個を選び、順序を区別しない場合の数を ₙHₖ と書く。
  /// 選んだ k 個を丸で表し、種類の境目に n − 1 本の仕切りを置く。丸を置く k か所を選べば、各種類の個数が決まる。
  /// 5 種類から 2 個を選ぶ場合は、丸 2 個と仕切り 4 本を並べるので ₆C₂ = 15 通りとなる。
  ///
  /// ```swift
  /// 5.multichoose(2)  // 15
  /// ```
  @available(*, deprecated, renamed: "multichoose(_:)")
  func 重複組合せ数(_ k: Int) -> Int {
    multichoose(k)
  }

  /// Counts ordered selections with replacement in O(k) time.
  /// Requires a nonnegative receiver and a result representable by Int.
  ///
  /// ```swift
  /// 5.repeatedPermutationCount(2)  // 25
  /// ```
  @inlinable
  func repeatedPermutationCount(_ k: Int) -> Int {
    precondition(self >= 0)
    guard k >= 0 else { return 0 }
    if k == 0 { return 1 }
    if self < 2 { return self }
    return repeatElement(self, count: k).reduce(1, *)
  }

  /// 重複を許す順列の数
  ///
  /// n 種類から繰り返し選んで k 個を並べるとき、各位置で n 通りの選択がある。積の法則により全部で nᵏ 通りとなる。
  /// 5 種類の文字で長さ 2 の列を作る方法は 5 × 5 = 25 通りである。長さ 0 の列は空列の 1 通りとする。
  ///
  /// ```swift
  /// 5.repeatedPermutationCount(2)  // 25
  /// ```
  @available(*, deprecated, renamed: "repeatedPermutationCount(_:)")
  func 重複順列数(_ k: Int) -> Int {
    repeatedPermutationCount(k)
  }
}
