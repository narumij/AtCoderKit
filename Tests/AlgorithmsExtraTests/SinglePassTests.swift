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
    check(axes) { Array($0.productReductions(0, +)) }
    check(axes) { $0.flatCollect() }
    check(axes) { Array($0.lazy.flatCollect()) }
  }
}
