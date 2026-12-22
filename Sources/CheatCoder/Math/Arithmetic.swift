import AtCoder
import CxxMath
import AtCoderAdditionals

// (astra) 日本語名は競プロ用語から探すための入口。非推奨の警告で英語の呼び出し方を示す。
// ceil・floor・mod は AtCoderAdditionals、gcd・lcm は AcFoundation、pow_mod は ACL にある。

public extension Sequence where Element: AdditiveArithmetic {
  /// 総和。標準の reduce に初期値 0 と + を渡す。空なら 0。
  ///
  ///     [3, 1, 4].reduce(0, +)  // 8
  @available(*, deprecated, message: "reduce(0, +)")
  func 総和() -> Element {
    reduce(.zero, +)
  }
}

// (claude) AcFoundation の IOReader にも Numeric プロトコルがあるので、標準のものは Swift.Numeric と書く。
public extension Sequence where Element: Swift.Numeric {
  /// 総積。標準の reduce に初期値 1 と * を渡す。空なら 1。
  /// 2 つの列の直積は関数の `product(_:_:)`（`直積`）。
  ///
  ///     [3, 1, 4].reduce(1, *)  // 12
  @available(*, deprecated, message: "reduce(1, *)")
  func 総積() -> Element {
    reduce(1, *)
  }
}

public extension BinaryInteger {
  /// 切り上げ除算。正の整数で割り、商を正の無限大側に丸める。
  ///
  ///     7.切り上げ除算(2)     // 4
  ///     (-7).切り上げ除算(2)  // -3
  @available(*, deprecated, renamed: "ceil(_:)")
  func 切り上げ除算(_ d: Self) -> Self {
    self.ceil(d)
  }

  /// 切り捨て除算。正の整数で割り、商を負の無限大側に丸める。
  ///
  ///     (-7).切り捨て除算(2)  // -4（-7 / 2 は -3）
  @available(*, deprecated, renamed: "floor(_:)")
  func 切り捨て除算(_ d: Self) -> Self {
    self.floor(d)
  }

  /// 正の整数 d で割った余りを 0..<d の範囲で返す。
  ///
  ///     (-7).非負の剰余(3)  // 2（-7 % 3 は -1）
  @available(*, deprecated, renamed: "mod(_:)")
  func 非負の剰余(_ d: Self) -> Self {
    self.mod(d)
  }
}

/// 最大公約数。AcFoundation の gcd(_:_:)。
///
///     gcd(12, 18)  // 6
@available(*, deprecated, renamed: "gcd(_:_:)")
public func 最大公約数(_ a: Int, _ b: Int) -> Int {
  gcd(a, b)
}

/// 最小公倍数。AcFoundation の lcm(_:_:)。積がオーバーフローしない範囲で使う。
///
///     lcm(4, 6)  // 12
@available(*, deprecated, renamed: "lcm(_:_:)")
public func 最小公倍数(_ a: Int, _ b: Int) -> Int {
  lcm(a, b)
}

/// 繰り返し二乗法。x の n 乗を m で割った余り。ACL の pow_mod(_:_:_:)。
///
///     pow_mod(2, 10, 1000)  // 24
@available(*, deprecated, renamed: "pow_mod(_:_:_:)")
public func 繰り返し二乗法(_ x: Int, _ n: Int, _ m: Int) -> Int {
  pow_mod(x, n, m)
}

public extension BinaryInteger {
  /// 約数列挙。i * i <= n の範囲で i と n / i を組にして集め、昇順で返す。O(√n)。
  /// AtCoderKit には無いので、提出では関数ごと写す。
  ///
  ///     12.divisors()  // [1, 2, 3, 4, 6, 12]
  func divisors() -> [Self] {
    precondition(self > 0)
    var small: [Self] = []
    var large: [Self] = []
    var i: Self = 1
    while i * i <= self {
      if self % i == 0 {
        small.append(i)
        if i * i != self { large.append(self / i) }
      }
      i += 1
    }
    return small + large.reversed()
  }

