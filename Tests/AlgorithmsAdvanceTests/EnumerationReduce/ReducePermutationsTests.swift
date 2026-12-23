import Algorithms
import AlgorithmsAdvance
import XCTest

final class ReducePermutationsTests: XCTestCase {
  func testEveryLengthAndOrder() {
    for n in 0...7 {
      let input = Array(0...n).dropFirst()
      for k in 0...(n + 1) {
        let expected = input.permutations(ofCount: k).map { $0.reduce(0) { $0 * 10 + $1 } }
        let actual = input.reducePermutations(ofCount: k, 0) { $0 * 10 + $1 }
        XCTAssertEqual(Array(actual), expected)
      }
    }
  }

  func testAllPositionsIncludingEqualValues() {
    let input = ["b", "a", "b"]
    let values = input.reducePermutations(">", +)
    let expected = input.permutations().map { $0.reduce(">", +) }
    XCTAssertEqual(Array(values), expected)
    XCTAssertEqual(Array(values), expected)
    XCTAssertEqual(Array([Int]().reducePermutations(42, +)), [42])
  }

  func testSharedPrefixesAndEarlyExit() {
    var calls = 0
    let values = (1...4).reducePermutations(ofCount: 3, 0) { value, digit in
      calls += 1
      return value * 10 + digit
    }
    XCTAssertEqual(calls, 0)
    XCTAssertEqual(Array(values.prefix(2)), [123, 124])
    XCTAssertEqual(calls, 4)
    calls = 0
    XCTAssertEqual(Array(values).count, 24)
    XCTAssertEqual(calls, 4 + 12 + 24)
  }

  func testOptionalResultsAndEmptySelection() {
    let input = [1, 2]
    let values = input.reducePermutations(Int?.none) { _, x in x == 2 ? nil : x }
    XCTAssertEqual(Array(values), [nil, 1])
    XCTAssertEqual(Array(input.reducePermutations(ofCount: 0, Int?.none) { _, x in x }), [nil])
    XCTAssertTrue(Array(input.reducePermutations(ofCount: Int.max, 0, +)).isEmpty)
  }
}
