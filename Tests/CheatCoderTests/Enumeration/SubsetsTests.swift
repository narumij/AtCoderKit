import AtCoderKit
import CheatCoder
import XCTest

final class SubsetsTests: XCTestCase {
  @available(*, deprecated)
  func testValueSubsets() {
    XCTAssertEqual(Array([7, 7].組合せ(ofCount: 0...)), [[], [7], [7], [7, 7]])
    XCTAssertEqual(Array([7, 7].組合せ(ofCount: 1...)), [[7], [7], [7, 7]])
    XCTAssertEqual(Array([7, 7].組合せ(ofCount: 2)), [[7, 7]])
    let values = [3, 2, 1].組合せ(ofCount: 1...).compactMap { Int(桁列: $0, 基数: 10) }
    XCTAssertEqual(values.sorted(), [1, 2, 3, 21, 31, 32, 321])
  }
}
