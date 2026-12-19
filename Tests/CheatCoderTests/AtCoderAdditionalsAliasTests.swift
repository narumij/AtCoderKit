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
}
