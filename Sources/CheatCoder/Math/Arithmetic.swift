import AtCoder
import CxxMath
import AtCoderAdditionals

// (astra) 日本語名は競プロ用語から探すための入口。非推奨の警告で英語の呼び出し方を示す。
// ceil・floor・mod は AtCoderAdditionals、gcd・lcm は AcFoundation、pow_mod は ACL にある。

public extension Sequence where Element: AdditiveArithmetic {
  /// 数列の総和
  ///
  /// 各項をすべて足した値を総和といい、記号 Σ で表す。
  /// 例として、1 から 4 までの総和は 1 + 2 + 3 + 4 = 10 となる。空列の総和は 0 とする。
  ///
  /// ```swift
  /// [1, 2, 3, 4].reduce(0, +)  // 10
  /// ```
  @available(*, deprecated, message: "reduce(0, +)")
  func 総和() -> Element {
    reduce(.zero, +)
  }
}

// (claude) AcFoundation の IOReader にも Numeric プロトコルがあるので、標準のものは Swift.Numeric と書く。
public extension Sequence where Element: Swift.Numeric {
  /// 数列の総積
  ///
  /// 各項をすべて掛けた値を総積といい、記号 Π で表す。
  /// 1 から n までの総積を階乗 n! という。空列の総積は 1 であり、0! = 1 となる。
  ///
  /// ```swift
  /// [1, 2, 3, 4].reduce(1, *)  // 24
  /// ```
  @available(*, deprecated, message: "reduce(1, *)")
  func 総積() -> Element {
    reduce(1, *)
  }
}

public extension BinaryInteger {
  /// 商の切り上げ
  ///
  /// 正の整数 d に対し、⌈n/d⌉ は n/d 以上の最小の整数を表す。
  /// 7 個を 2 個ずつ箱に入れるには、3 箱では 1 個余るため 4 箱を要する。
  /// 負の数でも数直線上で右へ丸めるため、⌈−3.5⌉ = −3 となる。
  ///
  /// ```swift
  /// 7.ceil(2)     // 4
  /// (-7).ceil(2)  // -3
  /// ```
  @available(*, deprecated, renamed: "ceil(_:)")
  func 切り上げ除算(_ d: Self) -> Self {
    self.ceil(d)
  }

  /// 商の切り捨て
  ///
  /// 正の整数 d に対し、⌊n/d⌋ は n/d 以下の最大の整数を表す。
  /// −4 ≤ −3.5 < −3 より、⌊−7/2⌋ = −4 となる。
  /// Swift の整数除算は 0 に向けて丸めるため、−7 / 2 は −3 となる。
  ///
  /// ```swift
  /// (-7).floor(2)  // -4
  /// ```
  @available(*, deprecated, renamed: "floor(_:)")
  func 切り捨て除算(_ d: Self) -> Self {
    self.floor(d)
  }

  /// 整数の除法における非負の余り
  ///
  /// 整数 n と正の整数 d に対し、n = dq + r、0 ≤ r < d を満たす整数 q と r は一意に定まる。
  /// このとき q は ⌊n/d⌋、r は余りである。−7 = 3 × (−3) + 2 より、余りは 2 となる。
  /// Swift の % では商を 0 に向けて丸めるため、−7 % 3 は −1 となる。
  ///
  /// ```swift
  /// (-7).mod(3)  // 2
  /// ```
  @available(*, deprecated, renamed: "mod(_:)")
  func 非負の剰余(_ d: Self) -> Self {
    self.mod(d)
  }
}

/// 最大公約数（GCD）
///
/// 二つの正整数をともに割り切る正整数を公約数という。そのうち最大のものが最大公約数である。
/// 12 と 18 の公約数は 1、2、3、6 であるため、最大公約数は 6 となる。
///
/// ```swift
/// gcd(12, 18)  // 6
/// ```
@available(*, deprecated, renamed: "gcd(_:_:)")
public func 最大公約数(_ a: Int, _ b: Int) -> Int {
  gcd(a, b)
}

