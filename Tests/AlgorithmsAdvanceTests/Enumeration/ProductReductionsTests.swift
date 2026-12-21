import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class ProductReductionsTests: XCTestCase {
  func testProductAtEveryPrefix() {
    XCTAssertEqual(Array([[1, 2], [3, 4]].productReductions(0, +)), [[0], [1, 2], [4, 5, 5, 6]])
    for n in 0...4 {
      for input in [[], [1], [2, 2], [3, 4]].repeatedPermutations(ofCount: n) {
        let layers = Array(input.productReductions(0) { 10 * $0 + $1 })
        XCTAssertEqual(layers.count, n + 1)
        for (i, layer) in layers.enumerated() {
          XCTAssertEqual(layer, input.prefix(i).productReduce(0) { 10 * $0 + $1 })
        }
      }
    }
  }

  func testNoLookaheadAndSinglePass() {
    var reads = 0
    let axes = AnyIterator { () -> [Int]? in
      reads += 1
      return [reads, reads + 1]
    }
    var calls = 0
    let layers = axes.productReductions(0) { a, b in calls += 1; return a + b }
    var cursor = layers.makeIterator()
    XCTAssertEqual(cursor.next(), [0])
    XCTAssertEqual(reads, 0)
    XCTAssertEqual(cursor.next(), [1, 2])
    XCTAssertEqual(reads, 1)
    XCTAssertEqual(calls, 2)
    XCTAssertEqual(cursor.next(), [3, 4, 4, 5])
    XCTAssertEqual(reads, 2)
    XCTAssertEqual(calls, 6)
  }

  func testOneInputIteratorPerTraversal() {
    var calls = 0
    let axes = AnySequence {
      calls += 1
      return [[1], [2]].makeIterator()
    }
    let layers = axes.productReductions(0, +)
    var a = layers.makeIterator()
    var b = layers.makeIterator()
    XCTAssertEqual(a.next(), [0])
    XCTAssertEqual(a.next(), [1])
    XCTAssertEqual(calls, 1)
    XCTAssertEqual(b.next(), [0])
    XCTAssertEqual(b.next(), [1])
    XCTAssertEqual(a.next(), [3])
    XCTAssertEqual(b.next(), [3])
    XCTAssertNil(a.next())
    XCTAssertNil(b.next())
    XCTAssertEqual(calls, 2)
  }

  func testEmptyLayerDoesNotEndInput() {
    let layers = [[1], [], [2]].productReductions(0, +)
    XCTAssertEqual(Array(layers), [[0], [1], [], []])
    XCTAssertEqual(Array(layers), [[0], [1], [], []])
  }
}
