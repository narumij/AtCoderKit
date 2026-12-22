import Algorithms
import AlgorithmsExtra
import XCTest

final class FlatReductionsTests: XCTestCase {
  func testHistoriesAndFinalStates() {
    let xs = [1, 2]
    func step(_ s: Int, _ x: Int) -> AnyIterator<Int> {
      AnyIterator([s, s + x].makeIterator())
    }
    let histories = xs.flatReductions(0, step)
    XCTAssertEqual(histories, [[0, 0, 0], [0, 0, 2], [0, 1, 1], [0, 1, 3]])
    XCTAssertEqual(Array(xs.lazy.flatReductions(0, step)), histories)
    XCTAssertEqual(histories.map { $0.last! }, xs.flatReduce(0, step))
  }

  func testEmptyInputAndPruning() {
    func step(_ s: Int, _ x: Int) -> [Int] { x == 0 ? [] : [s, s] }
    for xs in [[], [1], [1, 0]] {
      let expected = xs.isEmpty ? [[7]] : xs.count == 1 ? [[7, 7], [7, 7]] : []
      XCTAssertEqual(xs.flatReductions(7, step), expected)
      XCTAssertEqual(Array(xs.lazy.flatReductions(7, step)), expected)
    }
  }

  func testOptionalStateIsNotAnEmptyPrefix() {
    func step(_ s: Int?, _ x: Int) -> [Int?] { [s == nil ? x : nil] }
    let expected: [[Int?]] = [[7, nil, 2]]
    XCTAssertEqual([1, 2].flatReductions(7 as Int?, step), expected)
    XCTAssertEqual(Array([1, 2].lazy.flatReductions(7 as Int?, step)), expected)
  }

  func testFirstHistoryDoesNotExpandSiblings() {
    var visited = [Int]()
    let paths = [1, 2].lazy.flatReductions(0) { state, _ in
      visited.append(state)
      return [state + 1, state + 2]
    }
    XCTAssertEqual(visited, [])
    XCTAssertEqual(Array(paths.prefix(1)), [[0, 1, 2]])
    XCTAssertEqual(visited, [0, 1])
  }

  func testWithoutInitialValue() {
    for xs in [[], [10], [10, 3, 2]] {
      let expected = xs.reductions(-)
      XCTAssertEqual(xs.flatReductions { [$0 - $1] }, [expected])
      XCTAssertEqual(Array(xs.lazy.flatReductions { [$0 - $1] }), [expected])
    }
  }

  func testBranchesWithoutInitialValue() {
    let xs = [1, 2, 3]
    func step(_ s: Int, _ x: Int) -> [Int] { s == 3 ? [] : [s, s + x, s] }
    let expected = [[1, 1, 1], [1, 1, 4], [1, 1, 1]] + [[1, 1, 1], [1, 1, 4], [1, 1, 1]]
    XCTAssertEqual(xs.flatReductions(step), expected)
    XCTAssertEqual(Array(AnyIterator(xs.makeIterator()).lazy.flatReductions(step)), expected)
    let input = AnyIterator(xs.makeIterator())
    let paths = input.lazy.flatReductions { _, _ in [Int]() }
    XCTAssertTrue(Array(paths).isEmpty)
    XCTAssertEqual(input.next(), 3)
  }
}
