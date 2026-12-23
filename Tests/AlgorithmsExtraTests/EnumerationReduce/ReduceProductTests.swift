import AlgorithmsExtra
import XCTest

final class ReduceProductTests: XCTestCase {
  // ABC015 C — 各行から一つ選んで XOR が 0 になるか。
  func test_zeroXor() {
    let rows = [[1, 2], [3, 4], [2, 7]]
    XCTAssertTrue(rows.reduceProduct(0, ^).contains(0))
    XCTAssertFalse([[1], [2]].reduceProduct(0, ^).contains(0))
  }

  func test_orderAndSharedPrefixes() {
    var calls = 0
    let values = [[1, 2], [3], [4, 5]].reduceProduct(0) { x, y in
      calls += 1
      return x * 10 + y
    }
    XCTAssertEqual(Array(values), [134, 135, 234, 235])
    XCTAssertEqual(calls, 2 + 2 + 4)
  }

  func test_matchesEagerFlatReduce() {
    let options = [[], [1, 2], [3, 3]]
    for axes in independentInputs(options, length: 3) {
      let actual = AnyIterator(axes.makeIterator())
      let reference = AnyIterator(axes.makeIterator())
      var calls: [Int] = []
      var expectedCalls: [Int] = []
      let values = actual.reduceProduct(0) { prefix, digit in
        let value = prefix * 10 + digit
        calls.append(value)
        return value
      }
      let expected = reference.flatReduce(0) { prefix, axis in
        axis.map { digit in
          let value = prefix * 10 + digit
          expectedCalls.append(value)
          return value
        }
      }
      XCTAssertEqual(values, expected)
      XCTAssertEqual(calls, expectedCalls)
      XCTAssertEqual(Array(actual), Array(reference))
    }
  }

  func test_emptyProductAndEmptyAxis() {
    XCTAssertEqual(Array([[Int]]().reduceProduct(1, *)), [1])
    let axes = AnyIterator([[1], [], [2]].makeIterator())
    XCTAssertEqual(axes.reduceProduct(1, *), [])
    XCTAssertEqual(axes.next(), [2])
  }

  func test_singlePassAndThrowingInputs() {
    let axes = [[1, 2], [3, 4]]
    XCTAssertEqual(AnyIterator(axes.makeIterator()).reduceProduct(0, +), [4, 5, 5, 6])
    enum Failure: Error { case stop }
    XCTAssertThrowsError(try axes.reduceProduct(0) { _, _ in throw Failure.stop })
  }

  func test_lazyProductMatchesEagerOrder() {
    let inputs: [[[Int]]] = [[], [[1], [], [2]], [[1, 2], [3, 3, 4]]]
    for axes in inputs {
      let digits = { (prefix: Int, digit: Int) in prefix * 10 + digit }
      XCTAssertEqual(Array(axes.lazyReduceProduct(0, digits)), axes.reduceProduct(0, digits))
    }
  }

  func test_earlyExitWithFlatReduce() {
    let axes = [[1, 2], [3, 4]]
    var calls = 0
    let sums = axes.lazyReduceProduct(0) { sum, value in
      calls += 1
      return sum + value
    }
    XCTAssertEqual(Array(sums.prefix(1)), [4])
    XCTAssertEqual(calls, 2)
  }
}

private extension Collection where Element: Collection {
  func lazyReduceProduct<Result>(
    _ initial: Result,
    _ combine: @escaping (Result, Element.Element) -> Result
  ) -> some Sequence<Result> {
    let empty = contains(where: \.isEmpty)
    return lazy.flatReduce(initial) { value, axis in
      (empty ? axis.prefix(0) : axis[...]).lazy.map { combine(value, $0) }
    }
  }
}
