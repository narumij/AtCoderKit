import CheatCoder
import XCTest

final class RepeatedPermutationsTests: XCTestCase {
  @available(*, deprecated)
  func testRepeatedPermutationsAlias() {
    let rows = (0..<3).重複順列(ofCount: 3)
    XCTAssertEqual(Array(rows), (0..<27).map { [Int]($0, radix: 3, minimumWidth: 3) })
  }
}
