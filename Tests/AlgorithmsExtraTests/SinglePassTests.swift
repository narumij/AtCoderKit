import AlgorithmsExtra
import XCTest

final class SinglePassTests: XCTestCase {
  private func check<Element, Output>(
    _ values: [Element], _ consume: (AnySequence<Element>) -> Output,
    file: StaticString = #filePath, line: UInt = #line
  ) {
    var calls = 0
    let input = AnySequence {
      calls += 1
      return values.makeIterator()
    }
    _ = consume(input)
    XCTAssertEqual(calls, 1, file: file, line: line)
  }

  func testOneIteratorForEachOperation() {
    let xs = [1, 2, 3]
    check(xs) { $0.maybeCollect { $0 } }
    check(xs) { $0.maybeMap { $0 } }
    check(xs) { $0.maybeReduce(0, +) }
    check(xs) { $0.maybeReductions(0, +) }
    check(xs) { $0.selections { _, x in x } }
    check(xs) { $0.maybeSelections { _, x in x } }
    check(xs) { $0.transduce(0) { ($0 + $1, $1) } }
    check(xs) { $0.maybeTransduce(0) { ($0 + $1, $1) } }
    check(xs) { $0.subsetReduce(0, +) }

    func success(_ n: Int) -> Result<Int, Never> { .success(n) }
    check(xs) { $0.resultCollect(success) }
    check(xs) { $0.resultReduce(0) { success($0 + $1) } }
    check(xs) { $0.resultReductions(0) { success($0 + $1) } }
    check(xs) { $0.resultSelections { _, x in success(x) } }
    check(xs) { $0.resultTransduce(0) { Result<(Int, Int), Never>.success(($0 + $1, $1)) } }
    check(xs.map(success)) { $0.resultCollect() }
    check(xs.map(Optional.some)) { $0.maybeCollect() }

    let axes = [[1], [2, 3]]
    check(axes) { $0.productReduce(0, +) }
    check(axes) { $0.flatCollect() }
    check(axes) { Array($0.lazy.flatCollect()) }
  }

  func testLazyBranchesReuseSinglePassInputs() {
    let xs = [1, 2, 3]
    func input() -> AnyIterator<Int> { AnyIterator(xs.makeIterator()) }
    func choices(_ prefix: [Int], _ x: Int) -> [Int] {
      prefix.last == 0 && x == 2 ? [] : [0, x]
    }
    func step(_ state: Int, _ x: Int) -> [Int] {
      state == 0 && x == 2 ? [] : [state, state + x]
    }
    func emit(_ state: Int, _ x: Int) -> [(Int, Bool)] {
      step(state, x).map { ($0, $0 != state) }
    }
    XCTAssertEqual(Array(input().lazy.flatSelections(choices)), xs.flatSelections(choices))
    XCTAssertEqual(Array(input().lazy.flatReductions(0, step)), xs.flatReductions(0, step))
    let paths = Array(input().lazy.flatTransduce(0, emit))
    let expected = xs.flatTransduce(0, emit)
    XCTAssertEqual(paths.map(\.accumulator), expected.map(\.accumulator))
    XCTAssertEqual(paths.map(\.outputs), expected.map(\.outputs))
  }

  func testLazyPruningLeavesRemainingInputUnread() {
    let a = AnyIterator([1, 2].makeIterator())
    let b = AnyIterator([1, 2].makeIterator())
    let c = AnyIterator([1, 2].makeIterator())
    XCTAssertTrue(Array(a.lazy.flatSelections { _, _ in [Int]() }).isEmpty)
    XCTAssertTrue(Array(b.lazy.flatReductions(0) { _, _ in [Int]() }).isEmpty)
    XCTAssertTrue(Array(c.lazy.flatTransduce(0) { _, _ in [(Int, Bool)]() }).isEmpty)
    XCTAssertEqual(a.next(), 2)
    XCTAssertEqual(b.next(), 2)
    XCTAssertEqual(c.next(), 2)
  }
}
