import CheatCoder
import XCTest

final class PairsTests: XCTestCase {
  func testPairs() {
    XCTAssertTrue(Array([Int]().pairs()).isEmpty)
    XCTAssertTrue(Array([1].pairs()).isEmpty)
    let a = [0, 7, 7, 9][1...]
    XCTAssertEqual(a.pairs().map { [$0, $1] }, [[7, 7], [7, 9], [7, 9]])
    XCTAssertEqual(a.indices.pairs().map { [$0, $1] }, [[1, 2], [1, 3], [2, 3]])
  }
}
