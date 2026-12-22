import AlgorithmsExtra
import XCTest

final class FlatReduceTests: XCTestCase {
  func testSinglePassStopsWhenAllBranchesEnd() {
    let input = AnyIterator([1, 2, 3].makeIterator())
    let values = input.flatReduce(0) { state, x in
      x == 2 ? [] : [state, state + x]
    }
    XCTAssertEqual(values, [])
    XCTAssertEqual(input.next(), 3)
  }

  func testThrowStopsBeforeNextBranchAndInput() {
    enum Failure: Error { case stop }
    let input = AnyIterator([1, 2, 3].makeIterator())
    var visited = [Int]()
    XCTAssertThrowsError(try input.flatReduce(0) { state, x -> [Int] in
      visited.append(state)
      if x == 2 { throw Failure.stop }
      return [1, 2]
    })
    XCTAssertEqual(visited, [0, 1])
    XCTAssertEqual(input.next(), 3)
  }

  func testSingleChoiceMatchesReduce() {
    let xs = [1, 2, 3]
    XCTAssertEqual(Array(xs.lazy.flatReduce(0) { [$0 + $1] }), [xs.reduce(0, +)])
  }

  func test_emptyInputAndOptionalStates() {
    let empty = [Int]().lazy.flatReduce(Int?.none) { _, _ in [Int?]() }
    XCTAssertEqual(Array(empty), [nil])
    let rows = [1].lazy.flatReduce(Int?.none) { _, x in [nil, x] }
    XCTAssertEqual(Array(rows), [nil, 1])
  }

  func test_matchesEagerFoldWithDeadEndsAndSinglePassChoices() {
    let input = [0, 1, 2, 3].dropFirst()
    func step(_ state: Int, _ x: Int) -> [Int] {
      state == 1 ? [] : [state * 10, state * 10 + x]
    }
    let expected = input.reduce([0]) { states, x in states.flatMap { step($0, x) } }
    let rows = input.lazy.flatReduce(0) { state, x in AnyIterator(step(state, x).makeIterator()) }
    XCTAssertEqual(Array(rows), expected)
    XCTAssertEqual(Array(rows), [0, 3, 20, 23])
  }

  func test_firstResultDoesNotVisitOtherBranches() {
    var calls = 0
    let rows = (0..<10).lazy.flatReduce(0) { value, _ in
      calls += 1
      return [value * 2, value * 2 + 1]
    }
    XCTAssertEqual(calls, 0)
    XCTAssertEqual(Array(rows.prefix(1)), [0])
    XCTAssertEqual(calls, 10)
  }

  func test_documentedOrderAndDuplicates() {
    let rows = [[1, 2], [3, 4], [5, 6]]
    let numbers = rows.lazy.flatReduce(0) { value, digits in
      digits.lazy.map { value * 10 + $0 }
    }
    XCTAssertEqual(Array(numbers.prefix(3)), [135, 136, 145])
    XCTAssertEqual(Array([1, 1].lazy.flatReduce(0) { s, x in [s, s + x] }), [0, 1, 1, 2])
  }

  func test_deepSingleBranch() {
    let rows = (0..<10_000).lazy.flatReduce(0) { count, _ in CollectionOfOne(count + 1) }
    XCTAssertEqual(Array(rows), [10_000])
  }

  // ABC015 C — 各行から一つずつ選ぶ。途中状態は選択済みの列を持たず XOR だけでよい。
  func testXorByChoosingOneValuePerRow() {
    let rows = [[1, 2], [3, 4], [2, 7]]
    let values = rows.lazy.flatReduce(0) { xor, row in row.lazy.map { xor ^ $0 } }
    XCTAssertEqual(Array(values), AnyIterator(rows.makeIterator()).productReduce(0, ^))
    XCTAssertTrue(values.contains(0))
  }
}
