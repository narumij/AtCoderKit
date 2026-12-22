import Algorithms
import AlgorithmsAdvance
import XCTest

final class UniquePermutationReduceTests: XCTestCase {
  func testEveryLengthAndOrder() {
    for n in 0...5 {
      for input in [3, 1, 2].repeatedPermutations(ofCount: n) {
        for k in 0...(n + 1) {
          let expected = input.uniquePermutations(ofCount: k).map { $0.reduce(0) { $0 * 10 + $1 } }
          let actual = input.uniquePermutationReduce(ofCount: k, 0) { $0 * 10 + $1 }
          XCTAssertEqual(Array(actual), expected)
        }
      }
    }
  }

  func testFirstOccurrenceAndEqualResults() {
    let input = ["x", "b", "a", "b"].dropFirst()
    let words = input.uniquePermutationReduce("", +)
    XCTAssertEqual(Array(words), ["bba", "bab", "abb"])
    XCTAssertEqual(Array(words), ["bba", "bab", "abb"])
    XCTAssertEqual(Array([1, 1, 2].uniquePermutationReduce(0, +)), [4, 4, 4])
  }

  func testSharedPrefixesAndEarlyExit() {
    var calls = 0
    let values = [1, 1, 2].uniquePermutationReduce(0) { x, y in
      calls += 1
      return x * 10 + y
    }
    XCTAssertEqual(calls, 0)
    XCTAssertEqual(Array(values.prefix(2)), [112, 121])
    XCTAssertEqual(calls, 5)
  }

  func testEmptyOversizedAndOptionalResults() {
    XCTAssertEqual(Array([Int]().uniquePermutationReduce(42, +)), [42])
    let input = [1, 1, 2]
    XCTAssertTrue(Array(input.uniquePermutationReduce(ofCount: Int.max, 0, +)).isEmpty)
    XCTAssertEqual(Array(input.uniquePermutationReduce(ofCount: 0, Int?.none) { _, x in x }), [nil])
    let last = input.uniquePermutationReduce(Int?.none) { _, x in x == 2 ? nil : x }
    XCTAssertEqual(Array(last), [nil, 1, 1])
  }
}
