// (claude) 注意: `Int.isPrime` は BigNum と名前が重なる
//
// (claude) BigNum は `FixedWidthInteger` に `isPrime: Bool?` を生やしている（BigInt に変換して BPSW 判定するので遅い）。
// (claude) このファイルの `Int.isPrime: Bool` は Int 自身の拡張なので、プロトコル拡張の BigNum 版より優先される。
// (claude) - 型注釈なしの `n.isPrime` や `if n.isPrime` では、こちら（Bool）が選ばれる。
// (claude) - `let r: Bool? = n.isPrime` のように Bool? を書いた場合にどちらが選ばれるかは確認していない。
// (claude) - Int 以外の整数型（UInt64 など）の `.isPrime` は BigNum 版になる。速い判定は `Primes.isPrime(_:)` を使う。
// (claude) 両方を import した状態で確認するテストは PrimesTests.swift の PrimesOverloadTests。
//
// (claude) 課題: `multiply`（a × b mod n）をモンゴメリ乗算に置き換える
//
// (claude) 今は UInt128 の % で余りを取っていて、128 ÷ 64 ビットの割り算がライブラリ呼び出しになり遅い。
// (claude) 速さはまだ測っていない。置き換える前後で測ること。
// (claude) 方針（R = 2^64、n は奇数。偶数は先に 2 で割るので問題ない）:
// (claude) - 値を a·R mod n（モンゴメリ表現）で持つ。割り算は n ごとの前計算だけ。
// (claude) - 前計算: n⁻¹ mod 2^64 はニュートン法 `inv &*= 2 &- n &* inv` を 5 回（3→6→12→24→48→96 ビット）。
// (claude)   R² mod n は UInt128 の % で 1 回だけ求める。
// (claude) - 積: (hi, lo) = a.multipliedFullWidth(by: b)、m = lo &* n⁻¹、
// (claude)   結果 = hi − (m × n の上位 64 ビット)。負なら n を足す。
// (claude)   m × n の下位 64 ビットが lo と一致するので、引くと下位がちょうど 0 になり、上位の差が ÷R の答えになる。
// (claude)   a, b < n なら結果は (−n, n) に収まるので、n が 2^63 を超えても補正は 1 回で足りる。
// (claude) - ミラーラビン法では、底と比較相手の 1、n − 1 をモンゴメリ表現にしておけば、表現のまま比較できる。
// (claude) - ρ 法の f(x) = x² + c も表現のまま回せる。gcd に渡す差は表現のままでも n との公約数は変わらない
// (claude)   （R と n が互いに素なので）。

import Algorithms

/// 64 ビット整数の素数判定と素因数分解。
///
/// 2^16 未満は表を引くだけで済ませ、それ以上はミラーラビン法と Pollard の ρ 法を使う。
public enum Primes {
  // (claude) 表の大きさ
  // (claude) 2^16 未満の素数は 6542 個。UInt16 で持つと約 13KB。
  // (claude) 2^16 未満の合成数の最小素因数は √65535 未満、つまり 251 以下なので UInt8 に収まる。
  // (claude) 最小素因数表は 64KB。素数（と 0、1）には 0 を入れる。
  static let tableLimit = 1 << 16

  /// n < 2^16 の最小素因数。素数と 0、1 は 0。
  static let smallestFactors: [UInt8] = {
    var table = [UInt8](repeating: 0, count: tableLimit)
    for p in 2..<256 where table[p] == 0 {
      for multiple in stride(from: p * p, to: tableLimit, by: p) where table[multiple] == 0 {
        table[multiple] = UInt8(p)
      }
    }
    return table
  }()

  /// 2^16 未満の素数を昇順に並べたもの。
  public static let belowUInt16: [UInt16] = (2..<tableLimit)
    .filter { smallestFactors[$0] == 0 }
    .map { UInt16($0) }

  /// n が素数かどうか。
  public static func isPrime(_ n: UInt64) -> Bool {
    if n < tableLimit { return n >= 2 && smallestFactors[Int(n)] == 0 }
    // (claude) 小さい素数で割り切れるものは先に弾く
    for p: UInt64 in [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37] where n % p == 0 {
      return false
    }
    // (claude) 決定的な底
    // (claude) n < 2^32 は {2, 7, 61}、n < 2^64 は Sinclair の 7 個で誤判定が無い。
    if n < 1 << 32 { return millerRabin(n, bases: [2, 7, 61]) }
    return millerRabin(n, bases: [2, 325, 9375, 28178, 450775, 9780504, 1795265022])
  }

  /// n の素因数分解。素因数の昇順に (素数, 指数) を並べる。n = 1 なら空。
  public static func factorize(_ n: UInt64) -> [(prime: UInt64, exponent: Int)] {
    precondition(n >= 1)
    var primes: [UInt64] = []
    collectPrimeFactors(n, into: &primes)
    return primes.sorted().chunked(on: { $0 }).map { ($0.0, $0.1.count) }
  }

