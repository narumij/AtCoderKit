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
    check(xs) { $0.maybeReduce(0, +) }
    check(xs) { $0.maybeReductions(0, +) }
    check(xs) { $0.transduce(0) { ($0 + $1, $1) } }
    check(xs) { $0.maybeTransduce(0) { ($0 + $1, $1) } }
    check(xs) { $0.reduceSubsets(0, +) }

    func success(_ n: Int) -> Result<Int, Never> { .success(n) }
    check(xs) { $0.resultCollect(success) }
    check(xs) { $0.resultReduce(0) { success($0 + $1) } }
    check(xs) { $0.resultReductions(0) { success($0 + $1) } }
    check(xs) { $0.resultTransduce(0) { Result<(Int, Int), Never>.success(($0 + $1, $1)) } }
    check(xs.map(success)) { $0.resultCollect { $0 } }
    check(xs.map(Optional.some)) { $0.maybeCollect { $0 } }

    let axes = [[1], [2, 3]]
    check(axes) { $0.reduceProduct(0, +) }
    check(axes) { $0._sequenceA() }
    check(axes) { Array($0.lazy._sequenceA()) }
    check(axes) { $0.flatCollect { $0 } }
    check(axes) { Array($0.lazy.flatCollect { $0 }) }
  }

  func testLazyBranchesReuseSinglePassInputs() {
    let xs = [1, 2, 3]
    func input() -> AnyIterator<Int> { AnyIterator(xs.makeIterator()) }
    func step(_ state: Int, _ x: Int) -> [Int] {
      state == 0 && x == 2 ? [] : [state, state + x]
    }
    func emit(_ state: Int, _ x: Int) -> [(Int, Bool)] {
      step(state, x).map { ($0, $0 != state) }
    }
    XCTAssertEqual(Array(input().lazy.flatReductions(0, step)), xs.flatReductions(0, step))
    let paths = Array(input().lazy.flatTransduce(0, emit))
    let expected = xs.flatTransduce(0, emit)
    XCTAssertEqual(paths.map(\.accumulator), expected.map(\.accumulator))
    XCTAssertEqual(paths.map(\.outputs), expected.map(\.outputs))
  }

  func testLazyPruningLeavesRemainingInputUnread() {
    let b = AnyIterator([1, 2].makeIterator())
    let c = AnyIterator([1, 2].makeIterator())
    XCTAssertTrue(Array(b.lazy.flatReductions(0) { _, _ in [Int]() }).isEmpty)
    XCTAssertTrue(Array(c.lazy.flatTransduce(0) { _, _ in [(Int, Bool)]() }).isEmpty)
    XCTAssertEqual(b.next(), 2)
    XCTAssertEqual(c.next(), 2)
  }

  func testMapAfterLazyOperationsOnlyVisitsRequestedOutputs() {
    let xs = [1, 2, 3].lazy
    var calls = 0
    func visit<T>(_ value: T) -> Int {
      calls += 1
      return calls
    }
    let a = xs.transduce(0) { ($0 + $1, $1) }.map(visit)
    let b = xs.flatReduce(0) { [$0, $0 + $1] }.map(visit)
    let c = xs.flatTransduce(0) { [($0, $1), ($0 + $1, $1)] }.map(visit)
    let d = xs.flatReductions(0) { [$0, $0 + $1] }.map(visit)
    let e = xs.flatReductions { [$0, $0 + $1] }.map(visit)
    let f = xs.flatCollect { [0, $0] }.map(visit)
    XCTAssertEqual(calls, 0)
    XCTAssertEqual(Array(a.prefix(1)), [1])
    XCTAssertEqual(Array(b.prefix(1)), [2])
    XCTAssertEqual(Array(c.prefix(1)), [3])
    XCTAssertEqual(Array(d.prefix(1)), [4])
    XCTAssertEqual(Array(e.prefix(1)), [5])
    XCTAssertEqual(Array(f.prefix(1)), [6])
    XCTAssertEqual(calls, 6)
  }
}
