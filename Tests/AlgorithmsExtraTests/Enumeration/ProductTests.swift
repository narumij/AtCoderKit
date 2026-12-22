import Algorithms
import AlgorithmsExtra
import XCTest

final class CartesianProductParameterPackTests: XCTestCase {
  func testTwoAxesPreferSwiftAlgorithms() {
    let rows = product(1...2, ["A", "B"])
    let _: Product2Sequence<ClosedRange<Int>, [String]> = rows
    XCTAssertEqual(rows.map { String($0) + $1 }, ["1A", "1B", "2A", "2B"])
  }

  func testMixedTypes() {
    let labels = ["X", "A", "B"].dropFirst()
    var result = [String]()
    for (i, label, flag) in product(1...2, labels, [true, false]) {
      result.append(String(i) + label + (flag ? "+" : "-"))
    }
    XCTAssertEqual(result, ["1A+", "1A-", "1B+", "1B-", "2A+", "2A-", "2B+", "2B-"])
  }

  func testOrderAndRepeatedIteration() {
    let rows = product(1...2, 3...4, 5...7)
    let expected = Array([1...2, 3...4, 5...7].cartesianProduct())
    XCTAssertEqual(rows.map { [$0, $1, $2] }, expected)
    XCTAssertEqual(rows.map { [$0, $1, $2] }, expected)
  }

  func testEmptyAxis() {
    XCTAssertTrue(Array(product(1...2, [String](), [false])).isEmpty)
  }
}

final class RestartingProductTests: XCTestCase {
  // ABC332 D — 行の順列と列の順列を独立に選ぶ。
  func test_rowAndColumnPermutations() {
    let rows = (0..<2).permutations()
    let orders = product(rows, restarting: { (0..<3).permutations() })
    var expected = [[Int]]()
    for row in rows {
      for column in (0..<3).permutations() {
        expected.append(row + column)
      }
    }
    XCTAssertEqual(orders.map { $0 + $1 }, expected)
  }

  func test_singlePassRightAndEarlyExit() {
    var starts = 0
    let pairs = product(1...100, restarting: {
      starts += 1
      return AnyIterator((1...2).makeIterator())
    })
    XCTAssertEqual(starts, 0)
    XCTAssertEqual(pairs.prefix(3).map { 10 * $0 + $1 }, [11, 12, 21])
    XCTAssertEqual(starts, 2)
  }
}