/// 最小公倍数（LCM）
///
/// 二つの正整数に共通する正の倍数のうち、最小のものを最小公倍数という。
/// 4 と 6 の正の公倍数は 12、24、36、… である。
/// 正整数 a、b について、最大公約数と最小公倍数の積は ab に等しい。積の桁あふれに注意する。
///
/// ```swift
/// lcm(4, 6)  // 12
/// ```
@available(*, deprecated, renamed: "lcm(_:_:)")
public func 最小公倍数(_ a: Int, _ b: Int) -> Int {
  lcm(a, b)
}

/// 繰り返し二乗法による累乗の剰余
///
/// 指数を 2 の累乗の和に分けると、同じ数を何度も掛ける手間を省ける。
/// 例えば 13 = 8 + 4 + 1 より、x¹³ = x⁸ × x⁴ × x となる。x²、x⁴、x⁸ は順に二乗して求める。
/// 積を求めるたびに法 m で割った余りに置き換えても、最後の余りは変わらない。
///
/// ```swift
/// pow_mod(2, 10, 1000)  // 24
/// ```
@available(*, deprecated, renamed: "pow_mod(_:_:_:)")
public func 繰り返し二乗法(_ x: Int, _ n: Int, _ m: Int) -> Int {
  pow_mod(x, n, m)
}

public extension BinaryInteger {
  /// 約数列挙。i * i <= n の範囲で i と n / i を組にして集め、昇順で返す。O(√n)。
  ///
  /// ```swift
  /// 12.divisors()  // [1, 2, 3, 4, 6, 12]
  /// ```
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

  /// 正の約数の昇順列挙
  ///
  /// 正整数 n を割り切る正整数 d を n の約数という。d が約数なら n/d も約数である。
  /// 36 の約数は 1 と 36、2 と 18、3 と 12、4 と 9、6 と 6 の組になる。
  /// 各組の小さい方は √36 以下であり、同じ数が対になる 6 は一度だけ数える。
  ///
  /// ```swift
  /// 36.divisors()  // [1, 2, 3, 4, 6, 9, 12, 18, 36]
  /// ```
  @available(*, deprecated, renamed: "divisors()")
  func 約数列挙() -> [Self] {
    divisors()
  }

  /// 素因数分解。素因数と指数の組を昇順で返す。試し割りで O(√n)。
  ///
  /// ```swift
  /// 360.primeFactors()  // [(2, 3), (3, 2), (5, 1)]
  /// ```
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

  /// 素因数と指数の組
  ///
  /// 2 以上の整数は、順序を除いてただ一通りに素数の積で表せる。
  /// 360 = 2³ × 3² × 5 では、素因数 2、3、5 の指数はそれぞれ 3、2、1 である。
  /// 約数は各指数を 0 から元の指数まで選んで作るため、全部で 4 × 3 × 2 = 24 個ある。
  ///
  /// ```swift
  /// 360.primeFactors()  // [(2, 3), (3, 2), (5, 1)]
  /// ```
  @available(*, deprecated, renamed: "primeFactors()")
  func 素因数分解() -> [(prime: Self, exponent: Int)] {
    primeFactors()
  }

  /// 桁和。0 以上の整数の 10 進表記の各桁を足す。
  /// 文字列から求めるなら `s.compactMap(\.wholeNumberValue).reduce(0, +)`。
  ///
  /// ```swift
  /// 1234.digitSum()  // 10
  /// ```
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

  /// 十進表記の桁和
  ///
  /// 各桁の数字を足した値を桁和という。123 の桁和は 1 + 2 + 3 = 6 である。
  /// 10 を 9 で割った余りは 1 なので、10 の各累乗も 9 で割ると 1 余る。
  /// したがって、元の数と桁和は 9 で割った余りが等しい。3 についても同様である。
  ///
  /// ```swift
  /// 123.digitSum()  // 6
  /// ```
  @available(*, deprecated, renamed: "digitSum()")
  func 桁和() -> Self {
    digitSum()
  }
}

public extension FixedWidthInteger {
  /// 整数平方根。非負の n に対し、x² ≤ n を満たす最大の整数 x を返す。
  /// x² があふれないよう、x と n / x を比較して二分探索する。
  ///
  /// ```swift
  /// 15.integerSquareRoot()  // 3
  /// 16.integerSquareRoot()  // 4
  /// ```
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

