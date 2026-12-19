import AtCoderKit
import XCTest

final class EnumerationTests: XCTestCase {
  func testCartesianProduct() {
    let axes = [1...2, 1...1, 1...2]
    let rows = axes.cartesianProduct()
    XCTAssertEqual(Array(rows), [[1, 1, 1], [1, 1, 2], [2, 1, 1], [2, 1, 2]])
    XCTAssertEqual(rows.filter { $0.reduce(0, +) % 2 == 0 }, [[1, 1, 2], [2, 1, 1]])
    XCTAssertEqual(Array([[Int]]().cartesianProduct()), [[]])
    XCTAssertEqual(Array([[1], [], [2]].cartesianProduct()), [])
  }
}
