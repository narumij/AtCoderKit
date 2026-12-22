import AlgorithmsExtra
import XCTest

final class EnumerationTests: XCTestCase {
  func testMatchesFlatSelections() {
    for axes in [[], [[]], [[1], []], [[1, 2], [3, 3, 4]]] as [[[Int]]] {
      let empty = axes.contains(where: \.isEmpty)
      let expected = axes.lazy.flatSelections { _, axis in empty ? axis.prefix(0) : axis[...] }
      XCTAssertEqual(Array(axes.cartesianProduct()), Array(expected))
    }
  }

  func testCartesianProduct() {
    let axes = [1...2, 1...1, 1...2]
    let rows = axes.cartesianProduct()
    XCTAssertEqual(Array(rows), [[1, 1, 1], [1, 1, 2], [2, 1, 1], [2, 1, 2]])
    XCTAssertEqual(rows.filter { $0.reduce(0, +) % 2 == 0 }, [[1, 1, 2], [2, 1, 1]])
    XCTAssertEqual(Array([[Int]]().cartesianProduct()), [[]])
    XCTAssertEqual(Array([[1], [], [2]].cartesianProduct()), [])
  }

  func testLazyProductAndEmptyLastAxis() {
    let axes = Array(repeating: [0, 1], count: 60)
    let zeros = Array(repeating: 0, count: 60)
    XCTAssertEqual(Array(axes.cartesianProduct().prefix(2)), [zeros, Array(zeros.dropLast()) + [1]])
    XCTAssertTrue(Array((axes + [[]]).cartesianProduct()).isEmpty)
  }
}