  /// 平方根の整数部分
  ///
  /// 非負整数 n に対し、r² ≤ n < (r + 1)² を満たす非負整数 r を求める。
  /// 3² ≤ 15 < 4² より、√15 の整数部分は 3 である。16 ではちょうど 4 となる。
  ///
  /// ```swift
  /// 15.integerSquareRoot()  // 3
  /// ```
  @available(*, deprecated, renamed: "integerSquareRoot()")
  func 整数平方根() -> Self {
    integerSquareRoot()
  }
}

public extension Int {
  /// 素数の判定
  ///
  /// 2 以上の整数のうち、正の約数が 1 とその数自身の二つだけであるものを素数という。
  /// 1 の正の約数は一つしかないため、1 は素数に含めない。
  ///
  /// ```swift
  /// 97.isPrime  // true
  /// ```
  @available(*, deprecated, renamed: "isPrime")
  var 素数判定: Bool { isPrime }
}

/// 素数列挙。エラトステネスの篩で n 以下の素数を昇順に返す。
/// p より小さい素因数の倍数は消してあるので、p² から消す。
///
/// ```swift
/// primes(upTo: 11)  // [2, 3, 5, 7, 11]
/// ```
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

/// エラトステネスの篩による素数列挙
///
/// 2 から上限 n までの整数を並べ、小さい素数から順に、その素数自身を除く倍数を消す。
/// 合成数は必ず √n 以下の素因数をもつため、√n 以下の素数について処理すれば十分である。
///
/// ```swift
/// primes(upTo: 11)  // [2, 3, 5, 7, 11]
/// ```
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
  /// ```swift
  /// 10.binaryDigits()  // [1, 0, 1, 0]
  /// ```
  func binaryDigits() -> [Int] {
    digits(radix: 2)
  }

  /// 二進数の桁列
  ///
  /// 右端から順に 1、2、4、8、… の位を表す。
  /// 10 = 1 × 8 + 0 × 4 + 1 × 2 + 0 × 1 なので、二進表記は 1010 となる。
  ///
  /// ```swift
  /// 10.binaryDigits()  // [1, 0, 1, 0]
  /// ```
  @available(*, deprecated, renamed: "binaryDigits()")
  func 二進数の桁列() -> [Int] {
    binaryDigits()
  }

  /// 非負の整数を上の桁から並べる。入力の先頭の 0 も必要なら文字列のまま扱う。
  ///
  /// ```swift
  /// 305.decimalDigits()  // [3, 0, 5]
  /// ```
  func decimalDigits() -> [Int] {
    digits(radix: 10)
  }

  /// 十進数の桁列
  ///
  /// 右端から順に一、十、百、… の位を表す。
  /// 305 = 3 × 100 + 0 × 10 + 5 であり、十の位の 0 も一つの桁として残す。
  ///
  /// ```swift
  /// 305.decimalDigits()  // [3, 0, 5]
  /// ```
  @available(*, deprecated, renamed: "decimalDigits()")
  func 十進数の桁列() -> [Int] {
    decimalDigits()
  }

  /// 正の整数を 2 で割れるだけ割る。末尾の 0 ビットの個数だけ右にシフトする。
  ///
  /// ```swift
  /// 40.oddPart()  // 5
  /// ```
  func oddPart() -> Self {
    precondition(self > 0)
    return self >> trailingZeroBitCount
  }

  /// 正整数の奇数部分
  ///
  /// 正整数は 2ᵏ × m の形に一意に表せる。ただし k は非負整数、m は奇数とする。
  /// 40 = 2³ × 5 の奇数部分は 5 である。二進表記 101000 の末尾の 0 の個数が指数 3 に等しい。
  ///
  /// ```swift
  /// 40.oddPart()  // 5
  /// ```
  @available(*, deprecated, renamed: "oddPart()")
  func 二で割れるだけ割る() -> Self {
    oddPart()
  }
}

/// Counts positive divisors of each integer from 1 through n.
///
/// Index zero is unused and contains zero.
///
/// ```swift
/// divisorCounts(upTo: 6)  // [0, 1, 2, 2, 3, 2, 4]
/// ```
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

