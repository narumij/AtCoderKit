import AlgorithmsExtra
import XCTest

final class ProductReduceTests: XCTestCase {
  // ABC015 C — 各行から一つ選んで XOR が 0 になるか。
  func test_zeroXor() {
    let rows = [[1, 2], [3, 4], [2, 7]]
    XCTAssertTrue(rows.productReduce(0, ^).contains(0))
    XCTAssertFalse([[1], [2]].productReduce(0, ^).contains(0))
  }

  func test_orderAndSharedPrefixes() {
    var calls = 0
    let values = [[1, 2], [3], [4, 5]].productReduce(0) { x, y in
      calls += 1
      return x * 10 + y
    }
    XCTAssertEqual(Array(values), [134, 135, 234, 235])
    XCTAssertEqual(calls, 2 + 2 + 4)
  }

  func test_emptyProductAndEmptyAxis() {
    XCTAssertEqual(Array([[Int]]().productReduce(1, *)), [1])
    let axes = AnyIterator([[1], [], [2]].makeIterator())
    XCTAssertEqual(axes.productReduce(1, *), [])
    XCTAssertEqual(axes.next(), [2])
  }

  func test_singlePassAndThrowingInputs() {
    let axes = [[1, 2], [3, 4]]
    XCTAssertEqual(AnyIterator(axes.makeIterator()).productReduce(0, +), [4, 5, 5, 6])
    enum Failure: Error { case stop }
    XCTAssertThrowsError(try axes.productReduce(0) { _, _ in throw Failure.stop })
  }

  func test_lazyProductMatchesEagerOrder() {
    let inputs: [[[Int]]] = [[], [[1], [], [2]], [[1, 2], [3, 3, 4]]]
    for axes in inputs {
      let digits = { (prefix: Int, digit: Int) in prefix * 10 + digit }
      XCTAssertEqual(Array(axes.lazyProductReduce(0, digits)), axes.productReduce(0, digits))
    }
  }

  func test_earlyExitWithFlatReduce() {
    let axes = [[1, 2], [3, 4]]
    var calls = 0
    let sums = axes.lazyProductReduce(0) { sum, value in
      calls += 1
      return sum + value
    }
    XCTAssertEqual(Array(sums.prefix(1)), [4])
    XCTAssertEqual(calls, 2)
  }
}

private extension Collection where Element: Collection {
  func lazyProductReduce<Result>(
    _ initial: Result,
    _ combine: @escaping (Result, Element.Element) -> Result
  ) -> some Sequence<Result> {
    let empty = contains(where: \.isEmpty)
    return lazy.flatReduce(initial) { value, axis in
      (empty ? axis.prefix(0) : axis[...]).lazy.map { combine(value, $0) }
    }
  }
}
