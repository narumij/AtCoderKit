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

  func testRepeatedPermutations() {
    XCTAssertEqual(Array([Int]().repeatedPermutations(ofCount: 0)), [[]])
    XCTAssertEqual(Array([Int]().repeatedPermutations(ofCount: 1)), [])
    let rows = (0..<3).repeatedPermutations(ofCount: 3)
    XCTAssertEqual(Array(rows), (0..<27).map { [$0 / 9, $0 / 3 % 3, $0 % 3] })
    let first = (0..<2).repeatedPermutations(ofCount: 100).prefix(2)
    XCTAssertEqual(first.map { $0.last! }, [0, 1])
  }
}
