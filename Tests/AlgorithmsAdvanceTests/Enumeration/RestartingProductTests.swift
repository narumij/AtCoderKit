import Algorithms
import AlgorithmsAdvance
import XCTest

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
