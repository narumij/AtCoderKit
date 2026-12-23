import AlgorithmsExtra
import XCTest

final class FlatCollectTests: XCTestCase {
  func testProduct() {
    let xs = [1, 2]
    let choices = { (x: Int) in [x, -x] }
    let rows = Array([1, 2].lazy.flatCollect { (x: Int) in [x, -x] })
    XCTAssertEqual(rows, [[1, 2], [1, -2], [-1, 2], [-1, -2]])
    XCTAssertEqual(rows, Array(xs.map(choices).flatCollect()))
    XCTAssertEqual(Array(xs.lazy.flatCollect { [$0, $0] }).count, 4)
    XCTAssertTrue(Array(xs.lazy.flatCollect { $0 == 1 ? [1] : [] }).isEmpty)
  }

  func testIdentityAndEmptyInput() {
    let axes = [[1, 2], [3, 4]]
    XCTAssertEqual(Array(axes.lazy.flatCollect { $0 }), Array(axes.flatCollect()))
    XCTAssertEqual(Array([Int]().lazy.flatCollect { [$0] }), [[]])
  }
}

extension FlatCollectTests {
  func testMatchesFlatReduce() {
    for axes in [[], [[]], [[1], []], [[1, 2], [3, 3, 4]]] as [[[Int]]] {
      let expected = axes.flatReduce([Int]()) { prefix, axis in
        axis.map { prefix + [$0] }
      }
      XCTAssertEqual(Array(axes.flatCollect()), Array(expected))
    }
  }

  func testCartesianProduct() {
    let axes = [1...2, 1...1, 1...2]
    let rows = axes.flatCollect()
    XCTAssertEqual(Array(rows), [[1, 1, 1], [1, 1, 2], [2, 1, 1], [2, 1, 2]])
    XCTAssertEqual(rows.filter { $0.reduce(0, +) % 2 == 0 }, [[1, 1, 2], [2, 1, 1]])
    XCTAssertEqual(Array([[Int]]().flatCollect()), [[]])
    XCTAssertEqual(Array([[1], [], [2]].flatCollect()), [])
  }

  func testLazyProductAndEmptyLastAxis() {
    let axes = Array(repeating: [0, 1], count: 60)
    let zeros = Array(repeating: 0, count: 60)
    XCTAssertEqual(Array(axes.flatCollect().prefix(2)), [zeros, Array(zeros.dropLast()) + [1]])
    XCTAssertTrue(Array((axes + [[]]).flatCollect()).isEmpty)
  }
}
