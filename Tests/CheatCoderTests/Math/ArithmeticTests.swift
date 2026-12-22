import AtCoderAdditionals
import CheatCoder
import AtCoderKit
import XCTest

final class ArithmeticTests: XCTestCase {

  func test_divisionHelpersRoundOnTheNumberLine() {
    XCTAssertEqual(7.ceil(2), 4)
    XCTAssertEqual((-7).ceil(2), -3)
    XCTAssertEqual(6.ceil(2), 3)
    XCTAssertEqual((-7).floor(2), -4)
    XCTAssertEqual(-7 / 2, -3)
    XCTAssertEqual((-7).mod(3), 2)
    XCTAssertEqual(-7 % 3, -1)
  }

  func test_existingNumberHelpers() {
    XCTAssertEqual([3, 1, 4].reduce(0, +), 8)
    XCTAssertEqual([Int]().reduce(0, +), 0)
    XCTAssertEqual([3, 1, 4].reduce(1, *), 12)
    XCTAssertEqual([Int]().reduce(1, *), 1)
    XCTAssertEqual(gcd(12, 18), 6)
    XCTAssertEqual(lcm(4, 6), 12)
    XCTAssertEqual(pow_mod(2, 10, 1000), 24)
    XCTAssertEqual(pow_mod(5, 0, 7), 1)
  }

  func test_divisorsAreSortedAndSquaresAppearOnce() {
    XCTAssertEqual(1.divisors(), [1])
    XCTAssertEqual(12.divisors(), [1, 2, 3, 4, 6, 12])
    XCTAssertEqual(36.divisors(), [1, 2, 3, 4, 6, 9, 12, 18, 36])
    XCTAssertEqual(97.divisors(), [1, 97])
    for n in 1...200 {
      XCTAssertEqual(n.divisors(), (1...n).filter { n % $0 == 0 })
    }
  }

  func test_primeFactorsMultiplyBack() {
    XCTAssertTrue(1.primeFactors().isEmpty)
    XCTAssertEqual(360.primeFactors().map(\.prime), [2, 3, 5])
    XCTAssertEqual(360.primeFactors().map(\.exponent), [3, 2, 1])
    XCTAssertEqual(998_244_353.primeFactors().map(\.prime), [998_244_353])
    for n in 1...500 {
      let back = n.primeFactors().reduce(1) { total, f in
        total * repeatElement(f.prime, count: f.exponent).reduce(1, *)
      }
      XCTAssertEqual(back, n)
    }
  }

  func test_digitSum() {
    XCTAssertEqual(0.digitSum(), 0)
    XCTAssertEqual(1234.digitSum(), 10)
    XCTAssertEqual("1234".compactMap(\.wholeNumberValue).reduce(0, +), 10)
  }

  func test_integerSquareRoot() {
    XCTAssertEqual((0...5).map { $0.integerSquareRoot() }, [0, 1, 1, 1, 2, 2])
    let x: Int64 = 3_037_000_499
    XCTAssertEqual((x * x - 1).integerSquareRoot(), x - 1)
    XCTAssertEqual((x * x).integerSquareRoot(), x)
    XCTAssertEqual(Int64.max.integerSquareRoot(), x)
    XCTAssertEqual(UInt64.max.integerSquareRoot(), UInt64(UInt32.max))
  }

  func test_sieveIncludesTheUpperBound() {
    XCTAssertEqual(primes(upTo: 1), [])
    XCTAssertEqual(primes(upTo: 2), [2])
    XCTAssertEqual(primes(upTo: 11), [2, 3, 5, 7, 11])
    XCTAssertEqual(primes(upTo: 49).last, 47)
  }

  func test_digitsStartAtMostSignificantPlace() {
    XCTAssertEqual(0.binaryDigits(), [0])
    XCTAssertEqual(0.decimalDigits(), [0])
    XCTAssertEqual(10.binaryDigits(), [1, 0, 1, 0])
    XCTAssertEqual(305.decimalDigits(), [3, 0, 5])
    XCTAssertEqual(UInt8.max.binaryDigits(), Array(repeating: 1, count: 8))
  }

  func test_oddPart() {
    XCTAssertEqual(40.oddPart(), 5)
    XCTAssertEqual(7.oddPart(), 7)
    XCTAssertEqual((UInt64(1) << 63).oddPart(), 1)
  }

  func test_divisorCounts() {
    XCTAssertEqual(divisorCounts(upTo: 0), [0])
    XCTAssertEqual(divisorCounts(upTo: 100), [0] + (1...100).map { $0.divisors().count })
  }

  func test_squareFreePart() {
    XCTAssertEqual(1.squareFreePart(), 1)
    XCTAssertEqual(72.squareFreePart(), 2)
    XCTAssertEqual(UInt8(251).squareFreePart(), 251)
    for n in 1...256 {
      let square = (1...16).map { $0 * $0 }.last { n % $0 == 0 }!
      XCTAssertEqual(n.squareFreePart(), n / square)
    }
  }

  func test_isPerfectSquare() {
    XCTAssertFalse(Int.min.isPerfectSquare)
    XCTAssertTrue(0.isPerfectSquare)
    XCTAssertTrue(1.isPerfectSquare)
    XCTAssertTrue(UInt8(225).isPerfectSquare)
    XCTAssertFalse(UInt64.max.isPerfectSquare)
    let square = UInt64(UInt32.max) * UInt64(UInt32.max)
    XCTAssertFalse((square - 1).isPerfectSquare)
    XCTAssertTrue(square.isPerfectSquare)
    XCTAssertFalse((square + 1).isPerfectSquare)
  }

  func test_integerCubeRoot() {
    for n in UInt8.min...UInt8.max {
      let r = Int(n.integerCubeRoot())
      XCTAssertLessThanOrEqual(r * r * r, Int(n))
      XCTAssertGreaterThan((r + 1) * (r + 1) * (r + 1), Int(n))
    }
    XCTAssertEqual(Int.max.integerCubeRoot(), (1 << 21) - 1)
    XCTAssertEqual(1_000_000_000_000_000_000.integerCubeRoot(), 1_000_000)
  }
}

extension ArithmeticTests {
  func test_divisorCount() {
    for n in 1...256 {
      XCTAssertEqual(n.divisorCount(), n.divisors().count)
    }
  }

  func test_signedAndUnsignedCubes() {
    let cubes = Set((-6...6).map { $0 * $0 * $0 })
    for n in Int8.min...Int8.max {
      XCTAssertEqual(n.isPerfectCube, cubes.contains(Int(n)))
    }
    XCTAssertTrue(Int.min.isPerfectCube)
    XCTAssertFalse(Int.max.isPerfectCube)
    XCTAssertTrue(UInt64(1_000_000_000_000_000_000).isPerfectCube)
    XCTAssertFalse(UInt64.max.isPerfectCube)
  }

  @available(*, deprecated)
  func testPrimeAlias() {
    for n in [-7, 0, 1, 2, 49, 97] {
      XCTAssertEqual(n.素数判定, n.isPrime)
    }
  }

  @available(*, deprecated)
  func testDivisionAliases() {
    XCTAssertEqual((-7).切り上げ除算(2), (-7).ceil(2))
    XCTAssertEqual((-7).切り捨て除算(2), (-7).floor(2))
    XCTAssertEqual((-7).非負の剰余(3), (-7).mod(3))
    XCTAssertEqual(UInt64(7).切り上げ除算(2), 4)
    XCTAssertEqual(Int32(-7).切り捨て除算(2), -4)
    XCTAssertEqual(Int8(-7).非負の剰余(3), 2)
  }
}