/// 1 から n までの正の約数の個数表
///
/// d が m の約数であることと、m が d の倍数であることは同値である。
/// 各 d について d、2d、3d、… の個数欄に 1 を加えると、6 の欄には 1、2、3、6 から合計 4 回加算される。
/// 添字 0 は未使用で、値は 0 とする。
///
/// ```swift
/// divisorCounts(upTo: 6)  // [0, 1, 2, 2, 3, 2, 4]
/// ```
@available(*, deprecated, renamed: "divisorCounts(upTo:)")
public func 約数個数表(upTo n: Int) -> [Int] {
  divisorCounts(upTo: n)
}

public extension BinaryInteger {
  /// Divides a positive integer by its largest square divisor.
  ///
  /// ```swift
  /// 72.squareFreePart()  // 2
  /// ```
  ///
  /// Two positive integers have a square product exactly when their
  /// square-free parts are equal.
  func squareFreePart() -> Self {
    primeFactors().reduce(1) { product, factor in
      factor.exponent.isMultiple(of: 2) ? product : product * factor.prime
    }
  }

  /// 正整数から最大の平方因子を除いた値
  ///
  /// 平方数の素因数分解では、すべての指数が偶数になる。
  /// 72 = 2³ × 3² = 6² × 2 では、各指数から偶数部分を除くと 2 だけが残る。
  /// 二つの正整数の積が平方数となるのは、この残りが等しい場合に限る。例えば 72 × 8 = 24² となる。
  ///
  /// ```swift
  /// 72.squareFreePart()  // 2
  /// ```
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

  /// 平方数の判定
  ///
  /// ある整数の二乗で表せる整数を平方数という。0 も 0² であるため平方数に含める。
  /// 非負整数 n の平方根の整数部分を r とすると、r² = n のときに限り n は平方数である。
  ///
  /// ```swift
  /// 16.isPerfectSquare  // true
  /// ```
  @available(*, deprecated, renamed: "isPerfectSquare")
  var 平方数判定: Bool { isPerfectSquare }
}

public extension FixedWidthInteger {
  /// Returns the largest integer whose cube does not exceed this nonnegative value.
  ///
  /// ```swift
  /// 26.integerCubeRoot()  // 2
  /// ```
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
  ///
  /// r³ ≤ n < (r + 1)³ を満たす非負整数 r を求める。
  /// 2³ ≤ 26 < 3³ より、26 の立方根の整数部分は 2 となる。
  ///
  /// ```swift
  /// 26.integerCubeRoot()  // 2
  /// ```
  @available(*, deprecated, renamed: "integerCubeRoot()")
  func 整数立方根() -> Self {
    integerCubeRoot()
  }
}

public extension Int {
  /// Counts the positive divisors of a positive integer in O(√n) time.
  ///
  /// ```swift
  /// 72.divisorCount()  // 12
  /// ```
  @inlinable
  func divisorCount() -> Int {
    primeFactors().reduce(1) { $0 * ($1.exponent + 1) }
  }

  /// 正の約数の個数
  ///
  /// 素因数の指数が e なら、約数に含まれるその素因数の指数は 0 から e までの e + 1 通りある。
  /// 72 = 2³ × 3² の正の約数は 2 の指数を 4 通り、3 の指数を 3 通りから選べるため、4 × 3 = 12 個となる。1 の正の約数は 1 だけである。
  ///
  /// ```swift
  /// 72.divisorCount()  // 12
  /// ```
  @available(*, deprecated, renamed: "divisorCount()")
  func 約数の個数() -> Int {
    divisorCount()
  }
}

public extension FixedWidthInteger {
  /// Returns whether this value is the cube of an integer, including negative integers.
  ///
  /// ```swift
  /// (-27).isPerfectCube  // true
  /// ```
  @inlinable
  var isPerfectCube: Bool {
    let root = magnitude.integerCubeRoot()
    return root * root * root == magnitude
  }

  /// 立方数の判定
  ///
  /// ある整数を 3 乗して得られる数を立方数という。0³ = 0 であり、負の整数の 3 乗は負になる。
  /// 例えば (−3)³ = −27 なので、−27 も立方数である。絶対値の立方根の整数部分を 3 乗し、元の絶対値と比較すれば判定できる。
  ///
  /// ```swift
  /// (-27).isPerfectCube  // true
  /// ```
  @available(*, deprecated, renamed: "isPerfectCube")
  var 立方数判定: Bool {
    isPerfectCube
  }
}
