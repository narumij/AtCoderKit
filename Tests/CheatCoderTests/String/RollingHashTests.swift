import AtCoderAdditionals
import CheatCoder
import XCTest

final class RollingHashTests: XCTestCase {
  @available(*, deprecated)
  func testRollingHashAlias() {
    let bytes = "abracadabra".utf8
    let hash = ローリングハッシュ(bytes)
    XCTAssertEqual(hash[...], RollingHash(bytes)[...])
    XCTAssertEqual(hash[..<4], hash[7...])
  }
}
