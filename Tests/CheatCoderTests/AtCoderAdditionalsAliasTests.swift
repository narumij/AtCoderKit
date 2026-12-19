import AtCoderAdditionals
@testable import CheatCoder
import XCTest

final class AtCoderAdditionalsAliasTests: XCTestCase {
  @available(*, deprecated)
  func testPrimeAlias() {
    for n in [-7, 0, 1, 2, 49, 97] {
      XCTAssertEqual(n.素数判定, n.isPrime)
    }
  }

  @available(*, deprecated)
  func testRollingHashAlias() {
    let bytes = "abracadabra".utf8
    let hash = ローリングハッシュ(bytes)
    XCTAssertEqual(hash[...], RollingHash(bytes)[...])
    XCTAssertEqual(hash[..<4], hash[7...])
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

  @available(*, deprecated)
  func testPrefixSumAliases() {
    let a = [1, 2, 3]
    let grid = [[1, 2], [3, 4]]
    let volume = [grid, grid]
    XCTAssertEqual(a.累積和(), a.prefixSum())
    XCTAssertEqual(二次元累積和(grid), grid.prefixSum())
    XCTAssertEqual(三次元累積和(volume), volume.prefixSum())
  }
}
