@testable import AtCoderAdditionals
import XCTest

final class PrimesTests: XCTestCase {

  func test_tableOfPrimesBelowUInt16() {
    XCTAssertEqual(Primes.belowUInt16.count, 6542)
    XCTAssertEqual(Primes.belowUInt16.prefix(5), [2, 3, 5, 7, 11])
    XCTAssertEqual(Primes.belowUInt16.last, 65521)
  }

  func test_isPrimeMatchesSieve() {
    // 表の範囲とミラーラビン法の範囲の両方を篩と比べる
    let limit = 1 << 20
    var composite = [Bool](repeating: false, count: limit)
    composite[0] = true
    composite[1] = true
    for p in 2..<1024 where !composite[p] {
      for m in stride(from: p * p, to: limit, by: p) { composite[m] = true }
    }
    for n in 0..<limit {
      XCTAssertEqual(Primes.isPrime(UInt64(n)), !composite[n], "\(n)")
    }
  }

  func test_isPrimeKnownValues() {
    let primes: [UInt64] = [
      998_244_353, 1_000_000_007,
      4_294_967_291,  // 2^32 未満で最大の素数
      4_294_967_311,  // 2^32 より大きい最小の素数
      (1 << 61) - 1,
      18_446_744_073_709_551_557,  // 2^64 未満で最大の素数
    ]
    for p in primes {
      XCTAssertTrue(Primes.isPrime(p), "\(p)")
    }
    let composites: [UInt64] = [
      4_294_967_297,  // 641 × 6700417
      3_215_031_751,  // 底 2, 3, 5, 7 の強擬素数
      3_825_123_056_546_413_051,  // 2〜23 の素数すべてを底とする強擬素数
      4_294_967_291 * 4_294_967_291,
      4_294_967_291 * 4_294_967_279,
      UInt64.max,
    ]
    for n in composites {
      XCTAssertFalse(Primes.isPrime(n), "\(n)")
    }
  }

  func test_factorizeKnownValues() {
    XCTAssertTrue(Primes.factorize(1).isEmpty)
    assertFactorization(2, [(2, 1)])
    assertFactorization(65536, [(2, 16)])
    assertFactorization(65535, [(3, 1), (5, 1), (17, 1), (257, 1)])
    assertFactorization(600_851_475_143, [(71, 1), (839, 1), (1471, 1), (6857, 1)])
    assertFactorization(
      UInt64.max,
      [(3, 1), (5, 1), (17, 1), (257, 1), (641, 1), (65537, 1), (6_700_417, 1)])
    assertFactorization(4_294_967_291 * 4_294_967_291, [(4_294_967_291, 2)])
    assertFactorization(
      4_294_967_291 * 4_294_967_279, [(4_294_967_279, 1), (4_294_967_291, 1)])
    assertFactorization(18_446_744_073_709_551_557, [(18_446_744_073_709_551_557, 1)])
  }

  func test_factorizeRandomValues() {
    // 再現できるように xorshift で値を作る
    var state: UInt64 = 0x9E37_79B9_7F4A_7C15
    for bits in [16, 20, 32, 40, 48, 56, 64] {
      for _ in 0..<200 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        let n = bits == 64 ? state : max(1, state >> (64 - bits))
        let factors = Primes.factorize(n)
        XCTAssertEqual(factors.map(\.prime), factors.map(\.prime).sorted(), "\(n)")
        var product: UInt64 = 1
        for (p, e) in factors {
          XCTAssertTrue(Primes.isPrime(p), "\(p) | \(n)")
          XCTAssertGreaterThan(e, 0)
          for _ in 0..<e { product *= p }
        }
        XCTAssertEqual(product, n)
      }
    }
  }

  func test_intConvenience() {
    XCTAssertTrue(1.primeFactorization().isEmpty)
    let factors = 360.primeFactorization()
    XCTAssertEqual(factors.map(\.prime), [2, 3, 5])
    XCTAssertEqual(factors.map(\.exponent), [3, 2, 1])
  }

  private func assertFactorization(
    _ n: UInt64, _ expected: [(UInt64, Int)], file: StaticString = #filePath, line: UInt = #line
  ) {
    let actual = Primes.factorize(n)
    XCTAssertEqual(actual.map(\.prime), expected.map(\.0), "\(n)", file: file, line: line)
    XCTAssertEqual(actual.map(\.exponent), expected.map(\.1), "\(n)", file: file, line: line)
  }
}

// BigNum の `FixedWidthInteger.isPrime: Bool?` と並んだときにどちらが選ばれるか
// AtCoderKit ごと import すると Miscellaneous の SIMD 拡張がこのターゲットの試作とぶつかるので BigNum だけ
import BigNum

final class PrimesOverloadTests: XCTestCase {

  func test_intIsPrimeWithBigNumImported() {
    let n = 1_000_000_007
    let inferred = n.isPrime
    let bigNum: Bool? = n.isPrime
    XCTAssertTrue(type(of: inferred) == Bool.self)
    XCTAssertEqual(inferred, true)
    XCTAssertEqual(bigNum, true)
    XCTAssertFalse((-7).isPrime)
    XCTAssertFalse(1.isPrime)
    if 998_244_353.isPrime {} else { XCTFail() }
  }
}