  /// 約数列挙。使い方は `divisors()` を参照。
  @available(*, deprecated, renamed: "divisors()")
  func 約数列挙() -> [Self] {
    divisors()
  }

  /// 素因数分解。素因数と指数の組を昇順で返す。試し割りで O(√n)。
  /// AtCoderKit には無いので、提出では関数ごと写す。
  ///
  ///     360.primeFactors()  // [(2, 3), (3, 2), (5, 1)]
  func primeFactors() -> [(prime: Self, exponent: Int)] {
    precondition(self > 0)
    var n = self
    var result: [(prime: Self, exponent: Int)] = []
    var p: Self = 2
    while p <= n / p {
      var e = 0
      while n % p == 0 {
        n /= p
        e += 1
      }
      if e > 0 { result.append((p, e)) }
      p += 1
    }
    if n > 1 { result.append((n, 1)) }
    return result
  }

  /// 素因数分解。使い方は `primeFactors()` を参照。
  @available(*, deprecated, renamed: "primeFactors()")
  func 素因数分解() -> [(prime: Self, exponent: Int)] {
    primeFactors()
  }

  /// 桁和。0 以上の整数の 10 進表記の各桁を足す。
  /// 文字列から求めるなら `s.compactMap(\.wholeNumberValue).reduce(0, +)`。
  ///
  ///     1234.digitSum()  // 10
  func digitSum() -> Self {
    precondition(self >= 0)
    var n = self
    var total: Self = 0
    while n > 0 {
      total += n % 10
      n /= 10
    }
    return total
  }

  /// 桁和。使い方は `digitSum()` を参照。
  @available(*, deprecated, renamed: "digitSum()")
  func 桁和() -> Self {
    digitSum()
  }
}

public extension FixedWidthInteger {
  /// 整数平方根。非負の n に対し、x² ≤ n を満たす最大の整数 x を返す。
  /// x² があふれないよう、x と n / x を比較して二分探索する。
  ///
  ///     15.integerSquareRoot()  // 3
  ///     16.integerSquareRoot()  // 4
  func integerSquareRoot() -> Self {
    precondition(self >= 0)
    guard self > 1 else { return self }
    var low: Self = 1
    var high = self
    while high - low > 1 {
      let mid = low + (high - low) / 2
      if mid <= self / mid {
        low = mid
      } else {
        high = mid
      }
    }
    return low
  }

  /// 整数平方根。使い方は `integerSquareRoot()` を参照。
  @available(*, deprecated, renamed: "integerSquareRoot()")
  func 整数平方根() -> Self {
    integerSquareRoot()
  }
}

public extension Int {
  /// 素数なら true を返す。負の数、0、1 は false。
  ///
  ///     97.素数判定  // true
  @available(*, deprecated, renamed: "isPrime")
  var 素数判定: Bool { isPrime }
}

/// 素数列挙。エラトステネスの篩で n 以下の素数を昇順に返す。
/// p より小さい素因数の倍数は消してあるので、p² から消す。
///
///     primes(upTo: 11)  // [2, 3, 5, 7, 11]
public func primes(upTo n: Int) -> [Int] {
  guard n >= 2 else { return [] }
  var prime = Array(repeating: true, count: n + 1)
  for p in 2..<(n.integerSquareRoot() + 1) where prime[p] {
    for multiple in stride(from: p * p, through: n, by: p) {
      prime[multiple] = false
    }
  }
  return (2...n).filter { prime[$0] }
}

/// 素数列挙。上限を含む。使い方は `primes(upTo:)` を参照。
@available(*, deprecated, renamed: "primes(upTo:)")
public func 素数列挙(upTo n: Int) -> [Int] {
  primes(upTo: n)
}

public extension BinaryInteger {
  private func digits(radix: Int) -> [Int] {
    precondition(self >= 0)
    return String(self, radix: radix).utf8.map { Int($0 - UInt8(ascii: "0")) }
  }

