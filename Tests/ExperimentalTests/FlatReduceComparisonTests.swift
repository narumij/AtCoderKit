import AlgorithmsExtra
import XCTest

/// selections と比較するため、選択済みの列を状態として渡す。
func selectionsViaFoldM<Choices: Sequence>(
  ofCount k: Int,
  choices: @escaping ([Choices.Element]) -> Choices
) -> some Sequence<[Choices.Element]> {
  precondition(k >= 0)
  return (0..<k).flatReduce([Choices.Element]()) { prefix, _ in
    choices(prefix).lazy.map { prefix + [$0] }
  }
}

final class FlatReduceComparisonTests: XCTestCase {
  // ABC335 B
  func test_matchesSelections() {
    func choices(_ prefix: [Int]) -> ClosedRange<Int> {
      0...(4 - prefix.reduce(0, +))
    }
    for k in 0...4 {
      let expected = selections(ofCount: k, choices: choices)
      XCTAssertEqual(Array(selectionsViaFoldM(ofCount: k, choices: choices)), Array(expected))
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
    let rows = selectionsViaFoldM(ofCount: 10, choices: choices)
    XCTAssertEqual(calls, 0)
    let first = Array(rows.prefix(1))
    XCTAssertEqual(first, [Array(repeating: 0, count: 10)])
    XCTAssertEqual(calls, 10)
    XCTAssertEqual(pulled, 10)

    calls = 0
    pulled = 0
    XCTAssertEqual(Array(selections(ofCount: 10, choices: choices).prefix(1)), first)
    XCTAssertEqual(calls, 10)
    XCTAssertEqual(pulled, 10)
  }

  // ABC015 C — 各行から一つずつ選ぶ。途中状態は選択済みの列を持たず XOR だけでよい。
  func test_productReductions() {
    let rows = [[1, 2], [3, 4], [2, 7]]
    let values = rows.flatReduce(0) { xor, row in row.lazy.map { xor ^ $0 } }
    XCTAssertEqual(Array(values), rows.productReductions(0, ^))
    XCTAssertTrue(values.contains(0))
  }
}
