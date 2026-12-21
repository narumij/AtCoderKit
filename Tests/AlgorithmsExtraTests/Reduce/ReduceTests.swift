import AlgorithmsExtra
import XCTest

final class ReduceTests: XCTestCase {
  func testDeferredAndStandardOverloads() {
    var reads = 0
    let source = [1, 2, 3].lazy.map { reads += 1; return $0 }
    let differences = source.reduce(initial: 0, -)
    XCTAssertEqual(reads, 0)
    XCTAssertEqual(Array(differences.prefix(2)), [-1, -3])
    XCTAssertEqual(reads, 2)
    XCTAssertEqual(Array(differences), [-1, -3, -6])
    let sum = source.reduce(0, +)
    XCTAssertEqual(sum, 6)
  }

  func testStateAndOutputAreIndependent() {
    let input = AnyIterator([1, 2, 3].makeIterator())
    let paths = input.lazy.reduce(initial: (accumulator: 0, outputs: [Int]())) { path, x in
      (path.accumulator + x, path.outputs + [x * x])
    }
    var iterator = paths.makeIterator()
    XCTAssertEqual(iterator.next()?.outputs, [1])
    XCTAssertEqual(iterator.next()?.accumulator, 3)
    XCTAssertEqual(input.next(), 3)
  }

  func testOptionalState() {
    let values = [1, 2, 3].lazy.reduce(initial: Int?.none) { _, x in x == 2 ? nil : x }
    XCTAssertEqual(Array(values), [1, nil, 3])
  }

  func testEmptyAndDeep() {
    XCTAssertEqual(Array([Int]().lazy.reduce(initial: 7, +)), [])
    let sums = (1...).lazy.reduce(initial: 0, +)
    XCTAssertEqual(Array(sums.prefix(3)), [1, 3, 6])
    XCTAssertEqual(sums.prefix(100_000).reduce(0) { _, x in x }, 5_000_050_000)
  }
}
