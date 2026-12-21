import AtCoderKit
import XCTest

final class TransduceTests: XCTestCase {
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
      for xs in [-1, 0, 1].repeatedPermutations(ofCount: length) {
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
