// (claude) 講座: 素数篩 https://info.atcoder.jp/entry/algorithm_lectures/prime_sieve
//
// (claude) 講座との対応（講座に実装例の提出はないので、本文の手順に合わせた）
// (claude) - §3.1、§3.4 Eratosthenes の篩: n² <= N の n だけ外側を回し、n の倍数に n² から印を付ける。
// (claude) - §3.5 最小素因数配列: 素数を大きい順に、その倍数の spf を上書きする。最後に残るのが最小の素因数。
// (claude) - §4 線形篩（参考）: n ごとに、spf(n) 以下の素数 p について spf[n·p] = p とする。各合成数に 1 回だけ代入する。
// (claude) - §5.1 素因数分解: spf[n] で割ることを n > 1 の間繰り返す。
// (claude) - §5.2 乗法的関数: n = m·p^e（p = spf(n)、p ∤ m）と分けて f(n) = f(m)·f(p^e)。
// (claude) - §6 区間篩: √R 以下の素数で、[L, R] の中の倍数に max(⌈L/p⌉, p)·p から印を付ける。
//
// (claude) spf の 0 と 1 は 0 とする（素因数を持たない）。

public enum PrimeSieve {

  /// §3 Eratosthenes の篩。isPrime[i] は i が素数か（0 <= i <= n）。
  public static func isPrimeTable(upTo n: Int) -> [Bool] {
    precondition(n >= 0)
    var isPrime = [Bool](repeating: true, count: n + 1)
    isPrime[0] = false
    if n >= 1 { isPrime[1] = false }
    // (claude) §3.4 外側は n² <= N の範囲だけ、内側は n² から
    var p = 2
    while p * p <= n {
      if isPrime[p] {
        for m in stride(from: p * p, through: n, by: p) {
          isPrime[m] = false
        }
      }
      p += 1
    }
    return isPrime
  }

  /// §3 問題 1。n 以下の素数を昇順に。
  public static func primes(upTo n: Int) -> [Int] {
    let isPrime = isPrimeTable(upTo: n)
    return isPrime.indices.filter { isPrime[$0] }
  }

  /// §3.5 最小素因数配列。spf[i] は i の最小の素因数（0 <= i <= n）。spf[0] = spf[1] = 0。
  public static func smallestPrimeFactors(upTo n: Int) -> [Int] {
    var spf = [Int](repeating: 0, count: n + 1)
    // (claude) 素数を大きい順に、その倍数を上書きする
    for p in primes(upTo: n).reversed() {
      for m in stride(from: p, through: n, by: p) {
        spf[m] = p
      }
    }
    return spf
  }

  /// §4 線形篩。最小素因数配列と素数の列を O(N) で求める。
  public static func linearSieve(upTo n: Int) -> (spf: [Int], primes: [Int]) {
    var spf = [Int](repeating: 0, count: n + 1)
    var primes: [Int] = []
    if n < 2 { return (spf, primes) }
    for i in 2...n {
      // (claude) spf が未決定なら i は素数
      if spf[i] == 0 {
        spf[i] = i
        primes.append(i)
      }
      // (claude) spf(i) 以下の素数 p について、i·p の最小素因数は p
      for p in primes {
        if p > spf[i] || i * p > n { break }
        spf[i * p] = p
      }
    }
    return (spf, primes)
  }

  /// §5.1 素因数分解。x の素因数と指数を素因数の昇順に。1 <= x < spf.count。
  public static func factorize(_ x: Int, spf: [Int]) -> [(prime: Int, exponent: Int)] {
    precondition(1 <= x && x < spf.count)
    var x = x
    var result: [(prime: Int, exponent: Int)] = []
    while x > 1 {
      let p = spf[x]
      var e = 0
      while x % p == 0 {
        x /= p
        e += 1
      }
      result.append((p, e))
    }
    return result
  }

  /// §5.2 乗法的関数 f の値を 1 ... N について求める。結果の添字 0 は 0。
  ///
  /// `primePower(p, e)` は f(p^e)。f(1) = 1 とする。
  public static func multiplicative(
    upTo n: Int, spf: [Int], _ primePower: (_ p: Int, _ e: Int) -> Int
  ) -> [Int] {
    (0..<(n + 1)).reduce(into: [Int]()) { f, i in
      if i < 2 {
        f.append(i)
        return
      }
      // (claude) i = m·p^e、p = spf(i)、p ∤ m
      let p = spf[i]
      var (m, e) = (i, 0)
      while m % p == 0 {
        m /= p
        e += 1
      }
      f.append(f[m] * primePower(p, e))
    }
  }

  /// §6 区間篩。[l, r] の素数を昇順に。1 <= l <= r。
  public static func primes(in range: ClosedRange<Int>) -> [Int] {
    let (l, r) = (range.lowerBound, range.upperBound)
    precondition(l >= 1)
    // (claude) isPrime[i] は l + i が素数か
    var isPrime = [Bool](repeating: true, count: r - l + 1)
    if l == 1 { isPrime[0] = false }
    // (claude) √R 以下の素数（基底素数）
    var root = 0
    while (root + 1) * (root + 1) <= r { root += 1 }
    for p in primes(upTo: root) {
      // (claude) 区間内の最初の倍数 p·k、k = max(⌈L/p⌉, p)。p 自身は消さない
      let k = Swift.max((l + p - 1) / p, p)
      for m in stride(from: p * k, through: r, by: p) {
        isPrime[m - l] = false
      }
    }
    return isPrime.indices.filter { isPrime[$0] }.map { $0 + l }
  }
}