  /// 非負の整数を上の桁から並べる。先頭の 0 は付けず、0 は [0] とする。
  ///
  ///     10.binaryDigits()  // [1, 0, 1, 0]
  func binaryDigits() -> [Int] {
    digits(radix: 2)
  }

  /// 二進数の桁列。使い方は `binaryDigits()` を参照。
  @available(*, deprecated, renamed: "binaryDigits()")
  func 二進数の桁列() -> [Int] {
    binaryDigits()
  }

  /// 非負の整数を上の桁から並べる。入力の先頭の 0 も必要なら文字列のまま扱う。
  ///
  ///     305.decimalDigits()  // [3, 0, 5]
  func decimalDigits() -> [Int] {
    digits(radix: 10)
  }

  /// 十進数の桁列。使い方は `decimalDigits()` を参照。
  @available(*, deprecated, renamed: "decimalDigits()")
  func 十進数の桁列() -> [Int] {
    decimalDigits()
  }

  /// 正の整数を 2 で割れるだけ割る。末尾の 0 ビットの個数だけ右にシフトする。
  ///
  ///     40.oddPart()  // 5
  func oddPart() -> Self {
    precondition(self > 0)
    return self >> trailingZeroBitCount
  }

  /// 2 で割れるだけ割る。使い方は `oddPart()` を参照。
  @available(*, deprecated, renamed: "oddPart()")
  func 二で割れるだけ割る() -> Self {
    oddPart()
  }
}

/// Counts positive divisors of each integer from 1 through n.
///
/// Index zero is unused and contains zero.
///
///     divisorCounts(upTo: 6)  // [0, 1, 2, 2, 3, 2, 4]
///
/// - Complexity: O(n log n) time and O(n) space.
public func divisorCounts(upTo n: Int) -> [Int] {
  precondition(n >= 0)
  var counts = Array(repeating: 0, count: n + 1)
  for divisor in 1..<counts.count {
    for multiple in stride(from: divisor, through: n, by: divisor) {
      counts[multiple] += 1
    }
  }
  return counts
}

/// 1 から n までの正の約数の個数を添字順に並べた表。添字 0 の値は 0。
@available(*, deprecated, renamed: "divisorCounts(upTo:)")
public func 約数個数表(upTo n: Int) -> [Int] {
  divisorCounts(upTo: n)
}

public extension BinaryInteger {
  /// Divides a positive integer by its largest square divisor.
  ///
  ///     72.squareFreePart()  // 2
  ///
  /// Two positive integers have a square product exactly when their
  /// square-free parts are equal.
  func squareFreePart() -> Self {
    primeFactors().reduce(1) { product, factor in
      factor.exponent.isMultiple(of: 2) ? product : product * factor.prime
    }
  }

  /// 正整数を最大の平方因子で割った値
  @available(*, deprecated, renamed: "squareFreePart()")
  func 平方因子除去() -> Self {
    squareFreePart()
  }
}

public extension FixedWidthInteger {
  /// Whether the value is the square of an integer, including zero.
  var isPerfectSquare: Bool {
    guard self >= 0 else { return false }
    let root = integerSquareRoot()
    return root * root == self
  }

  /// 平方数なら true。0 を含み、負数を除く。
  @available(*, deprecated, renamed: "isPerfectSquare")
  var 平方数判定: Bool { isPerfectSquare }
}

public extension FixedWidthInteger {
  /// Returns the largest integer whose cube does not exceed this nonnegative value.
  ///
  ///     26.integerCubeRoot()  // 2
  ///
  /// Runs in O(log n) time and avoids overflow when testing a candidate.
  @inlinable
  func integerCubeRoot() -> Self {
    precondition(self >= 0)
    guard self > 1 else { return self }
    var low: Self = 1
    var high = self
    while high - low > 1 {
      let mid = low + (high - low) / 2
      if mid <= self / mid / mid {
        low = mid
      } else {
        high = mid
      }
    }
    return low
  }

  /// 非負整数の立方根の整数部分
  @available(*, deprecated, renamed: "integerCubeRoot()")
  func 整数立方根() -> Self {
    integerCubeRoot()
  }
}
