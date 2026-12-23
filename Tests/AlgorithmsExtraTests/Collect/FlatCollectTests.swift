import AlgorithmsExtra
import XCTest

final class FlatCollectTests: XCTestCase {
  func testProduct() {
    let xs = [1, 2]
    let choices = { (x: Int) in [x, -x] }
    let rows = Array([1, 2].lazy.flatCollect { (x: Int) in [x, -x] })
    XCTAssertEqual(rows, [[1, 2], [1, -2], [-1, 2], [-1, -2]])
    XCTAssertEqual(rows, xs.map(choices)._flatCollect())
    XCTAssertEqual(Array(xs.lazy.flatCollect { [$0, $0] }).count, 4)
    XCTAssertTrue(Array(xs.lazy.flatCollect { $0 == 1 ? [1] : [] }).isEmpty)
  }

  func testIdentityAndEmptyInput() {
    let axes = [[1, 2], [3, 4]]
    XCTAssertEqual(Array(axes.lazy.flatCollect { $0 }), axes._flatCollect())
    XCTAssertEqual(Array([Int]().lazy.flatCollect { [$0] }), [[]])
  }
}

extension FlatCollectTests {
  func testSinglePassOuterSequence() {
    let input = AnyIterator([[1, 2], [3, 4]].makeIterator())
    let rows = input.lazy._flatCollect()
    let expected = [[1, 3], [1, 4], [2, 3], [2, 4]]
    XCTAssertEqual(Array(rows), expected)
    XCTAssertEqual(Array(rows), expected)
  }

  func testMatchesFlatReduce() {
    for axes in [[], [[]], [[1], []], [[1, 2], [3, 3, 4]]] as [[[Int]]] {
      let expected = axes.flatReduce([Int]()) { prefix, axis in
        axis.map { prefix + [$0] }
      }
      XCTAssertEqual(axes._flatCollect(), Array(expected))
    }
  }

  func testCartesianProduct() {
    let axes = [1...2, 1...1, 1...2]
    let rows: [[Int]] = axes._flatCollect()
    XCTAssertEqual(rows, [[1, 1, 1], [1, 1, 2], [2, 1, 1], [2, 1, 2]])
    XCTAssertEqual(rows.filter { $0.reduce(0, +) % 2 == 0 }, [[1, 1, 2], [2, 1, 1]])
    XCTAssertEqual([[Int]]()._flatCollect(), [[]])
    XCTAssertEqual([[1], [], [2]]._flatCollect(), [])
  }

  func testEmptyAxisBeforeCountingRows() {
    let axes = Array(repeating: [0, 1], count: 100) + [[]]
    XCTAssertEqual(axes._flatCollect(), [])
    XCTAssertEqual(axes.flatCollect { $0 }, [])
  }

  func testLazyProductAndEmptyLastAxis() {
    let axes = Array(repeating: [0, 1], count: 60)
    let zeros = Array(repeating: 0, count: 60)
    XCTAssertEqual(Array(axes.lazy._flatCollect().prefix(2)), [zeros, Array(zeros.dropLast()) + [1]])
    XCTAssertTrue(Array((axes + [[]]).lazy._flatCollect()).isEmpty)
  }
}
