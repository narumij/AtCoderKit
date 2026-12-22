import AlgorithmsExtra
import XCTest

final class MaybeSelectionsTests: XCTestCase {
  func testParents() {
    func depth(_ prefix: [Int], _ parent: Int) -> Int? {
      if parent == -1 { return 0 }
      return prefix.indices.contains(parent) ? prefix[parent] + 1 : nil
    }
    XCTAssertEqual([Int]().maybeSelections(depth), [])
    XCTAssertEqual([-1, 0, 1, 0].maybeSelections(depth), [0, 1, 2, 1])
    let input = AnyIterator([-1, 2, 0].makeIterator())
    XCTAssertNil(input.maybeSelections(depth))
    XCTAssertEqual(input.next(), 0)
  }

  func testThrowStopsBeforeNextInput() {
    enum Failure: Error { case stop }
    let input = AnyIterator([1, 2, 3].makeIterator())
    XCTAssertThrowsError(try input.maybeSelections { _, x -> Int? in
      if x == 2 { throw Failure.stop }
      return x
    }) { error in
      XCTAssertEqual(error as? Failure, .stop)
    }
    XCTAssertEqual(input.next(), 3)
  }
}
