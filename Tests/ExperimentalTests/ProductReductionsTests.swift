import XCTest

final class ProductReductionsTests: XCTestCase {
  // ABC015 C — 各行から一つ選んで XOR が 0 になるか。
  func test_zeroXor() {
    let rows = [[1, 2], [3, 4], [2, 7]]
    XCTAssertTrue(rows.productReductions(0, ^).contains(0))
    XCTAssertFalse([[1], [2]].productReductions(0, ^).contains(0))
  }

  func test_orderAndSharedPrefixes() {
    var calls = 0
    let values = [[1, 2], [3], [4, 5]].productReductions(0) { x, y in
      calls += 1
      return x * 10 + y
    }
    XCTAssertEqual(values, [134, 135, 234, 235])
    XCTAssertEqual(calls, 2 + 2 + 4)
  }

  func test_emptyProductAndEmptyAxis() {
    XCTAssertEqual([[Int]]().productReductions(1, *), [1])
    XCTAssertEqual([[1], [], [2]].productReductions(1, *), [])
  }
}
