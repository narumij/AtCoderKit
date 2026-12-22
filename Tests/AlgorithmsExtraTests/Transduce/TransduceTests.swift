import AlgorithmsExtra
import XCTest

final class TransduceTests: XCTestCase {
  func testLazyMatchesEagerOutputs() {
    func step(_ carry: Int, _ sum: Int) -> (Int, Int) {
      let total = carry + sum
      return (total / 10, total % 10)
    }
    for input in [[], [17], [17, 9, 9]] {
      XCTAssertEqual(Array(input.lazy.transduce(0, step)), input.transduce(0, step).outputs)
    }
  }

  func testBothFormsMatchReductionWithOptionalOutputs() {
    func step(_ sum: Int, _ x: Int) -> (Int, String?) {
      (sum + x, x == 0 ? nil : String(sum))
    }
    for n in 0...6 {
      for input in repeatElement([0, 1], count: n).cartesianProduct() {
        let expected = input.reduce((accumulator: 0, outputs: [String?]())) { path, x in
          let (next, output) = step(path.accumulator, x)
          return (accumulator: next, outputs: path.outputs + [output])
        }
        let eager = input.transduce(0, step)
        XCTAssertEqual(eager.accumulator, expected.accumulator)
        XCTAssertEqual(eager.outputs, expected.outputs)
        XCTAssertEqual(Array(input.lazy.transduce(0, step)), expected.outputs)
      }
    }
  }

  func testLazySinglePassDoesNotReadAhead() {
    var reads = 0
    let source = AnyIterator<Int> { reads += 1; return reads }
    let sums = source.lazy.transduce(0) { ($0 + $1, $0 + $1) }
    XCTAssertEqual(reads, 0)
    XCTAssertEqual(Array(sums.prefix(3)), [1, 3, 6])
    XCTAssertEqual(reads, 3)
  }

  func testLazyKeepsOptionalOutputsAndSeparateIterators() {
    let values = [1, 1, 2].lazy.transduce(Set<Int>()) { seen, x -> (Set<Int>, Int?) in
      var next = seen
      let inserted = next.insert(x).inserted
      return (next, inserted ? x : nil)
    }
    var a = values.makeIterator()
    var b = values.makeIterator()
    XCTAssertEqual(a.next(), .some(1))
    XCTAssertEqual(a.next(), .some(nil))
    XCTAssertEqual(b.next(), .some(1))
    XCTAssertEqual(a.next(), .some(2))
    XCTAssertEqual(Array(values), [1, nil, 2])
  }

  func testLazyOutputCanDifferFromAccumulator() {
    let output = [1, 2, 3].lazy.transduce(0) { sum, n in (sum + n, String(sum + n)) }
    XCTAssertEqual(Array(output), ["1", "3", "6"])
  }

  func testCarry() {
    let (carry, digits) = [17, 9, 9].transduce(0) { carry, sum in
      let total = sum + carry
      return (total / 10, total % 10)
    }
    XCTAssertEqual(carry, 1)
    XCTAssertEqual(digits, [7, 0, 0])
  }

  func testEmptyInput() {
    let result = [Int]().transduce(7) { _, _ -> (Int, String) in
      XCTFail("Unexpected step")
      return (7, "")
    }
    XCTAssertEqual(result.accumulator, 7)
    XCTAssertEqual(result.outputs, [])
  }

  func testSinglePassAndOptionalOutput() {
    let it = AnyIterator([3, 1, 3].makeIterator())
    let result = it.transduce(Set<Int>()) { seen, x -> (Set<Int>, String?) in
      var next = seen
      let inserted = next.insert(x).inserted
      return (next, inserted ? String(x) : nil)
    }
    XCTAssertEqual(result.accumulator, Set([1, 3]))
    XCTAssertEqual(result.outputs, ["3", "1", nil])
  }

  func testSplittingAtEveryBoundary() {
    func step(_ balance: Int, _ change: Int) -> (Int, Bool) {
      let next = balance + change
      return (next, next < 0)
    }
    for length in 0...5 {
      for xs in repeatElement([-1, 0, 1], count: length).cartesianProduct() {
        let whole = xs.transduce(0, step)
        for cut in 0...length {
          let left = xs.prefix(cut).transduce(0, step)
          let right = xs.dropFirst(cut).transduce(left.accumulator, step)
          XCTAssertEqual(right.accumulator, whole.accumulator)
          XCTAssertEqual(left.outputs + right.outputs, whole.outputs)
        }
      }
    }
  }

  func testOnePassAndThrow() {
    enum Stop: Error { case failed }
    let it = AnyIterator([1, 2, 3].makeIterator())
    XCTAssertThrowsError(try it.transduce(0) { total, x -> (Int, String) in
      if x == 2 { throw Stop.failed }
      return (total + x, String(total + x))
    })
    XCTAssertEqual(it.next(), 3)
  }
}
