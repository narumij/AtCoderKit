import AlgorithmsExtra
import XCTest

final class FlatReduceComparisonTests: XCTestCase {
  // ABC335 B
  func test_matchesSelections() {
    func choices(_ prefix: [Int]) -> ClosedRange<Int> {
      0...(4 - prefix.reduce(0, +))
    }
    for k in 0...4 {
      let expected = selectionsUsingStack(ofCount: k, choices: choices)
      XCTAssertEqual(Array((0..<k).lazy.flatSelections { prefix, _ in choices(prefix) }), Array(expected))
    }
  }

  func test_firstSolutionOnly() {
    var calls = 0
    var pulled = 0
    func choices(_ prefix: [Int]) -> AnyIterator<Int> {
      calls += 1
      var bits = [0, 1].makeIterator()
      return AnyIterator {
        pulled += 1
        return bits.next()
      }
    }
    let rows = (0..<10).lazy.flatSelections { prefix, _ in choices(prefix) }
    XCTAssertEqual(calls, 0)
    let first = Array(rows.prefix(1))
    XCTAssertEqual(first, [Array(repeating: 0, count: 10)])
    XCTAssertEqual(calls, 10)
    XCTAssertEqual(pulled, 10)

    calls = 0
    pulled = 0
    XCTAssertEqual(Array(selectionsUsingStack(ofCount: 10, choices: choices).prefix(1)), first)
    XCTAssertEqual(calls, 10)
    XCTAssertEqual(pulled, 10)
  }

  // ABC015 C — 各行から一つずつ選ぶ。途中状態は選択済みの列を持たず XOR だけでよい。
  func test_productReduce() {
    let rows = [[1, 2], [3, 4], [2, 7]]
    let values = rows.lazy.flatReduce(0) { xor, row in row.lazy.map { xor ^ $0 } }
    XCTAssertEqual(Array(values), AnyIterator(rows.makeIterator()).productReduce(0, ^))
    XCTAssertTrue(values.contains(0))
  }
}
