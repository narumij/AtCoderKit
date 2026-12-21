import AtCoderLectures
import XCTest

final class PrimeSieveTests: XCTestCase {

  /// 試し割りによる素数判定
  private func isPrimeByTrialDivision(_ x: Int) -> Bool {
    if x < 2 { return false }
    var d = 2
    while d * d <= x {
      if x % d == 0 { return false }
      d += 1
    }
    return true
  }

  func test_eratosthenesMatchesTrialDivision() {
    // 上限を素数の平方とその前後に置く（§3.4 の n² <= N の境目）
    for n in [0, 1, 2, 3, 4, 8, 9, 10, 24, 25, 26, 48, 49, 50, 120, 121, 122, 1000] {
      let table = PrimeSieve.isPrimeTable(upTo: n)
      XCTAssertEqual(table.count, n + 1)
      for x in 0...n {
        XCTAssertEqual(table[x], isPrimeByTrialDivision(x), "n=\(n) x=\(x)")
      }
      XCTAssertEqual(PrimeSieve.primes(upTo: n), (0...n).filter(isPrimeByTrialDivision), "n=\(n)")
    }
  }

  func test_smallestPrimeFactorsMatchTrialDivision() {
    for n in [0, 1, 2, 30, 49, 1000] {
      let spf = PrimeSieve.smallestPrimeFactors(upTo: n)
      for x in 0...n {
        let expected = x < 2 ? 0 : (2...x).first { x % $0 == 0 }!
        XCTAssertEqual(spf[x], expected, "n=\(n) x=\(x)")
      }
    }
  }

  func test_linearSieveMatchesEratosthenes() {
    for n in [0, 1, 2, 3, 49, 100, 10_000] {
      let (spf, primes) = PrimeSieve.linearSieve(upTo: n)
      XCTAssertEqual(primes, PrimeSieve.primes(upTo: n), "n=\(n)")
      XCTAssertEqual(spf, PrimeSieve.smallestPrimeFactors(upTo: n), "n=\(n)")
    }
  }

  func test_factorizeRebuildsNumber() {
    // §5.1 素因数を掛け直すと元に戻り、素因数は昇順の素数
    let n = 5000
    let spf = PrimeSieve.smallestPrimeFactors(upTo: n)
    for x in 1...n {
      let factors = PrimeSieve.factorize(x, spf: spf)
      var product = 1
      for (p, e) in factors {
        XCTAssertTrue(isPrimeByTrialDivision(p))
        XCTAssertGreaterThan(e, 0)
        for _ in 0..<e { product *= p }
      }
      XCTAssertEqual(product, x)
      XCTAssertEqual(factors.map(\.prime), factors.map(\.prime).sorted())
    }
    XCTAssertTrue(PrimeSieve.factorize(1, spf: spf).isEmpty)
  }

  func test_multiplicativeBaseCases() {
    for n in 0...1 {
      let values = PrimeSieve.multiplicative(upTo: n, spf: []) { _, _ in
        XCTFail("No prime powers for n = \(n)")
        return 0
      }
      XCTAssertEqual(values, Array(0...n))
    }
  }

  func test_multiplicativeFunctions() {
    // §5.2 の例: 約数の個数、約数の和、Euler の φ を愚直な数え上げと比べる
    let n = 500
    let spf = PrimeSieve.smallestPrimeFactors(upTo: n)
    let tau = PrimeSieve.multiplicative(upTo: n, spf: spf) { _, e in e + 1 }
    let sigma = PrimeSieve.multiplicative(upTo: n, spf: spf) { p, e in
      // 1 + p + ... + p^e を x ← x·p + 1 で
      var x = 1
      for _ in 0..<e { x = x * p + 1 }
      return x
    }
    let phi = PrimeSieve.multiplicative(upTo: n, spf: spf) { p, e in
      var x = p - 1
      for _ in 1..<e { x *= p }
      return x
    }
    for x in 1...n {
      let divisors = (1...x).filter { x % $0 == 0 }
      XCTAssertEqual(tau[x], divisors.count, "τ(\(x))")
      XCTAssertEqual(sigma[x], divisors.reduce(0, +), "σ(\(x))")
      XCTAssertEqual(phi[x], (1...x).filter { gcd($0, x) == 1 }.count, "φ(\(x))")
    }
  }

  func test_segmentedSieveMatchesTrialDivision() {
    // 端に素数・合成数・素数の平方を置く。L = 1 と、L が基底素数より小さい場合も
    let ranges: [ClosedRange<Int>] = [
      1...1, 1...2, 1...100, 2...2, 4...4, 9...49, 50...100,
      1_000_000...1_000_200, 999_983...999_983, 1_018_081...1_018_200,
    ]
    for range in ranges {
      XCTAssertEqual(PrimeSieve.primes(in: range), range.filter(isPrimeByTrialDivision), "\(range)")
    }
  }

  private func gcd(_ a: Int, _ b: Int) -> Int { b == 0 ? a : gcd(b, a % b) }
}