  private static func collectPrimeFactors(_ n: UInt64, into primes: inout [UInt64]) {
    var n = n
    // (claude) 2^16 未満になったら表を引くだけで終わる
    if n < tableLimit {
      while n > 1 {
        let p = smallestFactors[Int(n)]
        let factor = p == 0 ? n : UInt64(p)
        primes.append(factor)
        n /= factor
      }
      return
    }
    if isPrime(n) {
      primes.append(n)
      return
    }
    let d = pollardRho(n)
    collectPrimeFactors(d, into: &primes)
    collectPrimeFactors(n / d, into: &primes)
  }

  // MARK: - ミラーラビン法

  private static func millerRabin(_ n: UInt64, bases: [UInt64]) -> Bool {
    let s = (n - 1).trailingZeroBitCount
    let d = (n - 1) >> s
    for base in bases {
      let a = base % n
      if a == 0 { continue }
      var x = power(a, d, n)
      if x == 1 || x == n - 1 { continue }
      var isWitness = true
      for _ in 1..<s {
        x = multiply(x, x, n)
        if x == n - 1 {
          isWitness = false
          break
        }
      }
      if isWitness { return false }
    }
    return true
  }

  // MARK: - Pollard の ρ 法（Brent の改良）

  /// 合成数 n の 1 でも n でもない約数を 1 つ返す。
  private static func pollardRho(_ n: UInt64) -> UInt64 {
    if n % 2 == 0 { return 2 }
    // (claude) gcd を毎回取らず、差の積をまとめてから 1 回だけ取る
    let batch = 128
    var c: UInt64 = 1
    while true {
      let f = { (x: UInt64) in add(multiply(x, x, n), c, n) }
      var x: UInt64 = 0
      var y: UInt64 = 2
      var ys: UInt64 = 2
      var q: UInt64 = 1
      var g: UInt64 = 1
      var r = 1
      repeat {
        x = y
        for _ in 0..<r { y = f(y) }
        var k = 0
        while k < r && g == 1 {
          ys = y
          for _ in 0..<min(batch, r - k) {
            y = f(y)
            q = multiply(q, x > y ? x - y : y - x, n)
          }
          g = gcd(q, n)
          k += batch
        }
        r <<= 1
      } while g == 1
      // (claude) まとめた積が n の倍数になったら 1 歩ずつやり直す
      if g == n {
        repeat {
          ys = f(ys)
          g = gcd(x > ys ? x - ys : ys - x, n)
        } while g == 1
      }
      if g != n { return g }
      c += 1
    }
  }

  // MARK: - 剰余演算

  // (claude) a × b mod n
  // (claude) ミラーラビン法と ρ 法の計算時間はほぼこの関数で決まる。
  // (claude) a × b は最大 128 ビットになるので UInt128 で掛け、% n で 64 ビットに戻している。
  // (claude) この % は 128 ビットを 64 ビットで割る割り算で、CPU の命令 1 つでは済まずライブラリ関数になり遅い。
  // (claude) 速さが必要なら、割り算を掛け算とシフトに置き換えるモンゴメリ乗算にする。
  @inline(__always)
  private static func multiply(_ a: UInt64, _ b: UInt64, _ n: UInt64) -> UInt64 {
    UInt64(UInt128(a) * UInt128(b) % UInt128(n))
  }

  @inline(__always)
  private static func add(_ a: UInt64, _ b: UInt64, _ n: UInt64) -> UInt64 {
    let (sum, overflow) = a.addingReportingOverflow(b)
    return overflow || sum >= n ? sum &- n : sum
  }

  private static func power(_ base: UInt64, _ exponent: UInt64, _ n: UInt64) -> UInt64 {
    var result: UInt64 = 1
    var base = base
    var exponent = exponent
    while exponent > 0 {
      if exponent & 1 == 1 { result = multiply(result, base, n) }
      base = multiply(base, base, n)
      exponent >>= 1
    }
    return result
  }

  private static func gcd(_ a: UInt64, _ b: UInt64) -> UInt64 {
    var (a, b) = (a, b)
    while b != 0 { (a, b) = (b, a % b) }
    return a
  }
}

extension Int {

  /// 素数かどうか。負の数は false。
  /// BigNum の `FixedWidthInteger.isPrime: Bool?` と同名。ファイル先頭の注意を参照。
  public var isPrime: Bool {
    self >= 2 && Primes.isPrime(UInt64(self))
  }

  /// 素因数分解。素因数の昇順に (素数, 指数) を並べる。1 なら空。
  public func primeFactorization() -> [(prime: Int, exponent: Int)] {
    precondition(self >= 1)
    return Primes.factorize(UInt64(self)).map { (Int($0.prime), $0.exponent) }
  }
}
